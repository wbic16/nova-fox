// ROW96 figure: the Small One's dodge draws his own figure from the
// shape record. A disk, a size-only scale, and a throwing material
// all fail, and they fail cleanly.
import { readFileSync } from "node:fs";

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
function band(flat, axis, y0, y1) {
  let lo = Infinity, hi = -Infinity, n = 0;
  for (let i = 0; i < flat.length; i += 3) {
    const y = flat[i + 1];
    if (y < y0 || y > y1) continue;
    const v = flat[i + axis];
    if (v < lo) lo = v;
    if (v > hi) hi = v;
    n++;
  }
  return n ? hi - lo : 0;
}
function flatten(flat, axis) {
  const b = bounds(flat);
  const out = flat.slice();
  const c = (b.min[axis] + b.max[axis]) / 2;
  for (let i = axis; i < out.length; i += 3) out[i] = c + (out[i] - c) * 0.01;
  return out;
}
function makeTHREE() {
  class BufferAttribute { constructor(array, itemSize) { this.array = array; this.itemSize = itemSize; } }
  class BufferGeometry {
    constructor() { this.attributes = {}; }
    setAttribute(name, attr) { this.attributes[name] = attr; }
  }
  class MeshBasicMaterial {
    constructor(opts) { Object.assign(this, opts || {}); this.userData = {}; }
  }
  class Mesh {
    constructor(geo, mat) {
      this.geometry = geo; this.material = mat; this.userData = {}; this.children = [];
      this.visible = true; this.renderOrder = 0;
      this.position = { set(x, y, z) { this.x = x; this.y = y; this.z = z; } };
      this.scale = { setScalar(v) { this.s = v; } };
    }
    add(c) { c.parent = this; this.children.push(c); }
    remove(c) { const i = this.children.indexOf(c); if (i >= 0) this.children.splice(i, 1); }
  }
  class Group extends Mesh { constructor() { super(null, null); } }
  class Sprite { constructor(mt) { this.material = mt; this.visible = true; this.userData = {}; this.position = { set() {} }; this.scale = { setScalar(s) { this.s = s; } }; } }
  class SpriteMaterial { constructor(o) { Object.assign(this, o); } }
  return {
    BufferAttribute, BufferGeometry, MeshBasicMaterial, Mesh, Group, Sprite, SpriteMaterial,
    CanvasTexture: class { constructor(c) { this.c = c; } }, AdditiveBlending: 2,
    PointLight: class { constructor() { throw new Error("light made"); } },
  };
}

