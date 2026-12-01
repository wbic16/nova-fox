"""Serve the p5realms area tree as https://fox.phext.io (127.0.0.5:443)
for the P-5 probe: the page's Origin must be the game's real origin
or the phext.tech gateway's CORS will refuse its calls. The gateway
itself is NOT spoofed — phext.tech resolves to the real awsbox.
Binds 127.0.0.5; P-1 holds 127.0.0.1, P-2 127.0.0.2, P-4 127.0.0.3,
S-2 127.0.0.4 — none of them disturbed."""
import http.server, ssl, os

ROOT = "/home/wbic16/nf-env/areas/p5realms/engine/integration"
CERT = "/home/wbic16/msg-probe/fox-cert.pem"
KEY = "/home/wbic16/msg-probe/fox-key.pem"

os.chdir(ROOT)
ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
ctx.load_cert_chain(CERT, KEY)
srv = http.server.ThreadingHTTPServer(("127.0.0.5", 443),
                                      http.server.SimpleHTTPRequestHandler)
srv.socket = ctx.wrap_socket(srv.socket, server_side=True)
print("serving", ROOT, "on 127.0.0.5:443", flush=True)
srv.serve_forever()
