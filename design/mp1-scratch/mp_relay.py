#!/usr/bin/env python3
"""mp_relay — Nova Fox multiplayer presence relay (MP-1, build 42).

Will (EE ~1151): "multiplayer on launch day if we can make it
happen with echolocation and web sockets." EE ~1153: "players get
stronger together." EE ~1154: "echolocation heals your friends."

The gateway's websocket room relay. A fox announces itself to its
realm's room (the hello, carrying its phext.tech login token); the
server answers with the echo — the room roster — and then relays
each fox's state to the room as it moves. Realm-scoped rooms only:
a fox hears only its own realm. One connection per fox (login
sub): a second hello from the same fox replaces the first.

The server is a RELAY, not an authority (v1, named): positions are
client-reported, movement is not validated server-side, and every
judgment that touches a fox's own state — its strength-in-numbers
bonus, its pulse healing — is made by the receiving client, which
is authoritative over its own fox. What the server does enforce:
the login (an unauthenticated connection is refused), the room
cap (40 — the raid size), the room walls (a state is relayed only
inside its sender's room), and silence discipline (a connection
unheard for HEARTBEAT_DEAD_MS is dropped and its part broadcast).

Stdlib only, like the gateway it rides in. The wire is one JSON
object per text frame; the codec and rooms are unit-tested in
test_mp_relay.py without a browser.

Households (Will, EE ~1157: "every device on your local Wi-Fi
makes you stronger"): connections arriving from the same egress —
the peer IP the relay sees, or the X-Forwarded-For first hop when
the platform's own loopback proxy presents it — form a household:
a couch, a family's agent seats under one login. Household foxes
are told about each other across realms ({"t":"house"}) and their
state and pulses relay across realms too. The signal is
connection co-location, honestly named — no device census is
claimed or faked; a browser cannot enumerate Wi-Fi devices.
"""

import base64
import hashlib
import json
import socket
import struct
import threading
import time

WS_GUID = "258EAFA5-E914-47DA-95CA-C5AB0DC85B11"
OP_CONT, OP_TEXT, OP_BIN, OP_CLOSE, OP_PING, OP_PONG = 0, 1, 2, 8, 9, 10
MAX_FRAME = 16384          # a state frame is ~100 bytes; this is generous
ROOM_CAP = 40              # the raid size
HEARTBEAT_DEAD_MS = 30000  # unheard this long, the fox is gone
HELLO_DEADLINE_S = 10      # the first frame must be the hello


def ws_accept(key: str) -> str:
    return base64.b64encode(
        hashlib.sha1((key + WS_GUID).encode("ascii")).digest()).decode("ascii")


def ws_encode(payload: bytes, opcode: int = OP_TEXT) -> bytes:
    n = len(payload)
    if n < 126:
        head = struct.pack("!BB", 0x80 | opcode, n)
    elif n < 65536:
        head = struct.pack("!BBH", 0x80 | opcode, 126, n)
    else:
        head = struct.pack("!BBQ", 0x80 | opcode, 127, n)
    return head + payload


