#!/bin/bash
set -eu
cd /home/wbic16/nf-repo
python3 - <<'PYEOF'
P = "builds/demo36/cdp_test3.mjs"
lines = open(P, encoding="utf-8").read().split("\n")
for i, l in enumerate(lines):
    if l.startswith("const PORT = Number(process.env.NF_PORT || 9423);"):
        lines[i] = "const PORT = Number(process.env.NF_PORT || 9423); // demo36: its own private port (9423 — fresh: 9416 is demo16's, 9415 is demo35's, 9407 is demo33's, 9393 is demo27's, 9385 is demo25's, 9377 demo23's/demo26's, 9369 demo21's, 9361 the old demo20 harness's, 9353 demo14's; no port from any existing tree is reused) — sibling trees' harnesses share 9335 and navigate each other's pages; a shared port is the root cause of the CDP unsettled-await abort — see send() below"
        break
else:
    raise SystemExit("port line not found")
open(P, "w", encoding="utf-8").write("\n".join(lines))
print("PORTFIX OK")
PYEOF
node --check builds/demo36/cdp_test3.mjs && echo CHECK_OK
grep -c '9423' builds/demo36/cdp_test3.mjs
