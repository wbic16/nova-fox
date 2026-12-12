// row47-sm-pins.mjs — ROW-47-SM (EE 3272) pins PIN-R47SM-1..5.
// Row 47, Quest Givers S1 (Seren): the missing smell -> colour leg. The
// giver's own mesh wears S-GLIMMER (scentSurfaceClass("collectible"):
// her figure IS the collectible figure) at the offer and the complete.
//
// Behavioural, not grep: the tree's OWN M3 glow block (SCENT_GLOW_MS
// through stepScentGlows), its OWN candLegsSm recorder and its OWN
// quest-giver glue (qgJoiTick through giverTick) are lifted from game3.js
// and run against the tree's real world.js scent tables, with a minimal
// THREE stand-in, stubbed quest decisions and a fake clock. The same
// harness runs on any tree, so fail-on-baseline is this code run
// against pristine demo345.
//
// row47SmPins(treeUrl) -> { pins: [{ id, ok, note }], failed: [ids] }

import { readFileSync } from "node:fs";

function slice(src, a, b) {
  const i = src.indexOf(a), j = src.indexOf(b, i);
  if (i < 0 || j < 0) throw new Error("anchor not found: " + (i < 0 ? a : b));
  return src.slice(i, j);
}
function liftCandLegs(src) {
  const i = src.indexOf("const CANDLEGS1_SEAMS = {};");
  const j = src.indexOf("\n}\n", src.indexOf("function candLegsSm(row, cls)", i));
  if (i < 0 || j < 0) throw new Error("candLegsSm anchors not found");
  return src.slice(i, j + 3);
}

// A THREE stand-in: just enough geometry for the halo's reads.
function makeThree() {
  class Vector3 {
    constructor(x = 0, y = 0, z = 0) { this.x = x; this.y = y; this.z = z; }
    set(x, y, z) { this.x = x; this.y = y; this.z = z; return this; }
    copy(v) { this.x = v.x; this.y = v.y; this.z = v.z; return this; }
  }
  class Box3 {
    constructor() { this.min = null; this.max = null; }
    setFromObject(o) { const b = o.userData && o.userData.bbox; if (b) { this.min = b.min; this.max = b.max; } return this; }
    isEmpty() { return !this.min; }
    getSize(v) { return v.set(this.max.x - this.min.x, this.max.y - this.min.y, this.max.z - this.min.z); }
    getCenter(v) { return v.set((this.max.x + this.min.x) / 2, (this.max.y + this.min.y) / 2, (this.max.z + this.min.z) / 2); }
  }
  const disposed = [];
  class SphereGeometry { constructor(r) { this.r = r; } dispose() { disposed.push(this); } }
  class BoxGeometry { constructor(w) { this.w = w; } dispose() { disposed.push(this); } }
  class MeshBasicMaterial { constructor(o) { Object.assign(this, o); } dispose() { disposed.push(this); } }
  class Mesh { constructor(g, m) { this.geometry = g; this.material = m; this.position = new Vector3(); this.userData = {}; } }
  return { THREE: { Vector3, Box3, SphereGeometry, BoxGeometry, MeshBasicMaterial, Mesh }, disposed };
}
function makeGroup(name, pos, h) {
  return {
    name, children: [], position: { ...pos },
    userData: { bbox: { min: { x: pos.x - 0.3, y: pos.y, z: pos.z - 0.3 }, max: { x: pos.x + 0.3, y: pos.y + h, z: pos.z + 0.3 } } },
    add(m) { this.children.push(m); m.parent = this; },
    remove(m) { const i = this.children.indexOf(m); if (i >= 0) this.children.splice(i, 1); m.parent = null; },
    updateMatrixWorld() {},
    worldToLocal(v) { v.x -= this.position.x; v.y -= this.position.y; v.z -= this.position.z; return v; },
  };
}

