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

  const names = ["row47GiverShapeFrame", "row47PushBox", "row47FigureGeometry", "row47FigureMaterial", "row47Buffer", "row47BuildFigure", "row47FadeFactor", "row47Figure", "row47NoteFigure", "row47Rejection", "row47Axes", "row47ToWorld", "row47BoxHits", "row47FootHits", "row47RayHits", "row47Aim", "row47Inside", "row47InFrame", "row47BrimIn", "row47BrimRoom", "row47ToLocal", "row47CloseView", "row47InFixture", "row47Tuck", "row47ForcedPlace", "row47AsForced", "row47MeshList", "row47SyncOutlines", "row47Seat", "row47HoldPlace", "row47EyeDist", "row47OffAxis", "row47BlocksLine", "row47OffsetCandidates", "row47ChooseOffset", "row47Retire", "row47MountFigure"];
  const have = names.filter((n) => sliceFn(n));
  const THREE = makeTHREE();
  const sfx = { stats: {} };
  let api = null, loadErr = "";
  try {
    if (shapeRecipe && have.length) {
      api = new Function("shapeRecipe", "THREE", "sfx",
        "let row47Last = null, row47Reject = null, row47Live = null, row47PlacePick = null, row47MeshSnap = [];\n"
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
        "let row47Last = null, row47Reject = null, row47Live = null, row47PlacePick = null, row47MeshSnap = [];\n"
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
        + " row47Retire: typeof row47Retire === \"function\" ? row47Retire : null,"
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
      const held = early.every((s) => s.fade === 1);
      const eased = late.every((s) => Math.abs(s.fade - (1 - 0.35 * (s.u - 0.72) / 0.28)) < 0.03);
      heldFade = early.every((s) => s.visible && s.scale > 0.4 && s.depth && s.op >= 0.5 && s.matched)
        && late.every((s) => s.op > 0.5 && s.hi <= 0.9 && s.matched && s.fade < 1)
        && held && eased;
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

  let shellHidden = false, shellNote = "no shell";
  let shellHalo = null;
  try {
    if (rt && rt.giverScentHalo && rt.stepGiverScentHalos) {
      rt.clock.t = 20000;
      standGiver("theia");
      rt.giverScentHalo({ id: "theia", realm: "nova" }, "complete");
      shellHalo = rt.qgScentHalos[rt.qgScentHalos.length - 1];
      const fig = shellHalo.mesh.userData && shellHalo.mesh.userData.row47Figure;
      rt.stepGiverScentHalos(shellHalo.born + 200);
      const mat = shellHalo.mesh.material;
      shellHidden = !!fig && !!mat && mat.opacity === 0 && mat.colorWrite === false;
      shellNote = mat ? `opacity ${mat.opacity} colorWrite ${mat.colorWrite}` : "no material";
    }
  } catch (err) { shellHidden = false; shellNote = String(err && err.message || err); }
  pin("PIN-R47F-23: while the figure is mounted the scent shell writes no colour — opacity 0 and colorWrite false",
    shellHidden, shellNote);

  let shellBack = false, shellBackNote = "no retire";
  try {
    if (shellHalo && rt && rt.row47Retire && rt.stepGiverScentHalos) {
      const fig = shellHalo.mesh.userData && shellHalo.mesh.userData.row47Figure;
      rt.row47Retire(fig);
      rt.stepGiverScentHalos(shellHalo.born + 400);
      const mat = shellHalo.mesh.material;
      const fade = 1 - (400 / 1600);
      shellBack = !!mat && mat.colorWrite === true && Math.abs(mat.opacity - 0.35 * fade) < 0.02
        && !(shellHalo.mesh.userData && shellHalo.mesh.userData.row47Figure);
      shellBackNote = mat ? `opacity ${Number(mat.opacity).toFixed(3)} colorWrite ${mat.colorWrite}` : "no material";
    }
  } catch (err) { shellBack = false; shellBackNote = String(err && err.message || err); }
  pin("PIN-R47F-24: after the figure is retired the shell's colorWrite comes back and it fades again",
    shellBack, shellBackNote);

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
        const box = feet ? api.row47FootHits(feet, solid) : 1;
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


  let viewed = false, viewNote = "no view";
  let bank21 = null;
  try {
    if (api && api.row47ChooseOffset && api.row47InFrame && api.row47EyeDist && api.row47OffAxis && api.row47RayHits && api.row47BlocksLine && api.row47FootHits) {
      const bank = {
        theia: { origin: { x: 37.5, y: 18, z: 35.5 }, cells: "32,15,30;33,15,30;34,15,30;35,15,30;36,15,30;37,15,30;38,15,30;39,15,30;40,15,30;41,15,30;42,15,30;43,15,30;32,15,31;33,15,31;34,15,31;35,15,31;36,15,31;37,15,31;38,15,31;39,15,31;40,15,31;41,15,31;42,15,31;43,15,31;32,15,32;33,15,32;34,15,32;35,15,32;36,15,32;37,15,32;38,15,32;39,15,32;40,15,32;41,15,32;42,15,32;43,15,32;32,15,33;33,15,33;34,15,33;35,15,33;36,15,33;37,15,33;38,15,33;39,15,33;40,15,33;41,15,33;42,15,33;43,15,33;32,15,34;33,15,34;34,15,34;35,15,34;36,15,34;37,15,34;38,15,34;39,15,34;40,15,34;41,15,34;42,15,34;43,15,34;32,15,35;33,15,35;34,15,35;35,15,35;36,15,35;37,15,35;38,15,35;39,15,35;40,15,35;41,15,35;42,15,35;43,15,35;32,15,36;33,15,36;34,15,36;35,15,36;36,15,36;37,15,36;38,15,36;39,15,36;40,15,36;41,15,36;42,15,36;43,15,36;32,15,37;33,15,37;34,15,37;35,15,37;36,15,37;37,15,37;38,15,37;39,15,37;40,15,37;41,15,37;42,15,37;43,15,37;32,15,38;33,15,38;34,15,38;35,15,38;36,15,38;37,15,38;38,15,38;39,15,38;40,15,38;41,15,38;42,15,38;43,15,38;32,15,39;33,15,39;34,15,39;35,15,39;36,15,39;37,15,39;38,15,39;39,15,39;40,15,39;41,15,39;42,15,39;43,15,39;32,15,40;33,15,40;34,15,40;35,15,40;36,15,40;37,15,40;38,15,40;39,15,40;40,15,40;41,15,40;42,15,40;43,15,40;32,15,41;33,15,41;34,15,41;35,15,41;36,15,41;37,15,41;38,15,41;39,15,41;40,15,41;41,15,41;42,15,41;43,15,41;38,16,30;39,16,30;40,16,30;41,16,30;42,16,30;43,16,30;37,16,31;38,16,31;39,16,31;40,16,31;41,16,31;42,16,31;43,16,31;33,16,32;34,16,32;35,16,32;36,16,32;37,16,32;38,16,32;39,16,32;40,16,32;41,16,32;42,16,32;43,16,32;32,16,33;33,16,33;34,16,33;35,16,33;36,16,33;37,16,33;38,16,33;39,16,33;40,16,33;41,16,33;42,16,33;43,16,33;32,16,34;33,16,34;34,16,34;35,16,34;36,16,34;37,16,34;38,16,34;39,16,34;40,16,34;41,16,34;42,16,34;43,16,34;32,16,35;33,16,35;34,16,35;35,16,35;36,16,35;37,16,35;38,16,35;39,16,35;40,16,35;41,16,35;42,16,35;43,16,35;32,16,36;33,16,36;34,16,36;35,16,36;36,16,36;37,16,36;38,16,36;39,16,36;40,16,36;41,16,36;42,16,36;43,16,36;32,16,37;33,16,37;34,16,37;35,16,37;36,16,37;37,16,37;38,16,37;39,16,37;40,16,37;41,16,37;42,16,37;43,16,37;32,16,38;33,16,38;34,16,38;35,16,38;36,16,38;37,16,38;38,16,38;39,16,38;40,16,38;41,16,38;42,16,38;43,16,38;32,16,39;33,16,39;34,16,39;35,16,39;36,16,39;37,16,39;38,16,39;39,16,39;40,16,39;41,16,39;42,16,39;43,16,39;32,16,40;33,16,40;34,16,40;35,16,40;36,16,40;37,16,40;38,16,40;39,16,40;40,16,40;41,16,40;42,16,40;43,16,40;32,16,41;33,16,41;34,16,41;36,16,41;37,16,41;38,16,41;39,16,41;40,16,41;41,16,41;42,16,41;43,16,41;38,17,30;39,17,30;40,17,30;41,17,30;42,17,30;43,17,30;38,17,31;39,17,31;40,17,31;41,17,31;42,17,31;43,17,31;38,17,32;39,17,32;40,17,32;41,17,32;42,17,32;43,17,32;36,17,33;37,17,33;38,17,33;39,17,33;40,17,33;41,17,33;42,17,33;43,17,33;33,17,34;34,17,34;35,17,34;36,17,34;37,17,34;38,17,34;39,17,34;40,17,34;41,17,34;42,17,34;43,17,34;33,17,35;34,17,35;35,17,35;36,17,35;37,17,35;38,17,35;39,17,35;40,17,35;41,17,35;42,17,35;43,17,35;33,17,36;34,17,36;35,17,36;36,17,36;37,17,36;38,17,36;39,17,36;40,17,36;41,17,36;42,17,36;43,17,36;34,17,37;35,17,37;36,17,37;37,17,37;38,17,37;39,17,37;40,17,37;41,17,37;42,17,37;43,17,37;38,17,38;39,17,38;40,17,38;41,17,38;42,17,38;43,17,38;35,17,39;38,17,39;39,17,39;40,17,39;41,17,39;42,17,39;43,17,39;32,17,40;34,17,40;35,17,40;36,17,40;38,17,40;39,17,40;40,17,40;41,17,40;42,17,40;43,17,40;35,17,41;38,17,41;39,17,41;40,17,41;41,17,41;42,17,41;43,17,41;38,18,30;39,18,30;40,18,30;41,18,30;42,18,30;43,18,30;38,18,31;39,18,31;40,18,31;41,18,31;42,18,31;43,18,31;38,18,32;39,18,32;40,18,32;41,18,32;42,18,32;43,18,32;38,18,33;39,18,33;40,18,33;41,18,33;42,18,33;43,18,33;38,18,34;39,18,34;40,18,34;41,18,34;42,18,34;43,18,34;36,18,35;38,18,35;39,18,35;40,18,35;41,18,35;42,18,35;43,18,35;38,18,36;39,18,36;40,18,36;41,18,36;42,18,36;43,18,36;38,18,37;39,18,37;40,18,37;41,18,37;42,18,37;43,18,37;38,18,38;39,18,38;40,18,38;41,18,38;42,18,38;43,18,38;34,18,39;35,18,39;36,18,39;38,18,39;39,18,39;40,18,39;41,18,39;42,18,39;43,18,39;32,18,40;34,18,40;35,18,40;36,18,40;38,18,40;39,18,40;40,18,40;41,18,40;42,18,40;43,18,40;34,18,41;35,18,41;36,18,41;38,18,41;39,18,41;40,18,41;41,18,41;42,18,41;43,18,41;38,19,30;39,19,30;40,19,30;41,19,30;42,19,30;43,19,30;38,19,31;39,19,31;40,19,31;41,19,31;42,19,31;43,19,31;38,19,32;39,19,32;40,19,32;41,19,32;42,19,32;43,19,32;38,19,33;39,19,33;40,19,33;41,19,33;42,19,33;43,19,33;38,19,34;39,19,34;40,19,34;41,19,34;42,19,34;43,19,34;36,19,35;38,19,35;39,19,35;40,19,35;41,19,35;42,19,35;43,19,35;38,19,36;39,19,36;40,19,36;41,19,36;42,19,36;43,19,36;38,19,37;39,19,37;40,19,37;41,19,37;42,19,37;43,19,37;38,19,38;39,19,38;40,19,38;41,19,38;42,19,38;43,19,38;32,19,39;35,19,39;38,19,39;39,19,39;40,19,39;41,19,39;42,19,39;43,19,39;32,19,40;33,19,40;34,19,40;35,19,40;36,19,40;38,19,40;39,19,40;40,19,40;41,19,40;42,19,40;43,19,40;32,19,41;35,19,41;38,19,41;39,19,41;40,19,41;41,19,41;42,19,41;43,19,41;38,20,30;39,20,30;40,20,30;41,20,30;42,20,30;43,20,30;38,20,31;39,20,31;40,20,31;41,20,31;42,20,31;43,20,31;38,20,32;39,20,32;40,20,32;41,20,32;42,20,32;43,20,32;38,20,33;39,20,33;40,20,33;41,20,33;42,20,33;43,20,33;36,20,34;38,20,34;39,20,34;40,20,34;41,20,34;42,20,34;43,20,34;35,20,35;36,20,35;37,20,35;38,20,35;39,20,35;40,20,35;41,20,35;42,20,35;43,20,35;36,20,36;38,20,36;39,20,36;40,20,36;41,20,36;42,20,36;43,20,36;38,20,37;39,20,37;40,20,37;41,20,37;42,20,37;43,20,37;38,20,38;39,20,38;40,20,38;41,20,38;42,20,38;43,20,38;32,20,39;33,20,39;38,20,39;39,20,39;40,20,39;41,20,39;42,20,39;43,20,39;32,20,40;33,20,40;38,20,40;39,20,40;40,20,40;41,20,40;42,20,40;43,20,40;32,20,41;33,20,41;38,20,41;39,20,41;40,20,41;41,20,41;42,20,41;43,20,41;38,21,30;39,21,30;40,21,30;41,21,30;42,21,30;43,21,30;38,21,31;39,21,31;40,21,31;41,21,31;42,21,31;43,21,31;38,21,32;39,21,32;40,21,32;41,21,32;42,21,32;43,21,32;38,21,33;39,21,33;40,21,33;41,21,33;42,21,33;43,21,33;35,21,34;36,21,34;37,21,34;38,21,34;39,21,34;40,21,34;41,21,34;42,21,34;43,21,34;35,21,35;36,21,35;37,21,35;38,21,35;39,21,35;40,21,35;41,21,35;42,21,35;43,21,35;35,21,36;36,21,36;37,21,36;38,21,36;39,21,36;40,21,36;41,21,36;42,21,36;43,21,36;38,21,37;39,21,37;40,21,37;41,21,37;42,21,37;43,21,37;38,21,38;39,21,38;40,21,38;41,21,38;42,21,38;43,21,38;32,21,39;38,21,39;39,21,39;40,21,39;41,21,39;42,21,39;43,21,39;32,21,40;33,21,40;38,21,40;39,21,40;40,21,40;41,21,40;42,21,40;43,21,40;32,21,41;38,21,41;39,21,41;40,21,41;41,21,41;42,21,41;43,21,41;38,22,30;39,22,30;40,22,30;41,22,30;42,22,30;43,22,30;38,22,31;39,22,31;40,22,31;41,22,31;42,22,31;43,22,31;38,22,32;39,22,32;40,22,32;41,22,32;42,22,32;43,22,32;38,22,33;39,22,33;40,22,33;41,22,33;42,22,33;43,22,33;36,22,34;38,22,34;39,22,34;40,22,34;41,22,34;42,22,34;43,22,34;35,22,35;36,22,35;37,22,35;38,22,35;39,22,35;40,22,35;41,22,35;42,22,35;43,22,35;36,22,36;38,22,36;39,22,36;40,22,36;41,22,36;42,22,36;43,22,36;38,22,37;39,22,37;40,22,37;41,22,37;42,22,37;43,22,37;38,22,38;39,22,38;40,22,38;41,22,38;42,22,38;43,22,38;38,22,39;39,22,39;40,22,39;41,22,39;42,22,39;43,22,39;38,22,40;39,22,40;40,22,40;41,22,40;42,22,40;43,22,40;38,22,41;39,22,41;40,22,41;41,22,41;42,22,41;43,22,41;38,23,30;39,23,30;40,23,30;41,23,30;42,23,30;38,23,31;39,23,31;40,23,31;41,23,31;42,23,31;38,23,32;39,23,32;40,23,32;41,23,32;42,23,32;43,23,32;38,23,33;39,23,33;40,23,33;41,23,33;42,23,33;43,23,33;38,23,34;39,23,34;40,23,34;41,23,34;42,23,34;43,23,34;38,23,35;39,23,35;40,23,35;41,23,35;42,23,35;43,23,35;38,23,36;39,23,36;40,23,36;41,23,36;42,23,36;43,23,36;38,23,37;39,23,37;40,23,37;41,23,37;42,23,37;43,23,37;38,23,38;39,23,38;40,23,38;41,23,38;42,23,38;43,23,38;38,23,39;39,23,39;40,23,39;41,23,39;42,23,39;38,23,40;39,23,40;40,23,40;41,23,40;42,23,40;38,23,41;39,23,41;40,23,41;41,23,41;42,23,41;40,24,30;39,24,31;40,24,31;39,24,32;40,24,32;38,24,33;39,24,33;40,24,33;38,24,34;39,24,34;40,24,34;38,24,35;39,24,35;40,24,35;38,24,36;39,24,36;40,24,36;38,24,37;39,24,37;39,24,41;39,25,41;39,26,40;38,26,41;39,26,41;40,26,41;38,27,40;39,27,40;40,27,40;38,27,41;39,27,41;40,27,41;39,28,40;38,28,41;39,28,41;40,28,41", eyes: {"N":{"x":37.5,"y":19.62,"z":37.9},"NE":{"x":39.2,"y":26.62,"z":37.2},"E":{"x":39.9,"y":26.62,"z":35.5},"SE":{"x":39.2,"y":26.62,"z":33.8},"S":{"x":37.5,"y":19.62,"z":33.1},"SW":{"x":35.8,"y":18.62,"z":33.8},"W":{"x":35.1,"y":19.62,"z":35.5},"NW":{"x":35.8,"y":19.62,"z":37.2}}, dirs: ["N","NE","E","SE","S","SW","W","NW"] },
        bard: { origin: { x: 13.5, y: 17, z: 10.5 }, cells: "9,14,6;10,14,6;11,14,6;12,14,6;13,14,6;14,14,6;15,14,6;16,14,6;17,14,6;18,14,6;9,14,7;10,14,7;11,14,7;12,14,7;13,14,7;14,14,7;15,14,7;16,14,7;17,14,7;18,14,7;9,14,8;10,14,8;11,14,8;12,14,8;13,14,8;14,14,8;15,14,8;16,14,8;17,14,8;18,14,8;9,14,9;10,14,9;11,14,9;12,14,9;13,14,9;14,14,9;15,14,9;16,14,9;17,14,9;18,14,9;9,14,10;10,14,10;11,14,10;12,14,10;13,14,10;14,14,10;15,14,10;16,14,10;17,14,10;18,14,10;9,14,11;10,14,11;11,14,11;12,14,11;13,14,11;14,14,11;15,14,11;16,14,11;17,14,11;18,14,11;9,14,12;10,14,12;11,14,12;12,14,12;13,14,12;14,14,12;15,14,12;16,14,12;17,14,12;18,14,12;9,14,13;10,14,13;11,14,13;12,14,13;13,14,13;14,14,13;15,14,13;16,14,13;17,14,13;18,14,13;9,14,14;10,14,14;11,14,14;12,14,14;13,14,14;14,14,14;15,14,14;16,14,14;17,14,14;18,14,14;9,14,15;10,14,15;11,14,15;12,14,15;13,14,15;14,14,15;15,14,15;16,14,15;17,14,15;18,14,15;9,15,6;10,15,6;11,15,6;12,15,6;13,15,6;14,15,6;15,15,6;16,15,6;17,15,6;18,15,6;9,15,7;10,15,7;11,15,7;12,15,7;13,15,7;14,15,7;15,15,7;16,15,7;17,15,7;18,15,7;9,15,8;10,15,8;11,15,8;12,15,8;13,15,8;14,15,8;15,15,8;16,15,8;17,15,8;18,15,8;9,15,9;10,15,9;11,15,9;12,15,9;13,15,9;14,15,9;15,15,9;16,15,9;17,15,9;18,15,9;9,15,10;10,15,10;11,15,10;12,15,10;13,15,10;14,15,10;15,15,10;16,15,10;17,15,10;18,15,10;9,15,11;10,15,11;11,15,11;12,15,11;13,15,11;14,15,11;15,15,11;16,15,11;17,15,11;18,15,11;9,15,12;10,15,12;11,15,12;12,15,12;13,15,12;14,15,12;15,15,12;16,15,12;17,15,12;18,15,12;9,15,13;10,15,13;11,15,13;12,15,13;13,15,13;14,15,13;15,15,13;16,15,13;17,15,13;18,15,13;9,15,14;10,15,14;11,15,14;12,15,14;13,15,14;14,15,14;15,15,14;16,15,14;17,15,14;18,15,14;9,15,15;10,15,15;11,15,15;12,15,15;13,15,15;14,15,15;15,15,15;16,15,15;17,15,15;18,15,15;9,16,6;10,16,6;11,16,6;12,16,6;13,16,6;14,16,6;18,16,6;9,16,7;10,16,7;11,16,7;12,16,7;13,16,7;14,16,7;15,16,7;18,16,7;9,16,8;10,16,8;11,16,8;12,16,8;13,16,8;14,16,8;15,16,8;16,16,8;18,16,8;9,16,9;10,16,9;11,16,9;12,16,9;13,16,9;14,16,9;15,16,9;16,16,9;17,16,9;18,16,9;9,16,10;10,16,10;11,16,10;12,16,10;13,16,10;14,16,10;15,16,10;16,16,10;17,16,10;18,16,10;9,16,11;10,16,11;11,16,11;12,16,11;13,16,11;14,16,11;15,16,11;16,16,11;17,16,11;18,16,11;9,16,12;10,16,12;11,16,12;12,16,12;13,16,12;14,16,12;15,16,12;16,16,12;17,16,12;18,16,12;9,16,13;10,16,13;11,16,13;12,16,13;13,16,13;14,16,13;15,16,13;9,16,14;10,16,14;11,16,14;12,16,14;13,16,14;14,16,14;9,16,15;10,16,15;11,16,15;12,16,15;13,16,15;14,16,15;9,17,8;9,17,9;10,17,9;9,17,10;10,17,10;11,17,10;16,17,10;9,17,11;10,17,11;9,17,12;10,17,12;9,17,13;9,18,10;16,18,10;16,19,9;9,19,10;15,19,10;16,19,10;17,19,10;16,19,11;15,20,9;16,20,9;17,20,9;9,20,10;15,20,10;16,20,10;17,20,10;15,20,11;16,20,11;17,20,11;9,21,9;16,21,9;9,21,10;10,21,10;15,21,10;16,21,10;17,21,10;9,21,11;16,21,11;9,21,15;9,22,9;10,22,9;9,22,10;10,22,10;9,22,11;10,22,11;9,23,9;9,23,10;10,23,10;9,23,11", eyes: {"N":{"x":13.5,"y":18.62,"z":12.9},"NE":{"x":15.2,"y":18.62,"z":12.2},"E":{"x":15.9,"y":18.62,"z":10.5},"SE":{"x":15.2,"y":18.62,"z":8.8},"S":{"x":13.5,"y":18.62,"z":8.1},"SW":{"x":11.8,"y":18.62,"z":8.8},"W":{"x":11.1,"y":19.62,"z":10.5},"NW":{"x":11.8,"y":18.62,"z":12.2}}, dirs: ["S"] },
        penelope: { origin: { x: 13.5, y: 17, z: 12.5 }, cells: "9,14,8;10,14,8;11,14,8;12,14,8;13,14,8;14,14,8;15,14,8;16,14,8;17,14,8;18,14,8;9,14,9;10,14,9;11,14,9;12,14,9;13,14,9;14,14,9;15,14,9;16,14,9;17,14,9;18,14,9;9,14,10;10,14,10;11,14,10;12,14,10;13,14,10;14,14,10;15,14,10;16,14,10;17,14,10;18,14,10;9,14,11;10,14,11;11,14,11;12,14,11;13,14,11;14,14,11;15,14,11;16,14,11;17,14,11;18,14,11;9,14,12;10,14,12;11,14,12;12,14,12;13,14,12;14,14,12;15,14,12;16,14,12;17,14,12;18,14,12;9,14,13;10,14,13;11,14,13;12,14,13;13,14,13;14,14,13;15,14,13;16,14,13;17,14,13;18,14,13;9,14,14;10,14,14;11,14,14;12,14,14;13,14,14;14,14,14;15,14,14;16,14,14;17,14,14;18,14,14;9,14,15;10,14,15;11,14,15;12,14,15;13,14,15;14,14,15;15,14,15;16,14,15;17,14,15;18,14,15;9,14,16;10,14,16;11,14,16;12,14,16;13,14,16;14,14,16;15,14,16;16,14,16;17,14,16;18,14,16;9,14,17;10,14,17;11,14,17;12,14,17;13,14,17;14,14,17;15,14,17;16,14,17;17,14,17;18,14,17;9,15,8;10,15,8;11,15,8;12,15,8;13,15,8;14,15,8;15,15,8;16,15,8;17,15,8;18,15,8;9,15,9;10,15,9;11,15,9;12,15,9;13,15,9;14,15,9;15,15,9;16,15,9;17,15,9;18,15,9;9,15,10;10,15,10;11,15,10;12,15,10;13,15,10;14,15,10;15,15,10;16,15,10;17,15,10;18,15,10;9,15,11;10,15,11;11,15,11;12,15,11;13,15,11;14,15,11;15,15,11;16,15,11;17,15,11;18,15,11;9,15,12;10,15,12;11,15,12;12,15,12;13,15,12;14,15,12;15,15,12;16,15,12;17,15,12;18,15,12;9,15,13;10,15,13;11,15,13;12,15,13;13,15,13;14,15,13;15,15,13;16,15,13;17,15,13;18,15,13;9,15,14;10,15,14;11,15,14;12,15,14;13,15,14;14,15,14;15,15,14;16,15,14;17,15,14;18,15,14;9,15,15;10,15,15;11,15,15;12,15,15;13,15,15;14,15,15;15,15,15;16,15,15;17,15,15;18,15,15;9,15,16;10,15,16;11,15,16;12,15,16;13,15,16;14,15,16;15,15,16;16,15,16;17,15,16;18,15,16;9,15,17;10,15,17;11,15,17;12,15,17;13,15,17;14,15,17;15,15,17;16,15,17;17,15,17;18,15,17;9,16,8;10,16,8;11,16,8;12,16,8;13,16,8;14,16,8;15,16,8;16,16,8;18,16,8;9,16,9;10,16,9;11,16,9;12,16,9;13,16,9;14,16,9;15,16,9;16,16,9;17,16,9;18,16,9;9,16,10;10,16,10;11,16,10;12,16,10;13,16,10;14,16,10;15,16,10;16,16,10;17,16,10;18,16,10;9,16,11;10,16,11;11,16,11;12,16,11;13,16,11;14,16,11;15,16,11;16,16,11;17,16,11;18,16,11;9,16,12;10,16,12;11,16,12;12,16,12;13,16,12;14,16,12;15,16,12;16,16,12;17,16,12;18,16,12;9,16,13;10,16,13;11,16,13;12,16,13;13,16,13;14,16,13;15,16,13;9,16,14;10,16,14;11,16,14;12,16,14;13,16,14;14,16,14;9,16,15;10,16,15;11,16,15;12,16,15;13,16,15;14,16,15;9,16,16;10,16,16;11,16,16;12,16,16;13,16,16;9,16,17;10,16,17;11,16,17;12,16,17;13,16,17;9,17,8;9,17,9;10,17,9;9,17,10;10,17,10;11,17,10;16,17,10;9,17,11;10,17,11;9,17,12;10,17,12;9,17,13;9,17,17;9,18,10;16,18,10;16,19,9;9,19,10;15,19,10;16,19,10;17,19,10;16,19,11;15,20,9;16,20,9;17,20,9;9,20,10;15,20,10;16,20,10;17,20,10;15,20,11;16,20,11;17,20,11;9,20,16;9,21,9;16,21,9;9,21,10;10,21,10;15,21,10;16,21,10;17,21,10;9,21,11;16,21,11;9,21,15;9,21,16;9,21,17;9,22,9;10,22,9;9,22,10;10,22,10;9,22,11;10,22,11;9,22,16;9,23,9;9,23,10;10,23,10;9,23,11", eyes: {"N":{"x":13.5,"y":18.62,"z":14.9},"NE":{"x":15.2,"y":17.62,"z":14.2},"E":{"x":15.9,"y":18.62,"z":12.5},"SE":{"x":15.2,"y":18.62,"z":10.8},"S":{"x":13.5,"y":18.62,"z":10.1},"SW":{"x":11.8,"y":19.62,"z":10.8},"W":{"x":11.1,"y":18.62,"z":12.5},"NW":{"x":11.8,"y":18.62,"z":14.2}}, dirs: ["N"] },
        claude: { origin: { x: 4.5, y: 19, z: 8.5 }, cells: "0,14,4;1,14,4;2,14,4;3,14,4;4,14,4;5,14,4;6,14,4;7,14,4;8,14,4;9,14,4;0,14,5;1,14,5;2,14,5;3,14,5;4,14,5;5,14,5;6,14,5;7,14,5;8,14,5;9,14,5;0,14,6;1,14,6;2,14,6;3,14,6;4,14,6;5,14,6;6,14,6;7,14,6;8,14,6;9,14,6;0,14,7;1,14,7;2,14,7;3,14,7;4,14,7;5,14,7;6,14,7;7,14,7;8,14,7;9,14,7;0,14,8;1,14,8;2,14,8;3,14,8;4,14,8;5,14,8;6,14,8;7,14,8;8,14,8;9,14,8;0,14,9;1,14,9;2,14,9;3,14,9;4,14,9;5,14,9;6,14,9;7,14,9;8,14,9;9,14,9;0,14,10;1,14,10;2,14,10;3,14,10;4,14,10;5,14,10;6,14,10;7,14,10;8,14,10;9,14,10;0,14,11;1,14,11;2,14,11;3,14,11;4,14,11;5,14,11;6,14,11;7,14,11;8,14,11;9,14,11;0,14,12;1,14,12;2,14,12;3,14,12;4,14,12;5,14,12;6,14,12;7,14,12;8,14,12;9,14,12;0,14,13;1,14,13;2,14,13;3,14,13;4,14,13;5,14,13;6,14,13;7,14,13;8,14,13;9,14,13;0,15,4;1,15,4;2,15,4;3,15,4;4,15,4;5,15,4;6,15,4;7,15,4;8,15,4;9,15,4;0,15,5;1,15,5;2,15,5;3,15,5;4,15,5;5,15,5;6,15,5;7,15,5;8,15,5;9,15,5;0,15,6;1,15,6;2,15,6;3,15,6;4,15,6;5,15,6;6,15,6;7,15,6;8,15,6;9,15,6;0,15,7;1,15,7;2,15,7;3,15,7;4,15,7;5,15,7;6,15,7;7,15,7;8,15,7;9,15,7;0,15,8;1,15,8;2,15,8;3,15,8;4,15,8;5,15,8;6,15,8;7,15,8;8,15,8;9,15,8;0,15,9;1,15,9;2,15,9;3,15,9;4,15,9;5,15,9;6,15,9;7,15,9;8,15,9;9,15,9;0,15,10;1,15,10;2,15,10;3,15,10;4,15,10;5,15,10;6,15,10;7,15,10;8,15,10;9,15,10;0,15,11;1,15,11;2,15,11;3,15,11;4,15,11;5,15,11;6,15,11;7,15,11;8,15,11;9,15,11;0,15,12;1,15,12;2,15,12;3,15,12;4,15,12;5,15,12;6,15,12;7,15,12;8,15,12;9,15,12;0,15,13;1,15,13;2,15,13;3,15,13;4,15,13;5,15,13;6,15,13;7,15,13;8,15,13;9,15,13;0,16,4;1,16,4;2,16,4;3,16,4;4,16,4;5,16,4;6,16,4;7,16,4;8,16,4;9,16,4;0,16,5;1,16,5;2,16,5;3,16,5;4,16,5;5,16,5;6,16,5;7,16,5;8,16,5;9,16,5;0,16,6;1,16,6;2,16,6;3,16,6;4,16,6;5,16,6;6,16,6;7,16,6;8,16,6;9,16,6;0,16,7;1,16,7;2,16,7;3,16,7;4,16,7;5,16,7;6,16,7;7,16,7;8,16,7;9,16,7;0,16,8;1,16,8;2,16,8;3,16,8;4,16,8;5,16,8;6,16,8;7,16,8;8,16,8;9,16,8;0,16,9;1,16,9;2,16,9;3,16,9;4,16,9;5,16,9;6,16,9;7,16,9;8,16,9;9,16,9;0,16,10;1,16,10;2,16,10;3,16,10;4,16,10;5,16,10;6,16,10;7,16,10;8,16,10;9,16,10;0,16,11;1,16,11;2,16,11;3,16,11;4,16,11;5,16,11;6,16,11;7,16,11;8,16,11;9,16,11;0,16,12;1,16,12;2,16,12;3,16,12;4,16,12;5,16,12;6,16,12;7,16,12;8,16,12;9,16,12;0,16,13;1,16,13;2,16,13;3,16,13;4,16,13;5,16,13;6,16,13;7,16,13;8,16,13;9,16,13;0,17,4;1,17,4;2,17,4;3,17,4;4,17,4;5,17,4;6,17,4;7,17,4;8,17,4;9,17,4;0,17,5;1,17,5;2,17,5;3,17,5;4,17,5;5,17,5;6,17,5;7,17,5;8,17,5;0,17,6;1,17,6;2,17,6;3,17,6;4,17,6;5,17,6;6,17,6;7,17,6;8,17,6;0,17,7;1,17,7;2,17,7;3,17,7;4,17,7;5,17,7;6,17,7;7,17,7;8,17,7;0,17,8;1,17,8;2,17,8;3,17,8;4,17,8;5,17,8;6,17,8;7,17,8;8,17,8;9,17,8;0,17,9;1,17,9;2,17,9;3,17,9;4,17,9;5,17,9;6,17,9;7,17,9;8,17,9;9,17,9;0,17,10;1,17,10;2,17,10;3,17,10;4,17,10;5,17,10;6,17,10;7,17,10;8,17,10;9,17,10;0,17,11;1,17,11;2,17,11;3,17,11;4,17,11;5,17,11;6,17,11;7,17,11;8,17,11;9,17,11;0,17,12;1,17,12;2,17,12;3,17,12;4,17,12;5,17,12;6,17,12;7,17,12;8,17,12;9,17,12;0,17,13;1,17,13;2,17,13;3,17,13;4,17,13;5,17,13;6,17,13;7,17,13;8,17,13;9,17,13;0,18,4;1,18,4;2,18,4;3,18,4;4,18,4;5,18,4;6,18,4;8,18,4;9,18,4;0,18,5;1,18,5;2,18,5;3,18,5;4,18,5;5,18,5;6,18,5;9,18,5;0,18,6;1,18,6;2,18,6;3,18,6;4,18,6;5,18,6;6,18,6;0,18,7;1,18,7;2,18,7;3,18,7;4,18,7;5,18,7;6,18,7;0,18,8;1,18,8;2,18,8;3,18,8;4,18,8;5,18,8;6,18,8;7,18,8;1,18,9;2,18,9;3,18,9;4,18,9;5,18,9;6,18,9;7,18,9;2,18,10;3,18,10;4,18,10;5,18,10;6,18,10;7,18,10;9,18,10;2,18,11;3,18,11;4,18,11;5,18,11;6,18,11;7,18,11;3,18,12;4,18,12;5,18,12;0,19,4;1,19,4;2,19,4;3,19,4;8,19,4;9,19,4;0,19,5;1,19,5;2,19,5;3,19,5;8,19,5;9,19,5;0,19,6;1,19,6;2,19,6;3,19,6;0,19,7;1,19,7;2,19,7;3,19,7;9,19,10;0,20,4;1,20,4;8,20,4;9,20,4;0,20,5;1,20,5;9,20,5;2,20,7;9,20,10;2,21,7;9,21,9;8,21,10;9,21,10;9,21,11;2,22,6;1,22,7;2,22,7;3,22,7;2,22,8;8,22,9;9,22,9;8,22,10;9,22,10;8,22,11;9,22,11;1,23,6;2,23,6;3,23,6;1,23,7;2,23,7;3,23,7;1,23,8;2,23,8;3,23,8;9,23,9;8,23,10;9,23,10;9,23,11;2,24,6;1,24,7;2,24,7;3,24,7;2,24,8", eyes: {"N":{"x":4.5,"y":20.62,"z":10.9},"NE":{"x":6.2,"y":20.62,"z":10.2},"E":{"x":6.9,"y":20.62,"z":8.5},"SE":{"x":6.2,"y":20.62,"z":6.8},"S":{"x":4.5,"y":20.62,"z":6.1},"SW":{"x":2.8,"y":21.62,"z":6.8},"W":{"x":2.1,"y":20.62,"z":8.5},"NW":{"x":2.8,"y":20.62,"z":10.2}}, dirs: ["SW"] },
      };
      const solidOf = (text) => { const set = new Set(text.split(";")); return (x, y, z) => set.has(x + "," + y + "," + z); };
      const rows = [];
      let ok = true;
      for (const name of Object.keys(bank)) {
        const spec = bank[name];
        const solid = solidOf(spec.cells);
        for (const dir of spec.dirs) {
          const eye = spec.eyes[dir];
          const yaw = Math.atan2(eye.x - spec.origin.x, eye.z - spec.origin.z) - Math.PI / 2;
          const pick = api.row47ChooseOffset(spec.origin, yaw, eye, solid);
          const feet = pick && pick.feet;
          const dist = feet ? api.row47EyeDist(eye, feet) : 0;
          const frame = feet ? api.row47InFrame(spec.origin, eye, feet) : false;
          const ray = feet ? api.row47RayHits(eye, feet, solid) : 1;
          const box = feet ? api.row47FootHits(feet, solid) : 1;
          const block = feet ? api.row47BlocksLine(spec.origin, eye, feet) : true;
          const aside = feet ? api.row47OffAxis(spec.origin, eye, feet) : 0;
          const pass = !!(pick && dist >= 1.5 && aside >= 0.7 && frame && ray === 0 && box === 0 && !block);
          if (!pass) ok = false;
          rows.push(name[0] + dir + ":" + (pick ? pick.name : "none") + "/" + dist.toFixed(1) + "/" + (frame ? "in" : "out") + "/r" + ray + "/b" + box + (block ? "/blk" : "") + (aside < 0.7 ? "/near" : ""));
        }
      }
      viewed = ok;
      viewNote = rows.join(" ");
      bank21 = bank;
    }
  } catch (err) { viewed = false; viewNote = String(err && err.message || err); }
  pin("PIN-R47F-13: aimed at the giver, the figure stays in frame, at least 1.5 m from the eye, and unoccluded — Theia's eight approaches on the real ridge, plus the bard from the south, Penelope from the north, and Claude from the southwest",
    viewed, viewNote);

  let legible = false, legibleNote = "no draw";
  try {
    if (bank21 && api && api.row47MountFigure && api.row47GiverShapeFrame && api.row47ChooseOffset) {
      const W = 160, H = 90, SCALE = 64;
      const halfV = 37 * Math.PI / 180;
      const halfH = Math.atan(Math.tan(halfV) * (16 / 9));
      const project = (aim, eye, x, y, z) => {
        const dx = x - eye.x, dy = y - eye.y, dz = z - eye.z;
        const lenH = Math.hypot(dx, dz);
        const fx = -Math.sin(aim.yaw), fz = -Math.cos(aim.yaw);
        const rx = -fz, rz = fx;
        const lat = dx * rx + dz * rz, fwd = dx * fx + dz * fz;
        const az = Math.atan2(lat, fwd), el = Math.atan2(dy, lenH);
        return { x: (az / halfH * 0.5 + 0.5) * W, y: (0.5 - ((el - aim.pitch) / halfV) * 0.5) * H, fwd };
      };
      const doorHit = (x, y, z) => x > 12.3 && x < 14.7 && y > 16.9 && y < 20.4 && z > 10.35 && z < 10.75;
      const occluded = (eye, point, solid) => {
        const n = 28;
        for (let i = 1; i < n; i++) {
          const t = i / n;
          const x = eye.x + (point.x - eye.x) * t, y = eye.y + (point.y - eye.y) * t, z = eye.z + (point.z - eye.z) * t;
          if (doorHit(x, y, z) || solid(Math.floor(x), Math.floor(y), Math.floor(z))) return true;
        }
        return false;
      };
      const solidOf = (text) => { const set = new Set(text.split(";")); return (x, y, z) => set.has(x + "," + y + "," + z); };
      const poses = [
        ["theia", "E", bank21.theia, bank21.theia.eyes.E],
        ["theia", "NE", bank21.theia, bank21.theia.eyes.NE],
        ["theia", "SE", bank21.theia, bank21.theia.eyes.SE],
        ["the-bard", "N", bank21.bard, { x: 13.5, y: 18.62, z: 11.45 }],
      ];
      const notes = [];
      let ok = true;
      for (const [id, dir, spec, eye] of poses) {
        const solid = solidOf(spec.cells);
        const yaw = Math.atan2(eye.x - spec.origin.x, eye.z - spec.origin.z) - Math.PI / 2;
        const giver = new THREE.Group();
        giver.position.set(spec.origin.x, spec.origin.y, spec.origin.z);
        giver.rotation.y = yaw;
        const halo = new THREE.Group();
        halo.position.y = 0.8;
        halo.userData = {};
        giver.add(halo);
        const prevSolid = globalThis.solidAt, prevEye = globalThis.eyePos;
        globalThis.solidAt = (x, y, z) => solid(x, y, z);
        globalThis.eyePos = () => ({ x: eye.x, y: eye.y, z: eye.z });
        let group = null;
        try { group = api.row47MountFigure(halo, api.row47GiverShapeFrame("complete", id)); }
        finally { globalThis.solidAt = prevSolid; globalThis.eyePos = prevEye; }
        const aim = api.row47Aim(spec.origin, eye);
        const c = Math.cos(yaw), s = Math.sin(yaw);
        const toWorld = (lx, ly, lz) => {
          const x = halo.position.x + group.position.x + lx;
          const y = halo.position.y + group.position.y + ly;
          const z = halo.position.z + group.position.z + lz;
          return {
            x: giver.position.x + x * c + z * s,
            y: giver.position.y + y,
            z: giver.position.z - x * s + z * c,
          };
        };
        let maxY = 0, pixels = 0, brimIn = false, hat = null;
        if (group && group.children) {
          let top = null;
          for (const mesh of group.children) {
            const arr = mesh.geometry && mesh.geometry.attributes && mesh.geometry.attributes.position && mesh.geometry.attributes.position.array;
            if (!arr) continue;
            for (let i = 1; i < arr.length; i += 3) if (arr[i] > maxY) { maxY = arr[i]; top = arr; }
          }
          hat = toWorld(0, maxY, 0);
          const hp = project(aim, eye, hat.x, hat.y, hat.z);
          brimIn = !!(hp.fwd > 0.3 && api.row47Inside(aim, eye, hat.x, hat.y, hat.z, 0));
          const buf = new Uint8Array(W * H);
          for (const mesh of group.children) {
            const arr = mesh.geometry && mesh.geometry.attributes && mesh.geometry.attributes.position && mesh.geometry.attributes.position.array;
            if (!arr) continue;
            const seeThrough = mesh.material && mesh.material.depthTest === false;
            let cx = 0, cy = 0, cz = 0, cn = 0;
            const P = [];
            for (let i = 0; i < arr.length; i += 3) {
              const w = toWorld(arr[i], arr[i + 1], arr[i + 2]);
              cx += w.x; cy += w.y; cz += w.z; cn++;
              P.push(project(aim, eye, w.x, w.y, w.z));
            }
            if (!seeThrough && cn && occluded(eye, { x: cx / cn, y: cy / cn, z: cz / cn }, solid)) continue;
            for (let i = 0; i < P.length; i += 3) {
              const a = P[i], b = P[i + 1], d = P[i + 2];
              if (!a || !b || !d || a.fwd < 0.2 || b.fwd < 0.2 || d.fwd < 0.2) continue;
              const area = (b.x - a.x) * (d.y - a.y) - (d.x - a.x) * (b.y - a.y);
              if (Math.abs(area) < 1e-4) continue;
              const minx = Math.max(0, Math.floor(Math.min(a.x, b.x, d.x)));
              const maxx = Math.min(W - 1, Math.ceil(Math.max(a.x, b.x, d.x)));
              const miny = Math.max(0, Math.floor(Math.min(a.y, b.y, d.y)));
              const maxy = Math.min(H - 1, Math.ceil(Math.max(a.y, b.y, d.y)));
              for (let y = miny; y <= maxy; y++) for (let x = minx; x <= maxx; x++) {
                if ((y < 18 && x < 42) || (y < 20 && x > 118) || y > 72) continue;
                const px = x + 0.5, py = y + 0.5;
                const w0 = ((b.x - px) * (d.y - py) - (d.x - px) * (b.y - py)) / area;
                const w1 = ((d.x - px) * (a.y - py) - (a.x - px) * (d.y - py)) / area;
                const w2 = 1 - w0 - w1;
                if (w0 < -0.001 || w1 < -0.001 || w2 < -0.001) continue;
                const k = y * W + x;
                if (buf[k]) continue;
                buf[k] = 1;
                pixels++;
              }
            }
          }
        }
        const count = pixels * SCALE;
        const pass = count >= 4000 && brimIn;
        if (!pass) ok = false;
        const hatP = group ? project(aim, eye, hat.x, hat.y, hat.z) : null;
        notes.push(id + " " + dir + " " + count + (brimIn ? " brim" : " nobrim"));
      }
      legible = ok;
      legibleNote = notes.join(" ");
    }
  } catch (err) { legible = false; legibleNote = String(err && err.message || err); }
  pin("PIN-R47F-21: the forced draw keeps the figure readable — Theia from the east, northeast and southeast, and the bard from the north, each show at least 4k centre-view pixels and the brim",
    legible, legibleNote);

  const origin = { x: 0, y: 0, z: 0 };
  const yawToward = (eye) => Math.atan2(eye.x - origin.x, eye.z - origin.z) - Math.PI / 2;
  const air = () => false;
  function ruled(eye, solid) {
    if (!api || !api.row47ChooseOffset) return null;
    return api.row47ChooseOffset(origin, yawToward(eye), eye, solid || air);
  }

  let frameKept = false, frameNote = "no chooser";
  try {
    if (api && api.row47InFrame && api.row47ToWorld && api.row47OffsetCandidates) {
      const eye = { x: 0, y: 1.6, z: -1.35 };
      const yaw = yawToward(eye);
      const blocked = new Set();
      for (const local of api.row47OffsetCandidates()) {
        if (local.y > 1) continue;
        const feet = api.row47ToWorld(origin, yaw, local);
        for (let dx = -1; dx <= 1; dx++) for (let dy = 0; dy <= 2; dy++) for (let dz = -1; dz <= 1; dz++) {
          blocked.add(`${Math.floor(feet.x) + dx},${Math.floor(feet.y) + dy},${Math.floor(feet.z) + dz}`);
        }
      }
      const solid = (x, y, z) => blocked.has(`${x},${y},${z}`);
      const pick = ruled(eye, solid);
      frameKept = !!(pick && pick.feet && api.row47InFrame(origin, eye, pick.feet));
      frameNote = pick ? `${pick.name} ${frameKept ? "in" : "out"}` : "none";
    }
  } catch (err) { frameKept = false; frameNote = String(err && err.message || err); }
  pin("PIN-R47F-14: Q1 the in-frame rule — without it the first clear spot is above the view",
    frameKept, frameNote);

  let farKept = false, farNote = "no chooser";
  try {
    if (api && api.row47EyeDist) {
      const eye = { x: 0, y: 1.7, z: -2.6 };
      const pick = ruled(eye, air);
      const dist = pick && pick.feet ? api.row47EyeDist(eye, pick.feet) : 0;
      farKept = dist >= 1.5;
      farNote = pick ? `${pick.name} ${dist.toFixed(2)}` : "none";
    }
  } catch (err) { farKept = false; farNote = String(err && err.message || err); }
  pin("PIN-R47F-15: Q2 the 1.5 m rule — without it the figure sits 1.45 m from the eye",
    farKept, farNote);

  let asideKept = false, asideNote = "no chooser";
  try {
    if (api && api.row47OffAxis) {
      const eye = { x: 0, y: 1.7, z: -2.4 };
      const pick = ruled(eye, air);
      const aside = pick && pick.feet ? api.row47OffAxis(origin, eye, pick.feet) : 0;
      asideKept = aside >= 0.7;
      asideNote = pick ? `${pick.name} ${aside.toFixed(2)}` : "none";
    }
  } catch (err) { asideKept = false; asideNote = String(err && err.message || err); }
  pin("PIN-R47F-16: Q3 the 0.7 m off-axis rule — without it the figure stands on the sight line",
    asideKept, asideNote);

  let clearLine = false, lineNote = "no chooser";
  try {
    if (api && api.row47BlocksLine) {
      const eye = { x: 0, y: 1.7, z: -2.4 };
      const pick = ruled(eye, air);
      clearLine = !!(pick && pick.feet && !api.row47BlocksLine(origin, eye, pick.feet));
      lineNote = pick ? `${pick.name} ${clearLine ? "clear" : "blocks"}` : "none";
    }
  } catch (err) { clearLine = false; lineNote = String(err && err.message || err); }
  pin("PIN-R47F-17: Q4 the blocks-line rule — without it the figure stands between the fox and the giver",
    clearLine, lineNote);

  let leastOcc = false, occNote = "no chooser";
  try {
    if (api && api.row47FootHits && api.row47RayHits && api.row47OffsetCandidates) {
      const eye = { x: 0, y: 1.7, z: -2.4 };
      const yaw = yawToward(eye);
      const heavy = new Set();
      for (const local of api.row47OffsetCandidates()) {
        if (!(local.z > 0)) continue;
        const feet = api.row47ToWorld(origin, yaw, local);
        heavy.add(`${Math.floor(feet.x)},${Math.floor(feet.y + 0.5)},${Math.floor(feet.z)}`);
        heavy.add(`${Math.floor(feet.x)},${Math.floor(feet.y + 1)},${Math.floor(feet.z)}`);
      }
      const curtain = new Set();
      for (let x = -2; x <= 2; x++) for (let y = 0; y <= 2; y++) { curtain.add(`${x},${y},-3`); curtain.add(`${x},${y},-2`); }
      const solid = (x, y, z) => curtain.has(`${x},${y},${z}`) || heavy.has(`${x},${y},${z}`);
      const eligible = [];
      for (const local of api.row47OffsetCandidates()) {
        const feet = api.row47ToWorld(origin, yaw, local);
        if (api.row47EyeDist(eye, feet) < 1.5 || api.row47OffAxis(origin, eye, feet) < 0.7) continue;
        if (!api.row47InFrame(origin, eye, feet) || api.row47BlocksLine(origin, eye, feet)) continue;
        eligible.push({ feet, score: api.row47FootHits(feet, solid) + api.row47RayHits(eye, feet, solid) });
      }
      const pick = ruled(eye, solid);
      const measured = pick && pick.feet ? api.row47FootHits(pick.feet, solid) + api.row47RayHits(eye, pick.feet, solid) : -1;
      const min = eligible.length ? Math.min(...eligible.map((e) => e.score)) : -1;
      const first = eligible.length ? eligible[0].score : -1;
      leastOcc = measured === min && min >= 0 && first > min;
      occNote = `first ${first} min ${min} got ${measured} ${pick && pick.name}`;
    }
  } catch (err) { leastOcc = false; occNote = String(err && err.message || err); }
  pin("PIN-R47F-18: Q7 the fallback keeps the least-occluded spot — ignoring the score keeps the first",
    leastOcc, occNote);

  let mountChose = false, q8Note = "no mount";
  try {
    if (api && api.row47MountFigure && api.row47GiverShapeFrame && api.row47ChooseOffset) {
      const eye = { x: 0, y: 1.7, z: -2.4 };
      const yaw = yawToward(eye);
      const fixed = api.row47ToWorld(origin, yaw, { x: 0.35, y: 0.02, z: 0.95 });
      const solid = (x, y, z) => Math.floor(x) === Math.floor(fixed.x) && Math.floor(z) === Math.floor(fixed.z) && y >= 0 && y <= 2;
      const frame = api.row47GiverShapeFrame("offer", "seren");
      const giver = new THREE.Group();
      giver.rotation.y = yaw;
      const halo = new THREE.Group();
      halo.position.y = 0.8;
      halo.userData = {};
      giver.add(halo);
      const prevSolid = globalThis.solidAt, prevEye = globalThis.eyePos;
      globalThis.solidAt = (x, y, z) => solid(x, y, z);
      globalThis.eyePos = () => ({ x: eye.x, y: eye.y, z: eye.z });
      let group = null;
      try { group = api.row47MountFigure(halo, frame); }
      finally { globalThis.solidAt = prevSolid; globalThis.eyePos = prevEye; }
      const lx = group ? halo.position.x + group.position.x : 0;
      const lz = group ? halo.position.z + group.position.z : 0;
      const fixedLocal = Math.abs(group && group.position.x - 0.35) < 0.05 && Math.abs(group && group.position.z - 0.95) < 0.05;
      const world = group ? api.row47ToWorld(origin, yaw, { x: lx, y: 0.02, z: lz }) : null;
      const buried = world ? solid(Math.floor(world.x), 1, Math.floor(world.z)) : true;
      mountChose = !!(group && !fixedLocal && !buried);
      q8Note = group ? `local ${lx.toFixed(2)},${lz.toFixed(2)} fixed ${fixedLocal}` : "no group";
    }
  } catch (err) { mountChose = false; q8Note = String(err && err.message || err); }
  pin("PIN-R47F-19: Q8 row47MountFigure asks the chooser — the old fixed offset is buried in the pillar",
    mountChose, q8Note);

  let scoreHonest = false, scoreNote = "no chooser";
  try {
    if (api && api.row47FootHits && api.row47RayHits) {
      const eye = { x: 0, y: 1.7, z: -2.4 };
      const yaw = yawToward(eye);
      const heavy = new Set(), curtain = new Set();
      for (let x = -2; x <= 2; x++) for (let y = 0; y <= 2; y++) { curtain.add(`${x},${y},-3`); curtain.add(`${x},${y},-2`); }
      for (const local of api.row47OffsetCandidates()) {
        if (!(local.z > 0)) continue;
        const feet = api.row47ToWorld(origin, yaw, local);
        heavy.add(`${Math.floor(feet.x)},${Math.floor(feet.y + 0.5)},${Math.floor(feet.z)}`);
      }
      const solid = (x, y, z) => curtain.has(`${x},${y},${z}`) || heavy.has(`${x},${y},${z}`);
      const pick = ruled(eye, solid);
      const measured = pick && pick.feet ? api.row47FootHits(pick.feet, solid) + api.row47RayHits(eye, pick.feet, solid) : -1;
      scoreHonest = !!(pick && measured > 0 && pick.occluded === measured);
      scoreNote = pick ? `reported ${pick.occluded} measured ${measured}` : "none";
    }
  } catch (err) { scoreHonest = false; scoreNote = String(err && err.message || err); }
  pin("PIN-R47F-20: Q9 the fallback score is the occlusion it measured — a forced 0 hides a blocked spot",
    scoreHonest, scoreNote);

  let scoped = false, scopeNote = "no scope";
  try {
    if (api && api.row47MountFigure && api.row47GiverShapeFrame && api.row47ChooseOffset && api.row47OffsetCandidates) {
      const outlinesOf = (group) => {
        const out = [];
        if (group && group.children) for (const mesh of group.children) {
          if (mesh.userData && mesh.userData.row47Outline) out.push(mesh);
        }
        return out;
      };
      const mountAt = (origin, eye, solid, giverId) => {
        const yaw = Math.atan2(eye.x - origin.x, eye.z - origin.z) - Math.PI / 2;
        const giver = new THREE.Group();
        giver.position.set(origin.x, origin.y, origin.z);
        giver.rotation.y = yaw;
        const halo = new THREE.Group();
        halo.position.y = 0.8;
        halo.userData = {};
        giver.add(halo);
        const prevSolid = globalThis.solidAt, prevEye = globalThis.eyePos;
        globalThis.solidAt = (x, y, z) => solid(x, y, z);
        globalThis.eyePos = () => ({ x: eye.x, y: eye.y, z: eye.z });
        let group = null;
        try { group = api.row47MountFigure(halo, api.row47GiverShapeFrame("complete", giverId)); }
        finally { globalThis.solidAt = prevSolid; globalThis.eyePos = prevEye; }
        const pick = api.row47ChooseOffset(origin, yaw, eye, solid);
        return { group, pick, outlines: outlinesOf(group) };
      };
      const air = () => false;
      const farEye = { x: 0, y: 1.7, z: -2.6 };
      const far = mountAt({ x: 0, y: 0, z: 0 }, farEye, air, "penelope");
      const plain = far.outlines.length === 0 && far.pick && far.pick.forced === false
        && far.group && far.group.children.every((mesh) => !mesh.material || mesh.material.depthTest !== false);
      const doorEye = { x: 13.5, y: 18.62, z: 11.45 };
      const doorOrigin = { x: 13.5, y: 17, z: 10.5 };
      const doorSolid = (x, y, z) => false;
      const door = mountAt(doorOrigin, doorEye, doorSolid, "the-bard");
      const marked = door.pick && door.pick.forced === true && door.group && door.group.userData.row47Forced === true
        && door.outlines.length >= 3
        && door.outlines.every((mesh) => mesh.material && mesh.material.depthTest === false && mesh.renderOrder === 4 && mesh.userData.row47Outline === true);
      const plainFlag = far.group && far.group.userData.row47Forced !== true;
      let brimmed = false;
      if (marked) {
        let maxY = 0;
        const arr = door.outlines[0].geometry && door.outlines[0].geometry.attributes.position.array;
        for (let i = 1; i < arr.length; i += 3) if (arr[i] > maxY) maxY = arr[i];
        brimmed = maxY > 1;
      }
      scoped = plain && plainFlag && marked && brimmed;
      scopeNote = `plain ${plain} forced ${door.pick && door.pick.forced} outlines ${door.outlines.length} order ${door.outlines.map((m) => m.renderOrder).join(",")}`;
    }
  } catch (err) { scoped = false; scopeNote = String(err && err.message || err); }
  pin("PIN-R47F-22: the outline is the forced draw — a clear stand draws none, and the close stand sets the forced flag, with the copies at render order 4",
    scoped, scopeNote);

  let unforcedFar = false, unforcedFarNote = "no fallback";
  try {
    if (api && api.row47ChooseOffset && api.row47OffsetCandidates && api.row47ToWorld && api.row47FootHits && api.row47RayHits) {
      const origin = { x: 0, y: 0, z: 0 };
      const eye = { x: 0, y: 1.7, z: -2.4 };
      const yaw = Math.atan2(eye.x - origin.x, eye.z - origin.z) - Math.PI / 2;
      const curtain = new Set();
      for (let x = -2; x <= 2; x++) for (let y = 0; y <= 2; y++) { curtain.add(`${x},${y},-3`); curtain.add(`${x},${y},-2`); }
      const heavy = new Set();
      for (const local of api.row47OffsetCandidates()) {
        if (!(local.z > 0)) continue;
        const feet = api.row47ToWorld(origin, yaw, local);
        heavy.add(`${Math.floor(feet.x)},${Math.floor(feet.y + 0.5)},${Math.floor(feet.z)}`);
      }
      const solid = (x, y, z) => curtain.has(`${x},${y},${z}`) || heavy.has(`${x},${y},${z}`);
      const pick = api.row47ChooseOffset(origin, yaw, eye, solid);
      const measured = pick && pick.feet ? api.row47FootHits(pick.feet, solid) + api.row47RayHits(eye, pick.feet, solid) : -1;
      unforcedFar = !!(pick && measured > 0 && pick.forced !== true);
      unforcedFarNote = pick ? `forced ${pick.forced} occ ${pick.occluded} measured ${measured}` : "none";
    }
  } catch (err) { unforcedFar = false; unforcedFarNote = String(err && err.message || err); }
  pin("PIN-R47F-25: a far occluded fallback is not the forced draw — marking every fallback forced fails",
    unforcedFar, unforcedFarNote);

  let crowned = false, crownNote = "no hat";
  try {
    if (api && api.row47FigureGeometry && api.row47GiverShapeFrame) {
      const geo = api.row47FigureGeometry(api.row47GiverShapeFrame("complete", "theia"));
      let maxY = 0;
      const mark = geo && geo.mark;
      if (mark) for (let i = 1; i < mark.length; i += 3) if (mark[i] > maxY) maxY = mark[i];
      crowned = maxY > 1.2;
      crownNote = `mark top ${maxY.toFixed(3)}`;
    }
  } catch (err) { crowned = false; crownNote = String(err && err.message || err); }
  pin("PIN-R47F-26: the hat wears a crown above the brim — a brim-only slab fails",
    crowned, crownNote);

  let edgeRoom = false, edgeNote = "no tuck";
  try {
    if (api && api.row47Tuck && api.row47BrimRoom) {
      const origin = { x: 0, y: 0, z: 0 };
      const eye = { x: 0.2, y: 1.75, z: -5.6 };
      const feet = { x: 0, y: 2.7, z: 0.2 };
      const tuck = api.row47Tuck(origin, eye, feet);
      const seated = { x: feet.x, y: feet.y - tuck, z: feet.z };
      edgeRoom = tuck >= 0.05 && api.row47BrimRoom(origin, eye, seated) >= 0.16;
      edgeNote = `tuck ${tuck} room ${api.row47BrimRoom(origin, eye, seated).toFixed(3)}`;
    }
  } catch (err) { edgeRoom = false; edgeNote = String(err && err.message || err); }
  pin("PIN-R47F-27: hat clearance includes the brim edge nearest the eye — centre-only sampling leaves that edge short",
    edgeRoom, edgeNote);

  let offCell = false, cellNote = "no chooser";
  try {
    if (api && api.row47ChooseOffset && api.row47InFixture) {
      const origin = { x: 0, y: 0, z: 0 };
      const eye = { x: 0, y: 1.7, z: -2.4 };
      const yaw = Math.atan2(eye.x - origin.x, eye.z - origin.z) - Math.PI / 2;
      const pick = api.row47ChooseOffset(origin, yaw, eye, () => false);
      offCell = !!(pick && pick.feet && pick.forced !== true && !api.row47InFixture(origin, pick.feet));
      cellNote = pick ? `forced ${pick.forced} z ${pick.local && pick.local.z} fixture ${api.row47InFixture(origin, pick.feet)}` : "none";
    }
  } catch (err) { offCell = false; cellNote = String(err && err.message || err); }
  pin("PIN-R47F-28: a clear cell on the giver's own floor is not an ordinary spot — deleting that check stands her in the door",
    offCell, cellNote);

  let reseated = false, reseatNote = "no hold";
  try {
    if (rt && rt.giverScentHalo && rt.stepGiverScentHalos && rt.row47Figure) {
      const eye = { x: 0, y: 1.7, z: -2.6 };
      const prevSolid = globalThis.solidAt, prevEye = globalThis.eyePos;
      globalThis.solidAt = () => false;
      globalThis.eyePos = () => eye;
      try {
        rt.clock.t = 30000;
        standGiver("claude");
        rt.giverScentHalo({ id: "claude", realm: "nova" }, "offer");
        const h = rt.qgScentHalos[rt.qgScentHalos.length - 1];
        const fig = h && h.mesh.userData && h.mesh.userData.row47Figure;
        const before = fig && fig.children ? fig.children.filter((c) => c.userData && c.userData.row47Outline).length : -1;
        const bornForced = rt.row47Figure() && rt.row47Figure().forced === true;
        eye.z = -1.0;
        rt.stepGiverScentHalos(h.born + 120);
        const after = fig && fig.children ? fig.children.filter((c) => c.userData && c.userData.row47Outline).length : -1;
        const rec = rt.row47Figure();
        reseated = before === 0 && !bornForced && after >= 3 && rec && rec.forced === true;
        reseatNote = `born ${before}/${bornForced} hold ${after} forced ${rec && rec.forced}`;
      } finally {
        globalThis.solidAt = prevSolid;
        globalThis.eyePos = prevEye;
      }
    }
  } catch (err) { reseated = false; reseatNote = String(err && err.message || err); }
  pin("PIN-R47F-29: the hold re-seats the figure for the eye that is looking — mounting once and never again leaves the birth pose",
    reseated, reseatNote);

  return { pins };
}
