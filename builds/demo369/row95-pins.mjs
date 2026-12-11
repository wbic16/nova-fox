// row95-pins.mjs — ROW-95 (EE 3420) pins PIN-R95-1..8.
// Row 95 countdown reader (Will, EE 3285): "Make the countdown readable —
// a visible recovery window." The countdown is the monster's
// nextActionTick in world.js _fightTick (ticks remaining =
// nextActionTick - tickCount, duration monsterActionInterval 3-7 ticks
// x 650 ms), read game3-only after a wide (non-landing) lunge.
// deathBandTicks (EE 3007's M2 row-95 carrier) is a DIFFERENT countdown
// — set only when a lunge/spit WILL land — and is not touched here.
//
// Behavioural where the code allows it: the pure reader helpers are
// lifted from game3.js and run directly, and stepFightEvents is run
// through the tree's own EE 1446 extraction seam (the same new Function
// parameter list test3.mjs uses), so a wide lunge opening the window
// and a landing lunge not opening it are executed, not grepped.
//
// row95Pins(treeUrl) -> { pins: [{ id, ok, note }], failed: [ids] }

import { readFileSync } from "node:fs";

export async function row95Pins(treeUrl) {
  const game = readFileSync(new URL("./game3.js", treeUrl), "utf8");
  const worldSrc = readFileSync(new URL("./world.js", treeUrl), "utf8");
  const W = await import(new URL("./world.js", treeUrl).href);
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note });
  const safe = (fn) => { try { return !!fn(); } catch { return false; } };

  // Lift the pure reader helpers (they sit between the HP-bar sprite
  // block's opening consts and foxWeaponDamage, definitions only).
  let H = null;
  safe(() => {
    const i = game.indexOf("const RECOVERY_SEGMENT_COLOR");
    const j = game.indexOf("function foxWeaponDamage()");
    if (i < 0 || j < i) return false;
    H = new Function(game.slice(i, j) +
      "; return { recoveryTicksFor, recoverySegmentsFor, recoveryClosingCueDue, RECOVERY_SEGMENT_COLOR };")();
    return true;
  });

  // The real stepFightEvents body, through the EE 1446 extraction seam.
  const runFight = (ev, m, subTick) => {
    const src = game.slice(game.indexOf("function stepFightEvents()"), game.indexOf("let slamSeenTick"));
    const fightFn = new Function("sub", "state", "monsterWorldPos", "sfx", "damagePopup", "FIGHT_STAGE_NAMES", "hurtPlayer", "FIGHT_HEIGHT_TOLERANCE",
      src + "; return stepFightEvents();");
    const hurts = [], popups = [], breaths = [];
    fightFn(
      { monsters: [m], tickCount: subTick, drainFightEvents: () => [ev] },
      { realm: "nova", yaw: 0, pos: { x: 0, y: 20, z: 0 } },
      () => ({ x: 0, y: 20, z: -2.3 }),
      { monsterMorph() {}, noise() {}, recoveryBreath(kind) { breaths.push(kind); } },
      (text) => popups.push(text),
      { surface: ["", "", ""], bouncer: ["", "", ""] },
      (d) => hurts.push(d), 2.5);
    return { hurts, popups, breaths };
  };

  pin("PIN-R95-1", safe(() => H &&
    H.recoveryTicksFor({ _recoveryUntilTick: 12 }, 7) === 5 &&
    H.recoveryTicksFor({ _recoveryUntilTick: 12 }, 12) === 0 &&
    H.recoveryTicksFor({ _recoveryUntilTick: 12 }, 20) === 0 &&
    H.recoveryTicksFor({}, 7) === 0 &&
    H.recoveryTicksFor(null, 7) === 0),
    "ticks-remaining derivation: nextActionTick - tickCount, clamped at 0, no window = 0");

  pin("PIN-R95-2", safe(() => {
    if (!H) return false;
    const s = H.recoverySegmentsFor(3, 5);
    return s.length === 5 && s.filter(Boolean).length === 3 &&
      H.recoverySegmentsFor(5, 5).filter(Boolean).length === 5 &&
      H.recoverySegmentsFor(0, 5).filter(Boolean).length === 0;
  }), "segment count == ticks remaining (filled segments drain one per tick)");

  pin("PIN-R95-3", safe(() => {
    const m = { id: 99, alive: true, realmId: "nova", kind: "surface", gx: 0, gy: -1, nextActionTick: 15 };
    const r = runFight({ monsterId: 99, realmId: "nova", action: "lunge", damage: 0, kind: "surface" }, m, 10);
    return m._recoveryUntilTick === 15 && m._recoveryTotalTicks === 5 &&
      r.hurts.length === 0 && r.popups.includes("it lunges — wide") && r.breaths.length === 1;
  }), "a wide lunge opens the window at the wide branch, speaks the popup, and plays the spent-breath cue");

  pin("PIN-R95-4", safe(() => {
    const m = { id: 99, alive: true, realmId: "nova", kind: "surface", gx: 0, gy: -1, nextActionTick: 15 };
    const r = runFight({ monsterId: 99, realmId: "nova", action: "lunge", damage: 3, kind: "surface" }, m, 10);
    return r.hurts.length === 1 && m._recoveryUntilTick === undefined;
  }), "GUARD: a landing lunge does NOT open the window (the death band marks the landing case)");

  pin("PIN-R95-5", safe(() => {
    const A = W.MONSTER_ACTIONS || {};
    const lunging = Object.keys(A).filter((k) => (A[k] || []).includes("lunge"));
    return lunging.length === 16 && !(A.guardian || []).includes("lunge") &&
      ((A.wisp || []).length === 0);
  }), "GUARD: guardian/wisp never lunge (16 lunging kinds) — they never show a window, no special-casing");

  pin("PIN-R95-6", safe(() => H &&
    H.recoveryClosingCueDue(1, 0) === true && H.recoveryClosingCueDue(3, 0) === true &&
    H.recoveryClosingCueDue(0, 0) === false && H.recoveryClosingCueDue(2, 1) === false &&
    game.slice(game.indexOf("function syncMonsterMeshes"), game.indexOf("function syncMonsterMeshes") + 30000)
      .includes("sfx.recoveryReady")),
    "closing-cue derivation at ticks-remaining 0, derived per-frame in syncMonsterMeshes");

  pin("PIN-R95-7", safe(() => {
    const fightEv = game.slice(game.indexOf("function stepFightEvents()"), game.indexOf("let slamSeenTick"));
    return !/deathBand/.test(fightEv) &&
      game.includes("deathBandTicks: m.deathBandTicks || 0, recoveryTicks: recoveryTicksFor(m, sub.tickCount)") &&
      worldSrc.includes("deathBandNote") && worldSrc.includes("DEATH_BAND_TICKS");
  }), "deathBand untouched: no deathBand in the fight-event slice; monstersNear carries recoveryTicks beside deathBandTicks");

  pin("PIN-R95-8", safe(() => H && H.RECOVERY_SEGMENT_COLOR === "#ffe9a8" &&
    game.slice(game.indexOf("function syncHpBarSprite"), game.indexOf("function syncHpBarSprite") + 2000)
      .includes("recoveryTicksFor(m, sub.tickCount)") &&
    game.slice(game.indexOf("function drawHpBarSprite"), game.indexOf("function drawHpBarSprite") + 3000)
      .includes("RECOVERY_SEGMENT_COLOR") &&
    game.slice(game.indexOf("function syncMonsterMeshes"), game.indexOf("function syncMonsterMeshes") + 40000)
      .includes("stance97.leanRad * 0.8")),
    "visual/gameplay legs: recovery row rides the HP-bar sprite (key includes ticks-remaining, pale colour != HP cyan); threat stance eases off while ticks remain");

  return { pins, failed: pins.filter((p) => !p.ok).map((p) => p.id) };
}
