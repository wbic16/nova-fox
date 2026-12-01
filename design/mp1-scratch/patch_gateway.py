#!/usr/bin/env python3
"""Patch the MP-1 gateway copy: route /api/v2/mp upgrades to mp_relay.
Anchored, fail-closed: every anchor must match exactly once."""
import sys

p = "/home/wbic16/mp1-gw/gateway.py"
s = open(p).read()

def sub(old, new):
    global s
    assert s.count(old) == 1, "anchor not unique/found: %r" % old[:60]
    s = s.replace(old, new)

# 1. docstring: name the new surface beside W-3's license line
sub("""  POST /api/v2/license-session  -> license validation on connect
""",
"""  POST /api/v2/license-session  -> license validation on connect
  GET  /api/v2/mp        LOGIN   -> websocket presence relay (MP-1):
                                    echolocation rooms per realm —
                                    announce, roster echo, state
                                    relay, the healing pulse
""")

# 2. import + relay instance (after the log() definition)
sub("""# ---------- tokens -----------------------------------------------------------
""",
"""import mp_relay

MP_RELAY = mp_relay.MpRelay(lambda m: log(m))


# ---------- tokens -----------------------------------------------------------
""")

# 3. the upgrade route inside do_GET, ahead of the 404
sub("""        if u.path == "/api/game-login":
            return self.game_login(q)
        return self.reply_json(404, {"ok": False, "error": "not found"})
""",
"""        if u.path == "/api/game-login":
            return self.game_login(q)
        if u.path == "/api/v2/mp":
            return self.mp_upgrade()
        return self.reply_json(404, {"ok": False, "error": "not found"})

    # -- multiplayer presence (MP-1): the websocket door. The login
    # token rides the hello frame, never the URL. Origins admitted:
    # the game's own, or a loopback origin (the local stand-ins the
    # probes boot the game from). The token is the real gate.
    def mp_upgrade(self):
        if (self.headers.get("Upgrade", "").lower() != "websocket"
                or not self.headers.get("Sec-WebSocket-Key")):
            return self.reply_json(400, {"ok": False,
                                         "error": "websocket upgrade required"})
        origin = self.headers.get("Origin", "")
        if origin and origin != GAME_ORIGIN and not (
                origin.startswith("http://127.0.0.1")
                or origin.startswith("http://localhost")
                or origin.startswith("https://127.0.0.1")):
            return self.reply_json(403, {"ok": False, "error": "origin not admitted"})
        self.send_response(101)
        self.send_header("Upgrade", "websocket")
        self.send_header("Connection", "Upgrade")
        self.send_header("Sec-WebSocket-Accept",
                         mp_relay.ws_accept(self.headers["Sec-WebSocket-Key"]))
        self.end_headers()
        self.close_connection = True
        mp_relay.serve(self.connection, check_token, MP_RELAY, log)
""")

open(p, "w").write(s)
print("gateway.py patched: mp route installed")
