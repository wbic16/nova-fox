#!/usr/bin/env python3
"""test_mp_relay — the MP-1 relay's unit pins, no browser.

Codec round-trips (masked client frames, fragmentation), room
law (roster is the echo, relay never echoes to the sender, part
removes), membership law (one connection per fox, the 40 cap).
Run: python3 test_mp_relay.py — exit 0 is green.
"""
import json
import struct
import sys

import mp_relay as mp

passed = failed = 0


def check(name, cond, extra=""):
    global passed, failed
    if cond:
        passed += 1
        print("  ok  %s" % name)
    else:
        failed += 1
        print("FAIL  %s %s" % (name, extra))


def client_frame(payload: bytes, opcode=1, fin=True, mask=b"\x01\x02\x03\x04"):
    n = len(payload)
    b0 = (0x80 if fin else 0) | opcode
    if n < 126:
        head = struct.pack("!BB", b0, 0x80 | n)
    else:
        head = struct.pack("!BBH", b0, 0x80 | 126, n)
    masked = bytes(c ^ mask[j % 4] for j, c in enumerate(payload))
    return head + mask + masked


class FakeSock:
    def __init__(self):
        self.sent = bytearray()
        self.closed = False

    def sendall(self, data):
        self.sent += data

    def shutdown(self, how):
        pass

    def close(self):
        self.closed = True


def frames_received(sock):
    p = mp.WSParser()
    return [(op, pl) for (op, pl) in p.feed(bytes(sock.sent)) if op is not None]


def json_received(sock):
    out = []
    for op, pl in frames_received(sock):
        if op == mp.OP_TEXT:
            out.append(json.loads(pl.decode("utf-8")))
    return out


def mkconn(relay, sub, name=None):
    c = mp.Conn(FakeSock())
    c.sub = sub
    c.name = name or sub
    c.last_state = None
    return c


# ---------- codec ----------
check("codec: the RFC 6455 accept vector",
      mp.ws_accept("dGhlIHNhbXBsZSBub25jZQ==") == "s3pPLMBiTxaQ9kYGzzhZRbK+xOo=")
p = mp.WSParser()
msgs = p.feed(client_frame(b'{"t":"ping"}'))
check("codec: a masked client frame parses whole",
      msgs == [(mp.OP_TEXT, b'{"t":"ping"}')], repr(msgs))
p = mp.WSParser()
msgs = p.feed(client_frame(b'{"t":"s",', fin=False) +
              client_frame(b'"p":[1,2,3]}', opcode=0, fin=True))
texts = [pl for (op, pl) in msgs if op == mp.OP_TEXT]
check("codec: fragments assemble into one message",
      texts == [b'{"t":"s","p":[1,2,3]}'], repr(msgs))
p = mp.WSParser()
msgs = p.feed(mp.ws_encode(b'{"t":"pong"}'))
check("codec: a server frame parses whole",
      msgs == [(mp.OP_TEXT, b'{"t":"pong"}')], repr(msgs))
p = mp.WSParser()
big = b"x" * 300
msgs = p.feed(client_frame(big))
check("codec: a 16-bit length frame parses", msgs == [(mp.OP_TEXT, big)])
p = mp.WSParser()
half = client_frame(b'{"t":"ping"}')
msgs = p.feed(half[:4])
check("codec: a partial frame waits", msgs == [])
msgs = p.feed(half[4:])
check("codec: the rest of the frame completes it",
      msgs == [(mp.OP_TEXT, b'{"t":"ping"}')], repr(msgs))

# ---------- rooms ----------
logs = []
relay = mp.MpRelay(lambda m: logs.append(m))
a = mkconn(relay, "fox-a", "A")
b = mkconn(relay, "fox-b", "B")
roster, err = relay.join(a, "nova")
check("room: the first fox's echo is an empty room",
      err is None and roster == [], repr(roster))
roster, err = relay.join(b, "nova")
check("room: the second fox's echo names the first",
      err is None and [r["id"] for r in roster] == ["fox-a"], repr(roster))
check("room: membership is by fox", set(relay.rooms["nova"].members) ==
      {"fox-a", "fox-b"})
a.last_state = {"p": [1, 2, 3], "h": 0.5}
c = mkconn(relay, "fox-c", "C")
roster, _ = relay.join(c, "nova")
ra = [r for r in roster if r["id"] == "fox-a"][0]
check("room: the echo carries a fox's last known stand",
      ra.get("p") == [1, 2, 3] and ra.get("h") == 0.5, repr(ra))
