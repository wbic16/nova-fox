// FIX-ANIM (EE 5330) — PIN-ANIM-1..4 + PIN-ANIM-G (DIAGNOSIS-FIX-ANIM-ee5330.md; PIN-KF-1..5 of the ee3052 brief, adapted to the roster).
// Will, 2026-12-16 21:28 CST (playtest of the live EE 5114 build): "enemies aren't animated - we need keyframe/kinematics" (F-GAME-148).
// The KEYFRAME-ANIM system (EE 3052) shipped for ONE kind (the withe); every other kind rendered as a static shape that slides.
// These pins run the REAL render-path players extracted from the tree's game3.js (syncWithe for the withe, syncKeyframed for the rest)
// against a stub mesh, for EVERY kind the build renders (FIGHT_STAGE_NAMES — the 18 kinds buildMonsterMesh builds), sampled across full cycles.
// PLAYED-PATH LEG: no MCP play server is reachable from this seat; the consumer's played run and Will's verdict are the confirming evidence.
//   node fixanim-pins.mjs [treeDir]      — PIN-ANIM-1..4 pass on this tree and FAIL by name on demo368; PIN-ANIM-G passes on both.
import { readFileSync, existsSync } from "node:fs";
import { fileURLToPath, pathToFileURL } from "node:url";

const between = (src, a, b) => { const i = src.indexOf(a), j = i >= 0 ? src.indexOf(b, i) : -1; return i >= 0 && j > i ? src.slice(i, j) : ""; };