function makeHarness(gameSrc, W) {
  const clock = { t: 0 };
  const { THREE, disposed } = makeThree();
  const seren = { id: "seren", name: "Seren", realm: "nova", offerBeat: "o", completeBeat: "c" };
  const joy = { id: "joi", name: "Joy", offerBeat: "jo", completeBeat: "jc" };
  const serenMesh = makeGroup("seren", { x: 10.5, y: 4, z: 12.5 }, 1.6);
  const joyMesh = makeGroup("joy", { x: 3, y: 5, z: 3 }, 0.4);
  const scene = makeGroup("scene", { x: 0, y: 0, z: 0 }, 0);
  const ctl = { near: seren, decision: { action: "offer" }, joiReady: false, joiOffer: false };
  const voices = [];
  const blank = () => ({});
  const stubs = {
    THREE, scene, joyMesh,
    performance: { now: () => clock.t },
    qgMeshes: new Map([["seren", serenMesh]]),
    qgNearId: null, qgState: {},
    giverById: (id) => (id === "joi" ? joy : id === "seren" ? seren : null),
    qgNearestGiver: () => (ctl.near ? { giver: ctl.near } : null),
    qgEdgeStep: (prev, id) => ({ nearId: id, fired: id && id !== prev ? id : null }),
    qgApproach: () => ctl.decision,
    qgAccept: () => true, qgComplete: () => ({ done: true, firstTime: false }),
    qgJoiCompleteReady: () => ctl.joiReady, qgJoiOfferFires: () => ctl.joiOffer,
    sfx: { giverVoice: (id, phase) => voices.push(id + ":" + phase) },
    BEAT_LINES: new Proxy({}, { get: () => "" }),
    scentSurfaceClass: W.scentSurfaceClass, scentClassForBlock: W.scentClassForBlock,
    SCENT_CLASSES: W.SCENT_CLASSES, SCENT_UI_ALPHA_MAX: W.SCENT_UI_ALPHA_MAX,
    COLLECT_MEET_RANGE: 3, state: { realm: "nova", pos: { x: 10, z: 12 }, dead: false, splash: false },
  };
  const env = new Proxy(stubs, {
    has: () => true,
    get: (t, k) => k === Symbol.unscopables ? undefined
      : k in t ? t[k] : k in globalThis ? globalThis[k] : blank,
    set: (t, k, v) => { t[k] = v; return true; },
  });
  const body = "with (env) {\n" +
    slice(gameSrc, "const SCENT_GLOW_MS = ", "function tryPlace()") + "\n" +
    liftCandLegs(gameSrc) + "\n" +
    slice(gameSrc, "let qgJoiOfferPlayed = false;", "// QUEST-GIVERS-S1-END") +
    "\nreturn { giverTick, qgJoiTick, stepScentGlows, scentBlockGlow, scentGlows, SCENT_GLOW_MS, CANDLEGS1_SEAMS,\n" +
    "  haloMs: typeof QG_SCENT_HALO_MS === 'number' ? QG_SCENT_HALO_MS : null,\n" +
    "  stepHalos: typeof stepGiverScentHalos === 'function' ? stepGiverScentHalos : null,\n" +
    "  halos: typeof qgScentHalos !== 'undefined' && Array.isArray(qgScentHalos) ? qgScentHalos : null };\n}";
  const api = new Function("env", body)(env);
  const halos = (g) => g.children.filter((m) => m.geometry instanceof THREE.SphereGeometry);
  return { clock, ctl, api, seren, serenMesh, joyMesh, scene, voices, disposed, halos, THREE };
}

