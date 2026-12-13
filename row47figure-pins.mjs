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
  class BufferGeometry { constructor() { this.attributes = {}; } setAttribute(name, attr) { this.attributes[name] = attr; } }
  class MeshBasicMaterial { constructor(opts) { Object.assign(this, opts || {}); this.userData = {}; } }
  class Mesh {
    constructor(geo, mat) {
      this.geometry = geo; this.material = mat; this.userData = {}; this.parent = null; this.children = [];
      this.position = { x: 0, y: 0, z: 0, set(x, y, z) { this.x = x; this.y = y; this.z = z; } };
      this.rotation = { x: 0, y: 0, z: 0 };
      this.scale = { s: 1, setScalar(v) { this.s = v; } };
    }
    add(c) { c.parent = this; this.children.push(c); }
    traverse(fn) { fn(this); for (const c of this.children) if (c.traverse) c.traverse(fn); else fn(c); }
  }
  class Group extends Mesh { constructor() { super(null, null); } }
  return { BufferAttribute, BufferGeometry, MeshBasicMaterial, Mesh, Group };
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

  const names = ["row47GiverShapeFrame", "row47PushBox", "row47FigureGeometry", "row47FigureMaterial", "row47Buffer", "row47BuildFigure", "row47MountFigure", "row47Figure", "row47NoteFigure", "row47Rejection"];
  const have = names.filter((n) => sliceFn(n));
  const THREE = makeTHREE();
  const sfx = { stats: {} };
  let api = null, loadErr = "";
  try {
    if (shapeRecipe && have.length) {
      api = new Function("shapeRecipe", "THREE", "sfx",
        have.map(sliceFn).join("\n") + "\nreturn { " + have.join(", ") + " };"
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
    const stepAt = g.indexOf("function stepGiverScentHalos(");
    const step = stepAt >= 0 ? g.slice(stepAt, g.indexOf("\nfunction ", stepAt + 12)) : "";
    const held = step.includes("fig.rotation.y = fig.userData.row47WorldYaw - h.parent.rotation.y");
    if (flat) {
      const face = readsBothSides(flat);
      const cardX = readsBothSides(flatten(flat, 0));
      const cardZ = readsBothSides(flatten(flat, 2));
      sided = face && cardX === false && cardZ === false && held;
      const r = ratios(flat);
      sideNote = `tx ${r.tx.toFixed(2)} tz ${r.tz.toFixed(2)} vol ${r.vol.toFixed(2)} card ${cardX}/${cardZ} held ${held}`;
    } else sideNote = held ? "no outline" : "yaw not held";
  } catch (err) { sided = false; sideNote = String(err && err.message || err); }
  pin("PIN-R47F-3: the figure reads from the front and from the side — wider at the top in both axes, with volume — and a flat card fails. The held world yaw keeps that side view as the giver turns",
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

  return { pins };
}
