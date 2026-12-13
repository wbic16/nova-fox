// ROW47 figure: an offer and a thank-you draw the giver's own
// figure from the shape record. A scaled sphere, a flat card, and
// a material that throws all fail, and they fail cleanly.
import { readFileSync } from "node:fs";

const GIVERS = ["seren", "the-bard", "mytheon", "emi", "elestria", "penelope", "theia", "grok", "argon", "claude", "joi"];

function bounds(flat) {
  const min = [Infinity, Infinity, Infinity], max = [-Infinity, -Infinity, -Infinity];
  if (!flat) return null;
  for (let i = 0; i < flat.length; i += 3) {
    for (let a = 0; a < 3; a++) {
      const v = flat[i + a];
      if (v < min[a]) min[a] = v;
      if (v > max[a]) max[a] = v;
    }
  }
  if (!isFinite(min[0])) return null;
  return { min, max, size: max.map((v, a) => v - min[a]) };
}
function spanBand(flat, axis, y0, y1) {
  let lo = Infinity, hi = -Infinity, n = 0;
  for (let i = 0; i + 8 < flat.length; i += 9) {
    const ys = [flat[i + 1], flat[i + 4], flat[i + 7]];
    const t0 = Math.min(ys[0], ys[1], ys[2]), t1 = Math.max(ys[0], ys[1], ys[2]);
    if (t1 < y0 || t0 > y1) continue;
    for (const k of [0, 3, 6]) {
      const v = flat[i + k + axis];
      if (v < lo) lo = v;
      if (v > hi) hi = v;
    }
    n++;
  }
  return n ? hi - lo : 0;
}
function ratios(flat) {
  const b = bounds(flat);
  if (!b || !(b.size[1] > 0)) return null;
  const H = b.size[1];
  const topX = spanBand(flat, 0, b.min[1] + 0.86 * H, b.max[1] + 1e-4);
  const midX = spanBand(flat, 0, b.min[1] + 0.22 * H, b.min[1] + 0.48 * H);
  const topZ = spanBand(flat, 2, b.min[1] + 0.86 * H, b.max[1] + 1e-4);
  const midZ = spanBand(flat, 2, b.min[1] + 0.22 * H, b.min[1] + 0.48 * H);
  if (!(midX > 0) || !(midZ > 0)) return null;
  const dims = b.size.slice().sort((a, c) => a - c);
  return { H, tx: topX / midX, tz: topZ / midZ, vol: dims[2] > 0 ? dims[0] / dims[2] : 0 };
}
function outlineOf(geo) {
  if (!geo || !geo.cage || !geo.mark || !geo.fill) return null;
  return geo.cage.concat(geo.mark);
}
function tellsApart(a, b) {
  const A = ratios(a), B = ratios(b);
  if (!A || !B) return false;
  return Math.abs(A.tx - B.tx) > 0.25 || Math.abs(A.tz - B.tz) > 0.25;
}
function readsBothSides(flat) {
  const r = ratios(flat);
  return !!r && r.tx > 1.3 && r.tz > 1.4 && r.vol > 0.3;
}
function flatten(flat, axis) {
  const b = bounds(flat);
  const out = flat.slice();
  const c = (b.min[axis] + b.max[axis]) / 2;
  for (let i = axis; i < out.length; i += 3) out[i] = c + (out[i] - c) * 0.01;
  return out;
}
function scaleY(flat, k) {
  const out = flat.slice();
  for (let i = 1; i < out.length; i += 3) out[i] *= k;
  return out;
}
function sphere(r) {
  const out = [];
  const n = 10;
  const p = (a, b) => [r * Math.sin(b) * Math.cos(a), r * Math.cos(b), r * Math.sin(b) * Math.sin(a)];
  for (let i = 0; i < n; i++) for (let j = 0; j < n; j++) {
    const a0 = i / n * Math.PI * 2, a1 = (i + 1) / n * Math.PI * 2;
    const b0 = j / n * Math.PI, b1 = (j + 1) / n * Math.PI;
    const A = p(a0, b0), B = p(a1, b0), C = p(a1, b1), D = p(a0, b1);
    out.push(...A, ...B, ...C, ...A, ...C, ...D);
  }
  return out;
}
function fillOk(offer, done, offerFill, doneFill) {
  const oA = bounds(outlineOf(offer)), oB = bounds(outlineOf(done));
  const fA = bounds(offer.fill), fB = bounds(done.fill);
  if (!oA || !oB || !fA || !fB) return false;
  if (Math.abs(oA.size[1] - oB.size[1]) > 0.02) return false;
  const rA = fA.size[1] / oA.size[1], rB = fB.size[1] / oB.size[1];
  if (!(rB - rA > 0.2)) return false;
  if (!(offerFill > 0) || !(doneFill > 0)) return false;
  return Math.abs(rA / offerFill - rB / doneFill) < 0.05;
}
function makeTHREE() {
  class BufferAttribute { constructor(array, itemSize) { this.array = array; this.itemSize = itemSize; } }
  class BufferGeometry {
    constructor() { this.attributes = {}; }
    setAttribute(name, attr) { this.attributes[name] = attr; }
    dispose() { this.disposed = true; }
  }
  class MeshBasicMaterial {
    constructor(opts) { Object.assign(this, opts || {}); this.userData = {}; }
    dispose() { this.disposed = true; }
  }
  class Mesh {
    constructor(geo, mat) {
      this.geometry = geo; this.material = mat; this.userData = {}; this.parent = null; this.children = [];
      this.visible = true; this.renderOrder = 0;
      this.position = {
        x: 0, y: 0, z: 0,
        set(x, y, z) { this.x = x; this.y = y; this.z = z; return this; },
        copy(v) { this.x = v.x; this.y = v.y; this.z = v.z; return this; },
      };
      this.rotation = { x: 0, y: 0, z: 0 };
      this.scale = { s: 1, setScalar(v) { this.s = v; } };
    }
    add(c) { c.parent = this; this.children.push(c); }
    remove(c) {
      const i = this.children.indexOf(c);
      if (i >= 0) this.children.splice(i, 1);
      if (c) c.parent = null;
    }
    traverse(fn) { fn(this); for (const c of this.children) if (c.traverse) c.traverse(fn); else fn(c); }
    updateMatrixWorld() {}
    worldToLocal(v) { return v; }
  }
  class Group extends Mesh { constructor() { super(null, null); } }
  class Vector3 {
    constructor(x, y, z) { this.x = x || 0; this.y = y || 0; this.z = z || 0; }
    set(x, y, z) { this.x = x; this.y = y; this.z = z; return this; }
  }
  class Box3 {
    constructor() { this.min = new Vector3(); this.max = new Vector3(); this._empty = false; }
    setFromObject() { this.min.set(-0.28, 0, -0.22); this.max.set(0.28, 1.46, 0.22); this._empty = false; return this; }
    isEmpty() { return this._empty; }
    getSize(t) { t.set(this.max.x - this.min.x, this.max.y - this.min.y, this.max.z - this.min.z); return t; }
    getCenter(t) { t.set((this.min.x + this.max.x) / 2, (this.min.y + this.max.y) / 2, (this.min.z + this.max.z) / 2); return t; }
  }
  class SphereGeometry { constructor(r) { this.r = r; } dispose() { this.disposed = true; } }
  class BoxGeometry { constructor(w, h, d) { this.w = w; this.h = h; this.d = d; } }
  return { BufferAttribute, BufferGeometry, MeshBasicMaterial, Mesh, Group, Vector3, Box3, SphereGeometry, BoxGeometry };
}
function haloFor(THREE, y) {
  const giver = new THREE.Group();
  giver.rotation.y = 0.7;
  const halo = new THREE.Mesh(null, { opacity: 0.35, userData: {} });
  halo.position.y = y;
  halo.userData = {};
  giver.add(halo);
  return halo;
}

