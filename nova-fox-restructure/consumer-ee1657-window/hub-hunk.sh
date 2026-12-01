#!/bin/bash
set +e
python3 - <<'PY'
import re
for name in ["ATMO_LIGHT-conflict-test3.mjs","HISTORIC-conflict-test3.mjs"]:
    txt=open(f"/tmp/c1657/{name}").read().splitlines(keepends=True)
    i=[n for n,l in enumerate(txt) if l.startswith("<<<<<<<")]
    print(f"===== {name} hunks={len(i)}")
    for s in i:
        # find ||||||| and ======= and >>>>>>>
        b=[n for n in range(s,len(txt)) if txt[n].startswith("|||||||")][0]
        e=[n for n in range(s,len(txt)) if txt[n].startswith("=======")][0]
        g=[n for n in range(s,len(txt)) if txt[n].startswith(">>>>>>>")][0]
        cur=txt[s+1:b]; base=txt[b+1:e]; oth=txt[e+1:g]
        print(f"hunk lines cur={len(cur)} base={len(base)} other={len(oth)}")
        print("--BASE--"); print("".join(base[:6]))
        print("--OTHER first6--"); print("".join(oth[:6]))
        print("--OTHER last4--"); print("".join(oth[-4:]))
        print("--CUR last4--"); print("".join(cur[-4:]))
PY
echo DONE
