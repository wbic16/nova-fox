// slide-pins.mjs — SLIDE-ON-PICKUP (EE 3051) pins PIN-SLIDE-1..4.
// Will (played EE 3046): "don't teleport after the first boss fight ends -
// teleport after picking up the piece of nova heart". D-SLIDE-2 settled.
//
// Behavioural, not grep: the tree's OWN pull code (PULL_DELAY_MS through
// onMonsterDefeated) and its OWN animate() quest branch are lifted from
// game3.js and run against the tree's real world.js (Subspace.checkQuest,
// DUNGEON, realms) with the view's effects stubbed and a fake clock. The
// same harness runs on any tree, so the fail-on-baseline comparison is
// the same code run against pristine demo325.
//
// slidePins(treeUrl) -> { pins: [{ id, ok, note }], failed: [ids] }

import { readFileSync } from "node:fs";

function liftPull(src) {
  const a = src.indexOf("const PULL_DELAY_MS = ");
  const b = src.indexOf("function trySandMelt()", a);
  if (a < 0 || b < 0) throw new Error("pull block anchors not found");
  return src.slice(a, b);
}
function liftQuestBranch(src) {
  const head = "    if (sub.checkQuest(bx, Math.floor(state.pos.y), bz) ||";
  const a = src.indexOf(head);
  if (a < 0) throw new Error("quest branch anchor not found");
  let i = src.indexOf("{", a), depth = 0;
  for (; i < src.length; i++) {
    if (src[i] === "{") depth++;
    else if (src[i] === "}" && --depth === 0) break;
  }
  return src.slice(a, i + 1);
}

function makeHarness(gameSrc, W) {
  const clock = { t: 0 };
  const crosses = [], rises = [];
  const state = { dead: false, transit: null, slidersPull: null, realm: "nova",
    pos: { x: 8.5, y: 0, z: 8.5 }, gravDir: 1, hp: 1, maxHp: 10 };
  const sub = new W.Subspace();
  const blank = () => ({});
  const sfx = new Proxy({}, { get: (_, k) => k === "travelSound"
    ? (verb, opts) => { rises.push({ verb, phase: opts && opts.phase, t: clock.t }); return {}; }
    : blank });
  const stubs = {
    state, sub, sfx,
    performance: { now: () => clock.t },
    doCross: (dest, opts) => { crosses.push({ dest, t: clock.t }); state.realm = dest.realmId; },
    BEAT_LINES: new Proxy({}, { get: () => "" }),
    PHEIGHT: 1.8,
  };
  const env = new Proxy(stubs, {
    has: () => true,
    get: (t, k) => k === Symbol.unscopables ? undefined
      : k in t ? t[k] : k in globalThis ? globalThis[k] : blank,
    set: (t, k, v) => { t[k] = v; return true; },
  });
  const body = "with (env) {\n" + liftPull(gameSrc) +
    "\nreturn { PULL_DELAY_MS, slidersPullStep, onMonsterDefeated,\n" +
    "  quest: function (bx, bz) {\n" + liftQuestBranch(gameSrc) + "\n  } };\n}";
  const api = new Function("env", body)(env);
  return {
    clock, crosses, rises, state, sub, api,
    at(t) { clock.t = t; api.slidersPullStep(t); },
    defeatGuardian(t) { clock.t = t; api.onMonsterDefeated({ kind: "guardian" }); },
    takePiece(t) {
      clock.t = t;
      const d = W.DUNGEON.deepStone;
      state.pos = { x: d.x + 0.5, y: d.y, z: d.z + 0.5 };
      api.quest(d.x, d.z);
    },
  };
}

