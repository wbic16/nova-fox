// AAA slam telegraph ring — PIN-SLAMTELL-*. The blow still lands on slamTick.
// Run: node slam-tell-pins.mjs
import { readFileSync } from "node:fs";

function between(src, a, b) {
  const i = src.indexOf(a);
  const j = i >= 0 ? src.indexOf(b, i + a.length) : -1;
  return i >= 0 && j > i ? src.slice(i, j) : "";
}

export async function slamTellPins(check, treeUrl) {
  const game = readFileSync(new URL("./game3.js", treeUrl), "utf8");
  const fn = between(game, "function stepGuardianSlam(now) {", "function checkMonsterContact()");
  const block = between(game, "// SLAM-TELL-BEGIN", "// SLAM-TELL-END");
  check("PIN-SLAMTELL-1: the shipped slam ring stands and grows during telegraph, with no sound and no hurt in that branch",
    block.includes('g.boss.state === "telegraph"') &&
    block.includes("slamRing.visible = true") &&
    block.includes("0.45 + k * 1.1") &&
    !block.includes("sfx.slam") && !block.includes("hurtPlayer") &&
    fn.includes("sfx.slam()") &&
    fn.includes('hurtPlayer(monsterActionDamage(g, 4)') &&
    fn.includes("if (slamRing && slamRing.visible && !telegraphing)"));
}

if (process.argv[1] && process.argv[1].endsWith("slam-tell-pins.mjs")) {
  let pass = 0, fail = 0;
  const check = (name, ok) => { if (ok) { pass++; console.log("  ok  " + name); } else { fail++; console.log("FAIL  " + name); } };
  await slamTellPins(check, import.meta.url);
  console.log(`\n${pass} passed, ${fail} failed`);
  process.exit(fail ? 1 : 0);
}