relay.rooms["nova"].relay(a, mp.ws_encode(b"state-bytes"))
check("relay: the room hears a fox's state",
      bytes(b.sock.sent) == mp.ws_encode(b"state-bytes"))
check("relay: the sender never hears itself", bytes(a.sock.sent) == b"")
relay.part(b)
check("room: a parted fox leaves the roster",
      set(relay.rooms["nova"].members) == {"fox-a", "fox-c"})
notes = json_received(a.sock)
check("room: the part is broadcast to those who remain",
      any(m.get("t") == "part" and m.get("id") == "fox-b" for m in notes),
      repr(notes))
relay.part(b)  # already gone: no second broadcast, no error
notes2 = json_received(a.sock)
check("room: a double part broadcasts once",
      len([m for m in notes2 if m.get("t") == "part"]) == 1)

# rooms are walls: another realm hears nothing
d = mkconn(relay, "fox-d", "D")
relay.join(d, "ashfall")
before = bytes(d.sock.sent)
relay.rooms["nova"].relay(a, mp.ws_encode(b"nova-only"))
check("room: a state never crosses the realm wall",
      bytes(d.sock.sent) == before)

# one connection per fox: a newer hello replaces the older
a2 = mkconn(relay, "fox-a", "A")
relay.join(a2, "nova")
check("room: a fox's newer hello replaces its older connection",
      relay.rooms["nova"].members.get("fox-a") is a2 and a.sock.closed)

# the cap is the raid size
relay2 = mp.MpRelay(lambda m: None)
for i in range(mp.ROOM_CAP):
    _, err = relay2.join(mkconn(relay2, "fox-%02d" % i), "nova")
    assert err is None
over = mkconn(relay2, "fox-over")
_, err = relay2.join(over, "nova")
check("room: the 41st fox is turned away (cap 40)", err == "full")
_, err = relay2.join(over, "ashfall")
check("room: a full room does not bar the realm next door", err is None)

# ---------- households: co-location across realms ----------
hrelay = mp.MpRelay(lambda m: None)
hx = mkconn(hrelay, "fox-x", "X"); hx.ip = "10.0.0.1"
hy = mkconn(hrelay, "fox-y", "Y"); hy.ip = "10.0.0.1"
hz = mkconn(hrelay, "fox-z", "Z"); hz.ip = "10.0.0.2"
hrelay.join(hx, "nova")
hrelay.join(hy, "ashfall")
hrelay.join(hz, "nova")
check("house: same-egress foxes list each other across realms",
      [e["id"] for e in hrelay.house_roster_for(hx)] == ["fox-y"] and
      [e["id"] for e in hrelay.house_roster_for(hy)] == ["fox-x"],
      repr(hrelay.house_roster_for(hx)))
check("house: the roster names the realm each fox stands in",
      hrelay.house_roster_for(hx)[0].get("realm") == "ashfall")
check("house: a different egress is not the household",
      hrelay.house_roster_for(hz) == [])
hrelay.relay_union(hy, mp.ws_encode(b"cross-realm-state"))
check("house: a household fox's state crosses the realm wall",
      bytes(hx.sock.sent) == mp.ws_encode(b"cross-realm-state"))
check("house: a fox outside the household and the room hears nothing",
      bytes(hz.sock.sent) == b"")
# dedupe: same realm AND same household -> one copy, never two
hrelay2 = mp.MpRelay(lambda m: None)
p1 = mkconn(hrelay2, "fox-p", "P"); p1.ip = "10.0.0.9"
p2 = mkconn(hrelay2, "fox-q", "Q"); p2.ip = "10.0.0.9"
hrelay2.join(p1, "nova")
hrelay2.join(p2, "nova")
hrelay2.relay_union(p2, mp.ws_encode(b"once-only"))
check("house: room+household membership still delivers once",
      bytes(p1.sock.sent) == mp.ws_encode(b"once-only"),
      repr(bytes(p1.sock.sent)))
check("house: the sender never hears itself on either road",
      bytes(p2.sock.sent) == b"")
# a room move keeps the household; a part leaves it
hrelay.move(hy, "nova")
check("house: a realm move keeps the household, realm updated",
      [e["id"] for e in hrelay.house_roster_for(hx)] == ["fox-y"] and
      hrelay.house_roster_for(hx)[0].get("realm") == "nova")
hrelay.part(hy)
check("house: a parted fox leaves the household",
      hrelay.house_roster_for(hx) == [])

print("\n%d passed, %d failed" % (passed, failed))
sys.exit(1 if failed else 0)
