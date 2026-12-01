#!/usr/bin/env python3
"""Mint a game-scoped gateway token on awsbox, from the on-box secret
(the EE 948 emise-backend-verify precedent: minted in-memory from the
on-box secret, never printed anywhere but this stdout, which the
caller captures straight into a 0600 file)."""
import base64, hashlib, hmac, json, time

SECRET = open("/home/wbic16/nova-phox/gateway-secret.txt",
              encoding="utf-8").read().strip()

def b64u(data: bytes) -> str:
    return base64.urlsafe_b64encode(data).decode("ascii").rstrip("=")

payload = {"sub": "emise-msg-probe", "name": "emise-msg-probe",
           "iat": int(time.time()), "exp": int(time.time()) + 30 * 24 * 3600}
body = b64u(json.dumps(payload, separators=(",", ":")).encode("utf-8"))
sig = hmac.new(SECRET.encode("utf-8"), ("npt1." + body).encode("ascii"),
               hashlib.sha256).digest()
print("npt1." + body + "." + b64u(sig))
