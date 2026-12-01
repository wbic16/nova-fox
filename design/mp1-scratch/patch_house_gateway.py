#!/usr/bin/env python3
"""patch_house_gateway — MP-1 household egress for the gateway's
websocket door: serve() learns the connection's egress (peer IP,
or the X-Forwarded-For first hop when the platform's own loopback
proxy presents it). Fail-closed: the anchor must match exactly
once or nothing is written."""
import sys

PATH = sys.argv[1] if len(sys.argv) > 1 else "/home/wbic16/mp1-gw/gateway.py"
OLD = """        self.close_connection = True
        mp_relay.serve(self.connection, check_token, MP_RELAY, log)
"""
NEW = """        self.close_connection = True
        # The household signal: the connection's egress as the
        # relay sees it. A direct connection presents its peer; the
        # platform's own loopback proxy presents the household's
        # real egress in X-Forwarded-For — honored only from a
        # loopback peer, never from the open internet.
        ip = self.client_address[0]
        xff = self.headers.get("X-Forwarded-For", "")
        if xff and ip.startswith("127."):
            ip = xff.split(",")[0].strip() or ip
        mp_relay.serve(self.connection, check_token, MP_RELAY, log, ip=ip)
"""
src = open(PATH, encoding="utf-8").read()
if NEW in src:
    print("already patched")
    sys.exit(0)
if src.count(OLD) != 1:
    print("ANCHOR MISS (count=%d)" % src.count(OLD))
    sys.exit(1)
open(PATH, "w", encoding="utf-8").write(src.replace(OLD, NEW))
print("gateway household egress: patched")