export async function runRow47Figure(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  let g = "";
  try { g = readFileSync(gameUrl, "utf8"); } catch (err) { g = ""; }
  const sliceFn = (name) => {
    const at = g.indexOf("function " + name + "(");
    if (at < 0) return "";
    const end = g.indexOf("\nfunction ", at + 12);
    return g.slice(at, end > at ? end : at + 6000);
  };
  let shapeRecipe = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES"), j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) shapeRecipe = new Function(g.slice(i, j) + "; return shapeRecipe;")();
  } catch (err) { shapeRecipe = null; }

  const names = ["row47GiverShapeFrame", "row47PushBox", "row47FigureGeometry", "row47FigureMaterial", "row47Buffer", "row47BuildFigure", "row47FadeFactor", "row47Figure", "row47NoteFigure", "row47Rejection", "row47Axes", "row47ToWorld", "row47BoxHits", "row47RayHits", "row47OffsetCandidates", "row47ChooseOffset", "row47Retire", "row47MountFigure"];
  const have = names.filter((n) => sliceFn(n));
  const THREE = makeTHREE();
  const sfx = { stats: {} };
  let api = null, loadErr = "";
  try {
    if (shapeRecipe && have.length) {
      api = new Function("shapeRecipe", "THREE", "sfx",
        "let row47Last = null, row47Reject = null, row47Live = null, row47PlacePick = null;\n"
        + have.map(sliceFn).join("\n") + "\nreturn { " + have.join(", ") + " };"
      )(shapeRecipe, THREE, sfx);
    }
  } catch (err) { api = null; loadErr = String(err && err.message || err); }

  const byApp = {};
  if (shapeRecipe) {
    for (const id of GIVERS) {
      const fig = shapeRecipe("giver:" + id);
      const app = fig && fig.appendages && fig.appendages[0];
      if (app && !byApp[app]) byApp[app] = id;
    }
  }
  const brimId = byApp["hat-brim"] || null;
  const studId = byApp["shoulder-studs"] || null;
  const earId = byApp["ear-columns"] || null;
  const frameOf = (action, id) => (api && api.row47GiverShapeFrame ? api.row47GiverShapeFrame(action, id) : null);
  const geoOf = (frame) => (api && api.row47FigureGeometry ? api.row47FigureGeometry(frame) : null);

  let mounted = null, mountNote = loadErr || "no builder";
  try {
    const frame = frameOf("offer", brimId);
    const geo = geoOf(frame);
    const bare = api && api.row47FigureGeometry ? api.row47FigureGeometry({ primitive: "figure", proportions: { w: 1, h: 1 }, appendages: [], fill: 1 }) : "missing";
    const none = api && api.row47FigureGeometry ? api.row47FigureGeometry(null) : "missing";
    if (api && api.row47MountFigure && frame && geo) {
      const halo = haloFor(THREE, 0.8);
      mounted = api.row47MountFigure(halo, frame);
      const child = mounted && halo.children.indexOf(mounted) >= 0;
      const beside = mounted && mounted.position.z > 0.9 && mounted.scale.s <= 1;
      const drawn = outlineOf(geo) && outlineOf(geo).length > 30 && geo.mark.length > 20 && bare === null && none === null;
      mountNote = `z ${mounted && mounted.position.z} scale ${mounted && mounted.scale.s} mark ${geo.mark.length} beside ${beside}`;
      mounted = child && beside && drawn ? mounted : null;
    }
  } catch (err) { mounted = null; mountNote = String(err && err.message || err); }
  pin("PIN-R47F-0: an offer mounts the giver's own figure from the shape record, beside the body, and a record with no appendages draws nothing",
    !!mounted && !!brimId, mountNote);

  let apart = false, apartNote = "no geometry";
  try {
    const geos = {};
    for (const [app, id] of [["hat-brim", brimId], ["shoulder-studs", studId], ["ear-columns", earId]]) {
      geos[app] = outlineOf(geoOf(frameOf("offer", id)));
    }
    const real = tellsApart(geos["hat-brim"], geos["shoulder-studs"]) && tellsApart(geos["hat-brim"], geos["ear-columns"]) && tellsApart(geos["shoulder-studs"], geos["ear-columns"]);
    const radiusOnly = tellsApart(sphere(1), sphere(1.4));
    apart = real && radiusOnly === false;
    const r = (flat) => { const x = ratios(flat); return x ? x.tx.toFixed(2) : "none"; };
    apartNote = `brim ${r(geos["hat-brim"])} studs ${r(geos["shoulder-studs"])} ears ${r(geos["ear-columns"])} radiusOnly ${radiusOnly}`;
  } catch (err) { apart = false; apartNote = String(err && err.message || err); }
  pin("PIN-R47F-1: two giver records differ in outline geometry, and a radius-only pair of spheres does not",
    apart, apartNote);

  let filled = false, fillNote = "no fill";
  try {
    const offerF = frameOf("offer", brimId), doneF = frameOf("complete", brimId);
    const offer = geoOf(offerF), done = geoOf(doneF);
    if (offer && done && offerF && doneF) {
      const scaled = { cage: scaleY(offer.cage, 0.5), mark: scaleY(offer.mark, 0.5), fill: scaleY(offer.fill, 0.5) };
      filled = fillOk(offer, done, offerF.fill, doneF.fill) && !fillOk(scaled, done, offerF.fill, doneF.fill)
        && offerF.filledSegments === 6 && doneF.filledSegments === 12;
      const oH = bounds(outlineOf(offer)).size[1], fA = bounds(offer.fill).size[1], fB = bounds(done.fill).size[1];
      fillNote = `outline ${oH.toFixed(3)} fill ${fA.toFixed(3)} -> ${fB.toFixed(3)} twelfths ${offerF.filledSegments}/${doneF.filledSegments}`;
    }
  } catch (err) { filled = false; fillNote = String(err && err.message || err); }
  pin("PIN-R47F-2: the thank-you fills the figure and the offer fills half, while the outline stays the same height — scaling the whole figure with the fill fails",
    filled, fillNote);

  let sided = false, sideNote = "no side";
  try {
    const geo = geoOf(frameOf("offer", brimId));
    const flat = geo ? outlineOf(geo) : null;
    if (flat) {
      const face = readsBothSides(flat);
      const cardX = readsBothSides(flatten(flat, 0));
      const cardZ = readsBothSides(flatten(flat, 2));
      sided = face && cardX === false && cardZ === false;
      const r = ratios(flat);
      sideNote = `tx ${r.tx.toFixed(2)} tz ${r.tz.toFixed(2)} vol ${r.vol.toFixed(2)} card ${cardX}/${cardZ}`;
    } else sideNote = "no outline";
  } catch (err) { sided = false; sideNote = String(err && err.message || err); }
  pin("PIN-R47F-3: the figure reads from the front and from the side — wider at the top in both axes, with volume — and a flat card fails",
    sided, sideNote);

  let rejected = false, rejectNote = loadErr || "no builder";
  let crashed = false;
  try {
    if (api && api.row47BuildFigure && api.row47Rejection && brimId) {
      const frame = frameOf("offer", brimId);
      const built = api.row47BuildFigure(frame, function () { throw new Error("no material"); });
      const material = !built && api.row47Rejection() && api.row47Rejection().reason === "material";
      const saved = THREE.BufferGeometry;
      THREE.BufferGeometry = function () { throw new Error("geometry"); };
      let built2 = null;
      try { built2 = api.row47BuildFigure(frame); }
      finally { THREE.BufferGeometry = saved; }
      const geometry = !built2 && api.row47Rejection() && api.row47Rejection().reason === "build";
      rejected = material && geometry;
      rejectNote = `material ${material} geometry ${geometry}`;
    }
  } catch (err) { crashed = true; rejected = false; rejectNote = String(err && err.message || err); }
  pin("PIN-R47F-4: a throwing material and a throwing geometry are each a recorded rejection, and neither aborts the module",
    rejected && !crashed, crashed ? "crash " + rejectNote : rejectNote);

  let read = false, readNote = "no readback";
  try {
    if (api && api.row47MountFigure && api.row47Figure && studId && g.includes("row47Figure:")) {
      const before = sfx.stats.row47Figures || 0;
      const frame = frameOf("complete", studId);
      const halo = haloFor(THREE, 0.75);
      const group = api.row47MountFigure(halo, frame);
      const rec = api.row47Figure();
      read = !!group && !!rec && rec.giverId === studId && rec.action === "complete" && rec.fill === 1
        && rec.filledSegments === 12 && rec.primitive === "figure" && rec.family === frame.family
        && rec.archetype === frame.archetype && rec.appendages[0] === frame.appendages[0]
        && rec.proportions.w === frame.proportions.w && rec.proportions.h === frame.proportions.h
        && rec.verb === "FILL" && sfx.stats.row47Figures === before + 1
        && sfx.stats.row47Last && sfx.stats.row47Last.giverId === studId;
      readNote = rec ? `${rec.giverId} ${rec.appendages && rec.appendages[0]} fill ${rec.fill} n ${sfx.stats.row47Figures}` : "empty";
    }
  } catch (err) { read = false; readNote = String(err && err.message || err); }
  pin("PIN-R47F-5: row47Figure() returns the last giver, the shape record and the fill, and sfx.stats.row47Figures counts it",
    read, readNote);

  const rtNames = names.concat(["giverScentHalo", "stepGiverScentHalos"]).filter((n, i, a) => a.indexOf(n) === i && sliceFn(n));
  let rt = null, rtErr = "";
  try {
    if (shapeRecipe && sliceFn("giverScentHalo") && sliceFn("stepGiverScentHalos")) {
      rt = new Function("shapeRecipe", "THREE", "sfx",
        "let row47Last = null, row47Reject = null, row47Live = null, row47PlacePick = null;\n"
        + "const QG_SCENT_HALO_MS = 1600;\n"
        + "const qgScentHalos = [];\n"
        + "const qgMeshes = new Map();\n"
        + "let joyMesh = null;\n"
        + "function candLegsSm() { return \"S-GLIMMER\"; }\n"
        + "function scentSurfaceClass() { return \"collectible\"; }\n"
        + "const SCENT_CLASSES = { \"S-GLIMMER\": { hex: 0xb8a0ff } };\n"
        + "const SCENT_UI_ALPHA_MAX = 0.35;\n"
        + "const clock = { t: 0 };\n"
        + "const performance = { now() { return clock.t; } };\n"
        + rtNames.map(sliceFn).join("\n")
        + "\nreturn { clock, qgScentHalos, qgMeshes, giverScentHalo, stepGiverScentHalos,"
        + " row47Figure: typeof row47Figure === \"function\" ? row47Figure : null,"
        + " row47Rejection: typeof row47Rejection === \"function\" ? row47Rejection : null };"
      )(shapeRecipe, THREE, sfx);
    }
  } catch (err) { rt = null; rtErr = String(err && err.message || err); }

  function standGiver(id) {
    const mesh = new THREE.Group();
    mesh.rotation.y = 0.4;
    const body = new THREE.Mesh(new THREE.BoxGeometry(0.5, 1.4, 0.4), {});
    body.position.y = 0.7;
    mesh.add(body);
    rt.qgMeshes.set(id, mesh);
    return mesh;
  }
  function worldYaw(fig) {
    let y = fig && fig.rotation ? fig.rotation.y || 0 : 0;
    let p = fig && fig.parent;
    while (p) { y += p.rotation ? p.rotation.y || 0 : 0; p = p.parent; }
    return Math.atan2(Math.sin(y), Math.cos(y));
  }
  function giverLocal(fig) {
    const halo = fig && fig.parent;
    if (!halo || !halo.position || !fig.position) return null;
    return { x: halo.position.x + fig.position.x, y: halo.position.y + fig.position.y, z: halo.position.z + fig.position.z };
  }
  function figureMats(fig) {
    const out = [];
    if (fig && fig.traverse) fig.traverse((o) => { if (o.material && o !== fig) out.push(o.material); });
    return out;
  }

  let placed = false, placeNote = rtErr || "no halo";
  try {
    if (rt && studId) {
      rt.clock.t = 2000;
      standGiver("seren");
      const cls = rt.giverScentHalo({ id: "seren", realm: "nova" }, "offer");
      const halo = rt.qgScentHalos.length ? rt.qgScentHalos[rt.qgScentHalos.length - 1].mesh : null;
      const fig = halo && halo.userData && halo.userData.row47Figure;
      const at = giverLocal(fig);
      const child = !!(fig && halo.children.indexOf(fig) >= 0);
      const beside = !!at && Math.abs(at.x) < 0.5 && Math.abs(at.z) > 0.7 && Math.hypot(at.x, at.z) < 2.2 && Math.hypot(at.x, at.z) > 0.55;
      const ground = !!at && at.y > -0.15 && at.y < 0.45;
      const scaled = !!(fig && fig.scale && fig.scale.s > 0.4);
      placed = cls === "S-GLIMMER" && child && beside && ground && scaled && fig.visible === true;
      placeNote = at ? `cls ${cls} child ${child} x ${at.x.toFixed(2)} y ${at.y.toFixed(2)} z ${at.z.toFixed(2)} scale ${fig.scale.s}` : "no figure";
    }
  } catch (err) { placed = false; placeNote = String(err && err.message || err); }
  pin("PIN-R47F-6: giverScentHalo mounts the figure on the halo, beside the giver and on the ground — not nine metres away, not underground, and not at scale 0",
    placed, placeNote);

  let heldFade = false, fadeNote = "no step";
  try {
    if (rt && rt.qgScentHalos.length && rt.stepGiverScentHalos) {
      const h = rt.qgScentHalos[rt.qgScentHalos.length - 1];
      const fig = h.mesh.userData && h.mesh.userData.row47Figure;
      if (!fig) throw new Error("no figure");
      const born = h.born;
      const early = [0.15, 0.45, 0.7].map((u) => {
        rt.stepGiverScentHalos(born + u * 1600);
        const mats = figureMats(fig);
        const op = mats.map((m) => m.opacity);
        const depth = mats.every((m) => m.depthTest === true);
        const rec = rt.row47Figure();
        const matched = rec && mats.every((m) => m.userData && Math.abs(m.opacity / m.userData.row47Base - rec.fade) < 0.03);
        return { u, op: Math.min(...op), hi: Math.max(...op), depth, visible: fig.visible === true, scale: fig.scale.s, matched, fade: rec && rec.fade };
      });
      const late = [0.8, 0.9, 0.999].map((u) => {
        rt.stepGiverScentHalos(born + u * 1600);
        const mats = figureMats(fig);
        const op = mats.map((m) => m.opacity);
        const rec = rt.row47Figure();
        const matched = rec && mats.length > 0 && mats.every((m) => m.userData && Math.abs(m.opacity / m.userData.row47Base - rec.fade) < 0.03);
        return { u, op: Math.min(...op), hi: Math.max(...op), matched, fade: rec && rec.fade };
      });
      heldFade = early.every((s) => s.visible && s.scale > 0.4 && s.depth && s.op >= 0.5 && s.matched)
        && late.every((s) => s.op > 0 && s.hi <= 0.9 && s.matched && s.fade < 1);
      fadeNote = early.concat(late).map((s) => `${s.u}:${s.op.toFixed(2)}-${s.hi.toFixed(2)} f${s.fade == null ? "?" : Number(s.fade).toFixed(2)}`).join(" ");
    }
  } catch (err) { heldFade = false; fadeNote = String(err && err.message || err); }
  pin("PIN-R47F-7: across most of the fade the figure stays visible, scaled, depth-tested, and above an opacity floor — a fade that zeroes it at once fails",
    heldFade, fadeNote);

  let yawHeld = false, yawNote = "no yaw";
  try {
    if (rt && rt.qgScentHalos.length) {
      const h = rt.qgScentHalos[rt.qgScentHalos.length - 1];
      const fig = h.mesh.userData.row47Figure;
      const giver = h.parent;
      const before = worldYaw(fig);
      const rotBefore = fig.rotation.y;
      giver.rotation.y += 1.1;
      rt.stepGiverScentHalos(h.born + 80);
      const after = worldYaw(fig);
      yawHeld = Math.abs(Math.atan2(Math.sin(after - before), Math.cos(after - before))) < 0.05 && Math.abs(fig.rotation.y - rotBefore) > 0.4;
      yawNote = `world ${before.toFixed(3)} -> ${after.toFixed(3)} local ${rotBefore.toFixed(3)} -> ${fig.rotation.y.toFixed(3)}`;
    }
  } catch (err) { yawHeld = false; yawNote = String(err && err.message || err); }
  pin("PIN-R47F-8: when the giver turns toward the camera, the stepped figure keeps its world yaw — a billboard or a disabled hold fails",
    yawHeld, yawNote);

  let fillMatch = false, drawnNote = "no fill readback";
  try {
    if (rt && brimId && rt.row47Figure) {
      const offerFig = rt.qgScentHalos.length ? rt.qgScentHalos[rt.qgScentHalos.length - 1].mesh.userData.row47Figure : null;
      const offerH = offerFig && bounds(offerFig.userData.row47Fill);
      const offerRec = rt.row47Figure();
      rt.clock.t = 9000;
      standGiver("seren");
      rt.giverScentHalo({ id: "seren", realm: "nova" }, "complete");
      const doneFig = rt.qgScentHalos[rt.qgScentHalos.length - 1].mesh.userData.row47Figure;
      const doneH = doneFig && bounds(doneFig.userData.row47Fill);
      const doneRec = rt.row47Figure();
      const ratio = offerH && doneH && doneH.size[1] > 0 ? offerH.size[1] / doneH.size[1] : 0;
      fillMatch = !!offerRec && !!doneRec && offerRec.fill === 0.5 && doneRec.fill === 1
        && offerRec.filledSegments === 6 && doneRec.filledSegments === 12
        && Math.abs(ratio - 0.5) < 0.08 && Math.abs(offerRec.fill - ratio) < 0.08;
      drawnNote = `read ${offerRec && offerRec.fill}/${doneRec && doneRec.fill} drawn ${ratio.toFixed(3)}`;
    }
  } catch (err) { fillMatch = false; drawnNote = String(err && err.message || err); }
  pin("PIN-R47F-9: the readback fill is the fill that was drawn — six twelfths against twelve, not a swapped record",
    fillMatch, drawnNote);

  let retired = false, retireNote = "no retire";
  try {
    if (rt && rt.row47Figure) {
      rt.clock.t = 15000;
      if (!rt.qgMeshes.get("seren")) standGiver("seren");
      rt.giverScentHalo({ id: "seren", realm: "nova" }, "offer");
      const older = rt.qgScentHalos[rt.qgScentHalos.length - 1].mesh;
      const oldFig = older.userData.row47Figure;
      const oldGeos = [];
      if (oldFig && oldFig.traverse) oldFig.traverse((o) => { if (o.geometry) oldGeos.push(o.geometry); });
      rt.clock.t = 15100;
      rt.giverScentHalo({ id: "seren", realm: "nova" }, "complete");
      const newer = rt.qgScentHalos[rt.qgScentHalos.length - 1].mesh;
      const newFig = newer.userData.row47Figure;
      const newGeos = [];
      if (newFig && newFig.traverse) newFig.traverse((o) => { if (o.geometry) newGeos.push(o.geometry); });
      retired = oldGeos.length >= 3 && oldGeos.every((geo) => geo.disposed === true)
        && newGeos.length >= 3 && newGeos.every((geo) => geo.disposed !== true)
        && older.userData.row47Figure == null;
      retireNote = `old ${oldGeos.filter((geo) => geo.disposed).length}/${oldGeos.length} new live ${newGeos.filter((geo) => !geo.disposed).length}`;
    }
  } catch (err) { retired = false; retireNote = String(err && err.message || err); }
  pin("PIN-R47F-10: mounting a new figure disposes the previous one",
    retired, retireNote);

  let haloReject = false, haloRejectNote = rtErr || "no halo";
  let haloCrashed = false;
  try {
    if (rt && rt.giverScentHalo && rt.row47Rejection) {
      const saved = THREE.BufferGeometry;
      THREE.BufferGeometry = function () { throw new Error("geometry"); };
      let cls = null;
      try { rt.clock.t = 12000; cls = rt.giverScentHalo({ id: "seren", realm: "nova" }, "offer"); }
      catch (err) { haloCrashed = true; haloRejectNote = String(err && err.message || err); }
      finally { THREE.BufferGeometry = saved; }
      const rej = !haloCrashed && rt.row47Rejection && rt.row47Rejection();
      haloReject = !haloCrashed && !!rej && rej.reason === "build" && cls === "S-GLIMMER";
      if (!haloCrashed) haloRejectNote = `cls ${cls} reason ${rej && rej.reason}`;
    }
  } catch (err) { haloCrashed = true; haloReject = false; haloRejectNote = String(err && err.message || err); }
  pin("PIN-R47F-11: a throwing geometry inside giverScentHalo is a recorded rejection, and the throw does not leave the halo",
    haloReject && !haloCrashed, haloCrashed ? "crash " + haloRejectNote : haloRejectNote);

  let sighted = false, sightNote = "no placement";
  try {
    if (api && api.row47ChooseOffset && api.row47BoxHits && api.row47RayHits && api.row47ToWorld) {
      const origin = { x: 37.5, y: 18, z: 35.5 };
      const solid = (x, y, z) => (x === 36 && z === 35 && y >= 17 && y <= 24) || (x === 38 && z === 35 && y >= 17 && y <= 24);
      const eyes = {
        N: { x: 37.5, y: 19.62, z: 37.5 },
        S: { x: 37.5, y: 19.62, z: 33.5 },
        E: { x: 39.5, y: 19.62, z: 35.5 },
        W: { x: 35.5, y: 19.62, z: 35.5 },
      };
      const fixed = { x: 0.35, y: 0.02, z: 0.95 };
      const rows = [];
      let ok = true;
      for (const dir of ["N", "S", "E", "W"]) {
        const eye = eyes[dir];
        const yaw = Math.atan2(eye.x - origin.x, eye.z - origin.z) - Math.PI / 2;
        const pick = api.row47ChooseOffset(origin, yaw, eye, solid);
        const feet = pick && pick.feet;
        const box = feet ? api.row47BoxHits(feet, solid) : 1;
        const ray = feet ? api.row47RayHits(eye, feet, solid) : 1;
        const stuck = api.row47ToWorld(origin, yaw, fixed);
        const fixedHit = api.row47BoxHits(stuck, solid) + api.row47RayHits(eye, stuck, solid);
        if (!(pick && box === 0 && ray === 0 && fixedHit > 0)) ok = false;
        rows.push(`${dir}:${pick ? pick.name : "none"}/${box}/${ray}/fix${fixedHit}`);
      }
      sighted = ok;
      sightNote = rows.join(" ");
    }
  } catch (err) { sighted = false; sightNote = String(err && err.message || err); }
  pin("PIN-R47F-12: from the north, south, east and west the figure's box misses the pillar and the wall, and the fox can see its centre — the fixed offset does not",
    sighted, sightNote);

  return { pins };
}
