// ROW28 silhouette: the roar draws the captain's profile, and the
// mouth in that profile opens with the roar. A missing record, a
// constant shape, and a shape that ignores the mouth all fail.
import { readFileSync } from "node:fs";

function heightOf(pts) {
  let minY = Infinity, maxY = -Infinity;
  for (const p of pts) { if (p[1] < minY) minY = p[1]; if (p[1] > maxY) maxY = p[1]; }
  return maxY - minY;
}
function sameBody(a, b) {
  if (!a || !b || a.length !== b.length) return false;
  const ha = heightOf(a), hb = heightOf(b);
  if (!(ha > 0) || Math.abs(ha - hb) > 0.01) return false;
  return a.every((p, i) => Math.abs(p[0] - b[i][0]) < 0.01 && Math.abs(p[1] - b[i][1]) < 0.01);
}
// A resize of one drawing: the second point list is the first, shifted and scaled.
function isUniformScale(a, b) {
  if (!a || !b || a.length !== b.length || a.length < 3) return false;
  const box = (pts) => {
    let x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity;
    for (const p of pts) { x0 = Math.min(x0, p[0]); y0 = Math.min(y0, p[1]); x1 = Math.max(x1, p[0]); y1 = Math.max(y1, p[1]); }
    return { x0, y0, x1, y1, h: y1 - y0 };
  };
  const A = box(a), B = box(b);
  if (!(A.h > 0) || !(B.h > 0)) return false;
  const k = B.h / A.h;
  return a.every((p, i) => Math.abs(B.x0 + (p[0] - A.x0) * k - b[i][0]) < 0.6 && Math.abs(B.y0 + (p[1] - A.y0) * k - b[i][1]) < 0.6);
}
function segmentsCross(pts) {
  if (!pts || pts.length < 4) return false;
  const cross = (p, q, r) => (q[0] - p[0]) * (r[1] - p[1]) - (q[1] - p[1]) * (r[0] - p[0]);
  const hit = (a, b, c, d) => {
    const c1 = cross(a, b, c), c2 = cross(a, b, d), c3 = cross(c, d, a), c4 = cross(c, d, b);
    if (c1 === 0 || c2 === 0 || c3 === 0 || c4 === 0) return false;
    return (c1 > 0) !== (c2 > 0) && (c3 > 0) !== (c4 > 0);
  };
  const n = pts.length;
  for (let i = 0; i < n; i++) for (let j = i + 1; j < n; j++) {
    if ((j + n - i) % n <= 1 || (i + n - j) % n <= 1) continue;
    if (hit(pts[i], pts[(i + 1) % n], pts[j], pts[(j + 1) % n])) return true;
  }
  return false;
}
function radiusSpread(pts) {
  let cx = 0, cy = 0;
  for (const p of pts) { cx += p[0]; cy += p[1]; }
  cx /= pts.length; cy /= pts.length;
  let minR = Infinity, maxR = 0;
  for (const p of pts) {
    const r = Math.hypot(p[0] - cx, p[1] - cy);
    if (r < minR) minR = r;
    if (r > maxR) maxR = r;
  }
  return minR > 0 ? maxR / minR : 0;
}

