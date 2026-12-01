#!/usr/bin/env python3
"""Local mock of phext.tech /api/game-login's documented return.
Live-session leg: mints a game-scoped signed token (HMAC-SHA256,
JWT shape — the shape takeLoginToken's regex accepts) and returns
302 to ?back= with #np_token= in the fragment.
No-session leg (/api/game-login-nosession): presents a sign-in page
whose form completes the SAME return — the behavior the cross-surface
requirement names."""
import base64, hashlib, hmac, json, sys, urllib.parse
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path

KEY = b"ee1531-local-mock-key-not-a-secret"
GAME_DIR = Path.home() / "nf-ee1522/builds/demo101"

def b64u(b): return base64.urlsafe_b64encode(b).rstrip(b"=").decode()
def mint():
    h = b64u(json.dumps({"alg": "HS256", "typ": "JWT"}).encode())
    p = b64u(json.dumps({"sub": "mock-fox", "name": "Mock Fox", "scope": "game",
                          "aud": "novafox", "exp": 9999999999}).encode())
    sig = b64u(hmac.new(KEY, f"{h}.{p}".encode(), hashlib.sha256).digest())
    return f"{h}.{p}.{sig}"

TOKEN = mint()
Path("/tmp/sso-mock-token.txt").write_text(TOKEN)

class H(BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_GET(self):
        u = urllib.parse.urlparse(self.path)
        q = urllib.parse.parse_qs(u.query)
        if u.path == "/api/game-login":
            back = q.get("back", [""])[0]
            self.send_response(302)
            self.send_header("Location", back + "#np_token=" + TOKEN)
            self.end_headers()
        elif u.path == "/api/game-login-nosession":
            back = q.get("back", [""])[0]
            body = (f'<html><body><h1>mock phext.tech sign-in</h1>'
                    f'<form method="GET" action="/api/game-login">'
                    f'<input type="hidden" name="back" value="{back}">'
                    f'<button type="submit">sign in</button></form></body></html>')
            self.send_response(200); self.send_header("Content-Type", "text/html"); self.end_headers()
            self.wfile.write(body.encode())
        elif u.path.startswith("/game/"):
            f = GAME_DIR / u.path[len("/game/"):]
            if f.is_file():
                self.send_response(200)
                self.send_header("Content-Type", "text/html" if f.suffix == ".html" else "application/octet-stream")
                self.end_headers(); self.wfile.write(f.read_bytes())
            else:
                self.send_response(404); self.end_headers()
        else:
            self.send_response(404); self.end_headers()

HTTPServer(("127.0.0.1", 18741), H).serve_forever()
