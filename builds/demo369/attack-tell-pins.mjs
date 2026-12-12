// AAA attack wind-up — PIN-ATELL-*. The tell is a read of the fight
// clock (world.js monsterAttackTell): the last ATTACK_TELL_TICKS
// before nextActionTick, mesh-only in game3.js. Damage timing is
// not this item's. Run: node attack-tell-pins.mjs
import { readFileSync } from "node:fs";

const KINDS = ["guardian", "surface", "husk", "bracehold", "flicker", "undercut", "stratum", "thicket", "withe", "bloom", "reach", "pale", "pillar", "mesa", "moss", "bouncer", "smallone", "wisp"];

function between(src, a, b) {
  const i = src.indexOf(a);
  const j = i >= 0 ? src.indexOf(b, i + a.length) : -1;
  return i >= 0 && j > i ? src.slice(i, j) : "";
}

export async function attackTellPins(check, treeUrl) {
  const worldUrl = new URL("./world.js", treeUrl);
  const gameUrl = new URL("./game3.js", treeUrl);
  const W = await import(worldUrl.href);
  const game = readFileSync(gameUrl, "utf8");
  const world = readFileSync(worldUrl, "utf8");
  const fight = between(world, "  _fightTick(m, pcx, pcy) {", "  drainFightEvents()");
  const sync = between(game, "function syncMonsterMeshes(dt) {", "function buildGummyMesh(");
  const block = between(game, "// ATTACK-TELL-GAME-BEGIN", "// ATTACK-TELL-GAME-END")
    + between(game, "// ATTACK-TELL-APPLY-BEGIN", "// ATTACK-TELL-APPLY-END");

  let shape = null;
  try {
    const qi = game.indexOf("const Q4_MUFFIN_STAGES");
    const qj = game.indexOf("// Q4-END");
    const H = new Function(game.slice(qi, qj) + "; return { shapeRecipe, attackTellShapeFrame };")();
    shape = H;
  } catch (err) {
    shape = null;
  }

  const base = (over) => ({ alive: true, engaged: true, kind: "surface", actionSeq: 0, nextActionTick: 10, ...over });

  check("PIN-ATELL-1: the tell is active only on the last ATTACK_TELL_TICKS before the action, names the next repertoire verb, and peaks at frac 1 on the tick before it lands",
    W.ATTACK_TELL_TICKS === 2 && W.MONSTER_TICK_MS === 650 &&
    W.monsterActionInterval("surface", 0, 0) >= 3 &&
    (() => {
      const early = W.monsterAttackTell(base(), 7);
      const mid = W.monsterAttackTell(base(), 8);
      const peak = W.monsterAttackTell(base(), 9);
      const land = W.monsterAttackTell(base(), 10);
      return early.active === false && early.ticksLeft === 3 && early.action === "lunge" &&
        mid.active === true && mid.action === "lunge" && mid.ticksLeft === 2 && mid.frac === 0.5 && mid.motion === 1 &&
        peak.active === true && peak.frac === 1 && peak.ticksLeft === 1 &&
        land.active === false && land.ticksLeft === 0;
    })());

  check("PIN-ATELL-2: the tell follows actionSeq through each kind's repertoire, and a quiet or unscheduled thing does not wind up",
    (() => {
      const spit = W.monsterAttackTell(base({ actionSeq: 1 }), 9);
      const guard = W.monsterAttackTell(base({ actionSeq: 2 }), 9);
      const brace = W.monsterAttackTell(base({ kind: "bracehold", actionSeq: 0 }), 9);
      const idle = W.monsterAttackTell(base({ engaged: false, aggro: false }), 9);
      const dead = W.monsterAttackTell(base({ alive: false }), 9);
      const wisp = W.monsterAttackTell(base({ kind: "wisp" }), 9);
      const unset = W.monsterAttackTell(base({ nextActionTick: null }), 9);
      return spit.action === "spit" && spit.active && guard.action === "guard" && guard.active &&
        brace.action === "brace" && brace.active &&
        idle.active === false && dead.active === false && wisp.active === false && wisp.action === null &&
        unset.active === false && unset.action === "lunge";
    })());

  check("PIN-ATELL-3: the flicker keeps stillness (motion 0) and the guardian coils at half, like his flinch; every other repertoire kind moves at full",
    (() => {
      const flicker = W.monsterAttackTell(base({ kind: "flicker" }), 9);
      const boss = W.monsterAttackTell(base({ kind: "guardian", actionSeq: 0 }), 9);
      const rest = ["surface", "husk", "bracehold", "undercut", "stratum", "thicket", "withe", "bloom", "reach", "pale", "pillar", "mesa", "moss", "bouncer", "smallone"];
      return flicker.active && flicker.motion === 0 && flicker.action === "lunge" &&
        boss.active && boss.motion === 0.5 && boss.action === "shadow-spit" &&
        rest.every((k) => W.monsterAttackTell(base({ kind: k }), 9).motion === 1);
    })());

  check("PIN-ATELL-4: the shape frame is the M6 resolver's own beast — TURN coils a lunge/spit/roar, FILL spreads a guard/brace, and the silhouette key is the kind's",
    !!shape && KINDS.filter((k) => k !== "wisp").every((k) => {
      const rec = shape.shapeRecipe("monster:" + k);
      const actions = W.MONSTER_ACTIONS[k] || [];
      return actions.every((a) => {
        const f = shape.attackTellShapeFrame(k, a, 1);
        if (!f || !rec) return false;
        const verb = (a === "guard" || a === "brace") ? "FILL" : "TURN";
        return f.verb === verb && f.family === "BEAST" && f.family === rec.family &&
          f.silhouetteKey === rec.silhouetteKey && f.primitive === rec.primitive &&
          f.primitive === "monster-" + k && f.action === a && f.frac === 1 &&
          (verb === "FILL" ? f.fill === 1 && f.turn === 0 : f.fill === 0 && f.turn !== 0);
      });
    }) && shape.attackTellShapeFrame("nope", "lunge", 1) === null &&
    shape.attackTellShapeFrame("surface", "dance", 1) === null &&
    shape.attackTellShapeFrame("surface", "lunge", 0.5).turn > 0);

  check("PIN-ATELL-5: the view applies the tell after the kind syncs, flares the kind's own scent, sounds the class pad once, and keeps the flicker's whistle exemption",
    sync.includes("applyAttackTell(m, mesh, heat);") &&
    block.includes("scentColorFor(m.kind)") &&
    block.includes("scentPadHz(scentClassFor(m.kind))") &&
    block.includes('m.kind !== "flicker"') &&
    block.includes("attackTellHeard.get(m.id) !== m.nextActionTick") &&
    sync.includes("attackTellHeard.delete(id);") &&
    !fight.includes("monsterAttackTell") &&
    !fight.includes("ATTACK_TELL"));

  check("PIN-ATELL-7: a lunge or spit draws a ground ring in the kind's own scent colour and hides it when the tell ends; guard and roar do not",
    block.includes("function syncAttackTellRing") &&
    block.includes("new THREE.RingGeometry(0.55, 0.78, 28)") &&
    block.includes('tell.action === "lunge"') &&
    block.includes('tell.action === "spit"') &&
    block.includes('tell.action === "shadow-spit"') &&
    block.includes("scentColorFor(kind)") &&
    block.includes("ring.visible = false") &&
    block.includes("syncAttackTellRing(mesh, m.kind,"));

  check("PIN-ATELL-8: the tell note keeps the class pad pitch and wears a different envelope per verb",
    block.includes("scentPadHz(scentClassFor(m.kind))") &&
    block.includes('tell.action === "lunge"') &&
    block.includes('tell.action === "spit"') &&
    block.includes('tell.action === "roar"') &&
    block.includes("decay: 0.08") && block.includes("decay: 0.28") && block.includes("decay: 0.42"));

  check("PIN-ATELL-6 (GUARD): the action still lands on nextActionTick — damage, the arc gate, and the minimum interval of 3 are the shipped fight clock",
    fight.includes('if (this.tickCount < m.nextActionTick) return;') &&
    fight.includes("facingErrorRad(m, pcx, pcy) <= MONSTER_STRIKE_ARC_RAD") &&
    fight.includes('if (action === "lunge")') &&
    fight.includes("deathBandNote(m)") &&
    world.includes("return Math.max(3, b - (stage || 0)") &&
    W.monsterActionInterval("husk", 0, 0) === 7 &&
    W.monsterActionInterval("surface", 2, 4) === 3);
}

if (process.argv[1] && process.argv[1].endsWith("attack-tell-pins.mjs")) {
  let pass = 0, fail = 0;
  const check = (name, ok) => { if (ok) { pass++; console.log("  ok  " + name); } else { fail++; console.log("FAIL  " + name); } };
  await attackTellPins(check, import.meta.url);
  console.log(`\n${pass} passed, ${fail} failed`);
  process.exit(fail ? 1 : 0);
}
