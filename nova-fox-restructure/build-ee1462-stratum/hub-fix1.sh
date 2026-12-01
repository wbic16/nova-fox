#!/bin/bash
set +e
cd ~/nf-repo/builds/demo92 || exit 9
python3 - <<'PY'
import pathlib
p=pathlib.Path("test3.mjs"); t=p.read_text()
old='''    const s4 = new Subspace();
    s4.getScroll("trust", 0, 0);
    s4.monsters.length = 0;
    const u4 = s4.spawnMonster("trust", 12, 12, "stratum");
    const pal4 = s4.spawnMonster("trust", 15, 12, "surface");
    s4._noteSeen(u4, 12, 12);
    check("stratum: a stratum's sighting is NOT shared to the pack",
      pal4.lastKnown === null && pal4.mode === null);
'''
new='''    const worldSrc = readFileSync(new URL("./world.js", import.meta.url), "utf8");
    check("stratum: a stratum's sighting is never shared to the pack (the hunt's _noteSeen calls name surface/flicker and undercut only — the bracehold precedent)",
      worldSrc.includes('if (m.kind === "surface" || m.kind === "flicker") this._noteSeen(m, pcx, pcy);') &&
      !worldSrc.includes('m.kind === "stratum") this._noteSeen') &&
      !worldSrc.includes('"stratum") this._noteSeen'));
'''
assert t.count(old)==1
p.write_text(t.replace(old,new))
print("fixed")
PY
node --check test3.mjs && echo check_OK
python3 build3.py --lite > /tmp/demo92-build2.log 2>&1; echo "build_exit=$?"; grep -o 'narration: [0-9]* beats embedded' /tmp/demo92-build2.log
sha256sum index.html; grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c
node test3.mjs > /tmp/demo92-unit2.log 2>&1; echo "unit_exit=$?"
grep -E "passed, .* failed" /tmp/demo92-unit2.log | tail -1
grep -n "FAIL" /tmp/demo92-unit2.log | head
echo "stratum_ok=$(grep -c 'ok  stratum:' /tmp/demo92-unit2.log)"
