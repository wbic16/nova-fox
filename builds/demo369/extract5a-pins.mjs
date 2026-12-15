// EXTRACT-5A (EE 4881) — the kernel + world engine boundary (E1/E2),
// PIN-EX5A-*. house style: state assertions on the tree's own files,
// no browser. runExtract5A(treeUrl) -> { pins: [{ id, ok, note }] }, where
// treeUrl is the tree directory (ending in "/"). The legs EXECUTE the
// boundary: the game's own glue (sliced from game3.js) runs through the
// tree's kernel-world.js and must reproduce, bit for bit, the shipped
// pre-extraction code (copied verbatim below from exo 448a64f) on the same
// inputs. Against a pristine tree PIN-EX5A-1..4 FAIL by name (there is no
// engine to load, and the glue never calls one); PIN-EX5A-G holds.
import { readFileSync, existsSync } from "node:fs";
import { createHash } from "node:crypto";

const sha = (t) => createHash("sha256").update(t).digest("hex");
const between = (s, a, b) => { const i = s.indexOf(a); const j = i >= 0 ? s.indexOf(b, i + a.length) : -1; return i >= 0 && j > i ? s.slice(i, j) : ""; };

// ---- the shipped reference (exo 448a64f game3.js, verbatim; state/solidAt injected)
const REF_PHYSICS = `
const HALF = 0.3, PHEIGHT = 1.8;
function playerBox() {
  const minY = state.gravDir > 0 ? state.pos.y : state.pos.y - PHEIGHT;
  return {
    minX: state.pos.x - HALF, maxX: state.pos.x + HALF,
    minY, maxY: minY + PHEIGHT,
    minZ: state.pos.z - HALF, maxZ: state.pos.z + HALF,
  };
}
function collides() {
  const b = playerBox();
  const x0 = Math.floor(b.minX), x1 = Math.floor(b.maxX - 1e-7);
  const y0 = Math.floor(b.minY), y1 = Math.floor(b.maxY - 1e-7);
  const z0 = Math.floor(b.minZ), z1 = Math.floor(b.maxZ - 1e-7);
  for (let y = y0; y <= y1; y++)
    for (let x = x0; x <= x1; x++)
      for (let z = z0; z <= z1; z++)
        if (solidAt(x, y, z)) return true;
  return false;
}
function moveAxis(axis, delta) {
  if (delta === 0) return false;
  if (axis === "y" && Math.abs(delta) > 0.4) {
    const steps = Math.ceil(Math.abs(delta) / 0.4);
    let hit = false;
    for (let i = 0; i < steps; i++) {
      if (moveAxis("y", delta / steps)) { hit = true; break; }
    }
    return hit;
  }
  state.pos[axis] += delta;
  if (!collides()) return false;
  const b = playerBox();
  if (axis === "x") {
    state.pos.x = delta > 0
      ? Math.floor(b.maxX) - HALF - 1e-4
      : Math.floor(b.minX) + 1 + HALF + 1e-4;
  } else if (axis === "z") {
    state.pos.z = delta > 0
      ? Math.floor(b.maxZ) - HALF - 1e-4
      : Math.floor(b.minZ) + 1 + HALF + 1e-4;
  } else {
    if (state.gravDir > 0) {
      state.pos.y = delta > 0
        ? Math.floor(b.maxY) - PHEIGHT - 1e-4
        : Math.floor(b.minY) + 1 + 1e-4;
    } else {
      state.pos.y = delta > 0
        ? Math.floor(b.maxY) - 1e-4 + 0
        : Math.floor(b.minY) + 1 + PHEIGHT + 1e-4;
      if (delta > 0) state.pos.y = Math.floor(b.maxY) - 1e-4;
    }
  }
  if (collides()) state.pos[axis] -= delta;
  return true;
}
return { playerBox, collides, moveAxis };`;
const refGravity = (vy, pull, dt) => { vy -= pull.perSec * dt; if (vy > pull.terminal) vy = pull.terminal; if (vy < -pull.terminal) vy = -pull.terminal; return vy; };
const refFrameDt = (now, lastT) => Math.min(0.1, (now - lastT) / 1000);