export async function runRow28Silhouette(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  const W = await import(new URL("./world.js", gameUrl).href);
  let shapeRecipe = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES"), j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) shapeRecipe = new Function(g.slice(i, j) + "; return shapeRecipe;")();
  } catch (err) { shapeRecipe = null; }
  let P = null;
  const pure = block("// ROW28SMTA-BEGIN", "// ROW28SMTA-END");
  if (pure && shapeRecipe) {
    try {
      P = new Function("scentClassFor", "SCENT_CLASSES", "shapeRecipe",
        pure + "\nreturn { row28RoarOutline: typeof row28RoarOutline === \"function\" ? row28RoarOutline : null, row28RoarShapeFrame, row28RoarHaloScale, row28Project: typeof row28Project === \"function\" ? row28Project : null, row28PaintOutline: typeof row28PaintOutline === \"function\" ? row28PaintOutline : null, row28ProfileAspect: typeof row28ProfileAspect === \"function\" ? row28ProfileAspect : null };")(
        W.scentClassFor, W.SCENT_CLASSES, shapeRecipe);
    } catch (err) { P = null; }
  }
  const outline = P && P.row28RoarOutline;
  const full = outline ? outline(1) : null;
  const quarter = outline ? outline(0.25) : null;
  const shut = outline ? outline(0) : "no-fn";
  const frame = P ? P.row28RoarShapeFrame(1) : null;

  pin("PIN-R28S-0: a roar with the mouth open carries an outline record, and a shut or missing mouth does not — a missing shape record fails",
    !!outline && !!full && Array.isArray(full.points) && full.points.length >= 12 &&
      full.mouthGap > 0 && Array.isArray(full.lip) && full.lip.length === 2 &&
      shut === null && outline(null) === null && outline(-0.2) === null && outline(1.1) === null &&
      !!frame && frame.outline && frame.outline.mouthGap === full.mouthGap,
    outline ? `gap ${full && full.mouthGap} shut ${shut === null}` : "no outline");

  const gapRatio = (rec) => rec && heightOf(rec.points) > 0 ? rec.mouthGap / heightOf(rec.points) : 0;
  const lipsMove = !!(full && quarter) && !sameBody(full.points, quarter.points) && !isUniformScale(full.points, quarter.points);
  const ratioMoves = !!(full && quarter) && gapRatio(full) - gapRatio(quarter) > 0.08 && Math.abs(heightOf(full.points) - heightOf(quarter.points)) < 0.01;
  const lipIsReal = !!(full && quarter) &&
    Math.abs(Math.abs(full.points[full.lip[0]][1] - full.points[full.lip[1]][1]) - full.mouthGap) < 0.01 &&
    Math.abs(Math.abs(quarter.points[quarter.lip[0]][1] - quarter.points[quarter.lip[1]][1]) - quarter.mouthGap) < 0.01;
  const accepts = (fn) => {
    const a = fn(1), b = fn(0.25);
    if (!a || !b || !a.points || !b.points) return false;
    const moved = !sameBody(a.points, b.points) && !isUniformScale(a.points, b.points);
    const ratios = heightOf(a.points) > 0 && heightOf(b.points) > 0 &&
      (a.mouthGap / heightOf(a.points)) - (b.mouthGap / heightOf(b.points)) > 0.08 &&
      Math.abs(heightOf(a.points) - heightOf(b.points)) < 0.01;
    const lips = a.lip && b.lip &&
      Math.abs(Math.abs(a.points[a.lip[0]][1] - a.points[a.lip[1]][1]) - a.mouthGap) < 0.01;
    return moved && ratios && lips;
  };
  const constant = (open) => {
    const k = 0.5 + Number(open);
    return { points: full.points.map((p) => [p[0] * k, p[1] * k]), mouthGap: full.mouthGap * k, lip: full.lip };
  };
  const ignored = () => full;
  const missing = () => null;
  pin("PIN-R28S-1: the mouth in the outline opens with the roar — a constant shape and a shape that ignores the open amount both fail",
    lipsMove && ratioMoves && lipIsReal && accepts(outline) && !accepts(constant) && !accepts(ignored) && !accepts(missing),
    full && quarter ? `ratio ${gapRatio(quarter).toFixed(3)} -> ${gapRatio(full).toFixed(3)} constant ${accepts(constant)} ignored ${accepts(ignored)} missing ${accepts(missing)}` : "no pair");

  const pts = full ? full.points : [];
  const peg = full && full.peg, brim = full && full.brim, boot = full && full.boot, belly = full && full.belly;
  const has = (p) => pts.some((q) => q[0] === p[0] && q[1] === p[1]);
  const bellyIsWidest = !!(belly && pts.length) && belly[0] === Math.max(...pts.filter((p) => p[1] > 40 && p[1] < 100).map((p) => p[0]));
  pin("PIN-R28S-2: the outline is the captain at play size — peg, boot, brim past the face, belly the widest part of the trunk — and it is not a circle",
    !!peg && !!brim && !!boot && !!belly && has(peg) && has(brim) && has(boot) && has(belly) &&
      peg[1] === Math.min(...pts.map((p) => p[1])) && peg[0] < boot[0] && brim[0] > 70 &&
      bellyIsWidest && radiusSpread(pts) > 1.8 && !segmentsCross(full.points) && !segmentsCross(quarter.points),
    pts.length ? `spread ${radiusSpread(pts).toFixed(2)} cross ${full && segmentsCross(full.points)}` : "no points");

  const rt = block("// ROW28-RUNTIME-BEGIN", "// ROW28-RUNTIME-END");
  let drawn = false, drawNote = "no runtime";
  if (outline && rt && full) {
    try {
      const calls = { radial: 0, line: 0, move: 0 };
      class Mesh { constructor(g, m) { this.geometry = g; this.material = m; this.position = { set() {} }; this.rotation = { x: 0, y: 0, z: 0, set(x, y, z) { this.x = x; this.y = y; this.z = z; } }; this.scale = { setScalar(s) { this.s = s; } }; this.visible = true; this.userData = {}; this.renderOrder = 0; } }
      class PlaneGeometry { constructor(w, h) { this.w = w; this.h = h; } }
      class MeshBasicMaterial { constructor(o) { Object.assign(this, o); this.color = { setHex(h) { this.hex = h; } }; } }
      const THREE = { Mesh, PlaneGeometry, MeshBasicMaterial, CanvasTexture: class { constructor(c) { this.c = c; } }, DoubleSide: 2, NormalBlending: 1 };
      const document = { createElement: () => ({ width: 0, height: 0, getContext: () => ({
        createRadialGradient() { calls.radial++; return { addColorStop() {} }; },
        clearRect() {}, beginPath() {}, moveTo() { calls.move++; }, lineTo() { calls.line++; }, closePath() {},
        fill() {}, stroke() {}, set fillStyle(v) {}, set strokeStyle(v) {}, set lineWidth(v) {}, set lineJoin(v) {},
      }) }) };
      const R = new Function("THREE", "document", "row28RoarShapeFrame", "row28RoarOutline", "row28RoarHaloScale", "row28PaintOutline", "row28ProfileAspect",
        rt + "\nreturn { row28StepRoar };")(THREE, document, P.row28RoarShapeFrame, outline, P.row28RoarHaloScale, P.row28PaintOutline, P.row28ProfileAspect);
      const mesh = { userData: {}, add() {} };
      R.row28StepRoar({ id: 7 }, mesh, 1);
      const rec = mesh.userData.roarShape28;
      drawn = calls.radial === 0 && calls.line >= full.points.length - 1 && calls.move >= 1 &&
        !!rec && rec.outline && rec.outline.mouthGap === full.mouthGap && mesh.userData.row28Halo && mesh.userData.row28Halo.visible === true;
      drawNote = JSON.stringify({ radial: calls.radial, line: calls.line, gap: rec && rec.outline && rec.outline.mouthGap });
    } catch (err) { drawn = false; drawNote = String(err && err.message); }
  }
  pin("PIN-R28S-3: the roar sprite is that outline, not a radial disk, and the shape record on the mesh is the same outline",
    drawn, drawNote);

  const mask = (P && P.row28PaintOutline && full) ? paintMask(P.row28PaintOutline, full, 160) : null;
  const disk = mask ? equalAreaDisk(mask.alpha, mask.size) : null;
  const profileOk = mask ? profilePixels(mask, full) : false;
  const diskBreak = disk ? profilePixels({ alpha: disk, size: mask.size, pix: mask.pix }, full) : true;
  pin("PIN-R28S-4: a rendered pixel mask shows the brim past the face and the peg and boot below the belly, and it is not a disk of equal area — a scaled disk fails this, and so does a tree with no outline",
    !!mask && profileOk && !diskBreak && mask.differs > 0.25,
    mask ? `differs ${mask.differs.toFixed(3)} profile ${profileOk} disk ${diskBreak}` : "no mask");

  return { pins };
}