export async function slidePins(treeUrl) {
  const gameSrc = readFileSync(new URL("game3.js", treeUrl), "utf8");
  const W = await import(new URL("world.js", treeUrl).href);
  const pins = [];
  const pin = (id, fn) => {
    let ok = false, note = "";
    try { const r = fn(); ok = r === true || (r && r.ok === true); note = (r && r.note) || ""; }
    catch (e) { note = "threw: " + e.message; }
    pins.push({ id, ok, note });
  };
  const delay = makeHarness(gameSrc, W).api.PULL_DELAY_MS;

  // PIN-SLIDE-1: guardian killed, piece not taken -> no slide, sampled past the old 4 s window.
  pin("PIN-SLIDE-1", () => {
    const h = makeHarness(gameSrc, W);
    h.defeatGuardian(0);
    for (const t of [1000, delay, delay + 1, 2 * delay, 60000]) h.at(t);
    const started = h.rises.some((r) => r.verb === "sliders" && !r.phase);
    return { ok: h.crosses.length === 0 && !started && !h.sub.questDone,
      note: `crosses=${h.crosses.length} riseStarted=${started}` };
  });

  // PIN-SLIDE-2: piece taken -> the pull rises at the take, nothing crosses before
  // the named delay, exactly one cross after. Two legs: without the fight, and after it.
  const pickupLeg = (withFight) => {
    const h = makeHarness(gameSrc, W);
    if (withFight) h.defeatGuardian(0);
    const t0 = 500;
    h.takePiece(t0);
    const rose = h.rises.some((r) => r.verb === "sliders" && !r.phase && r.t === t0);
    h.at(t0 + delay - 1);
    const early = h.crosses.length;
    h.at(t0 + delay);
    h.at(t0 + delay + 5000);
    const landed = h.rises.some((r) => r.verb === "sliders" && r.phase === "land" && r.t === t0 + delay);
    return { ok: h.sub.questDone && rose && early === 0 && h.crosses.length === 1 &&
      h.crosses[0].t === t0 + delay && landed,
      note: `fight=${withFight} questDone=${h.sub.questDone} rose@t0=${rose} early=${early} crosses=${h.crosses.length}` +
        (h.crosses[0] ? ` firstCross@${h.crosses[0].t}` : "") };
  };
  pin("PIN-SLIDE-2", () => {
    const a = pickupLeg(false), b = pickupLeg(true);
    return { ok: a.ok && b.ok, note: `${a.note} | ${b.note}` };
  });

  // PIN-SLIDE-3 (GUARD): the slide lands in Best Willow. Triggered by whichever
  // route slides in the tree under test, so it holds on both trees.
  pin("PIN-SLIDE-3", () => {
    let h = makeHarness(gameSrc, W);
    h.takePiece(0); h.at(delay); h.at(delay + 5000);
    if (h.crosses.length === 0) { h = makeHarness(gameSrc, W); h.defeatGuardian(0); h.at(delay); }
    const c = h.crosses[0], willow = W.realmById("willow");
    return { ok: h.crosses.length === 1 && c.dest.type === "realm" && c.dest.realmId === "willow" &&
      !!willow && willow.name === "Best Willow",
      note: c ? JSON.stringify(c.dest) : "no cross" };
  });

  // PIN-SLIDE-4: the first link, composed from the real geometry + the lifted
  // code (unit-composed; the played E2E stays the consumer's gate).
  pin("PIN-SLIDE-4", () => {
    const s = new W.Subspace();
    s.getScroll("nova", 0, 0);
    const D = W.DUNGEON, A = W.ARRIVAL.nova;
    // Same reads as the suite's own "the dungeon is in the generation" block.
    const hall = W.genChunk(s, "nova", 3, 2); // x 48..63, z 32..47
    const at = (x, y, z) => W.chunkBlock(hall, x - 48, y, z - 32);
    const ground = !W.inDungeon(A.x, A.z) &&
      W.baseBlockAt(s, "nova", D.shaftX + 1, D.ceilY + 4, D.shaftZ + 1) !== W.BLOCK.STONE &&
      at(50, D.floorY + 2, 35) === W.BLOCK.AIR &&
      at(D.deepStone.x, D.deepStone.y, D.deepStone.z) === W.BLOCK.DEEPSTONE;
    const h = makeHarness(gameSrc, W);
    h.defeatGuardian(1000);
    h.at(1000 + delay + 1000);
    const afterFight = h.crosses.length;
    h.takePiece(10000);
    h.at(10000 + delay);
    return { ok: ground && afterFight === 0 && h.sub.questDone && h.sub.hatGranted &&
      h.crosses.length === 1 && h.crosses[0].dest.realmId === "willow" && h.state.realm === "willow",
      note: `ground=${ground} crossesAfterFight=${afterFight} questDone=${h.sub.questDone} crosses=${h.crosses.length} realm=${h.state.realm}` };
  });

  return { pins, failed: pins.filter((p) => !p.ok).map((p) => p.id), delay };
}
