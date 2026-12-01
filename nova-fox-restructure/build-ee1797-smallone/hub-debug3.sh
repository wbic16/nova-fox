#!/bin/bash
set -u
cd ~/nf-build-ee1797/builds/demo179 || exit 1
python3 - <<'EOF'
import pathlib
g = pathlib.Path("game3.js").read_text()
for k in ("bouncer", "smallone"):
    a = g.index(f'if (kind === "{k}")')
    b = g.index("g.userData.mats = mats")
    sl = g[a:b]
    print(k, "start char", a, "line", g[:a].count("\n")+1, "PointLight in slice:", "THREE.PointLight" in sl)
EOF
grep -n "NO PointLight" test3.mjs
sed -n "$(grep -n 'NO PointLight' test3.mjs | head -1 | cut -d: -f1),+7p" test3.mjs
