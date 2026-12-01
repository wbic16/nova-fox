#!/bin/bash
set +e
cd ~/nf-repo/builds/demo97 || exit 9
python3 - <<'PY'
import pathlib
p=pathlib.Path("test3.mjs"); t=p.read_text()
old='for (let sy = 0; sy < 6; sy++) for (let sx = 0; sx < 6; sx++) s.getScroll("orchid", sx, sy);'
assert t.count(old)==1, t.count(old)
# Orchid density 0.005 is sparse and the realm cap holds the total at 32:
# the first bloom-rising scroll sits at (6,0), outside a 6x6 sweep (probe:
# 6x6 -> 0 blooms, 8x8 -> 5 blooms), so the sweep is 8x8.
t=t.replace(old,'for (let sy = 0; sy < 8; sy++) for (let sx = 0; sx < 8; sx++) s.getScroll("orchid", sx, sy); // 8x8: orchid is sparse (density 0.005, cap-held) — the first bloom scroll is (6,0), outside a 6x6 sweep')
p.write_text(t); print("patched")
PY
node --check test3.mjs && echo "check_test3=OK"
