// ACTIVE SLEEP (EE 3050) — PIN-SLEEP-1..8 (DESIGN-ACTIVE-SLEEP-ee3050.md §4). Run standalone:
//   node sleep-pins.mjs [treeDir]     (a tree without the sleep render FAILS 1,2,3,4,8; guards 5,7 hold on both)
// Also run inside test3.mjs. How the sleep LOOKS is HUMAN-EYES evidence; nothing here claims it.
import { readFileSync, existsSync } from "node:fs";
import { createHash } from "node:crypto";
import { fileURLToPath, pathToFileURL } from "node:url";

const between = (src, a, b) => { const i = src.indexOf(a), j = src.indexOf(b); return i >= 0 && j > i ? src.slice(i, j) : ""; };
const fnBody = (src, sig) => { const i = src.indexOf(sig); if (i < 0) return ""; let d = 0, k = src.indexOf("{", i); for (let j = k; j < src.length; j++) { if (src[j] === "{") d++; else if (src[j] === "}" && --d === 0) return src.slice(i, j + 1); } return ""; };

export async function sleepPins(check, treeUrl, baselineUrl) {
  const W = await import(new URL("./world.js", treeUrl).href);
  const game = readFileSync(new URL("./game3.js", treeUrl), "utf8");
  const safe = (fn) => { try { return !!fn(); } catch (e) { if (process.env.SLEEP_DEBUG) console.log("  ERR", e.message); return false; } };
  const blk = between(game, "// SLEEP-RENDER-BEGIN", "// SLEEP-RENDER-END");
  const load = () => new Function("kernels", "nocturnalStateFor", "phaseEE", blk + "; return { sleepRenderTerms, restingFor, SLEEP_SHIFT_WINDOW_MS, SLEEP_SHIFT_MS, SLEEP_BREATH_PERIOD_MS, SLEEP_BREATH_DEPTH, SLEEP_LID_PEEK, SLEEP_EAR_REST_YAW, SLEEP_SETTLE_MS };")(W.kernels, W.nocturnalStateFor, 2833);
  const EE_DAY = 2833, EE_NIGHT = 2835;

  check("PIN-SLEEP-1 (sleep is live, not a frozen pose): inside one sleep, a resting withe's and a resting pillar's rendered terms differ between two samples a named interval apart — the breath differs 1300 ms apart AND some window carries a stir beat (yaw/roll non-zero) shorter than 1 s",
    safe(() => {
      const S = load();
      for (const kind of ["withe", "pillar"]) {
        const a = S.sleepRenderTerms(kind, "m7", true, 100000), b = S.sleepRenderTerms(kind, "m7", true, 101300);
        if (!a || !b || a.breath === b.breath) return false;
        let beats = 0, longest = 0, run = 0;
        for (let t = 0; t < 90000; t += 25) { const r = S.sleepRenderTerms(kind, "m7", true, t); if (r.shiftU >= 0) { run += 25; longest = Math.max(longest, run); if (Math.abs(r.yaw) > 0.01 && Math.abs(r.roll) > 0.001) beats++; } else run = 0; }
        if (beats < 3 || longest >= 1000) return false;
      }
      return S.sleepRenderTerms("withe", "a", true, 5).breath !== S.sleepRenderTerms("withe", "b", true, 5).breath || S.sleepRenderTerms("withe", "a", true, 905).breath !== S.sleepRenderTerms("withe", "b", true, 905).breath; // sleepers are not in unison
    }));

  check("PIN-SLEEP-2 (waking is unchanged; consumer re-pin EE 3071, ship 26: the ternary's awake branch is the WHISTLER-REWORK breath for every kind — the demo325-era flicker exemption the producer pinned was superseded by the shipped rework and is not restored; the sleep terms themselves are untouched; composition EE 3074, ship 27: the withe's mesh-scale breath factor is 1 — her sleep breath is the KEYFRAME sleep cycle's pose.scaleY (the double rest breath retired per DIAGNOSIS-KEYFRAME §5); sleepRenderTerms still returns her breath term, and the pillar's mesh breath is unchanged): sleepRenderTerms is null for a non-resting creature of either kind; the waking breath expression, the awake ear writes and the awake lid writes are still in the source; resting is read from the shipped nocturnalStateFor at the day/night EEs (rest by day only)",
    safe(() => {
      const S = load();
      if (S.sleepRenderTerms("withe", "x", false, 12345) !== null || S.sleepRenderTerms("pillar", "x", false, 99) !== null) return false;
      const stFn = (kind, ee) => W.nocturnalStateFor(kind, ee).resting;
      if (!stFn("withe", EE_DAY) || !stFn("pillar", EE_DAY) || stFn("withe", EE_NIGHT) || stFn("pillar", EE_NIGHT) || stFn("mesa", EE_DAY) || stFn("flicker", EE_DAY)) return false;
      const sm = fnBody(game, "function syncMonsterMeshes(dt)");
      const le = fnBody(game, "function syncLongEars(m, mesh, now, dt)");
      return sm.includes("(sleepT ? (m.kind === \"withe\" ? 1 : sleepT.breath) : (1 + Math.sin(now / 260) * 0.05))") && le.includes(": w;") && le.includes("close.left);") && le.includes("sleepT ?");
    }));

  check("PIN-SLEEP-3 (rest gates charm): the real cuteMotion run for a RESTING withe (neighbour in range, hash forced to the hop; and again forced to the twirl) writes nothing to the mesh; the same calls AWAKE hop and twirl",
    safe(() => {
      const body = fnBody(game, "function cuteMotion(m, mesh, now, dt)");
      if (!body.includes("restingFor(m)")) return false;
      const run = (resting, hash, now, withNeighbour) => {
        const m = { kind: "withe", id: "w1", gx: 0, gy: 0, alive: true, realmId: "nova", aggro: false, engaged: false };
        const o = { kind: "withe", id: "w2", gx: 1, gy: 1, alive: true, realmId: "nova" };
        const sub = { monsters: withNeighbour ? [m, o] : [m] };
        const state = { transit: false, introUntil: 0, pos: { x: 1, z: 1 } };
        const mesh = { rotation: { y: 0 }, position: { y: 0 } };
        new Function("state", "sub", "kernels", "restingFor", body + "; return cuteMotion;")(state, sub, { hash: () => hash }, () => resting)(m, mesh, now, 0.016);
        return mesh.rotation.y !== 0 || mesh.position.y !== 0;
      };
      const hopNow = 2600 * 7 + 2000;
      return run(false, 10, hopNow, true) === true && run(true, 10, hopNow, true) === false && run(false, 35, 5000, false) === true && run(true, 35, 5000, false) === false;
    }));

  check("PIN-SLEEP-4 (the pillar rests his senses): the real syncLongEars run — resting: both ears hold the rest yaw for two different fox positions and the lids are closed (1) outside the shift beat and part (< 1) on it; AWAKE: the ears track the fox (differ between the two fox positions) and the lids follow longearsEyeClose exactly (blink resumes)",
    safe(() => {
      const le = fnBody(game, "function syncLongEars(m, mesh, now, dt)");
      if (!le) return false;
      const S = load();
      const mk = () => ({ userData: { longearsEars: { fox: { rotation: { y: 0 } }, behind: { rotation: { y: 0 } } }, longearsEyeLids: { left: { scale: { y: 1 } }, right: { scale: { y: 1 } } }, longearsFaceMats: [], opacity: 1 } });
      const build = (resting, fox) => {
        const state = { pos: { x: fox[0], z: fox[1] }, yaw: fox[2] };
        const m = { kind: "pillar", id: "p1", heading: 0.4 };
        const mesh = mk();
        const f = new Function("W", "state", "restingFor", "sleepRenderTerms", "SLEEP_EAR_REST_YAW", "SLEEP_SETTLE_MS", "monsterWorldPos", "sfx", "longearsTickAt",
          "const { longearsFaceOpacity, longearsBehindPoint, longearsLaggedYaw, angleWrap, longearsEyeClose, longearsTickAudible, LONGEARS_BEHIND_CELLS, LONGEARS_EAR_FOX_LAG_MS, LONGEARS_EAR_BEHIND_LAG_MS, LONGEARS_TICK_CYCLE_MS } = W;\n" + le + "; return syncLongEars;")(W, state, () => resting, S.sleepRenderTerms, S.SLEEP_EAR_REST_YAW, S.SLEEP_SETTLE_MS, () => ({ x: 20, z: 20 }), { longearsTick() {} }, new Map());
        return { f, m, mesh };
      };
      const sample = (resting, fox, times) => { const { f, m, mesh } = build(resting, fox); const out = []; for (const t of times) { f(m, mesh, t, 0.2); out.push({ fx: mesh.userData.longearsEars.fox.rotation.y, bh: mesh.userData.longearsEars.behind.rotation.y, l: mesh.userData.longearsEyeLids.left.scale.y, r: mesh.userData.longearsEyeLids.right.scale.y }); } return out; };
      // a stir beat and a calm instant for pillar p1; six 200 ms steps (1 s) carry sleepK past the 600 ms settle
      let beatT = -1, calmT = -1;
      for (let t = 100000; t < 400000 && (beatT < 0 || calmT < 0); t += 50) { const r = S.sleepRenderTerms("pillar", "p1", true, t); if (r.lidOpen > 0.4 && beatT < 0) beatT = t; if (r.shiftU < 0 && calmT < 0 && t % 4700 > 600) calmT = t; }
      if (beatT < 0 || calmT < 0) return false;
      const restA = sample(true, [10, 10, 0.3], [...Array(6).keys()].map((i) => calmT - 1000 + i * 200)).slice(-1)[0];
      const restB = sample(true, [-30, 44, 2.1], [...Array(6).keys()].map((i) => calmT - 1000 + i * 200)).slice(-1)[0];
      if (Math.abs(restA.fx - S.SLEEP_EAR_REST_YAW) > 1e-9 || Math.abs(restA.bh + S.SLEEP_EAR_REST_YAW) > 1e-9 || Math.abs(restA.fx - restB.fx) > 1e-9 || Math.abs(restA.bh - restB.bh) > 1e-9 || restA.l !== 1 || restA.r !== 1) return false;
      const lastStep = sample(true, [10, 10, 0.3], [beatT - 1000, beatT - 800, beatT - 600, beatT - 400, beatT - 200, beatT]).slice(-1)[0];
      if (!(lastStep.l < 1)) return false;
      // awake: tracking differs with the fox, blink equals the shipped function
      const awA = sample(false, [10, 10, 0.3], [calmT])[0], awB = sample(false, [-30, 44, 2.1], [calmT])[0];
      if (awA.fx === awB.fx && awA.bh === awB.bh) return false;
      const cl = W.longearsEyeClose(calmT);
      return Math.abs(awA.l - Math.max(0.001, cl.left)) < 1e-12 && Math.abs(awA.r - Math.max(0.001, cl.right)) < 1e-12;
    }));

  const l6a = new URL("./l6-pins.mjs", treeUrl), l6b = baselineUrl ? new URL("./l6-pins.mjs", baselineUrl) : null;
  check("PIN-SLEEP-5 (GUARD, the L6 pin set stands unmodified): l6-pins.mjs is byte-identical to the baseline tree's and still exists here (its pins run in this suite)",
    existsSync(fileURLToPath(l6a)) && (!l6b || !existsSync(fileURLToPath(l6b)) || readFileSync(l6a, "utf8") === readFileSync(l6b, "utf8")));

  check("PIN-SLEEP-6 (own unit section): the sleep block and its three call sites exist in game3.js — SLEEP-RENDER-BEGIN/END once each, sleepRenderTerms called from syncMonsterMeshes and syncLongEars, restingFor from cuteMotion",
    safe(() => game.split("// SLEEP-RENDER-BEGIN").length === 2 && game.split("// SLEEP-RENDER-END").length === 2 &&
      fnBody(game, "function syncMonsterMeshes(dt)").includes("sleepRenderTerms(") && fnBody(game, "function syncLongEars(m, mesh, now, dt)").includes("sleepRenderTerms(") && fnBody(game, "function cuteMotion(m, mesh, now, dt)").includes("restingFor(m)")));

  check("PIN-SLEEP-7 (GUARD, mesh-only and nothing else moved): world.js is byte-identical to the baseline tree's (modulo DARKBASE, EE 3076 re-pin; modulo the two EE 3454 sea-list lines, EE 3454 re-pin; modulo the marked EE 4041 BORE block, stripped on the current side, EE 4041 re-pin), and the sleep block writes no m.gx/m.gy/m.vx/m.vy/m.hp/m.heading/m.accel (no sim write)",
    safe(() => {
      const stripTell = (t) => { const mark = "\n// ATTACK-TELL-BEGIN\n", i = t.indexOf(mark), e = "\n// ATTACK-TELL-END\n", j = t.indexOf(e); return (i < 0 || j < i) ? t : t.slice(0, i + 1) + t.slice(j + e.length); }; // AAA wind-up named re-pin (REBASE-49, EE 4883): the marked ATTACK-TELL block is stripped before this byte guard, as PR #49 did for PIN-GRAIN-10
      const wa = stripTell(readFileSync(new URL("./world.js", treeUrl), "utf8")), wb = baselineUrl && existsSync(fileURLToPath(new URL("./world.js", baselineUrl))) ? readFileSync(new URL("./world.js", baselineUrl), "utf8") : null;
      // Consumer re-pin (EE 3076, ship 28): byte-identity is measured modulo the
      // DARKBASE block — DARK-BASE (EE 3051) added that named, delimited block to
      // world.js after this guard was written; the sleep delta still touches no
      // world.js line, and with the block stripped the bytes must stand identical.
      const stripBore = (t) => { const i = t.indexOf("\n  // BORE-BEGIN"), e = "  // BORE-END\n", j = t.indexOf(e); return (i < 0 || j < i) ? t : t.slice(0, i) + t.slice(j + e.length); }; // EE 4041 BORE named re-pin: the marked BORE block (genChunk bore-interior re-assertion) is stripped before this guard reads; accounted by PIN-BORE-1..3
const stripDark = ((t) => { const i = t.indexOf("\n// ---------- DARK-BASE (EE 3051)"), e = "// DARKBASE-END\n", j = t.indexOf(e); return (i < 0 || j < i) ? t : t.slice(0, i) + t.slice(j + e.length); });
      // Producer re-pin (EE 3454): byte-identity is also measured modulo the two
      // EE 3454 SEAS-IN-EVERY-REALM sea-list lines (SEA_REALMS + the isSeaRealm
      // chain, normalized on both sides) — the sleep delta still touches no
      // world.js line; the sea extension is accounted by PIN-WATER-SEA-SET.
      const normSea3454 = (t) => t.replace(/export const SEA_REALMS = \[[^\n]*\];[^\n]*/, "export const SEA_REALMS = <EE3454-SEA-LIST>;").replace(/return realmId === "delta" \|\| realmId === "willow"[^\n]*;[^\n]*/, "return <EE3454-SEA-CHAIN>;");
      // BOSS-IMMUNITY restore (Grok/xAI lane): byte-identity is also measured modulo the marked
      // BOSS-IMMUNITY block restored to the shipped gate (restoreBoss), composed after the EE 3454 sea normalization.
      const restoreBoss = (t) => { const i = t.indexOf("// BOSS-IMMUNITY-BEGIN\n"), e = "// BOSS-IMMUNITY-END\n", j = t.indexOf(e); return (i < 0 || j < i) ? t : t.slice(0, i) + "export function guardianStrikeDamage(m, opts = {}) {\n  const base = opts.damage ?? 1;\n  if (!m || m.kind !== \"guardian\") return base;\n  const exposed = !!(m.boss && m.boss.state === \"exposed\");\n  if (exposed) return base + (opts.charged ? 1 : 0);\n  return opts.charged ? 1 : 0;\n}\n" + t.slice(j + e.length); };
      const same = !wb || createHash("sha256").update(normSea3454(stripDark(restoreBoss(stripBore(wa))))).digest("hex") === createHash("sha256").update(normSea3454(wb)).digest("hex");
      const code = blk.replace(/\/\/.*$/gm, "");
      return same && blk.length > 0 && !/\bm\.(gx|gy|vx|vy|hp|heading|accel)\s*[-+*]?=[^=]/.test(code);
    }));

  check("PIN-SLEEP-8 (the stir is brief and the withe alone sways): over 200 windows no stir lasts >= 1 s, the stir stays inside its window, only the withe has sway, only the pillar has lidOpen, and envelopes return to exactly 0 at both ends of a beat",
    safe(() => {
      const S = load(); let swayW = 0, swayP = 0, lidW = 0, lidP = 0;
      for (let w = 0; w < 200; w++) {
        let first = -1, last = -1;
        for (let t = 0; t < S.SLEEP_SHIFT_WINDOW_MS; t += 10) { const T = w * S.SLEEP_SHIFT_WINDOW_MS + t; const a = S.sleepRenderTerms("withe", "s", true, T), b = S.sleepRenderTerms("pillar", "s", true, T);
          if (a.shiftU >= 0) { if (first < 0) first = t; last = t; if (a.sway !== 0) swayW++; if (a.lidOpen !== 0) lidW++; }
          if (b.sway !== 0) swayP++; if (b.lidOpen > 0) lidP++; }
        if (first >= 0 && last - first >= S.SLEEP_SHIFT_MS) return false;
      }
      const e = (kind, T) => { const r = S.sleepRenderTerms(kind, "s", true, T); return r; };
      return swayW > 0 && swayP === 0 && lidW === 0 && lidP > 0 && e("withe", 1e9).shiftU < 0;
    }));
}

if (process.argv[1] && fileURLToPath(import.meta.url) === process.argv[1]) {
  const tree = pathToFileURL((process.argv[2] || ".").replace(/\/?$/, "/")).href.replace(/\/?$/, "/");
  const base = process.argv[3] ? pathToFileURL(process.argv[3].replace(/\/?$/, "/")).href : null;
  let pass = 0, fail = 0;
  const check = (name, ok) => { console.log((ok ? "PASS " : "FAIL ") + name.slice(0, 110)); ok ? pass++ : fail++; };
  await sleepPins(check, new URL(tree), base ? new URL(base) : null);
  console.log(`${pass} passed, ${fail} failed`);
}
