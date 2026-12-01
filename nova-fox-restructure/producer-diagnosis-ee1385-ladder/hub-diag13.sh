#!/bin/bash
set +e
cat > /tmp/nf1385/sim.mjs <<'EOF'
import { dailyPrizeDraw, newEconomyState } from "/home/wbic16/nf-repo/builds/demo77/economy.js";
import { dailyPocket } from "/home/wbic16/nf-repo/builds/demo77/world.js";
console.log("dailyPocket 2026-11-28:", JSON.stringify(dailyPocket("2026-11-28")));
let wins=0; const N=9000;
for (let i=0;i<N;i++){
  const eco=newEconomyState();
  const r=dailyPrizeDraw(eco, "fox-"+(1000+i), "2026-11-28", 1);
  if(r.won) wins++;
}
console.log(`daily-prize win share, fox-1000..fox-9999, 2026-11-28: ${wins}/${N} = ${(wins/N).toFixed(3)}`);
// EE1287 repro re-run on demo77 modules: +1 pre-existing credit vs ladder assertions
import { convertTokens, buyRung } from "/home/wbic16/nf-repo/builds/demo77/economy.js";
for (const pre of [0,1,2]) {
  const eco=newEconomyState(); eco.credits=pre; eco.tokens=0;
  // harness: ecoAccrue(90000) == +500 tokens for a free fox
  eco.tokens += 500;
  for(let i=0;i<10;i++) convertTokens(eco,1);
  const afterConv=eco.credits;
  const buy=buyRung(eco,'keepsake-tune-pip', Date.now());
  const afterBuy=eco.credits;
  const beat2=buyRung(eco,'dragonward-helm', Date.now());
  console.log(`pre=${pre}: afterConv credits=${afterConv} (assert 10: ${afterConv===10}) buyOk=${buy.ok} afterBuy=${afterBuy} (assert 5: ${afterBuy===5}) beat2=${JSON.stringify(beat2)} credits=${eco.credits} (assert 5: ${eco.credits===5})`);
}
EOF
node /tmp/nf1385/sim.mjs 2>&1 | head -12