// A deterministic rough block grid: a floor, a ceiling vault, pillars and noise.
function makeGrid(seed) {
  let h = seed >>> 0;
  const rnd = () => { h = Math.imul(h ^ (h >>> 15), 2246822507) ^ Math.imul(h ^ (h >>> 13), 3266489909); h >>>= 0; return h / 4294967296; };
  const cells = new Set();
  for (let x = -8; x <= 8; x++) for (let z = -8; z <= 8; z++) {
    cells.add(`${x},0,${z}`); cells.add(`${x},14,${z}`);
    if (rnd() < 0.12) for (let y = 1; y < 1 + Math.floor(rnd() * 4); y++) cells.add(`${x},${y},${z}`);
    if (rnd() < 0.08) cells.add(`${x},${12 + Math.floor(rnd() * 2)},${z}`);
  }
  return (x, y, z) => cells.has(`${x},${y},${z}`);
}

// The sequence: a fox thrown about the grid in both gravities.
function moves(seed) {
  let h = (seed * 2654435761) >>> 0;
  const rnd = () => { h ^= h << 13; h >>>= 0; h ^= h >>> 17; h ^= h << 5; h >>>= 0; return h / 4294967296; };
  const out = [];
  for (let i = 0; i < 400; i++) {
    const axis = ["x", "y", "z", "y"][Math.floor(rnd() * 4)];
    const big = rnd() < 0.2;
    out.push({ axis, delta: (rnd() * 2 - 1) * (big ? 3.1 : 0.45), flip: rnd() < 0.03 });
  }
  return out;
}

