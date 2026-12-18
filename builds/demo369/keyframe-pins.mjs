// KEYFRAME-ANIM (EE 3052) — PIN-KF-1..9 (DESIGN-KEYFRAME-ANIM-ee3052.md §7). Run standalone:
//   node keyframe-pins.mjs [treeDir] [baselineDir]     (the baseline tree must FAIL PIN-KF-1; the new tree must pass all)
// Also run inside test3.mjs (PIN-KF-5 is the suite's own green x2 + node --check).
// PLAYED-PATH LEGS (PIN-KF-1..3 "in the played path, real input events") ARE BLOCKED at this seat: no MCP play server here.
// What runs instead is the REAL syncWithe (the render-path function itself, extracted from game3.js) against a stub mesh, sampled across a full cycle.
import { readFileSync, existsSync } from "node:fs";
import { createHash } from "node:crypto";
import { fileURLToPath, pathToFileURL } from "node:url";
import { restorePartTable } from "./row14-ti-pins.mjs"; // ROW-14-TI (EE 4061)

const between = (src, a, b) => { const i = src.indexOf(a), j = src.indexOf(b); return i >= 0 && j > i ? src.slice(i, j) : ""; };

export async function keyframePins(check, treeUrl, baselineUrl) {
  const safe = (fn) => { try { return !!fn(); } catch (e) { if (process.env.KF_DEBUG) console.log("  ERR", e.message); return false; } };
  const kfPath = new URL("./keyframes.js", treeUrl);
  const hasKf = existsSync(fileURLToPath(kfPath));
  const K = hasKf ? await import(kfPath.href) : null;
  const W = await import(new URL("./world.js", treeUrl).href);
  const game = readFileSync(new URL("./game3.js", treeUrl), "utf8");
  const blk = between(game, "// KEYFRAME-ANIM-GAME-BEGIN", "// KEYFRAME-ANIM-GAME-END");
  const EE_DAY = 2833, EE_NIGHT = 2835;
  // The real syncWithe against a stub mesh. phaseEE picks the state (day = asleep, night = awake).
  const rig = (ee, id = "w1") => {
    const strands = [...Array(6).keys()].map(() => ({ rotation: { z: 0 } }));
    const mk = () => ({ scale: { y: 1 }, rotation: { z: 0 }, position: { y: 0 }, userData: { witheStrands: strands } });
    const { syncWithe, kfActionAt } = new Function("K", "kernels", "nocturnalStateFor", "phaseEE",
      "const { kfPoseFor, kfSample, kfPhaseAt, KF_CYCLES } = K;\n" + blk + "; return { syncWithe, kfActionAt };")(K, W.kernels, W.nocturnalStateFor, ee);
    const m = { kind: "withe", id };
    const read = (now) => { const mesh = mk(); syncWithe(m, mesh, now, 0.016); return { sy: mesh.scale.y, lean: mesh.rotation.z, bob: mesh.position.y, s0: strands[0].rotation.z, s3: strands[3].rotation.z }; };
    return { read, kfActionAt, off: W.kernels.hash(`kf|${id}`) % 10000 };
  };
  const SC = { sy: 0.1, lean: 0.1, bob: 0.1, s0: 0.5, s3: 0.5 };
  const minWindowRange = (read, t0, t1, bound, step = 10) => {
    let worst = Infinity;
    for (let t = t0; t + bound <= t1; t += 5) {
      const mn = {}, mx = {}; for (const k in SC) { mn[k] = Infinity; mx[k] = -Infinity; }
      for (let s = 0; s <= bound; s += step) { const p = read(t + s); for (const k in SC) { mn[k] = Math.min(mn[k], p[k]); mx[k] = Math.max(mx[k], p[k]); } }
      worst = Math.min(worst, Math.max(...Object.keys(SC).map((k) => (mx[k] - mn[k]) / SC[k])));
    }
    return worst;
  };

  check("PIN-KF-1 (the locomotion cycle plays — unit-level; played-path leg BLOCKED, no MCP play server): the real syncWithe, awake, wears the named keyframe values in sequence across one cycle (gather 0.95 -> reach 1.06 -> gather2 0.95 -> reach2 1.06 on the body's y; lean 0.10/0.02/0.10/0.02 forward; bob 0/0.09/0/0.09)",
    safe(() => {
      if (!K || !blk) return false;
      const R = rig(EE_NIGHT), loco = K.KF_CYCLES.withe.locomotion, T = loco.periodMs;
      const seq = loco.keys.map((k) => { const now = ((((k.t * T - R.off) % T) + T) % T) + 100 * T; const p = R.read(now); return { name: k.name, p }; });
      const want = [[0.95, 0.10, 0.0], [1.06, 0.02, 0.09], [0.95, 0.10, 0.0], [1.06, 0.02, 0.09]];
      return seq.every((s, i) => Math.abs(s.p.sy - want[i][0]) < 1e-9 && Math.abs(-s.p.lean - want[i][1]) < 1e-9 && Math.abs(s.p.bob - want[i][2]) < 1e-9) && seq[0].p.s0 !== seq[2].p.s0;
    }));

  check("PIN-KF-2 (no pose holds beyond the bound — unit-level): through the real syncWithe, over a full cycle of the locomotion and of the sleep state, and across an action, no window of the named bound (400 ms) leaves every pose parameter within KF_MOTION_EPS (0.03 of its own scale)",
    safe(() => {
      if (!K || !blk) return false;
      if (!(K.KF_STILLNESS_BOUND_MS > 0 && K.KF_STILLNESS_BOUND_MS <= 400 && K.KF_MOTION_EPS > 0)) return false;
      const B = K.KF_STILLNESS_BOUND_MS, E = K.KF_MOTION_EPS;
      const awake = rig(EE_NIGHT), asleep = rig(EE_DAY);
      const loco = minWindowRange(awake.read, 50000, 50000 + K.KF_CYCLES.withe.locomotion.periodMs + B, B);
      const slp = minWindowRange(asleep.read, 50000, 50000 + K.KF_CYCLES.withe.sleep.periodMs + B, B);
      awake.kfActionAt.set("w1", 60000);
      const act = minWindowRange(awake.read, 59900, 59900 + K.KF_CYCLES.withe.action.periodMs + 2000, B);
      return loco >= E && slp >= E && act >= E;
    }));

  check("PIN-KF-3 (the action cycle fires on the action and returns to locomotion — unit-level): an attack event starts the overlay (the pose departs the locomotion-only pose by >= 1 scale-unit mid-action), at the cycle's end the pose equals the locomotion-only pose EXACTLY (no residue), and no frame freezes across the return; the event handler wires it for the withe",
    safe(() => {
      if (!K || !blk) return false;
      const R = rig(EE_NIGHT), R0 = rig(EE_NIGHT), P = K.KF_CYCLES.withe.action.periodMs, B = K.KF_STILLNESS_BOUND_MS;
      const t0 = 80000; R.kfActionAt.set("w1", t0);
      const dev = (t) => { const a = R.read(t), b = R0.read(t); return Math.max(...Object.keys(SC).map((k) => Math.abs(a[k] - b[k]) / SC[k])); };
      if (!(dev(t0 + 0.5 * P) >= 1 && dev(t0 + 0.3 * P) >= 0.5)) return false;
      if (!(dev(t0 + P) < 1e-9 && dev(t0 + P + 1234) < 1e-9 && dev(t0 - 5) < 1e-9)) return false;
      if (minWindowRange(R.read, t0 - 100, t0 + P + 1500, B) < K.KF_MOTION_EPS) return false;
      return /if \(ev\.kind === "withe"\) kfActionAt\.set\(ev\.monsterId, performance\.now\(\)\)/.test(game);
    }));

  const baseKf = baselineUrl ? existsSync(fileURLToPath(new URL("./keyframes.js", baselineUrl))) : false;
  check("PIN-KF-4 (the baseline lacks the system, so it fails PIN-KF-1 — here: this tree carries keyframes.js and a syncWithe wired at the withe call site; a tree without them fails PIN-KF-1 by name)",
    safe(() => !!K && !!blk && /if \(m\.kind === "withe"\) syncWithe\(m, mesh, now, dt\);/.test(game) && !baseKf));

  check("PIN-KF-6 (one pure interpolation law): kfSample is KF-COS — equals the key pose at every key time, is continuous across the wrap (phase 0 == phase 1 == any whole number), midpoint of two keys is their mean, and two calls agree (no hidden state); every cycle has t in [0,1) sorted starting at 0",
    safe(() => {
      if (!K) return false;
      for (const [kind, set] of Object.entries(K.KF_CYCLES)) for (const [name, c] of Object.entries(set)) {
        if (c.keys[0].t !== 0) return false;
        for (let i = 1; i < c.keys.length; i++) if (!(c.keys[i].t > c.keys[i - 1].t && c.keys[i].t < 1)) return false;
        for (const k of c.keys) for (const n of K.KF_PARAMS) if (Math.abs(K.kfSample(c, k.t)[n] - k.pose[n]) > 1e-12) return false;
        for (const n of K.KF_PARAMS) if (Math.abs(K.kfSample(c, 0)[n] - K.kfSample(c, 1)[n]) > 1e-12 || Math.abs(K.kfSample(c, 0)[n] - K.kfSample(c, 7)[n]) > 1e-9) return false;
        const a = c.keys[0], b = c.keys[1], mid = K.kfSample(c, (a.t + b.t) / 2);
        for (const n of K.KF_PARAMS) if (Math.abs(mid[n] - (a.pose[n] + b.pose[n]) / 2) > 1e-9) return false;
        if (JSON.stringify(K.kfSample(c, 0.37)) !== JSON.stringify(K.kfSample(c, 0.37))) return false;
      }
      return K.KF_LAW === "KF-COS";
    }));

  // RE-PINNED FIX-ANIM (EE 5330, named): "the one build kind, and only it" was the EE 3052 item's SCOPE ("the rest of the roster is follow-on
  // work, NOT this item"); Will's F-GAME-148 (2026-12-16: "enemies aren't animated - we need keyframe/kinematics") IS that follow-on. The pin
  // now holds the withe's own shape (exactly locomotion, action, sleep; a sleeper and a hunter) and that the roster carries cycles — the
  // per-kind coverage, the bound and the actions are PIN-ANIM-1..3 (fixanim-pins.mjs). On a pre-roll-out tree (withe only) it still passes.
  check("PIN-KF-7 (the build kind's shape; RE-PINNED FIX-ANIM EE 5330 — the roster roll-out is PIN-ANIM-1..3): KF_CYCLES lists the withe FIRST with exactly locomotion, action and sleep; every other kind listed has a locomotion cycle; the withe is a kind that sleeps (nocturnalStateFor day .resting) and hunts",
    safe(() => K && Object.keys(K.KF_CYCLES)[0] === "withe" && JSON.stringify(Object.keys(K.KF_CYCLES.withe).sort()) === '["action","locomotion","sleep"]' &&
      Object.entries(K.KF_CYCLES).every(([, set]) => set.locomotion && set.locomotion.kind === "loop") && K.kfCyclesFor("no-such-kind") === null &&
      W.nocturnalStateFor("withe", EE_DAY).resting === true && W.nocturnalStateFor("withe", EE_NIGHT).resting === false));

  check("PIN-KF-8 (GUARD, mesh-only and nothing else moved): the player block writes no sim field (m.gx/gy/vx/vy/hp/heading/accel), world.js is byte-identical to the baseline tree's (modulo DARKBASE, EE 3076 re-pin; modulo the two EE 3454 sea-list lines, EE 3454 re-pin), and the Whistler is untouched (no keyframe reference in syncWhistler)",
    safe(() => {
      const code = blk.replace(/\/\/.*$/gm, "");
      const wa = readFileSync(new URL("./world.js", treeUrl), "utf8"), bp = baselineUrl ? new URL("./world.js", baselineUrl) : null;
      // Consumer re-pin (EE 3076, ship 28): byte-identity modulo the DARKBASE
      // block, as in PIN-SLEEP-7 — the KF delta touches no world.js line.
      const stripDark = ((t) => { const i = t.indexOf("\n// ---------- DARK-BASE (EE 3051)"), e = "// DARKBASE-END\n", j = t.indexOf(e); return (i < 0 || j < i) ? t : t.slice(0, i) + t.slice(j + e.length); });
      // Producer re-pin (EE 3454): byte-identity also modulo the two EE 3454
      // SEAS-IN-EVERY-REALM sea-list lines (normalized on both sides), as in
      // PIN-SLEEP-7 — the KF delta touches no world.js line.
      const normSea3454 = (t) => t.replace(/export const SEA_REALMS = \[[^\n]*\];[^\n]*/, "export const SEA_REALMS = <EE3454-SEA-LIST>;").replace(/return realmId === "delta" \|\| realmId === "willow"[^\n]*;[^\n]*/, "return <EE3454-SEA-CHAIN>;");
      // BOSS-IMMUNITY restore (Grok/xAI lane): byte-identity also modulo the marked
      // BOSS-IMMUNITY block restored to the shipped gate (restoreBoss), as in PIN-SLEEP-7.
      const restoreBoss = (t) => { const i = t.indexOf("// BOSS-IMMUNITY-BEGIN\n"), e = "// BOSS-IMMUNITY-END\n", j = t.indexOf(e); return (i < 0 || j < i) ? t : t.slice(0, i) + "export function guardianStrikeDamage(m, opts = {}) {\n  const base = opts.damage ?? 1;\n  if (!m || m.kind !== \"guardian\") return base;\n  const exposed = !!(m.boss && m.boss.state === \"exposed\");\n  if (exposed) return base + (opts.charged ? 1 : 0);\n  return opts.charged ? 1 : 0;\n}\n" + t.slice(j + e.length); };
      const same = !bp || !existsSync(fileURLToPath(bp)) || createHash("sha256").update(normSea3454(stripDark(restoreBoss(wa)))).digest("hex") === createHash("sha256").update(normSea3454(readFileSync(bp, "utf8"))).digest("hex");
      const wh = between(game, "function syncWhistler(m, mesh, now, dt) {", "function syncCaptain(");
      return blk.length > 0 && same && !/\bm\.(gx|gy|vx|vy|hp|heading|accel)\s*[-+*]?=[^=]/.test(code) && wh.length > 0 && !/kf[A-Z]|KF_/.test(wh);
    }));

  check("PIN-KF-9 (the player is pure and the interplay is named): keyframes.js has no import, no DOM/THREE/performance/Math.random/Date reference; and the design note names ACTIVE-SLEEP, WHISTLER-REWORK and the Grok 1c verbs",
    safe(() => {
      const src = readFileSync(kfPath, "utf8").replace(/\/\/.*$/gm, "");
      if (/\bimport\b|document|THREE|performance|Math\.random|Date\./.test(src)) return false;
      const dp = new URL("../../DESIGN-KEYFRAME-ANIM-ee3052.md", treeUrl);
      if (!existsSync(fileURLToPath(dp))) return true; // the design note lives at the branch root; a tree checked out alone is not failed for its absence
      const d = readFileSync(dp, "utf8");
      return /ee3050-active-sleep/.test(d) && /ee3044-whistler-rework/.test(d) && /SHRINK/.test(d);
    }));

  check("PIN-KF-10 (GUARD, nothing else moved in build3.py): build3.py with the keyframes.js bundling lines removed hashes to the pre-item build3.py (sha d945638c...d2dd, the value PIN-BA2-4 held before its named re-pin) — the bundling is the ONLY change to the producer",
    safe(() => {
      const b = restorePartTable(readFileSync(new URL("./build3.py", treeUrl), "utf8")); // RE-PINNED EE 4061 (ROW-14-TI, ported from EE 3272): measured with the marked NF-PART-TABLE hoist + write lifted and the literal restored — the sha constant is unchanged
      const ins = '\n    "\\n// ===== keyframed enemy animation: cycle data + the one interpolation law (source: keyframes.js) =====\\n" +\n    re.sub(r"^export ", "", read("keyframes.js"), flags=re.M)';
      const withLine = '    re.sub(r"^export ", "", read("menufold.js"), flags=re.M) +' + ins + ",";
      if (b.split(withLine).length !== 2) return false;
      const pre = b.replace(withLine, '    re.sub(r"^export ", "", read("menufold.js"), flags=re.M),');
      return createHash("sha256").update(pre).digest("hex") === "d945638c4abee77efd72944a2ea9d8366c84d1d6fa5392fdfdc8723b3bd1d2dd";
    }));
}

if (process.argv[1] && fileURLToPath(import.meta.url) === process.argv[1]) {
  const dir = (p) => pathToFileURL((p || ".").replace(/\/?$/, "/")).href;
  let pass = 0, fail = 0;
  const check = (name, ok) => { console.log((ok ? "PASS " : "FAIL ") + name.slice(0, 110)); ok ? pass++ : fail++; };
  await keyframePins(check, new URL(dir(process.argv[2])), process.argv[3] ? new URL(dir(process.argv[3])) : null);
  console.log(`${pass} passed, ${fail} failed`);
}