export async function row47SmPins(treeUrl) {
  const gameSrc = readFileSync(new URL("game3.js", treeUrl), "utf8");
  const W = await import(new URL("world.js", treeUrl).href);
  const pins = [];
  const pin = (id, fn) => {
    let ok = false, note = "";
    try { const r = fn(); ok = r === true || (r && r.ok === true); note = (r && r.note) || ""; }
    catch (e) { note = "threw: " + e.message; }
    pins.push({ id, ok, note });
  };
  const GLIMMER = W.SCENT_CLASSES["S-GLIMMER"].hex;
  const isClassHalo = (m) => m.material.color === GLIMMER && m.material.transparent === true &&
    m.material.opacity === W.SCENT_UI_ALPHA_MAX && m.material.depthWrite === false;

  // PIN-R47SM-1: Seren's offer and complete each put one S-GLIMMER halo on
  // HER mesh, beside her voice, and record row 47's Sm seam. The class is
  // the collectible's (her figure is the collectible figure), a resting
  // class — never S-DANGER.
  pin("PIN-R47SM-1", () => {
    const h = makeHarness(gameSrc, W);
    h.clock.t = 100; const r1 = h.api.giverTick();
    const afterOffer = h.halos(h.serenMesh).length;
    h.ctl.near = null; h.api.giverTick(); // step out of range
    h.ctl.near = h.seren; h.ctl.decision = { action: "complete" };
    h.clock.t = 5000; const r2 = h.api.giverTick();
    const hs = h.halos(h.serenMesh);
    const cls = W.scentSurfaceClass("collectible");
    return { ok: r1 === "offer" && r2 === "complete" && afterOffer === 1 && hs.length === 2 && hs.every(isClassHalo) &&
        cls === "S-GLIMMER" && !W.SCENT_CLASSES[cls].state && h.api.CANDLEGS1_SEAMS[47] === 2 &&
        h.voices.join(",") === "seren:offer,seren:complete" && h.halos(h.scene).length === 0,
      note: `offer=${r1} complete=${r2} halosAfterOffer=${afterOffer} halosNow=${hs.length} seam47=${h.api.CANDLEGS1_SEAMS[47]} voices=${h.voices.join(",")}` };
  });

  // PIN-R47SM-2: Joy (the companion-form giver, no placement) wears the same
  // class on joyMesh at her offer and her completion.
  pin("PIN-R47SM-2", () => {
    const h = makeHarness(gameSrc, W);
    h.ctl.near = null; h.ctl.joiOffer = true;
    const a = h.api.qgJoiTick(); const n1 = h.halos(h.joyMesh).length;
    h.ctl.joiReady = true;
    const b = h.api.qgJoiTick(); const hs = h.halos(h.joyMesh);
    return { ok: a === "offer" && b === "complete" && n1 === 1 && hs.length === 2 && hs.every(isClassHalo),
      note: `offer=${a} complete=${b} joyHalos=${hs.length}` };
  });

  // PIN-R47SM-3: the halo belongs to the EVENT, not to a resting state:
  // standing in range (no new edge), a busy refusal and no giver near put
  // no halo anywhere. (Holds on the baseline too: a GUARD.)
  pin("PIN-R47SM-3", () => {
    const h = makeHarness(gameSrc, W);
    h.ctl.decision = { action: "busy" };
    const r = h.api.giverTick();          // edge fires, decision busy
    h.api.giverTick(); h.api.giverTick(); // standing inside: no edge
    h.ctl.near = null; h.api.giverTick();
    return { ok: r === null && h.halos(h.serenMesh).length === 0 && h.halos(h.joyMesh).length === 0 && !h.api.CANDLEGS1_SEAMS[47],
      note: `ret=${r} halos=${h.halos(h.serenMesh).length}` };
  });

  // PIN-R47SM-4: the halo is transient on its own stepper
  // (stepGiverScentHalos, called from animate beside the M3 block-glow
  // stepper) — at half its life it sits at half the 0.35 cap; at its life
  // it leaves the giver's mesh and its geometry and material are disposed.
  pin("PIN-R47SM-4", () => {
    const h = makeHarness(gameSrc, W);
    h.clock.t = 1000; h.api.giverTick();
    const [m] = h.halos(h.serenMesh);
    const life = h.api.haloMs;
    if (!m || !life || !h.api.stepHalos) return { ok: false, note: `halo=${!!m} life=${life} stepper=${!!h.api.stepHalos}` };
    h.api.stepHalos(1000 + life / 2);
    const mid = m.material.opacity;
    h.api.stepHalos(1000 + life);
    return { ok: Math.abs(mid - W.SCENT_UI_ALPHA_MAX / 2) < 1e-9 && h.halos(h.serenMesh).length === 0 &&
        h.disposed.includes(m.geometry) && h.disposed.includes(m.material) && h.api.halos.length === 0 && h.api.scentGlows.length === 0,
      note: `life=${life} mid=${mid} left=${h.halos(h.serenMesh).length}` };
  });

  // PIN-R47SM-5 (GUARD): the M3 block-glow stepper still runs a placed
  // block's glow as shipped — on the scene, over SCENT_GLOW_MS.
  pin("PIN-R47SM-5", () => {
    const h = makeHarness(gameSrc, W);
    h.clock.t = 0; h.api.scentBlockGlow(1, 2, 3, "STONE");
    const g = h.scene.children[0];
    h.api.stepScentGlows(h.api.SCENT_GLOW_MS - 1);
    const still = h.scene.children.length;
    h.api.stepScentGlows(h.api.SCENT_GLOW_MS);
    return { ok: h.api.SCENT_GLOW_MS === 900 && !!g && g.material.color === W.SCENT_CLASSES["S-STONE"].hex &&
        still === 1 && h.scene.children.length === 0,
      note: `ms=${h.api.SCENT_GLOW_MS} still=${still} after=${h.scene.children.length}` };
  });

  return { pins, failed: pins.filter((p) => !p.ok).map((p) => p.id) };
}