export async function runFixAnim(treeUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const err = (e) => String(e && e.message || e);
  const kfPath = new URL("./keyframes.js", treeUrl);
  const K = existsSync(fileURLToPath(kfPath)) ? await import(kfPath.href) : null;
  const W = await import(new URL("./world.js", treeUrl).href);
  const game = readFileSync(new URL("./game3.js", treeUrl), "utf8");
  const blkKF = between(game, "// KEYFRAME-ANIM-GAME-BEGIN", "// KEYFRAME-ANIM-GAME-END");
  const blkFA = between(game, "// FIX-ANIM-GAME-BEGIN", "// FIX-ANIM-GAME-END");
  const KINDS = Object.keys(W.FIGHT_STAGE_NAMES || {});
  const EE_DAY = 2833, EE_NIGHT = 2835; // the KF pins' clock: c 0 (day: sleepers rest) / c 2 (night: all awake)
  const SLEEPERS = KINDS.filter((k) => W.nocturnalStateFor(k, EE_DAY).resting);
  const ATTACKERS = KINDS.filter((k) => (W.MONSTER_ACTIONS[k] || []).some((a) => a === "lunge" || a === "spit" || a === "shadow-spit"));

  // The real players on a stub mesh. One sandbox per (clock): the KEYFRAME block (kfActionAt, syncWithe) + the FIX-ANIM block (syncKeyframed).
  const rig = (ee) => {
    if (!K || !blkKF || !blkFA) throw new Error("no roster player in this tree (FIX-ANIM-GAME block missing)");
    const restingFor = (m) => W.nocturnalStateFor(m.kind, ee).resting;
    const S = new Function("K", "kernels", "nocturnalStateFor", "phaseEE", "restingFor",
      "const { kfPoseFor, kfSample, kfPhaseAt, kfCyclesFor, KF_CYCLES, KF_LEG_SIGN } = K;\n" + blkKF + "\n" + blkFA +
      "\n;return { syncWithe, syncKeyframed, kfActionAt };")(K, W.kernels, W.nocturnalStateFor, ee, restingFor);
    const read = (kind, id, now) => {
      const legs = [0, 1, 2, 3].map(() => ({ rotation: { z: 0 } })), strands = [...Array(6).keys()].map(() => ({ rotation: { z: 0 } }));
      const mesh = { scale: { y: 1 }, rotation: { z: 0 }, position: { y: 0 }, userData: { kfLegs: legs, witheStrands: strands } };
      const m = { kind, id };
      if (kind === "withe") S.syncWithe(m, mesh, now, 0.016); else S.syncKeyframed(m, mesh, now, 0.016);
      return { sy: mesh.scale.y, lean: mesh.rotation.z, bob: mesh.position.y, l0: legs[0].rotation.z, l1: legs[1].rotation.z, s0: strands[0].rotation.z, st: mesh.userData.kfState };
    };
    return { read, kfActionAt: S.kfActionAt };
  };
  const SC = { sy: 0.1, lean: 0.1, bob: 0.1, l0: 0.5, l1: 0.5, s0: 0.5 };
  const off = (id) => W.kernels.hash(`kf|${id}`) % 10000;
  const worstWindow = (read, t0, t1, bound) => {
    let worst = Infinity;
    for (let t = t0; t + bound <= t1; t += 5) {
      const mn = {}, mx = {}; for (const k in SC) { mn[k] = Infinity; mx[k] = -Infinity; }
      for (let s = 0; s <= bound; s += 10) { const p = read(t + s); for (const k in SC) { mn[k] = Math.min(mn[k], p[k]); mx[k] = Math.max(mx[k], p[k]); } }
      worst = Math.min(worst, Math.max(...Object.keys(SC).map((k) => (mx[k] - mn[k]) / SC[k])));
    }
    return worst;
  };

  // 1. cycle visibility on the render path, every kind.
  let ok1 = false, n1 = "";
  try {
    const R = rig(EE_NIGHT), bad = [];
    for (const kind of KINDS) {
      const set = K.kfCyclesFor(kind), c = set && set.locomotion;
      if (!c) { bad.push(`${kind}:no-cycle`); continue; }
      const id = `a-${kind}`, T = c.periodMs;
      const at = (t) => ((((t * T - off(id)) % T) + T) % T) + 100 * T;
      const seq = c.keys.map((k) => ({ k, p: R.read(kind, id, at(k.t)) }));
      const hit = seq.every(({ k, p }) => Math.abs(p.sy - k.pose.scaleY) < 1e-9 && Math.abs(-p.lean - k.pose.leanFwd) < 1e-9 && Math.abs(p.bob - k.pose.bob) < 1e-9);
      const limbs = kind === "withe" ? seq[0].p.s0 !== seq[2].p.s0
        : seq.every(({ k, p }) => Math.abs(p.l0 - k.pose.swing) < 1e-9 && Math.abs(p.l1 + k.pose.swing) < 1e-9) && seq[0].p.l0 !== seq[2].p.l0;
      const awake = kind === "withe" || seq[0].p.st === "locomotion";
      if (!(hit && limbs && awake && c.keys.length >= 4)) bad.push(kind);
    }
    ok1 = KINDS.length >= 18 && bad.length === 0; n1 = `kinds=${KINDS.length} bad=[${bad.join(",")}]`;
  } catch (e) { n1 = err(e); }
  pin("PIN-ANIM-1 (F-GAME-148: every rendered kind is keyframed on the render path — unit-level; the played leg is the consumer's): for EACH of the kinds buildMonsterMesh renders (FIGHT_STAGE_NAMES, 18), the real player (syncWithe for the withe, syncKeyframed for the rest) awake wears every named locomotion key in sequence (body y / forward lean / bob = the key pose at the key's beat), and the limbs stride: the shared brick legs trot (diagonal pairs opposite, = the key's swing) or, for the withe, the strands sweep", ok1, n1);

  // 2. the stillness bound across full cycles, every kind, every sleeper, every action.
  let ok2 = false, n2 = "";
  try {
    const B = K.KF_STILLNESS_BOUND_MS, E = K.KF_MOTION_EPS;
    if (!(B > 0 && B <= 400 && E >= 0.03)) throw new Error(`bound ${B} eps ${E}`);
    const awake = rig(EE_NIGHT), asleep = rig(EE_DAY), low = [];
    let worst = Infinity;
    for (const kind of KINDS) {
      const set = K.kfCyclesFor(kind), id = `b-${kind}`;
      const w1 = worstWindow((t) => awake.read(kind, id, t), 50000, 50000 + set.locomotion.periodMs + B, B);
      worst = Math.min(worst, w1); if (!(w1 >= E)) low.push(`${kind}/loco=${w1.toFixed(3)}`);
      if (SLEEPERS.includes(kind)) {
        if (!set.sleep) { low.push(`${kind}/no-sleep`); continue; }
        const w2 = worstWindow((t) => asleep.read(kind, id, t), 50000, 50000 + set.sleep.periodMs + B, B);
        worst = Math.min(worst, w2); if (!(w2 >= E)) low.push(`${kind}/sleep=${w2.toFixed(3)}`);
      }
      if (set.action) {
        awake.kfActionAt.set(id, 60000);
        const w3 = worstWindow((t) => awake.read(kind, id, t), 59900, 59900 + set.action.periodMs + 1500, B);
        awake.kfActionAt.delete(id);
        worst = Math.min(worst, w3); if (!(w3 >= E)) low.push(`${kind}/action=${w3.toFixed(3)}`);
      }
    }
    ok2 = KINDS.length >= 18 && SLEEPERS.length >= 2 && low.length === 0;
    n2 = `bound=${B}ms eps=${E} worst=${worst.toFixed(3)} sleepers=[${SLEEPERS.join(",")}] low=[${low.join(",")}]`;
  } catch (e) { n2 = err(e); }
  pin("PIN-ANIM-2 (no pose holds beyond the bound — Will, 2026-12-06: \"stillness is exiled in all reference frames - stillness is death\"): through the real players, over a FULL cycle of every kind's locomotion, of the sleep cycle of every kind that sleeps (nocturnalStateFor .resting by day — the withe and the pillar), and across every kind's action, no window of KF_STILLNESS_BOUND_MS (400 ms) leaves every pose parameter within KF_MOTION_EPS (0.03 of its own scale)", ok2, n2);

  // 3. every attacker's action fires on its attack event and returns to locomotion with no frozen frame.
  let ok3 = false, n3 = "";
  try {
    const R = rig(EE_NIGHT), R0 = rig(EE_NIGHT), B = K.KF_STILLNESS_BOUND_MS, bad = [];
    for (const kind of ATTACKERS) {
      const a = K.kfCyclesFor(kind).action, id = `c-${kind}`;
      if (!a || a.kind !== "oneshot" || !a.additive) { bad.push(`${kind}:no-action`); continue; }
      const P = a.periodMs, t0 = 80000; R.kfActionAt.set(id, t0);
      const dev = (t) => { const x = R.read(kind, id, t), y = R0.read(kind, id, t); return Math.max(...Object.keys(SC).map((k) => Math.abs(x[k] - y[k]) / SC[k])); };
      const fires = dev(t0 + 0.5 * P) >= 1 && dev(t0 + 0.3 * P) >= 0.5;
      const returns = dev(t0 + P) < 1e-9 && dev(t0 + P + 1234) < 1e-9 && dev(t0 - 5) < 1e-9;
      const flows = worstWindow((t) => R.read(kind, id, t), t0 - 100, t0 + P + 1500, B) >= K.KF_MOTION_EPS;
      if (!(fires && returns && flows)) bad.push(`${kind}:fires=${fires},returns=${returns},flows=${flows}`);
    }
    const wired = /if \(ev\.kind === "withe"\) kfActionAt\.set\(ev\.monsterId, performance\.now\(\)\);[^\n]*\n\s*else if \(typeof kfCyclesFor === "function" && kfCyclesFor\(ev\.kind\) && kfCyclesFor\(ev\.kind\)\.action\) kfActionAt\.set\(ev\.monsterId, performance\.now\(\)\);/.test(game);
    const wisp = (W.MONSTER_ACTIONS.wisp || []).length === 0 && !K.kfCyclesFor("wisp").action;
    ok3 = ATTACKERS.length >= 17 && bad.length === 0 && wired && wisp;
    n3 = `attackers=${ATTACKERS.length} wired=${wired} wispNoAction=${wisp} bad=[${bad.join(";")}]`;
  } catch (e) { n3 = err(e); }
  pin("PIN-ANIM-3 (every attacker's action cycle fires on its attack and returns to locomotion — unit-level): stepFightEvents starts the kind's own action cycle on every attack event (lunge / spit / shadow-spit), for EACH kind whose MONSTER_ACTIONS attack: mid-action the pose departs the locomotion-only pose by >= 1 scale unit, at the cycle's end it equals the locomotion-only pose EXACTLY (no residue), and no frame freezes across the start or the return; the wisp, which never attacks, has no action", ok3, n3);

  // 4. wired into the shipped render path.
  const sm = between(game, "function syncMonsterMeshes(dt) {", "  for (const [id, mesh] of monsterMeshes) {");
  const iSmall = sm.indexOf('if (m.kind === "smallone") syncSmallOne(m, mesh, now, dt);'), iKf = sm.indexOf("syncKeyframed(m, mesh, now, dt);"), iCute = sm.indexOf('if (m.kind !== "flicker") cuteMotion(m, mesh, now, dt);');
  const wired4 = iSmall > 0 && iKf > iSmall && iCute > iKf && sm.includes('if (m.kind === "withe") syncWithe(m, mesh, now, dt);') &&
    game.includes("kfLegs.push(leg);") && game.includes("g.userData.kfLegs = kfLegs.filter((leg) => leg.parent === g);") &&
    !/\bm\.(gx|gy|vx|vy|hp|heading|accel)\s*[-+*]?=[^=]/.test(blkFA.replace(/\/\/.*$/gm, ""));
  pin("PIN-ANIM-4 (wired into the shipped render path, mesh-only): syncMonsterMeshes calls syncKeyframed for every monster after the per-kind syncs (so it composes onto them) and before the charm motion, the withe's own call stands, buildMonsterMesh tags the shared brick legs (kfLegs, only those still standing after a whole rebuild), and the player writes no sim field", wired4,
    `syncKeyframed@${iKf} afterSmallOne=${iKf > iSmall} beforeCute=${iCute > iKf}`);

  // G. guard (both trees): the EE 3052 system the roll-out stands on.
  let okG = false, nG = "";
  try {
    const w = K.KF_CYCLES.withe;
    const keyVals = (c) => c.keys.map((k) => `${k.name}@${k.t}:${k.pose.scaleY},${k.pose.leanFwd},${k.pose.bob},${k.pose.swing}`).join("|");
    okG = K.KF_LAW === "KF-COS" && K.KF_STILLNESS_BOUND_MS === 400 && K.KF_MOTION_EPS === 0.03 && JSON.stringify(K.KF_PARAMS) === '["scaleY","leanFwd","bob","swing"]' &&
      keyVals(w.locomotion) === "gather@0:0.95,0.1,0,-0.25|reach@0.25:1.06,0.02,0.09,0|gather2@0.5:0.95,0.1,0,0.25|reach2@0.75:1.06,0.02,0.09,0" && w.locomotion.periodMs === 840 &&
      keyVals(w.action) === "rest@0:0,0,0,0|windup@0.3:0.1,-0.22,0.1,0.5|spit@0.5:-0.12,0.3,-0.04,-0.7|recover@0.75:0.03,0.05,0.02,0.15" && w.action.periodMs === 700 &&
      keyVals(w.sleep) === "exhale@0:0.93,0.02,-0.03,0|drift-in@0.25:1,0,0,0.06|inhale@0.5:1.07,-0.02,0.02,0|drift-out@0.75:1,0,0,-0.06" && w.sleep.periodMs === 5200 &&
      blkKF.includes("function syncWithe(m, mesh, now, dt) {") && /if \(m\.kind === "withe"\) syncWithe\(m, mesh, now, dt\);/.test(game) &&
      /if \(ev\.kind === "withe"\) kfActionAt\.set\(ev\.monsterId, performance\.now\(\)\)/.test(game) && KINDS.length === 18 && SLEEPERS.join(",") === "withe,pillar";
    nG = `law=${K.KF_LAW} bound=${K.KF_STILLNESS_BOUND_MS} kinds=${KINDS.length} sleepers=${SLEEPERS.join(",")}`;
  } catch (e) { nG = err(e); }
  pin("PIN-ANIM-G (GUARD, both trees): the EE 3052 system the roll-out stands on is unchanged — one law (KF-COS), the 400 ms bound and 0.03 eps, the four pose parameters, the withe's three cycles key for key, her player and its call site and attack line; the roster is the 18 rendered kinds and the sleepers are the withe and the pillar", okG, nG);
  return { pins };
}

if (process.argv[1] && fileURLToPath(import.meta.url) === process.argv[1]) {
  const dir = pathToFileURL((process.argv[2] || ".").replace(/\/?$/, "/")).href;
  const { pins } = await runFixAnim(new URL(dir));
  let pass = 0, fail = 0;
  for (const p of pins) { console.log(`${p.ok ? "PASS" : "FAIL"} ${p.id.slice(0, 100)} :: ${p.note}`); p.ok ? pass++ : fail++; }
  console.log(`${pass} passed, ${fail} failed`);
}
