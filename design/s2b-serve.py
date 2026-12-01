#!/usr/bin/env python3
"""Serve the s2bgate area tree as https://fox.phext.io (127.0.0.8:443)
for the S-2b probe: the page's Origin must be the game's real origin
or the phext.tech gateway's CORS will refuse its calls. The gateway
itself is NOT spoofed — phext.tech resolves to the real awsbox."""
import http.server, ssl, os

ROOT = "/home/wbic16/nf-env/areas/s2bgate/engine/integration"
CERT = "/home/wbic16/msg-probe/fox-cert.pem"
KEY = "/home/wbic16/msg-probe/fox-key.pem"

os.chdir(ROOT)
ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
ctx.load_cert_chain(CERT, KEY)
srv = http.server.ThreadingHTTPServer(("127.0.0.8", 443),
                                      http.server.SimpleHTTPRequestHandler)
srv.socket = ctx.wrap_socket(srv.socket, server_side=True)
print("serving", ROOT, "on 127.0.0.8:443", flush=True)
srv.serve_forever()
