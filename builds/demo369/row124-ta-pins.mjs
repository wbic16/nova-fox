// row124-ta-pins.mjs — ROW-124-TA (EE 4020 sequential) pins PIN-R124-1..6.
// Row 124, Gameplay #1 CX5-1 The Blow Lands: the missing taste->shape
// leg. At the landed strike (applyStrikeHit / tryStrike, hurtSeq
// advance), the struck monster's silhouette performs GROK-1C's NOTCH
// verb keyed through the M6 resolver: shapeRecipe("monster:"+kind)
// supplies family BEAST, the kind's silhouetteKey and primitive; the
// frame (m6StrikeNotchFrame) drives a wedge laid across the body's
// top edge in buildMonsterMesh, scaled in by syncMonsterMeshes for
// the 800 ms window and hidden after it.
//
// Behavioural where the code allows it: the tree's OWN Q4/M6 block
// (Q4_MUFFIN_STAGES through // Q4-END, which contains shapeRecipe,
// the M6 resolver and the ROW124 frame/note functions — definitions
// only, no DOM/THREE/clock at top level) is lifted and run directly,
// and world.js is imported for the flinch guard. Wiring pins are
// source pins, stated as such (the row95 pattern).
//
// row124TaPins(treeUrl) -> { pins: [{ id, ok, note }], failed: [ids] }

import { readFileSync } from "node:fs";

export async function row124TaPins(treeUrl) {
  const game = readFileSync(new URL("./game3.js", treeUrl), "utf8");
  const W = await import(new URL("./world.js", treeUrl).href);
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note });
  const safe = (fn) => { try { return !!fn(); } catch { return false; } };

  // Lift the pure Q4/M6/ROW124 block (definitions only).
  let H = null;
  safe(() => {
    const i = game.indexOf("const Q4_MUFFIN_STAGES");
    const j = game.indexOf("// Q4-END");
    if (i < 0 || j < i) return false;
    H = new Function(game.slice(i, j) +
      "; return { shapeRecipe, m6StrikeNotchFrame, M6_STRIKE_NOTCH_MS, M6_STRIKE_NOTCH_DEPTH, Q4_MONSTER_KINDS };")();
    return true;
  });

  pin("PIN-R124-1", safe(() => {
    if (!H) return false;
    const f0 = H.m6StrikeNotchFrame("surface", 0);
    const fMid = H.m6StrikeNotchFrame("surface", 400);
    const fEnd = H.m6StrikeNotchFrame("surface", H.M6_STRIKE_NOTCH_MS);
    const fNeg = H.m6StrikeNotchFrame("surface", -5);
    return f0 && f0.verb === "NOTCH" && f0.family === "BEAST" &&
      f0.silhouetteKey === "round belly, small ears" && f0.primitive === "monster-surface" &&
      f0.active === true && f0.frac === 1 && Math.abs(f0.depth - H.M6_STRIKE_NOTCH_DEPTH) < 1e-9 &&
      fMid.active === true && fMid.depth < f0.depth && fMid.depth > 0 &&
      fEnd.active === false && fEnd.depth === 0 && fNeg.active === false &&
      !("offset" in f0) && !("tilt" in f0) && !("scalePulse" in f0) &&
      H.m6StrikeNotchFrame("nosuchkind", 0) === null && H.m6StrikeNotchFrame(null, 0) === null;
  }), "pure NOTCH frame: verb/family/key/primitive from the M6 resolver; depth full at the strike, decaying linearly, inactive at/after the window and before it; the frame carries none of the flinch's fields (offset/tilt/scalePulse); unknown kind = null");

  pin("PIN-R124-2", safe(() => {
    if (!H) return false;
    return H.Q4_MONSTER_KINDS.length === 18 && H.Q4_MONSTER_KINDS.every((k) => {
      const f = H.m6StrikeNotchFrame(k, 0);
      return f && f.family === "BEAST" && typeof f.silhouetteKey === "string" && f.silhouetteKey.length > 0 && f.primitive === "monster-" + k;
    });
  }), "all 18 monster kinds resolve through the M6 resolver to BEAST with their own GROK-1C silhouette key");

  pin("PIN-R124-3", safe(() => {
    if (!H) return false;
    const fh = H.m6StrikeNotchFrame("husk", 0);
    const fg = H.m6StrikeNotchFrame("guardian", 0);
    const fw = H.m6StrikeNotchFrame("wisp", 0);
    return fh && fh.silhouetteKey === "near-black, ember seams, ×1.3" &&
      fg && Math.abs(fg.depth - H.M6_STRIKE_NOTCH_DEPTH * 0.5) < 1e-9 && fg.wedgeScale < fh.wedgeScale &&
      fw && fw.silhouetteKey === "pale plastic brick";
  }), "per-kind keying: each kind's frame carries its own silhouette key (husk/guardian/wisp shown); the guardian notches at half depth and half wedge (rooted)");

  pin("PIN-R124-4", safe(() => {
    const a = game.slice(game.indexOf("function applyStrikeHit"), game.indexOf("function stepDashCombat"));
    const t = game.slice(game.indexOf("function tryStrike"), game.indexOf("// ---------- the chisel"));
    const sync = game.slice(game.indexOf("function syncMonsterMeshes"), game.indexOf("function syncMonsterMeshes") + 60000);
    return a.includes("monsterHitAt.set(m.id, performance.now())") &&
      t.includes("monsterHitAt.set(best.id, performance.now())") &&
      sync.includes("monsterHitAt.get(m.id)") &&
      sync.includes("m6StrikeNotchFrame(m.kind, now - notchAt124)") &&
      sync.includes("mesh.userData.strikeNotchMesh") &&
      sync.includes("mesh.userData.strikeNotch =");
  }), "wiring (source pin): the notch clock is the shipped landed-strike write (monsterHitAt, set in both strike paths — neither strike function is modified by this item); syncMonsterMeshes reads the frame off it and records it on the mesh state surface");

  pin("PIN-R124-5", safe(() => {
    const p = W.strikeFlinchPose(12, "surface");
    const g = W.strikeFlinchPose(12, "guardian");
    return p.active === true && p.offset === 0.38 && p.tilt === 0.30 && Math.abs(p.scalePulse - 1.16) < 1e-9 &&
      g.offset === 0.19 && Math.abs(g.scalePulse - 1.08) < 1e-9;
  }), "GUARD distinctness: the shipped flinch pose stands byte-for-value (offset/tilt/scale pulse, guardian half) — world.js is untouched by this item, so the flinch, the recoil and the stage scale the notch must differ from all stand as shipped (holds on the baseline tree too)");

  pin("PIN-R124-6", safe(() => {
    const b = game.slice(game.indexOf("function buildMonsterMesh"), game.indexOf("function buildMonsterMesh") + 120000);
    const ret = b.indexOf("return g;");
    const wedge = b.indexOf("strikeNotchWedge");
    return wedge > 0 && wedge < ret && b.includes("g.userData.strikeNotchMesh = strikeNotchWedge") &&
      b.includes("strikeNotchWedge.visible = false") && b.includes("new THREE.BoxGeometry(0.62, 0.62, 1.14)");
  }), "the notch wedge is built on the body in buildMonsterMesh (every kind, before the return), hidden at rest, stored as the mesh's strikeNotchMesh");

  return { pins, failed: pins.filter((p) => !p.ok).map((p) => p.id) };
}