function paintMask(paint, outline, size) {
  const alpha = new Uint8Array(size * size);
  let path = [];
  let lineWidth = 1;
  let fillA = 230;
  const ctx = {
    clearRect() { alpha.fill(0); },
    beginPath() { path = []; },
    moveTo(x, y) { path.push([x, y]); },
    lineTo(x, y) { path.push([x, y]); },
    closePath() { if (path.length) path.push(path[0].slice()); },
    set fillStyle(v) { fillA = String(v).indexOf("0.72") >= 0 ? 180 : 230; },
    set strokeStyle(v) {},
    set lineWidth(v) { lineWidth = Number(v) || 1; },
    set lineJoin(v) {},
    fill() { fillPoly(alpha, size, path, fillA); },
    stroke() { strokePoly(alpha, size, path, lineWidth); },
  };
  let pix = null;
  try { pix = paint(ctx, outline, size); }
  catch (err) { return null; }
  const disk = equalAreaDisk(alpha, size);
  let diff = 0, union = 0;
  for (let i = 0; i < alpha.length; i++) {
    const A = alpha[i] > 40, B = disk[i] > 40;
    if (A || B) union++;
    if (A !== B) diff++;
  }
  return { alpha, size, pix, differs: union ? diff / union : 0 };
}
function profilePixels(mask, outline) {
  const { alpha, size, pix } = mask;
  if (!pix || !outline) return false;
  const at = (p) => {
    const x = Math.round(p[0]), y = Math.round(p[1]);
    for (let dy = -2; dy <= 2; dy++) for (let dx = -2; dx <= 2; dx++) {
      const xx = x + dx, yy = y + dy;
      if (xx >= 0 && yy >= 0 && xx < size && yy < size && alpha[yy * size + xx] > 40) return true;
    }
    return false;
  };
  const idx = (pt) => outline.points.findIndex((q) => q[0] === pt[0] && q[1] === pt[1]);
  const brim = pix[idx(outline.brim)], peg = pix[idx(outline.peg)], boot = pix[idx(outline.boot)], belly = pix[idx(outline.belly)];
  const lip = pix[outline.lip[0]];
  if (!brim || !peg || !boot || !belly || !lip) return false;
  return at(brim) && at(peg) && at(boot) && at(belly) &&
    brim[0] > lip[0] + 4 && peg[1] > belly[1] + 4 && boot[1] > belly[1] + 4 && boot[0] > peg[0] + 4;
}
function equalAreaDisk(alpha, size) {
  let n = 0, cx = 0, cy = 0;
  for (let y = 0; y < size; y++) for (let x = 0; x < size; x++) if (alpha[y * size + x] > 40) { n++; cx += x; cy += y; }
  const out = new Uint8Array(size * size);
  if (!n) return out;
  cx /= n; cy /= n;
  const r = Math.sqrt(n / Math.PI);
  const r2 = r * r;
  for (let y = 0; y < size; y++) for (let x = 0; x < size; x++) {
    if ((x - cx) * (x - cx) + (y - cy) * (y - cy) <= r2) out[y * size + x] = 255;
  }
  return out;
}
function fillPoly(alpha, size, pts, a) {
  const poly = pts.length > 1 && pts[0][0] === pts[pts.length - 1][0] && pts[0][1] === pts[pts.length - 1][1] ? pts.slice(0, -1) : pts;
  if (poly.length < 3) return;
  for (let y = 0; y < size; y++) {
    const ys = y + 0.5, xs = [];
    for (let i = 0; i < poly.length; i++) {
      const p = poly[i], q = poly[(i + 1) % poly.length];
      if ((p[1] <= ys && q[1] > ys) || (q[1] <= ys && p[1] > ys)) {
        const t = (ys - p[1]) / (q[1] - p[1]);
        xs.push(p[0] + t * (q[0] - p[0]));
      }
    }
    xs.sort((u, v) => u - v);
    for (let i = 0; i + 1 < xs.length; i += 2) {
      const x0 = Math.max(0, Math.ceil(xs[i])), x1 = Math.min(size - 1, Math.floor(xs[i + 1]));
      for (let x = x0; x <= x1; x++) alpha[y * size + x] = a;
    }
  }
}
function strokePoly(alpha, size, pts, width) {
  const r = Math.max(1, width / 2), r2 = r * r;
  const stamp = (x, y) => {
    const x0 = Math.max(0, Math.floor(x - r)), x1 = Math.min(size - 1, Math.ceil(x + r));
    const y0 = Math.max(0, Math.floor(y - r)), y1 = Math.min(size - 1, Math.ceil(y + r));
    for (let yy = y0; yy <= y1; yy++) for (let xx = x0; xx <= x1; xx++) {
      if ((xx - x) * (xx - x) + (yy - y) * (yy - y) <= r2) alpha[yy * size + xx] = 255;
    }
  };
  for (let i = 1; i < pts.length; i++) {
    const a = pts[i - 1], b = pts[i];
    const steps = Math.max(1, Math.ceil(Math.hypot(b[0] - a[0], b[1] - a[1])));
    for (let s = 0; s <= steps; s++) stamp(a[0] + (b[0] - a[0]) * s / steps, a[1] + (b[1] - a[1]) * s / steps);
  }
}