class WSParser:
    """Buffered RFC 6455 frame parser. feed() returns a list of
    (opcode, payload) for complete messages; fragmented messages
    are assembled and reported once, whole."""

    def __init__(self):
        self.buf = bytearray()
        self.frag = bytearray()
        self.frag_op = None

    def feed(self, data: bytes):
        self.buf += data
        out = []
        while True:
            msg = self._next()
            if msg is None:
                return out
            out.append(msg)

    def _next(self):
        b = self.buf
        if len(b) < 2:
            return None
        fin = b[0] & 0x80
        op = b[0] & 0x0F
        masked = b[1] & 0x80
        ln = b[1] & 0x7F
        i = 2
        if ln == 126:
            if len(b) < i + 2:
                return None
            ln = struct.unpack("!H", b[i:i + 2])[0]
            i += 2
        elif ln == 127:
            if len(b) < i + 8:
                return None
            ln = struct.unpack("!Q", b[i:i + 8])[0]
            i += 8
        if ln > MAX_FRAME:
            raise ValueError("frame too large")
        mask = None
        if masked:
            if len(b) < i + 4:
                return None
            mask = bytes(b[i:i + 4])
            i += 4
        if len(b) < i + ln:
            return None
        payload = bytes(b[i:i + ln])
        del b[:i + ln]
        if mask:
            payload = bytes(c ^ mask[j % 4] for j, c in enumerate(payload))
        if op == OP_CONT:
            self.frag += payload
            if fin:
                whole = (self.frag_op, bytes(self.frag))
                self.frag = bytearray()
                self.frag_op = None
                return whole
            return self._next_or_none()
        if op in (OP_CLOSE, OP_PING, OP_PONG):
            return (op, payload)
        if fin:
            return (op, payload)
        self.frag = bytearray(payload)
        self.frag_op = op
        return self._next_or_none()

    def _next_or_none(self):
        # A fragment was consumed but no message is complete; the
        # caller loop in feed() would spin on an empty buffer check,
        # so signal "no message yet" via an empty continuation read.
        return (None, None)


class Conn:
    """One fox's connection. send() is thread-safe and never raises
    into the relay: a dead socket reports False and is parted."""

    def __init__(self, sock):
        self.sock = sock
        self.sub = None
        self.name = None
        self.room = None
        self.ip = None
        self.last_state = None
        self.last_seen = time.time()
        self._send_lock = threading.Lock()
        self.alive = True

    def send(self, data: bytes) -> bool:
        with self._send_lock:
            if not self.alive:
                return False
            try:
                self.sock.sendall(data)
                return True
            except OSError:
                self.alive = False
                return False

    def send_json(self, obj) -> bool:
        return self.send(ws_encode(json.dumps(obj).encode("utf-8")))

    def close(self, code: int = 1000):
        self.alive = False
        try:
            payload = struct.pack("!H", code) if code >= 1000 else b""
            self.sock.sendall(ws_encode(payload, OP_CLOSE))
        except OSError:
            pass
        try:
            self.sock.shutdown(socket.SHUT_RDWR)
        except OSError:
            pass
        try:
            self.sock.close()
        except OSError:
            pass


class Room:
    """A realm's room: its foxes, by login sub. join/part/relay are
    the whole law of the room — relay never echoes to the sender,
    and the cap is the raid size."""

    def __init__(self, name):
        self.name = name
        self.members = {}  # sub -> Conn

    def roster_for(self, conn):
        return [{"id": c.sub, "name": c.name,
                 **({"p": c.last_state["p"], "h": c.last_state["h"]}
                    if getattr(c, "last_state", None) else {})}
                for c in self.members.values() if c is not conn]

    def join(self, conn):
        self.members[conn.sub] = conn
        conn.room = self

    def part(self, conn):
        if self.members.get(conn.sub) is conn:
            del self.members[conn.sub]
        if conn.room is self:
            conn.room = None

    def relay(self, sender, data: bytes):
        for c in list(self.members.values()):
            if c is not sender:
                c.send(data)


