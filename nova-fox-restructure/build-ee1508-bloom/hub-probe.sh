#!/bin/bash
set +e
cd ~/nf-repo/builds/demo97 || exit 9
node - <<'JS'
import("./world.js").then(async (w) => {
  const { Subspace, LIFE_N } = w;
  for (const n of [6, 8, 10, 12]) {
    const s = new Subspace();
    for (let sy = 0; sy < n; sy++) for (let sx = 0; sx < n; sx++) s.getScroll("orchid", sx, sy);
    const blooms = s.monsters.filter(m=>m.kind==="bloom");
    const surf = s.monsters.filter(m=>m.kind==="surface");
    console.log(`grid ${n}x${n}: total=${s.monsters.length} blooms=${blooms.length} surface=${surf.length}`);
    if (blooms.length) console.log(" first bloom at", blooms[0].gx, blooms[0].gy, "scroll", Math.floor(blooms[0].gx/LIFE_N), Math.floor(blooms[0].gy/LIFE_N), "rises?", w.bloomRises("orchid-flow", Math.floor(blooms[0].gx/LIFE_N), Math.floor(blooms[0].gy/LIFE_N)));
  }
  // willow comparison in demo97
  const s = new Subspace();
  for (let sy = 0; sy < 6; sy++) for (let sx = 0; sx < 6; sx++) s.getScroll("willow", sx, sy);
  console.log("willow 6x6 withes=", s.monsters.filter(m=>m.kind==="withe").length, "total=", s.monsters.length);
});
JS
echo "probe_exit=$?"
grep -n "density" world.js | head -5
sed -n '1330,1370p' world.js
