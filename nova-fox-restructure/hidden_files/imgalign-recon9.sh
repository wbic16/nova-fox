#!/bin/bash
# Runs ON the hub: explode the deployed book with the builder's own functions; print media scrolls.
set -u
python3 - <<'PYEOF'
import importlib.util, hashlib, base64, json
spec = importlib.util.spec_from_file_location("bw", "/home/wbic16/imgalign-build-wiki.py")
# build-wiki.py runs builds at import; instead copy its functions inline:
LEVEL_BYTES = [0x01, 0x1F, 0x1E, 0x1D, 0x1C, 0x1A, 0x19, 0x18, 0x17]
BYTE_TO_DIM = {b: i for i, b in enumerate(LEVEL_BYTES)}
def fmt(c): return f"{c[0]}.{c[1]}.{c[2]}/{c[3]}.{c[4]}.{c[5]}/{c[6]}.{c[7]}.{c[8]}"
def explode(data):
    scrolls, state, buf = {}, [1]*9, bytearray()
    for b in data:
        dim = BYTE_TO_DIM.get(b)
        if dim is None: buf.append(b)
        else:
            if buf: scrolls[fmt(tuple(state))] = buf.decode("utf-8"); buf = bytearray()
            state[dim] += 1
            for j in range(dim+1, 9): state[j] = 1
    if buf: scrolls[fmt(tuple(state))] = buf.decode("utf-8")
    return scrolls
data = open("/home/wbic16/wiki-work.phext","rb").read()
s = explode(data)
print("scroll count:", len(s))
for k in sorted(s): print(k, "len", len(s[k]))
meta = s.get("9.9.9/9.9.9/1.2.1")
print("METADATA slot1:", repr(meta))
pay = s.get("9.9.9/9.9.9/1.1.1")
print("PAYLOAD slot1 header:", repr(pay[:30]))
raw = base64.b64decode(pay.split("\n",1)[1])
print("payload decoded bytes:", len(raw), "sha256:", hashlib.sha256(raw).hexdigest())
print("payload stored len:", len(pay))
PYEOF
echo "================ RUNBOOK (awsbox launch copy) ================"
scp -q -o BatchMode=yes wbic16@100.78.221.38:/home/wbic16/nova-fox-wiki-launch/RUNBOOK.md /home/wbic16/imgalign-RUNBOOK.md
grep -n "standard\|Standard" /home/wbic16/imgalign-RUNBOOK.md | head -20