class MpRelay:
    def __init__(self, log):
        self.rooms = {}
        self.by_sub = {}
        self.households = {}  # egress ip -> {sub: Conn}
        self.lock = threading.Lock()
        self.log = log

    def room(self, name):
        r = self.rooms.get(name)
        if r is None:
            r = self.rooms[name] = Room(name)
        return r

    def join(self, conn, realm):
        """Place conn in realm's room. Returns (roster, error)."""
        with self.lock:
            old = self.by_sub.get(conn.sub)
            if old is not None and old is not conn:
                self._part_locked(old)
                old.close(4409)  # replaced by its own newer hello
            room = self.room(realm)
            if len(room.members) >= ROOM_CAP and conn.sub not in room.members:
                return None, "full"
            if conn.room is not None:
                self._part_locked(conn)
            roster = room.roster_for(conn)
            room.join(conn)
            self.by_sub[conn.sub] = conn
            if conn.ip:
                self.households.setdefault(conn.ip, {})[conn.sub] = conn
            return roster, None

    def move(self, conn, realm):
        with self.lock:
            if conn.room is not None:
                self._part_locked(conn)
            room = self.room(realm)
            if len(room.members) >= ROOM_CAP and conn.sub not in room.members:
                return None, "full"
            roster = room.roster_for(conn)
            room.join(conn)
            if conn.ip:
                self.households.setdefault(conn.ip, {})[conn.sub] = conn
            return roster, None

    def _part_locked(self, conn):
        room = conn.room
        if room is not None:
            room.part(conn)
            note = ws_encode(json.dumps(
                {"t": "part", "id": conn.sub}).encode("utf-8"))
            room.relay(conn, note)
        if self.by_sub.get(conn.sub) is conn:
            del self.by_sub[conn.sub]
        if conn.ip:
            house = self.households.get(conn.ip, {})
            if house.get(conn.sub) is conn:
                del house[conn.sub]

    def part(self, conn):
        with self.lock:
            self._part_locked(conn)

    # --- households: co-located connections, across realms ---
    def house_others(self, conn):
        with self.lock:
            house = self.households.get(conn.ip, {})
            return [c for c in house.values() if c is not conn]

    def house_roster_for(self, conn):
        with self.lock:
            house = self.households.get(conn.ip, {})
            out = []
            for c in house.values():
                if c is conn:
                    continue
                entry = {"id": c.sub, "name": c.name,
                         "realm": c.room.name if c.room is not None else None}
                if c.last_state:
                    entry["p"] = c.last_state["p"]
                    entry["h"] = c.last_state["h"]
                out.append(entry)
            return out

    def house_sync(self, conn):
        """Tell conn its household, and refresh every member's
        view of it. Sends happen outside the lock; Conn.send is
        thread-safe and never raises."""
        conn.send_json({"t": "house", "roster": self.house_roster_for(conn)})
        for other in self.house_others(conn):
            other.send_json({"t": "house",
                             "roster": self.house_roster_for(other)})

    def relay_targets(self, conn):
        """Room ∪ household, minus the sender, each fox once:
        state and pulses travel both roads but land once."""
        with self.lock:
            seen = {conn.sub}
            out = []
            if conn.room is not None:
                for c in conn.room.members.values():
                    if c.sub not in seen:
                        seen.add(c.sub)
                        out.append(c)
            for c in self.households.get(conn.ip, {}).values():
                if c.sub not in seen:
                    seen.add(c.sub)
                    out.append(c)
            return out

    def relay_union(self, conn, data: bytes):
        for c in self.relay_targets(conn):
            c.send(data)


def _is_pos(p):
    return (isinstance(p, list) and len(p) == 3 and
            all(isinstance(x, (int, float)) for x in p))


def _is_realm(r):
    return (isinstance(r, str) and 1 <= len(r) <= 32 and
            all(c.islower() or c.isdigit() or c == "-" for c in r) and
            r[0].isalnum())