export async function runExtract5A(treeUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note });
  const rd = (f) => { const u = new URL(f, treeUrl); return existsSync(u) ? readFileSync(u, "utf8") : ""; };
  const game = rd("game3.js"), engSrc = rd("kernel-world.js"), built = rd("_built_module3.mjs"), b3 = rd("build3.py"), world = rd("world.js");
  let E = null;
  try { if (engSrc) E = await import(new URL("kernel-world.js", treeUrl).href); } catch (e) { E = null; }

  // PIN-EX5A-1: the boundary — kernel-world.js exists, loads, exports the
  // E1/E2 surface, and holds no Nova Fox fact (no game state, no DOM/THREE,
  // no realm/block vocabulary, none of the fox's numbers).
  try {
    const API = ["KW_ENGINE", "kernelFrameDt", "kernelStageSize", "worldBodyBox", "worldBoxHitsSolid", "worldMoveAxis", "worldGravityApply"];
    const has = !!E && API.every((k) => k in E) && E.KW_ENGINE === "kernel-world/1";
    const code = engSrc.replace(/\/\/[^\n]*/g, "");
    const realmIds = [...world.matchAll(/\bid: "([a-z]+)"/g)].map((m) => m[1]).filter((v, i, a) => a.indexOf(v) === i);
    const nova = /\bstate\b|document|window|THREE|performance|localStorage|\bfox\b|0\.3\b|1\.8\b|0\.4\b|0\.1\b/.test(code) ||
      realmIds.some((r) => new RegExp(`"${r}"`).test(code));
    pin("PIN-EX5A-1: kernel-world.js is the KW-ENGINE boundary — it loads, exports the E1/E2 surface, and its code holds no Nova Fox fact", has && !nova,
      JSON.stringify({ has, nova, realms: realmIds.length }));
  } catch (e) { pin("PIN-EX5A-1: kernel-world.js is the KW-ENGINE boundary", false, String(e)); }

  // PIN-EX5A-2: the game consumes it — the shipped inline machinery is gone
  // from game3.js and each site routes through the engine; build3.py appends
  // the engine to the world part inside the marked block, and the Full
  // module carries it exactly once, after world.js and before economy.js.
  try {
    const fn = (h) => { const i = game.indexOf(h); return i < 0 ? "" : game.slice(i, game.indexOf("\n}\n", i)); };
    const routed = fn("function onResize()").includes("kernelStageSize(") &&
      fn("function animate()").includes("const dt = kernelFrameDt(now, lastT, 0.1);") &&
      fn("function updatePlayer(dt)").includes("worldGravityApply(state.vel.y, pull.perSec, pull.terminal, dt)") &&
      game.includes("function moveAxis(axis, delta) { return worldMoveAxis(foxBody(), axis, delta, solidAt, FOX_FALL_SUBSTEP); }") &&
      game.includes("function collides() { return worldBoxHitsSolid(playerBox(), solidAt); }");
    const gone = !game.includes("Math.min(0.1, (now - lastT) / 1000)") && !game.includes("state.vel.y -= pull.perSec * dt;") &&
      !/function moveAxis\(axis, delta\) \{\n/.test(game);
    const marked = /# KW-ENGINE-BEGIN[\s\S]*read\("kernel-world\.js"\)[\s\S]*# KW-ENGINE-END\n/.test(b3);
    const w0 = built.indexOf("// ===== subspace + generator (source: world.js) ====="), w1 = built.indexOf("// ===== the economy:");
    const once = built.split("function worldMoveAxis(").length === 2 && w0 >= 0 && w1 > w0 && built.indexOf("function worldMoveAxis(") > w0 && built.indexOf("function worldMoveAxis(") < w1;
    pin("PIN-EX5A-2: the game consumes the boundary — onResize/animate/updatePlayer/collides/moveAxis route through the KW-ENGINE, the inline machinery is gone, and the built module carries the engine once inside the world part",
      routed && gone && marked && once, JSON.stringify({ routed, gone, marked, once }));
  } catch (e) { pin("PIN-EX5A-2: the game consumes the boundary", false, String(e)); }

  // PIN-EX5A-3 (E2, executed): the game's OWN glue (sliced from game3.js)
  // runs through the tree's engine and reproduces the shipped physics bit
  // for bit: 6 grids x 400 moves, upright and inverted gravity, every
  // return value and every position exact — and the engine is really
  // called (a glue that never reaches it fails).
  try {
    if (!E) throw new Error("no engine");
    const glueSrc = between(game, "const HALF = 0.3, PHEIGHT = 1.8;", "// Horizontal move with a one-block step assist");
    let calls = 0;
    const spy = { ...E, worldMoveAxis: (...a) => { calls++; return E.worldMoveAxis(...a); } };
    let diffs = 0, n = 0, hits = 0, inv = 0;
    for (let seed = 1; seed <= 6; seed++) {
      const solidAt = makeGrid(seed);
      const sA = { pos: { x: 0.5, y: 1, z: 0.5 }, gravDir: 1 }, sB = { pos: { x: 0.5, y: 1, z: 0.5 }, gravDir: 1 };
      const G = new Function("state", "solidAt", "worldBodyBox", "worldBoxHitsSolid", "worldMoveAxis",
        glueSrc + "\nreturn { playerBox, collides, moveAxis };")(sA, solidAt, spy.worldBodyBox, spy.worldBoxHitsSolid, spy.worldMoveAxis);
      const R = new Function("state", "solidAt", REF_PHYSICS)(sB, solidAt);
      for (const m of moves(seed)) {
        if (m.flip) { sA.gravDir = -sA.gravDir; sB.gravDir = sA.gravDir; }
        if (sA.gravDir < 0) inv++;
        const a = G.moveAxis(m.axis, m.delta), b = R.moveAxis(m.axis, m.delta);
        n++; if (a) hits++;
        if (a !== b || sA.pos.x !== sB.pos.x || sA.pos.y !== sB.pos.y || sA.pos.z !== sB.pos.z ||
          G.collides() !== R.collides()) diffs++;
        if (Math.abs(sA.pos.x) > 6 || Math.abs(sA.pos.z) > 6 || sA.pos.y < 1 || sA.pos.y > 12) { // stay on the grid
          sA.pos = { x: 0.5, y: sA.gravDir > 0 ? 1 : 13.99, z: 0.5 }; sB.pos = { ...sA.pos };
        }
      }
    }
    pin("PIN-EX5A-3: E2 executed — the game's glue through the KW-ENGINE reproduces the shipped collision + axis move (gravity inversion included) bit for bit, and the engine is really called",
      diffs === 0 && calls >= n && hits > 50 && inv > 50, JSON.stringify({ n, diffs, calls, hits, inv }));
  } catch (e) { pin("PIN-EX5A-3: E2 executed — the glue through the KW-ENGINE reproduces the shipped physics", false, String(e)); }

  // PIN-EX5A-4 (E1 + gravity, executed): the game's own onResize, run
  // against a mocked stage/camera/renderer, sizes through the engine
  // exactly as shipped (a laid-out holder sets aspect + size; a zero-area
  // holder touches nothing); the frame step equals the shipped clamp; the
  // engine's gravity integration equals the shipped three lines.
  try {
    if (!E) throw new Error("no engine");
    const onResizeSrc = between(game, "function onResize() {", "\n}\n");
    let used = 0;
    const kss = (w, h) => { used++; return E.kernelStageSize(w, h); };
    const run = (w, h) => {
      const cam = { aspect: -1, upd: 0, updateProjectionMatrix() { this.upd++; } };
      const ren = { size: null, setSize(a, b) { this.size = [a, b]; } };
      new Function("$", "camera", "renderer", "kernelStageSize", onResizeSrc + "\n}\nonResize();")(
        () => ({ clientWidth: w, clientHeight: h }), cam, ren, kss);
      return { aspect: cam.aspect, upd: cam.upd, size: ren.size };
    };
    const a = run(800, 600), z = run(0, 600), z2 = run(800, 0);
    const resizeOk = a.aspect === 800 / 600 && a.upd === 1 && a.size[0] === 800 && a.size[1] === 600 &&
      z.aspect === -1 && z.upd === 0 && z.size === null && z2.size === null && used === 3;
    let dtOk = true;
    for (const [now, last] of [[1000, 984], [5000, 1000], [16.7, 0], [100, 100], [2e6, 1e6 - 3]]) if (E.kernelFrameDt(now, last, 0.1) !== refFrameDt(now, last)) dtOk = false;
    let gOk = true;
    for (let i = 0; i < 2000; i++) {
      const vy = Math.sin(i * 1.3) * 40, pull = { perSec: (i % 7 - 3) * 9.1, terminal: 5 + (i % 11) * 2.3 }, dt = (i % 9) / 60;
      if (E.worldGravityApply(vy, pull.perSec, pull.terminal, dt) !== refGravity(vy, pull, dt)) gOk = false;
    }
    pin("PIN-EX5A-4: E1 executed — the game's onResize sizes the stage through the KW-ENGINE exactly as shipped, the frame step equals the shipped 0.1 s clamp, and the engine's gravity integration equals the shipped clamp",
      resizeOk && dtOk && gOk, JSON.stringify({ a, z, used, dtOk, gOk }));
  } catch (e) { pin("PIN-EX5A-4: E1 executed — onResize / frame step / gravity through the KW-ENGINE", false, String(e)); }

  // PIN-EX5A-G (GUARD, holds on both trees): the Nova facts stayed game-side
  // and nothing else moved — world.js is byte-identical to exo 448a64f's
  // (sha a091d44a...), the fox's body facts (HALF 0.3, PHEIGHT 1.8) are
  // still declared in game3.js, the PART_NAMES literal is unchanged, and
  // build3.py with the marked block lifted is unchanged in shape.
  try {
    const worldOk = sha(world) === "a091d44a0c6e5a27f967ff2f8941d5fd43e88a5bcfb22b1d4d84be481aa49778";
    const body = game.includes("const HALF = 0.3, PHEIGHT = 1.8;");
    const parts = b3.includes('PART_NAMES = ["three", "wasm-core", "narration", "intro", "world",\n              "economy", "identity", "persistence", "solver", "forms", "speedrun", "banter",');
    const gravityModel = /function gravityStep\(/.test(rd("gdial.js")) && !/gravityStep|dialMag/.test(engSrc); // the gravity model (dial, ripple, down) is the game's gdial.js
    pin("PIN-EX5A-G (guard): world.js is byte-identical to exo 448a64f, the fox's body facts and the gravity model (gdial.js) stay game-side, and the part table is unchanged",
      worldOk && body && parts && gravityModel, JSON.stringify({ worldOk, body, parts, gravityModel }));
  } catch (e) { pin("PIN-EX5A-G (guard)", false, String(e)); }

  return { pins };
}
