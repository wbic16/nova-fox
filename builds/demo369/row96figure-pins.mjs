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
    dispose() { this.disposed = true; this.disposeCalls = (this.disposeCalls || 0) + 1; }
  }
  class MeshBasicMaterial {
    constructor(opts) { Object.assign(this, opts || {}); this.userData = {}; }
    dispose() { this.disposed = true; this.disposeCalls = (this.disposeCalls || 0) + 1; }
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

  let shapeRecipe = null;
  try {
    const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
    if (qi >= 0 && qj > qi) shapeRecipe = new Function(g.slice(qi, qj) + "; return shapeRecipe;")();
  } catch (err) { shapeRecipe = null; }
  const liveRec = shapeRecipe ? shapeRecipe("monster:smallone") : null;
  const beast = liveRec ? { ...liveRec, fill: 1, filledSegments: 12, verb: "SHRINK" } : null;
  const disc = { family: "ROUND", primitive: "disc", appendages: [], fill: 1, filledSegments: 12, verb: "SHRINK", silhouetteKey: "" };
  const half = beast ? { ...beast, fill: 0.5, filledSegments: 6 } : null;

  let told = false, toldNote = loadErr || "no geometry";
  try {
    if (api && api.row96FigureGeometry && beast && Array.isArray(liveRec.appendages) && liveRec.appendages.length === 0) {
      const a = api.row96FigureGeometry(beast);
      const c = api.row96FigureGeometry(disc);
      const ba = a && bounds(a.flat), bc = c && bounds(c.flat);
      const round = !!(ba && bc && ba.size[1] > 1 && bc.size[1] < 0.25 && bc.size[0] > 0.9 && c.parts.indexOf("ear") < 0 && a.parts.indexOf("ear") >= 0 && a.parts.indexOf("tail") < 0);
      const sameBox = bounds([0, 0, 0, 0.5, 0.5, 0.5]);
      const sizeOnly = !!(sameBox && ba && Math.abs(sameBox.size[1] - ba.size[1]) > 0.4);
      told = round && sizeOnly && liveRec.primitive === "monster-smallone" && liveRec.family === "BEAST";
      toldNote = `appendages ${liveRec.appendages.length} round ${round} notSize ${sizeOnly}`;
    }
  } catch (err) { told = false; toldNote = String(err && err.message || err); }
  pin("PIN-R96F-1: the live record's family and primitive select the beast branch — a ROUND disc is a different figure — and the body, head and ear sizes are constants, not fields of that record",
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
      const poison = { family: "BEAST", primitive: "monster-smallone", appendages: [], get fill() { throw new Error("geometry"); } };
      const builtG = api.row96BuildFigure(poison);
      const geometry = !builtG && api.row96Rejection() && api.row96Rejection().reason === "geometry";
      rejected = material && geometry;
      rejectNote = `material ${material} geometry ${geometry}`;
    }
  } catch (err) { crashed = true; rejected = false; rejectNote = String(err && err.message || err); }
  pin("PIN-R96F-4: a throwing material and a throwing geometry builder are each a recorded rejection, and neither aborts the module",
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
      const frames = { fn: (age) => P.row96ScatterShapeFrame(age) };
      step = new Function("THREE", "document", "state", "monsterDistFor", "monsterWorldPos", "row96ScatterAt", "scatterFlashK", "scatterScentHex", "ROW96_FLASH_MS", "ROW96_HALO_Y", "ROW96_HALO_SIZE", "row96ScatterShapeFrame", "row96ScatterHaloScale", "sfx",
        rt + "\nreturn { row96StepScatter, row96Figure, row96BodyCentre, row96BuildStats, row96HoldFill, row96Rejection };")(
        THREE, document, { pos: { x: 0, y: 0, z: 0 } }, () => 10, () => ({ x: 10, y: 0, z: 0 }),
        P.row96ScatterAt, P.scatterFlashK, P.scatterScentHex, P.ROW96_FLASH_MS, P.ROW96_HALO_Y, P.ROW96_HALO_SIZE,
        (age) => frames.fn(age), P.row96ScatterHaloScale, sfx);
      step.P = P;
      step.frames = frames;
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

  function maxY(flat, yLo, yHi) {
    let m = -Infinity, n = 0;
    for (let i = 0; i < flat.length; i += 3) {
      const y = flat[i + 1];
      if (y < yLo || y > yHi) continue;
      if (y > m) m = y;
      n++;
    }
    return n ? m : null;
  }
  function earVerts(flat) {
    let n = 0;
    for (let i = 0; i < flat.length; i += 3) if (Math.abs(flat[i + 2]) > 0.16 && flat[i + 1] > 0.7) n++;
    return n;
  }
  let cutShort = false, cutNote = "no cut";
  let earsCut = false, earNote = "no ears";
  try {
    if (api && api.row96FigureGeometry && beast && half) {
      const full = api.row96FigureGeometry(beast);
      const six = api.row96FigureGeometry(half);
      const headFull = maxY(full.flat, 0.35, 0.7);
      const headSix = maxY(six.flat, 0, 2);
      const cut = 1.16 * 0.5;
      cutShort = headFull != null && headSix != null && headSix < headFull - 0.015 && headSix <= cut + 0.001 && headSix > cut - 0.04;
      cutNote = `head ${headFull && headFull.toFixed(3)} -> ${headSix && headSix.toFixed(3)} cut ${cut.toFixed(3)}`;
      const gone = earVerts(six.flat) === 0 && earVerts(full.flat) > 0 && six.parts.indexOf("ear") < 0 && six.parts.indexOf("body") >= 0 && six.parts.indexOf("head") >= 0;
      earsCut = gone;
      earNote = `ear verts full ${earVerts(full.flat)} six ${earVerts(six.flat)} parts ${six.parts.join(",")}`;
    }
  } catch (err) { cutShort = false; earsCut = false; cutNote = String(err && err.message || err); earNote = cutNote; }
  pin("PIN-R96F-8: a box the cut passes through is shortened to the cut — drawing that box at its full height leaves the head tall",
    cutShort, cutNote);
  pin("PIN-R96F-9: at 6/12 the ears are gone and the mark is body and head — ears drawn past the cut are still ears",
    earsCut, earNote);

  let seated = false, seatNote = "no seat";
  let once = false, onceNote = "no counter";
  let vary = false, varyNote = "no pixels";
  let shown = false, showNote = "no reattach";
  let opaque = false, opNote = "no opacity";
  let leaked = false, leakNote = "no builds";
  let restored = false, restNote = "no empty frame";
  try {
    if (step && step.P && beast && half && api && api.row96FigureGeometry) {
      const mesh = { userData: { mats: [{ tag: "body" }] }, add() {} };
      const m = { id: 11, kind: "smallone" };
      const before = sfx.stats.row96Figures || 0;
      const stat0 = step.row96BuildStats();
      step.P.scatterDodgeScent(m, 2000);
      step.row96StepScatter(m, mesh, 2000);
      step.row96StepScatter(m, mesh, 2010);
      step.row96StepScatter(m, mesh, 2020);
      const fig = mesh.userData.row96Figure;
      const sc = fig && fig.scale ? (fig.scale.s != null ? fig.scale.s : fig.scale.x) : 0;
      const atSeat = fig && Math.abs(fig.position.x - 0) < 1e-6 && Math.abs(fig.position.y - 0.55) < 1e-6 && Math.abs(fig.position.z - 0) < 1e-6;
      const child = fig && fig.children && fig.children.length === 1 ? fig.children[0] : null;
      const vertsOf = (m) => {
        const attr = m && m.geometry && m.geometry.attributes && m.geometry.attributes.position;
        return attr && attr.array ? attr.array.length / 3 : 0;
      };
      const expectFull = api.row96FigureGeometry(beast).flat.length / 3;
      const expectHalf = api.row96FigureGeometry(half).flat.length / 3;
      const fullVerts = vertsOf(child);
      const geo12 = child && child.geometry;
      const mat12 = child && child.material;
      opaque = !!(child && child.material && child.material.opacity > 0.5);
      opNote = `opacity ${child && child.material && child.material.opacity}`;
      const px12 = step.row96Figure() && step.row96Figure().pixels;
      const built12 = step.row96BuildStats().built - stat0.built;
      step.row96StepScatter(m, mesh, 2000 + step.P.ROW96_FLASH_MS / 2);
      const sc6 = fig && fig.scale ? (fig.scale.s != null ? fig.scale.s : fig.scale.x) : 0;
      const px6 = step.row96Figure() && step.row96Figure().pixels;
      const segs = step.row96Figure() && step.row96Figure().filledSegments;
      const halfChild = fig && fig.children && fig.children.length === 1 ? fig.children[0] : null;
      const halfVerts = vertsOf(halfChild);
      const replaced = !!(halfChild && halfVerts === expectHalf && halfChild.geometry !== geo12
        && geo12 && geo12.disposeCalls === 1 && mat12 && mat12.disposeCalls === 1
        && fullVerts === expectFull && fig.children.length === 1);
      seated = !!(atSeat && Math.abs(sc - 1.45) < 1e-6 && Math.abs(sc6 - 1.45) < 1e-6 && segs === 6);
      seatNote = `pos ${fig && fig.position.x},${fig && fig.position.y},${fig && fig.position.z} scale ${sc} -> ${sc6}`;
      vary = px12 > 0 && px6 > 0 && px12 !== px6;
      varyNote = `px ${px12} -> ${px6}`;
      const midBuilt = step.row96BuildStats().built - stat0.built;
      step.row96StepScatter(m, mesh, 2000 + step.P.ROW96_FLASH_MS);
      const end = step.row96BuildStats();
      const built = end.built - stat0.built;
      const disposed = end.disposed - stat0.disposed;
      const countedOnce = (sfx.stats.row96Figures || 0) === before + 1;
      const halfGone = halfChild && halfChild.geometry && halfChild.geometry.disposeCalls === 1 && halfChild.material && halfChild.material.disposeCalls === 1;
      leaked = !!(replaced && halfGone && built12 === 1 && midBuilt === 2 && built === 2 && disposed === built * 2);
      leakNote = `kids ${fig && fig.children && fig.children.length} verts ${fullVerts}->${halfVerts} expect ${expectFull}/${expectHalf} geoDispose ${geo12 && geo12.disposeCalls} matDispose ${mat12 && mat12.disposeCalls} endGeo ${halfChild && halfChild.geometry && halfChild.geometry.disposeCalls}`;
      step.P.scatterDodgeScent(m, 4000);
      step.row96StepScatter(m, mesh, 4000);
      const countedTwice = (sfx.stats.row96Figures || 0) === before + 2;
      once = countedOnce && countedTwice && built12 === 1;
      onceNote = `first ${countedOnce} second ${countedTwice} buildsAt12 ${built12}`;
      shown = !!(fig && fig.visible === true && countedTwice);
      showNote = `visible ${fig && fig.visible} count ${(sfx.stats.row96Figures || 0) - before}`;
      const halo = mesh.userData.row96Halo;
      if (halo && halo.material) halo.material.colorWrite = false;
      step.frames.fn = () => null;
      step.row96StepScatter(m, mesh, 4010);
      restored = !!(halo && halo.material && halo.material.colorWrite === true);
      restNote = `write ${halo && halo.material && halo.material.colorWrite}`;
      step.frames.fn = (age) => step.P.row96ScatterShapeFrame(age);
    }
  } catch (err) {
    seatNote = String(err && err.message || err);
    onceNote = seatNote; varyNote = seatNote; showNote = seatNote; opNote = seatNote; leakNote = seatNote; restNote = seatNote;
  }
  pin("PIN-R96F-10: the figure is seated at (0, 0.55, 0) with scale 1.45, and that scale does not follow the fill",
    seated, seatNote);
  pin("PIN-R96F-12: each fill step leaves one mesh of that step's vertex count, and the mesh it replaced had geometry.dispose and material.dispose called",
    leaked, leakNote);
  pin("PIN-R96F-13: the figure's material is not opacity 0 — a blank material draws nothing",
    opaque, opNote);
  pin("PIN-R96F-14: the next dodge shows the figure again — leaving it invisible on re-attach keeps the birth pose hidden",
    shown, showNote);
  pin("PIN-R96F-15: the counter counts once per dodge, and the flag resets when the flash ends — a per-frame count and a stuck flag both lie",
    once, onceNote);
  pin("PIN-R96F-16: the readback pixel count changes from 12 twelfths to 6 — a constant count does not",
    vary, varyNote);
  pin("PIN-R96F-17: when the step has no figure the disk may write colour again — a missing frame must not leave it colourless",
    restored, restNote);

  let held = false, holdNote = "no hold";
  try {
    if (step && step.row96HoldFill && step.P && api && api.row96FigureGeometry && half) {
      step.row96HoldFill(6);
      const mesh = { userData: { mats: [] }, add() {} };
      const m = { id: 19, kind: "smallone" };
      step.P.scatterDodgeScent(m, 8000);
      step.row96StepScatter(m, mesh, 8000);
      const rec = step.row96Figure();
      const fig = mesh.userData.row96Figure;
      const only = fig && fig.children && fig.children.length === 1 ? fig.children[0] : null;
      const attr = only && only.geometry && only.geometry.attributes && only.geometry.attributes.position;
      const n = attr && attr.array ? attr.array.length / 3 : 0;
      const expect = api.row96FigureGeometry(half).flat.length / 3;
      held = !!(rec && rec.filledSegments === 6 && rec.parts.indexOf("ear") < 0 && rec.parts.indexOf("body") >= 0 && rec.parts.indexOf("head") >= 0 && n === expect && expect > 0);
      holdNote = `segs ${rec && rec.filledSegments} parts ${rec && rec.parts && rec.parts.join(",")} verts ${n} expect ${expect}`;
      step.row96HoldFill(null);
    }
  } catch (err) { held = false; holdNote = String(err && err.message || err); }
  pin("PIN-R96F-18: row96HoldFill(6) draws the 6/12 mark on the dodge's first frame — ignoring the hold leaves twelve twelfths and the ears",
    held, holdNote);

  return { pins };
}
