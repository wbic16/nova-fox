#!/bin/bash
# Runs ON awsbox: byte-exact comparison of provider vs wiki SSO secret.
# Prints only EQUAL/NOT-EQUAL and lengths.
set -eu
python3 - <<'PYEOF'
import subprocess

def pid_of(unit, user=False):
    cmd = ["systemctl"] + (["--user"] if user else []) + ["show", "-p", "MainPID", "--value", unit]
    return int(subprocess.check_output(cmd).decode().strip())

def env_of(pid):
    env = {}
    for part in open(f"/proc/{pid}/environ", "rb").read().split(b"\0"):
        if b"=" in part:
            k, v = part.split(b"=", 1)
            env[k.decode()] = v
    return env

prov = env_of(pid_of("phext-edit.service")).get("PHEXT_SSO_SECRET", b"")
wiki = env_of(pid_of("nova-fox-wiki", user=True)).get("PHEXT_SSO_SECRET", b"")
print(f"provider len={len(prov)}  wiki len={len(wiki)}  EQUAL={prov == wiki and len(prov) > 0}")
PYEOF
