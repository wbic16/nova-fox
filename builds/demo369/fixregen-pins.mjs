// FIX-REGEN (EE 5330) -- pre-registered pins PIN-REGEN-* for F-GAME-149
// (Will, 2026-12-16 21:28 CST: "need automatic health regen").
// Run against a tree's game3.js, so the suite can prove each leg on this
// tree AND fail it by name on the pristine baseline (demo368).
// The spans and bounds below are written HERE, never read from the
// tree under test (a tree cannot grade itself); the tree supplies only
// its regenStep and its DERIVED constants.
//   PIN-REGEN-1  regen: a damaged fox (6/20 HP, last hit at t=0), no
//                item used, rises in health over the named span 0..60 s.
//   PIN-REGEN-2  no-resurrect: from the death state (dead, or hp <= 0)
//                regen never raises health, over 120 s.
//   PIN-REGEN-3  combat pressure: no regen inside the first 1.2 s
//                post-hit window, a fresh hit restarts the delay, and
//                health never exceeds maxHp.
//   PIN-REGEN-4  wiring: hurtPlayer records the landed hit, animate
//                calls regenTick, and regenTick redraws the hearts
//                (syncHud) -- the display is the teacher.
//   PIN-REGEN-5  Hardcore: regenerates (not a trap) and no faster than
//                normal mode.
//   PIN-REGEN-G  guard (baseline-invariant shipped code): the health
//                model regen sits on -- hurtPlayer's subtraction, the
//                death band (dead, respawn at 10), the Muffin heal, the
//                hearts + "HP x / y" display.
import { readFileSync } from "node:fs";

export const SPAN_MS = 60000;     // PIN-REGEN-1's named span
export const FRAME_MS = 16;       // one 60 Hz frame
export const DEAD_SPAN_MS = 120000;

function loadRegen(g) {
  const a = g.indexOf("const REGEN_DELAY_MS");
  const b = g.indexOf("function regenTick(");
  if (a < 0 || b < 0 || b < a) return null;
  try { return new Function(g.slice(a, b) + "\nreturn { regenStep, REGEN_DELAY_MS };")(); }
  catch { return null; }
}
function run(R, s0, fromMs, toMs, hardcore) {
  const s = { ...s0 };
  for (let t = fromMs; t < toMs; t += FRAME_MS) {
    const r = R.regenStep(s, t, FRAME_MS, hardcore);
    s.hp = r.hp; s.regenAcc = r.acc;
  }
  return s;
}

export async function runFixRegen(gameUrl) {
  let g = "";
  try { g = readFileSync(gameUrl, "utf8"); } catch { g = ""; }
  const R = loadRegen(g);
  const pins = [];
  const P = (id, ok, note) => pins.push({ id, ok: !!ok, note: note || "" });

  // 1 -- regen over the named span, no item
  {
    let ok = false, note = "regenStep absent";
    if (R) {
      const s = run(R, { hp: 6, maxHp: 20, dead: false, lastHurtAt: 0, regenAcc: 0 }, 0, SPAN_MS, false);
      ok = s.hp > 6 && s.hp <= 20; note = `hp 6 -> ${s.hp} over ${SPAN_MS / 1000} s`;
    }
    P("PIN-REGEN-1: a damaged fox (6/20) regenerates with no item over 0..60 s", ok, note);
  }
  // 2 -- no resurrection
  {
    let ok = false, note = "regenStep absent";
    if (R) {
      const a = run(R, { hp: 0, maxHp: 20, dead: true, lastHurtAt: 0, regenAcc: 0 }, 0, DEAD_SPAN_MS, false);
      const b = run(R, { hp: -3, maxHp: 20, dead: false, lastHurtAt: 0, regenAcc: 0 }, 0, DEAD_SPAN_MS, false);
      const c = run(R, { hp: 0, maxHp: 20, dead: true, lastHurtAt: 0, regenAcc: 0 }, 0, DEAD_SPAN_MS, true);
      ok = a.hp === 0 && b.hp === -3 && c.hp === 0; note = `dead 0->${a.hp}, hp-3->${b.hp}, hardcore dead 0->${c.hp}`;
    }
    P("PIN-REGEN-2: regen never raises health from the death state (120 s)", ok, note);
  }
  // 3 -- combat pressure
  {
    let ok = false, note = "regenStep absent";
    if (R) {
      const early = run(R, { hp: 6, maxHp: 20, dead: false, lastHurtAt: 0, regenAcc: 0 }, 0, 1200, false);
      // hit again at 59 s after healing: the next second shows no gain
      const mid = run(R, { hp: 6, maxHp: 20, dead: false, lastHurtAt: 0, regenAcc: 0 }, 0, 59000, false);
      const after = run(R, { ...mid, lastHurtAt: 59000, regenAcc: 0 }, 59000, 60200, false);
      const cap = run(R, { hp: 19, maxHp: 20, dead: false, lastHurtAt: 0, regenAcc: 0 }, 0, 300000, false);
      ok = early.hp === 6 && after.hp === mid.hp && cap.hp === 20;
      note = `0..1.2 s: ${early.hp}; re-hit hold ${mid.hp}->${after.hp}; cap ${cap.hp}`;
    }
    P("PIN-REGEN-3: no regen in the post-hit window, a fresh hit restarts the delay, capped at maxHp", ok, note);
  }
  // 4 -- wiring into play
  {
    const hurt = /function hurtPlayer\([^)]*\) \{[\s\S]*?state\.hp -= amount;\s*state\.lastHurtAt = now;/.test(g);
    const loop = /function animate\(\) \{[\s\S]{0,600}?if \(!state\.dead\) regenTick\(now, dt\);/.test(g);
    const hud = /function regenTick\(now, dt\) \{[\s\S]{0,400}?syncHud\(\);/.test(g);
    P("PIN-REGEN-4: hurtPlayer records the hit, animate runs regenTick, the hearts redraw", hurt && loop && hud, `hurt=${hurt} loop=${loop} hud=${hud}`);
  }
  // 5 -- Hardcore
  {
    let ok = false, note = "regenStep absent";
    if (R) {
      const n = run(R, { hp: 6, maxHp: 20, dead: false, lastHurtAt: 0, regenAcc: 0 }, 0, SPAN_MS, false);
      const h = run(R, { hp: 6, maxHp: 20, dead: false, lastHurtAt: 0, regenAcc: 0 }, 0, SPAN_MS, true);
      ok = h.hp > 6 && h.hp <= n.hp; note = `60 s: normal ${n.hp}, hardcore ${h.hp}`;
    }
    P("PIN-REGEN-5: Hardcore regenerates, no faster than normal", ok, note);
  }
  // G -- baseline-invariant guard
  {
    const sub = /state\.hp -= amount;/.test(g);
    const death = /if \(state\.hp <= 0\) \{\s*state\.flying = false;\s*state\.dead = true;/.test(g) && /state\.hp = 10;\s*state\.dead = false;/.test(g);
    const muffin = g.includes('if (def.kind === "muffin") { state.hp = Math.min(state.maxHp, state.hp + (def.heal || MUFFIN_HEAL)); }');
    const hud = g.includes("$(\"hpnum\").textContent = `HP ${Math.max(0, state.hp)} / ${state.maxHp}`;");
    P("PIN-REGEN-G: guard -- hurtPlayer subtraction, death band, Muffin heal, hearts display stand", sub && death && muffin && hud,
      `sub=${sub} death=${death} muffin=${muffin} hud=${hud}`);
  }
  return { pins };
}
