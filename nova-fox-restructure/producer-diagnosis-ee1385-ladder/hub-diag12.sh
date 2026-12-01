#!/bin/bash
set +e
echo "--- build 61 ladder lines (tuned-only demo75, EE1369 consumer) ---"
grep -E "ladder:" /tmp/nf1385/console-61.txt
grep -E "E2E-SUMMARY" /tmp/nf1385/console-61.txt | tail -1
cd ~/nf-repo || exit 1
cat > /tmp/nf1385/sim.mjs <<'EOF'
import { dailyPrizeDraw, freshEconomy } from "./builds/demo77/economy.js";
import { dailyPocket } from "./builds/demo77/world.js";
console.log("dailyPocket 2026-11-28:", JSON.stringify(dailyPocket("2026-11-28")));
let wins=0; const N=9000;
for (let i=0;i<N;i++){
  const name="fox-"+(1000+i);
  const eco=freshEconomy ? freshEconomy() : null;
  if(!eco){ console.log("no freshEconomy export"); break; }
  const r=dailyPrizeDraw(eco, name, "2026-11-28", 1);
  if(r.won) wins++;
}
console.log(`win share over fox-1000..fox-9999 for 2026-11-28: ${wins}/${N} = ${(wins/N).toFixed(3)}`);
EOF
node /tmp/nf1385/sim.mjs 2>&1 | head -10
grep -n "export function freshEconomy\|export function newEconomy\|function freshEco" builds/demo77/economy.js | head -3
echo "=== cdp pocket/daily visits before ladder ==="
grep -n -i -E "pocket|daily" builds/demo77/cdp_test3.mjs | head -20
echo "=== ladderBase present in demo77 harness? (EE1287 fix landed?) ==="
grep -n "ladderBase" builds/demo77/cdp_test3.mjs builds/demo73/cdp_test3.mjs; echo "grep_exit=$?"
