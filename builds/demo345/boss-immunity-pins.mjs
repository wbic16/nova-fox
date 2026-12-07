// BOSS-IMMUNITY (EE 3051) — pre-registered pins PIN-BOSS-1..4
// (DESIGN-BOSS-IMMUNITY-ee3051.md §7). Run against a tree's world.js
// and game3.js (the candlegs1-pins.mjs precedent), so the suite can
// prove each pin on this tree AND fail it by name on pristine demo326.
// The bounds are the DESIGN's numbers, written here, never read from
// the tree under test (a tree cannot grade itself).
import { readFileSync } from "node:fs";

export const BOUND_MAX_TICKS = 3;     // DESIGN §3: GUARDIAN_IMMUNE_MAX_TICKS
export const BOUND_SHARE = 0.40;      // DESIGN §3: GUARDIAN_IMMUNE_SHARE_MAX

// One instrumented fight on the real Subspace.tick / guardianStrikeDamage
// / strikeMonster paths. Immune tick = sampled after tick(), wake -> kill
// (or the cap), an uncharged Lance blow deals 0.
//   A — the shipped F-GAME-61 reference: the fox holds the adjacent cell
//       west of the post; Star Lance; one charged strike per open window.
//   B — the taught dodge: two cells back in the telegraph, adjacent again
//       otherwise; strikes as A.
//   C — the kiter: three cells off all fight, never strikes (60 ticks).
export function instrumentedFight(W, pattern, cap = 2000) {
  const s = new W.Subspace(); s.getScroll("nova", 0, 0); s.monsters.length = 0;
  const g = s.spawnMonster("nova", 27, 19, "guardian");
  let fc = { x: 26, y: 19 };
  const foxOf = (c) => ({ realmId: "nova", bx: c.x * 2 + 1, bz: c.y * 2 + 1 });
  let ticks = 0, wake = -1, kill = -1, strikes = 0, struck = false;
  const trace = []; // { state, immune, prev }
  let prev = null;
  s.drainFightEvents();
  const limit = pattern === "C" ? 60 : cap;
  while (g.alive && ticks < limit) {
    if (g.boss && pattern === "B") {
      if (g.boss.state === "telegraph") fc = { x: g.gx - 2, y: g.gy };
      else if (g.boss.state === "exposed" || g.boss.state === "stalk") fc = { x: g.gx - 1, y: g.gy };
    }
    if (pattern === "C") fc = { x: g.gx - 3, y: g.gy };
    s.tick(foxOf(fc)); ticks++;
    s.drainFightEvents();
    if (wake < 0 && g.boss && g.boss.state !== "guard") wake = ticks;
    if (wake < 0) continue;
    const st = g.boss.state;
    const immune = W.guardianStrikeDamage(g, { damage: 2, charged: false }) <= 0;
    trace.push({ state: st, immune, prev, t: g.boss.t });
    prev = st;
    if (immune) struck = false;
    if (pattern !== "C" && g.alive && !immune && !struck) {
      struck = true; strikes++;
      const landed = W.guardianStrikeDamage(g, { damage: 2, charged: true });
      let k = false;
      for (let d = 0; d < landed && !k; d++) k = s.strikeMonster(g, fc);
      if (k) kill = ticks;
    }
  }
  const runs = []; let cur = 0;
  for (const r of trace) { if (r.immune) cur++; else { if (cur) runs.push(cur); cur = 0; } }
  if (cur) runs.push(cur);
  const immuneTicks = trace.filter((r) => r.immune).length;
  return { s, g, pattern, ticks: trace.length, ttk: kill > 0 ? kill - wake : -1, killed: !g.alive, strikes,
    runs, maxRun: runs.length ? Math.max(...runs) : 0, immuneTicks,
    share: trace.length ? immuneTicks / trace.length : 1, trace };
}

export async function runBossImmunity(dirUrl) {
  const W = await import(new URL("./world.js", dirUrl).href);
  const game = readFileSync(new URL("./game3.js", dirUrl), "utf8");
  const A = instrumentedFight(W, "A"), B = instrumentedFight(W, "B"), C = instrumentedFight(W, "C");
  const pins = [];
  const pin = (id, ok, note) => pins.push({ id, ok: !!ok, note });

  pin(`PIN-BOSS-1: no single immune interval exceeds ${BOUND_MAX_TICKS} ticks (${BOUND_MAX_TICKS * W.MONSTER_TICK_MS} ms) in the instrumented fights A/B/C`,
    A.maxRun <= BOUND_MAX_TICKS && B.maxRun <= BOUND_MAX_TICKS && C.maxRun <= BOUND_MAX_TICKS,
    `maxRun A=${A.maxRun} B=${B.maxRun} C=${C.maxRun} runsA=${A.runs.join(",")}`);

  pin(`PIN-BOSS-2: total immune time <= ${BOUND_SHARE} of reference fight A (wake -> kill)`,
    A.killed && A.share <= BOUND_SHARE,
    `A immune ${A.immuneTicks}/${A.ticks} = ${A.share.toFixed(3)} (B ${B.share.toFixed(3)})`);

  // PIN-BOSS-3: every shuttered beat inside the fight is telegraphed.
  // In-sim: a shuttered slam follows the telegraph (the rear); a
  // shuttered wind/rush follows the wind (wind itself follows the
  // exposure, and the view gives it the crouch). No other engaged
  // state is ever shuttered. View: the rear and the crouch tells are
  // in syncGuardianHeart, and the Heart is dark on shuttered beats.
  const all = [...A.trace, ...B.trace, ...C.trace];
  const bad = all.filter((r) => r.immune && !(
    (r.state === "slam" && r.prev === "telegraph") ||
    (r.state === "wind") ||
    (r.state === "rush" && (r.prev === "wind" || r.prev === "rush"))));
  const sh = game.slice(game.indexOf("function syncGuardianHeart("));
  const body = sh.slice(0, sh.indexOf("\nfunction "));
  const rearTell = body.includes('if (st === "telegraph") {') && body.includes("mesh.position.y += 0.22");
  const crouchTell = /if \(st === "wind"\) \{[\s\S]*?mesh\.position\.y -= [\s\S]*?isEye[\s\S]*?\}/.test(body);
  const darkWhenShut = body.includes("guardianShuttered(m)") && !/st === "wind"\) target = /.test(body);
  pin("PIN-BOSS-3: every shuttered beat is telegraphed — slam only after the rear, wind/rush only from the crouch (view: rear + crouch tells, Heart dark when shut)",
    bad.length === 0 && rearTell && crouchTell && darkWhenShut,
    `untold shuttered samples=${bad.length}${bad[0] ? ` (first ${bad[0].state} after ${bad[0].prev})` : ""} rear=${rearTell} crouch=${crouchTell} dark=${darkWhenShut}`);

  // PIN-BOSS-4: end to end on the real tick.
  const hp0 = W.monsterMaxHp("guardian");
  const engaged = A.ticks > 0 && A.trace[0].state !== "guard";
  const d = W.DUNGEON.deepStone;
  const reached = A.killed && A.s.checkQuest(d.x, d.y, d.z) === true;
  pin("PIN-BOSS-4: the fight completes end to end — engageable (wakes), killable under reference A (hp 30 unchanged), the Deep Stone's Heart piece reachable after",
    engaged && A.killed && hp0 === 30 && reached,
    `engaged=${engaged} killed=${A.killed} ttk=${A.ttk} strikes=${A.strikes} hp=${hp0} reached=${reached}`);

  return { pins, A, B, C };
}