export async function runRow96Figure(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  let g = "";
  try { g = readFileSync(gameUrl, "utf8"); } catch (err) { g = ""; }
  const sliceFn = (name) => {
    const at = g.indexOf("function " + name + "(");
    if (at < 0) return "";
    const end = g.indexOf("\nfunction ", at + 12);
    return g.slice(at, end > at ? end : at + 4000);
  };
  const names = ["row96PushBox", "row96FigureGeometry", "row96Pixels", "row96FigureMaterial", "row96Buffer", "row96BuildFigure", "row96Figure", "row96Rejection", "row96MeshList", "row96Note"];
  const have = names.filter((n) => sliceFn(n));
  const THREE = makeTHREE();
  const sfx = { stats: {} };
  let api = null, loadErr = "";
  try {
    if (have.length) {
      api = new Function("THREE", "sfx",
        "let row96Last = null, row96Reject = null;\n" + have.map(sliceFn).join("\n") + "\nreturn { " + have.join(", ") + " };"
      )(THREE, sfx);
    }
  } catch (err) { api = null; loadErr = String(err && err.message || err); }

  const beast = { family: "BEAST", primitive: "monster-smallone", appendages: [], fill: 1, filledSegments: 12, verb: "SHRINK", silhouetteKey: "smallest body, ×0.6" };
  const tailed = { ...beast, appendages: ["tail-stub"] };
  const disc = { family: "ROUND", primitive: "disc", appendages: [], fill: 1, filledSegments: 12, verb: "SHRINK", silhouetteKey: "" };
  const half = { ...beast, fill: 0.5, filledSegments: 6 };

  let told = false, toldNote = loadErr || "no geometry";
  try {
    if (api && api.row96FigureGeometry) {
      const a = api.row96FigureGeometry(beast);
      const b = api.row96FigureGeometry(tailed);
      const c = api.row96FigureGeometry(disc);
      const ba = a && bounds(a.flat), bb = b && bounds(b.flat), bc = c && bounds(c.flat);
      const tail = !!(ba && bb && bb.min[0] < ba.min[0] - 0.12 && a.parts.indexOf("tail") < 0 && b.parts.indexOf("tail") >= 0);
      const round = !!(ba && bc && ba.size[1] > 1 && bc.size[1] < 0.25 && bc.size[0] > 0.9 && c.parts.indexOf("ear") < 0 && a.parts.indexOf("ear") >= 0);
      const sameBox = bounds([0, 0, 0, 0.5, 0.5, 0.5]);
      const sizeOnly = !!(sameBox && ba && Math.abs(sameBox.size[1] - ba.size[1]) > 0.4);
      told = tail && round && sizeOnly;
      toldNote = `tail ${tail} round ${round} notSize ${sizeOnly}`;
    }
  } catch (err) { told = false; toldNote = String(err && err.message || err); }
  pin("PIN-R96F-1: two records part by geometry — a tail stub lengthens the body, a ROUND disc stays a short wide mark — and a single scaled box does not",
    told, toldNote);

  let filled = false, fillNote = "no fill";
  try {
    if (api && api.row96FigureGeometry && api.row96Pixels) {
      const a = api.row96FigureGeometry(beast);
      const b = api.row96FigureGeometry(half);
      const ha = bounds(a.flat).size[1], hb = bounds(b.flat).size[1];
      const za = band(a.flat, 2, 0, 0.45), zb = band(b.flat, 2, 0, 0.45);
      const px = api.row96Pixels(a.flat) > api.row96Pixels(b.flat);
      filled = ha > hb * 1.6 && za > 0.2 && zb > za * 0.85 && px && a.parts.indexOf("ear") >= 0 && b.parts.indexOf("ear") < 0;
      fillNote = `h ${ha.toFixed(3)} -> ${hb.toFixed(3)} z ${za.toFixed(3)} -> ${zb.toFixed(3)} px ${api.row96Pixels(a.flat)}/${api.row96Pixels(b.flat)}`;
    }
  } catch (err) { filled = false; fillNote = String(err && err.message || err); }
  pin("PIN-R96F-2: half the twelfths cuts the ears off and shortens the figure, and the body's width stays — scaling the whole mark with the fill fails",
    filled, fillNote);

  let sided = false, sideNote = "no side";
  try {
    if (api && api.row96FigureGeometry) {
      const flat = api.row96FigureGeometry(beast).flat;
      const topZ = band(flat, 2, 0.75, 1.3);
      const topX = band(flat, 0, 0.75, 1.3);
      let neg = 0, pos = 0, face = 0;
      for (let i = 0; i < flat.length; i += 3) {
        if (flat[i + 1] > 0.75 && flat[i + 2] < -0.1) neg++;
        if (flat[i + 1] > 0.75 && flat[i + 2] > 0.1) pos++;
        if (flat[i] > 0.25) face++;
      }
      const card = flatten(flat, 2);
      let cardNeg = 0, cardPos = 0;
      for (let i = 0; i < card.length; i += 3) {
        if (card[i + 1] > 0.75 && card[i + 2] < -0.1) cardNeg++;
        if (card[i + 1] > 0.75 && card[i + 2] > 0.1) cardPos++;
      }
      sided = topZ > 0.3 && topX < 0.2 && neg > 0 && pos > 0 && face > 0 && cardNeg === 0 && cardPos === 0;
      sideNote = `topZ ${topZ.toFixed(2)} topX ${topX.toFixed(2)} ears ${neg}/${pos} face ${face} card ${cardNeg}/${cardPos}`;
    }
  } catch (err) { sided = false; sideNote = String(err && err.message || err); }
  pin("PIN-R96F-3: from the front the ears stand apart, and from the side they stack and the face still leads — a flat card has no side",
    sided, sideNote);

  let rejected = false, rejectNote = loadErr || "no builder";
  let crashed = false;
  try {
    if (api && api.row96BuildFigure && api.row96Rejection) {
      const built = api.row96BuildFigure(beast, function () { throw new Error("no material"); });
      const material = !built && api.row96Rejection() && api.row96Rejection().reason === "material";
      const saved = THREE.BufferGeometry;
      THREE.BufferGeometry = function () { throw new Error("geometry"); };
      let built2 = null;
      try { built2 = api.row96BuildFigure(beast); }
      finally { THREE.BufferGeometry = saved; }
      const geometry = !built2 && api.row96Rejection() && api.row96Rejection().reason === "build";
      rejected = material && geometry;
      rejectNote = `material ${material} geometry ${geometry}`;
    }
  } catch (err) { crashed = true; rejected = false; rejectNote = String(err && err.message || err); }
  pin("PIN-R96F-4: a throwing material and a throwing geometry are each a recorded rejection, and neither aborts the module",
    rejected && !crashed, crashed ? "crash " + rejectNote : rejectNote);

  let read = false, readNote = "no readback";
  try {
    if (api && api.row96BuildFigure && api.row96Note && api.row96Figure && g.includes("row96Figure:")) {
      const before = sfx.stats.row96Figures || 0;
      const group = api.row96BuildFigure(beast);
      const rec = api.row96Note(beast, group, true);
      const mesh0 = rec && rec.meshes && rec.meshes[0];
      read = !!rec && rec.family === "BEAST" && rec.primitive === "monster-smallone" &&
        rec.fill === 1 && rec.filledSegments === 12 && rec.verb === "SHRINK" &&
        rec.parts.indexOf("ear") >= 0 && rec.pixels > 20 &&
        mesh0 && mesh0.depthTest === true && mesh0.order === 2 &&
        sfx.stats.row96Figures === before + 1 && sfx.stats.row96Last && sfx.stats.row96Last.pixels === rec.pixels;
      readNote = rec ? `px ${rec.pixels} meshes ${rec.meshes.length} depth ${mesh0 && mesh0.depthTest} order ${mesh0 && mesh0.order} n ${sfx.stats.row96Figures}` : "none";
    }
  } catch (err) { read = false; readNote = String(err && err.message || err); }
  pin("PIN-R96F-5: row96Figure() returns the shape record, the fill, the mesh list and a pixel count, and sfx.stats.row96Figures counts the draw",
    read, readNote);

  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  const rt = block("// ROW96-RUNTIME-BEGIN", "// ROW96-RUNTIME-END");
  const pure = block("// ROW96SM-BEGIN", "// ROW96SM-END");
  let step = null, stepErr = "";
  try {
    if (rt && pure) {
      const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
      const shapeRecipe = new Function(g.slice(qi, qj) + "; return shapeRecipe;")();
      const W = await import(new URL("./world.js", gameUrl).href);
      const P = new Function("scentClassFor", "SCENT_CLASSES", "scentHaloK", "scentSurfaceTint", "shapeRecipe",
        pure + "\nreturn { ROW96_FLASH_MS, ROW96_HALO_Y, ROW96_HALO_SIZE, row96ScatterAt, scatterFlashK, scatterScentHex, scatterDodgeScent, row96ScatterShapeFrame, row96ScatterHaloScale };")(
        W.scentClassFor, W.SCENT_CLASSES, W.scentHaloK, W.scentSurfaceTint, shapeRecipe);
      const document = { createElement: () => ({ getContext: () => ({ createRadialGradient: () => ({ addColorStop() {} }), fillRect() {}, set fillStyle(v) {} }) }) };
      step = new Function("THREE", "document", "state", "monsterDistFor", "monsterWorldPos", "row96ScatterAt", "scatterFlashK", "scatterScentHex", "ROW96_FLASH_MS", "ROW96_HALO_Y", "ROW96_HALO_SIZE", "row96ScatterShapeFrame", "row96ScatterHaloScale", "sfx",
        rt + "\nreturn { row96StepScatter, row96Figure };")(
        THREE, document, { pos: { x: 0, y: 0, z: 0 } }, () => 10, () => ({ x: 10, y: 0, z: 0 }),
        P.row96ScatterAt, P.scatterFlashK, P.scatterScentHex, P.ROW96_FLASH_MS, P.ROW96_HALO_Y, P.ROW96_HALO_SIZE,
        P.row96ScatterShapeFrame, P.row96ScatterHaloScale, sfx);
      step.P = P;
    }
  } catch (err) { step = null; stepErr = String(err && err.message || err); }

  let drawn = false, drawNote = stepErr || "no step";
  let hidden = false, hideNote = "no shell";
  let back = false, backNote = "no restore";
  try {
    if (step && step.P) {
      const mats = [{ tag: "body" }];
      const kids = [];
      const mesh = { userData: { mats }, add: (o) => kids.push(o) };
      const m = { id: 7, kind: "smallone" };
      step.P.row96ScatterAt.delete(m.id);
      step.row96StepScatter(m, mesh, 0);
      const quiet = kids.length === 0;
      step.P.scatterDodgeScent(m, 1000);
      step.row96StepScatter(m, mesh, 1000);
      const fig = mesh.userData.row96Figure;
      const rec = step.row96Figure();
      const halo = mesh.userData.row96Halo;
      drawn = quiet && !!fig && fig.visible !== false && kids.length === 2 && mats.length === 1 &&
        rec && rec.family === "BEAST" && rec.primitive === "monster-smallone" && rec.fill === 1 &&
        rec.parts.indexOf("ear") >= 0 && rec.pixels > 20 &&
        halo && Math.abs(halo.material.opacity - 0.6) < 1e-9;
      drawNote = `quiet ${quiet} kids ${kids.length} fill ${rec && rec.fill} px ${rec && rec.pixels}`;
      hidden = drawn && halo.material.colorWrite === false;
      hideNote = `write ${halo && halo.material.colorWrite}`;
      step.row96StepScatter(m, mesh, 1000 + step.P.ROW96_FLASH_MS);
      back = halo && halo.visible === false && halo.material.colorWrite === true && (!fig || fig.visible === false) && !step.P.row96ScatterAt.has(m.id);
      backNote = `vis ${halo && halo.visible} write ${halo && halo.material.colorWrite} fig ${fig ? fig.visible : "none"}`;
    }
  } catch (err) { drawn = false; hidden = false; back = false; drawNote = String(err && err.message || err); }
  pin("PIN-R96F-0: a dodge runs the real step and draws the Small One's figure from his shape record, ears and all, outside the body materials",
    drawn, drawNote);
  pin("PIN-R96F-6: while that figure is up the disk writes no colour — leaving colorWrite true keeps the plain disk in front of him",
    hidden, hideNote);
  pin("PIN-R96F-7: when the flash is spent the disk may write colour again and the figure is gone — a shell left colourless stays invisible after him",
    back, backNote);

  return { pins };
}