def serve(sock, check_token, relay: MpRelay, log, ip=None):
    """Run one websocket connection to its end. Called by the
    gateway's handler after the 101 handshake, on the raw socket.
    The first frame must be the hello, carrying the login token;
    anything else — or a token that does not judge — is refused.
    ip is the connection's egress as the relay should see it (the
    gateway resolves X-Forwarded-For); default is the peer."""
    conn = Conn(sock)
    if ip is None:
        try:
            ip = sock.getpeername()[0]
        except OSError:
            ip = None
    conn.ip = ip
    parser = WSParser()
    sock.settimeout(HELLO_DEADLINE_S)
    try:
        hello = None
        while hello is None:
            data = sock.recv(65536)
            if not data:
                return
            for op, payload in parser.feed(data):
                if op is None:
                    continue
                if op == OP_CLOSE:
                    return
                if op == OP_PING:
                    conn.send(ws_encode(payload, OP_PONG))
                    continue
                if op != OP_TEXT:
                    continue
                try:
                    msg = json.loads(payload.decode("utf-8"))
                except Exception:
                    continue
                if isinstance(msg, dict) and msg.get("t") == "hello":
                    hello = msg
                    break
        payload = check_token(str(hello.get("token") or ""))
        if payload is None:
            conn.close(4401)  # unauthenticated: refused
            log("mp: hello refused (bad token)")
            return
        conn.sub = payload.get("sub")
        conn.name = payload.get("name") or conn.sub
        conn.last_state = None
        realm = hello.get("realm")
        if not _is_realm(realm):
            realm = "nova"
        roster, err = relay.join(conn, realm)
        if err == "full":
            conn.send_json({"t": "full"})
            conn.close(4413)
            log("mp: room %s full; %s turned away" % (realm, conn.sub))
            return
        conn.send_json({"t": "welcome", "id": conn.sub, "roster": roster})
        relay.house_sync(conn)
        note = ws_encode(json.dumps(
            {"t": "join", "id": conn.sub, "name": conn.name}).encode("utf-8"))
        conn.room.relay(conn, note)
        log("mp: %s joined %s (%d in room)"
            % (conn.sub, realm, len(conn.room.members)))

        sock.settimeout(5)
        while conn.alive:
            try:
                data = sock.recv(65536)
            except socket.timeout:
                if (time.time() - conn.last_seen) * 1000 > HEARTBEAT_DEAD_MS:
                    log("mp: %s silent too long; dropped" % conn.sub)
                    break
                continue
            if not data:
                break
            for op, payload in parser.feed(data):
                if op is None:
                    continue
                if op == OP_CLOSE:
                    conn.alive = False
                    break
                if op == OP_PING:
                    conn.send(ws_encode(payload, OP_PONG))
                    conn.last_seen = time.time()
                    continue
                if op != OP_TEXT:
                    continue
                conn.last_seen = time.time()
                try:
                    msg = json.loads(payload.decode("utf-8"))
                except Exception:
                    continue
                if not isinstance(msg, dict):
                    continue
                t = msg.get("t")
                if t == "ping":
                    conn.send_json({"t": "pong"})
                elif t == "s":
                    if not _is_pos(msg.get("p")):
                        continue
                    out = {"t": "s", "id": conn.sub,
                           "seq": msg.get("seq") if isinstance(msg.get("seq"), (int, float)) else 0,
                           "p": msg["p"],
                           "h": msg.get("h") if isinstance(msg.get("h"), (int, float)) else 0,
                           "a": msg.get("a") if isinstance(msg.get("a"), str) else ""}
                    conn.last_state = out
                    relay.relay_union(conn, ws_encode(
                        json.dumps(out).encode("utf-8")))
                elif t == "pulse":
                    if not _is_pos(msg.get("p")):
                        continue
                    out = {"t": "pulse", "id": conn.sub,
                           "name": conn.name, "p": msg["p"]}
                    relay.relay_union(conn, ws_encode(
                        json.dumps(out).encode("utf-8")))
                elif t == "room":
                    realm = msg.get("realm")
                    if not _is_realm(realm) or conn.room is None \
                            or realm == conn.room.name:
                        continue
                    roster, err = relay.move(conn, realm)
                    if err == "full":
                        conn.send_json({"t": "full"})
                        continue
                    conn.send_json({"t": "welcome", "id": conn.sub,
                                    "roster": roster})
                    relay.house_sync(conn)
                    note = ws_encode(json.dumps(
                        {"t": "join", "id": conn.sub,
                         "name": conn.name}).encode("utf-8"))
                    conn.room.relay(conn, note)
                    log("mp: %s moved to %s" % (conn.sub, realm))
    except (OSError, ValueError) as e:
        log("mp: connection ended: %r" % (e,))
    finally:
        if conn.sub:
            relay.part(conn)
            for other in relay.house_others(conn):
                other.send_json({"t": "house",
                                 "roster": relay.house_roster_for(other)})
            log("mp: %s parted" % conn.sub)
        conn.close(1000)
