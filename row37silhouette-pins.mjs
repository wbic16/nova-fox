// ROW37 silhouette: a classified gesture draws its own figure.
// Joy is a ring, the lance is a shaft plus a head, the credit is a
// diamond whose fill drains by twelfths. A width-only stroke, a
// missing painter, and a painter that throws all fail cleanly.
import { readFileSync } from "node:fs";

export async function runRow37Silhouette(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  let g = "";
  try { g = readFileSync(gameUrl, "utf8"); } catch (err) { g = ""; }
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : ""; };
  const fn = (name) => {
    const at = g.indexOf("function " + name);
    if (at < 0) return "";
    const end = g.indexOf("\nfunction ", at + 1);
    return g.slice(at, end > at ? end : at + 4000);
  };

  let shapeRecipe = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES"), j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) shapeRecipe = new Function(g.slice(i, j) + "; return shapeRecipe;")();
  } catch (err) { shapeRecipe = null; }

  const resolved = [];
  const sfx = { stats: {} };
  const trail = { el: null };
  const trailDoc = {
    createElement() {
      const ctx = rasterCtx(240);
      const el = { width: 0, height: 0, style: {}, getContext: () => ctx, alpha: ctx.alpha };
      trail.el = el;
      return el;
    },
    body: { appendChild() {} },
  };
  const trailWin = { innerWidth: 240, innerHeight: 240 };
  let api = null, loadErr = "";
  const pure = block("// Row 37's missing taste->shape", "// ROW37TOSM-END");
  const stepFn = fnUntil(g, "function stepStrokeTrail", "\ndocument.");
  try {
    if (pure && shapeRecipe && fn("gestureBegin") && fn("classifyStroke") && fn("strokeTrailOpacity") && stepFn) {
      api = new Function("shapeRecipe", "resolveGestureShape", "sfx", "document", "window",
        "var pointerLocked = false; const gesture = { active: false, pts: [], acc: { x: 0, y: 0 } };\n"
        + ((g.match(/const STROKE_FADE_MS = \d+;/) || ["const STROKE_FADE_MS = 1800;"])[0]) + "\n"
        + fn("strokeTrailOpacity") + "\n" + fn("classifyStroke") + "\n" + pure + "\n" + fn("gestureBegin") + "\n" + stepFn
        + "\nreturn { row37StrokeShapeFrame, row37PaintFrame, row37EasedWidth, row37NoteClassified, row37FinishClassified, row37HeldAlive, row37Frame, gestureBegin, classifyStroke, stepStrokeTrail };"
      )(shapeRecipe, (s) => { resolved.push(s); }, sfx, trailDoc, trailWin);
    }
  } catch (err) { api = null; loadErr = String(err && err.message || err); }

  const circlePts = circlePath(320, 240, 90, 36);
  const triPts = loop([[-80, -70], [80, -70], [0, 80]], 8, 320, 220);
  const gemPts = loop([[0, -90], [80, 0], [0, 90], [-80, 0]], 8, 300, 240);
  let painted = null;
  try { painted = api ? drawAll(api) : null; }
  catch (err) { painted = null; loadErr = String(err && err.message || err); }

  pin("PIN-R37S-0: a classified stroke draws its own figure from the shape record — joy a ring, lance a shaft and head, credit a diamond — and the release width eases off 4 instead of popping",
    !!painted && painted.joy && painted.lance && painted.gem && painted.ease0 === 4 && Math.abs(painted.ease1 - 8) < 0.05
      && painted.missing === false,
    painted ? `ease ${painted.ease0}->${painted.ease1.toFixed(2)} ring ${painted.joy} lance ${painted.lance} gem ${painted.gem}` : (loadErr || "no painter"));

  const pix = painted ? painted.pix : null;
  const widthOnly = api ? widthOnlyAccept(api) : true;
  let crashed = false, gradientFailed = false;
  try {
    const bad = raster((ctx) => { ctx.createRadialGradient(0, 0, 1, 80, 80, 40); }, null, 80, 80, 40);
    gradientFailed = !bad;
  } catch (err) { crashed = true; }
  pin("PIN-R37S-1: the three figures differ in the pixel mask — a ring with a hole, a lance taller than its shaft, a diamond filled from the record — and a width-only stroke or a gradient painter fails this without crashing the module",
    !!pix && pix.ring && pix.lance && pix.diamond && pix.half && pix.differ && !widthOnly && gradientFailed && !crashed,
    pix ? `ring ${pix.ring} lance ${pix.lance} diamond ${pix.diamond} half ${pix.half} differ ${pix.differ} widthOnly ${widthOnly} gradient ${gradientFailed} crash ${crashed}` : (loadErr || "no mask"));

  const touchSrc = between(g, 'document.addEventListener("touchend"', 'document.addEventListener("touchcancel"');
  const mouseSrc = between(g, 'document.addEventListener("mouseup"', 'function resolveGestureShape');
  let touchRec = null;
  try {
    if (api && api.classifyStroke) {
      const got = api.classifyStroke(circlePts, 400);
      touchRec = got ? api.row37FinishClassified(got, circlePts, "touch") : null;
    }
  } catch (err) { touchRec = null; loadErr = String(err && err.message || err); }
  pin("PIN-R37S-2: touch release classifies through the same finish as the mouse, records the figure, and counts it on sfx.stats",
    touchSrc.includes('classifyStroke(gesture.pts, strokeDurationMs(gesture.pts))') &&
      touchSrc.includes('strokeTrailShape = shape || null') &&
      touchSrc.includes('row37FinishClassified(shape, committed, "touch")') &&
      mouseSrc.includes('row37FinishClassified(shape, committed, "mouse")') &&
      !!touchRec && touchRec.class === "circle" && touchRec.primitive === "octahedron-torus" &&
      touchRec.appendages.indexOf("ring") >= 0 && sfx.stats.row37Frames === 1,
    touchRec ? `class ${touchRec.class} ${touchRec.primitive} frames ${sfx.stats.row37Frames}` : (loadErr || "touch path missing"));

  let kept = false, keptNote = "no frame";
  try {
    if (api) {
      resolved.length = 0;
      api.row37FinishClassified("triangle", triPts, "mouse");
      const before = api.row37HeldAlive(performance.now());
      api.gestureBegin({ clientX: 12, clientY: 12 });
      const after = api.row37HeldAlive(performance.now());
      const beginSrc = fn("gestureBegin");
      kept = !!before && !!after && before.shape === "triangle" && after.shape === "triangle" &&
        after.frame.primitive === "shaft-cone-beam" && !/row37Held\s*=\s*null/.test(beginSrc);
      keptNote = `before ${before && before.shape} after ${after && after.shape}`;
    }
  } catch (err) { kept = false; keptNote = String(err && err.message || err); }
  pin("PIN-R37S-3: a new press does not clear a classified figure that is still fading",
    kept, keptNote);

  const grad = realPaintOn(api, (ctx) => {
    ctx.createRadialGradient = () => { throw new Error("no gradient"); };
    return ctx;
  });
  pin("PIN-R37S-4: the real row37PaintFrame still draws when createRadialGradient throws, and that throw does not abort the module",
    grad.havePainter && !grad.crashed && grad.hostile && grad.drew,
    grad.note);
  const bomb = realPaintOn(api, (ctx) => {
    ctx.fill = () => { throw new Error("fill"); };
    ctx.stroke = () => { throw new Error("stroke"); };
    return ctx;
  });
  pin("PIN-R37S-5: the real row37PaintFrame on a context whose fill and stroke throw is a recorded rejection, not a module crash",
    bomb.havePainter && !bomb.crashed && bomb.rejected,
    bomb.note);

  let html = "";
  try { html = readFileSync(new URL("./index.html", gameUrl), "utf8"); } catch (err) { html = ""; }
  const overlayZ = Number((html.match(/\.overlay\s*\{[^}]*z-index:\s*(\d+)/) || [])[1]);
  const menuZ = Number((html.match(/#menu[^{]*\{[^}]*z-index:\s*(\d+)/) || [])[1]);
  const trailZ = Number((g.match(/id = "stroke-trail"[\s\S]{0,280}z-index:\s*(\d+)/) || [])[1]);
  const stepSrc = fn("stepStrokeTrail");
  const appends = (stepSrc.match(/appendChild\(/g) || []).length;
  pin("PIN-R37S-6: the stroke canvas stays under the HP panel and the menu, and it is not lifted every frame",
    overlayZ > 0 && menuZ > overlayZ && trailZ > 0 && trailZ < overlayZ && trailZ < menuZ && appends === 1,
    `trail ${trailZ} hp ${overlayZ} menu ${menuZ} appends ${appends}`);

  const paintCall = stepSrc.match(/row37PaintFrame\(ctx,\s*held\.frame,\s*ox \+ held\.x,\s*oy \+ held\.y,\s*(\d+)\)/);
  const figSize = paintCall ? Number(paintCall[1]) : 0;
  let centred = false, frameHook = false, centreNote = "no held";
  try {
    if (api) {
      const box = [{ x: 0, y: 0, t: 0 }, { x: 200, y: 0, t: 1 }, { x: 200, y: 160, t: 2 }, { x: 0, y: 160, t: 3 }];
      const rec = api.row37FinishClassified("circle", box, "mouse");
      const held = api.row37HeldAlive(performance.now());
      centred = !!held && Math.abs(held.x - 100) < 0.01 && Math.abs(held.y - 80) < 0.01 && figSize > 0 && figSize < 160;
      frameHook = g.includes("row37Frame: () => row37Frame()") && !!rec && rec.class === "circle" &&
        rec.primitive === "octahedron-torus" && api.row37Frame().class === "circle";
      trail.el = null;
      if (typeof api.stepStrokeTrail === "function") api.stepStrokeTrail(performance.now());
      const ink = trail.el && trail.el.alpha && countInk(trail.el.alpha);
      const paintedRing = !!(ink && isRing(trail.el.alpha));
      centred = centred && paintedRing;
      centreNote = `at ${held && held.x},${held && held.y} size ${figSize} hook ${frameHook} ink ${ink || 0}`;
    }
  } catch (err) { centreNote = String(err && err.message || err); }
  pin("PIN-R37S-7: stepStrokeTrail paints the held figure into pixels at the stroke's centre, smaller than the stroke, and row37Frame returns that record",
    centred && frameHook && !!paintCall, centreNote);

  return { pins };

  function paintGuarded(paint, ctx, frame, x, y, size) {
    try { return paint(ctx, frame, x, y, size); }
    catch (err) { return null; }
  }
  function realPaintOn(mod, arm) {
    const out = { havePainter: !!(mod && typeof mod.row37PaintFrame === "function"), crashed: false, hostile: false, drew: false, rejected: false, note: "no painter" };
    if (!out.havePainter) return out;
    try {
      const frame = mod.row37StrokeShapeFrame("circle", 1);
      const probe = arm(rasterCtx(32));
      try { probe.createRadialGradient(0, 0, 1, 0, 0, 4); } catch (err) { out.hostile = true; }
      const ctx = arm(rasterCtx(160));
      const result = paintGuarded(mod.row37PaintFrame, ctx, frame, 80, 80, 140);
      out.drew = result === true && !!(ctx.alpha && isRing(ctx.alpha));
      out.rejected = result == null;
      out.note = `drew ${out.drew} rejected ${out.rejected} hostile ${out.hostile}`;
    } catch (err) { out.crashed = true; out.note = String(err && err.message || err); }
    return out;
  }
  function drawAll(mod) {
    const joy = mod.row37StrokeShapeFrame("circle", 1);
    const lance = mod.row37StrokeShapeFrame("triangle", 1);
    const gem = mod.row37StrokeShapeFrame("diamond", 1);
    const gemHalf = mod.row37StrokeShapeFrame("diamond", 0.5);
    const blank = { verb: "SHRINK", family: "ROUND", primitive: "octahedron-torus", appendages: [], fill: null, scale: 1, lineWidth: 8, shape: "circle" };
    let missing = true;
    try { missing = paintGuarded(mod.row37PaintFrame, rasterCtx(32), blank, 16, 16, 24) !== false; } catch (err) { missing = true; }
    const jm = raster(mod.row37PaintFrame, joy, 80, 80, 140);
    const lm = raster(mod.row37PaintFrame, lance, 80, 80, 140);
    const dm = raster(mod.row37PaintFrame, gem, 80, 80, 140);
    const hm = raster(mod.row37PaintFrame, gemHalf, 80, 80, 140);
    return {
      joy: !!joy && joy.family === "ROUND" && paintGuarded(mod.row37PaintFrame, rasterCtx(32), joy, 16, 16, 28) === true,
      lance: !!lance && lance.appendages.indexOf("cone-tip") >= 0 && paintGuarded(mod.row37PaintFrame, rasterCtx(32), lance, 16, 16, 28) === true,
      gem: !!gem && gem.appendages.indexOf("facet-ring") >= 0 && gem.fill === 1,
      missing,
      ease0: mod.row37EasedWidth(joy, 0),
      ease1: mod.row37EasedWidth(joy, 220),
      pix: jm && lm && dm && hm ? {
        ring: isRing(jm), lance: isLance(lm), diamond: isDiamond(dm),
        half: halfDrained(dm, hm),
        differ: differ(jm, lm) > 0.25 && differ(jm, dm) > 0.25 && differ(lm, dm) > 0.25,
      } : null,
    };
  }
  function widthOnlyAccept(mod) {
    const paint = (ctx, frame, x, y, size) => {
      ctx.beginPath();
      row37Circle(ctx, x, y, size * 0.3);
      ctx.lineWidth = frame.lineWidth;
      ctx.stroke();
      return true;
    };
    const joy = raster(paint, mod.row37StrokeShapeFrame("circle", 1), 80, 80, 140);
    const lance = raster(paint, mod.row37StrokeShapeFrame("triangle", 1), 80, 80, 140);
    const gem = raster(paint, mod.row37StrokeShapeFrame("diamond", 1), 80, 80, 140);
    if (!joy || !lance || !gem) return true;
    return isRing(joy) && isLance(lance) && isDiamond(gem) && differ(joy, gem) > 0.25;
  }
}

function circlePath(ox, oy, r, n) {
  const pts = [];
  for (let i = 0; i <= n; i++) {
    const a = (i / n) * Math.PI * 2;
    pts.push({ x: ox + Math.cos(a) * r, y: oy + Math.sin(a) * r, t: i * 16 });
  }
  return pts;
}
function loop(corners, steps, ox, oy) {
  const pts = [];
  for (let c = 0; c < corners.length; c++) {
    const a = corners[c], b = corners[(c + 1) % corners.length];
    for (let s = 0; s < steps; s++) {
      const t = s / steps;
      pts.push({ x: ox + a[0] + (b[0] - a[0]) * t, y: oy + a[1] + (b[1] - a[1]) * t, t: pts.length * 16 });
    }
  }
  pts.push({ x: pts[0].x, y: pts[0].y, t: pts.length * 16 });
  return pts;
}
function fnUntil(src, start, stopMark) {
  const at = src.indexOf(start);
  if (at < 0) return "";
  const end = src.indexOf(stopMark, at + start.length);
  return end > at ? src.slice(at, end) : "";
}
function countInk(alpha) {
  let n = 0;
  for (let i = 0; i < alpha.length; i++) if (alpha[i] > 40) n++;
  return n;
}
function between(g, a, b) {
  const i = g.indexOf(a), j = g.indexOf(b, i + 1);
  return i >= 0 && j > i ? g.slice(i, j) : "";
}
function row37Circle(ctx, x, y, r) {
  const n = 40;
  for (let i = 0; i <= n; i++) {
    const a = (i / n) * Math.PI * 2;
    const px = x + Math.cos(a) * r, py = y + Math.sin(a) * r;
    if (i) ctx.lineTo(px, py); else ctx.moveTo(px, py);
  }
}
function raster(paint, frame, x, y, size) {
  try {
    const ctx = rasterCtx(160);
    const ok = paint(ctx, frame, x, y, size);
    if (ok === false) return null;
    return ctx.alpha;
  } catch (err) { return null; }
}
function rasterCtx(size) {
  const alpha = new Uint8Array(size * size);
  let path = [], lineWidth = 1, alphaK = 1;
  const stack = [];
  const write = (x, y, a) => {
    if (x < 0 || y < 0 || x >= size || y >= size) return;
    const v = Math.round(a * alphaK);
    if (v > alpha[y * size + x]) alpha[y * size + x] = v;
  };
  return {
    alpha,
    save() { stack.push({ alphaK, lineWidth }); },
    restore() { const s = stack.pop(); if (s) { alphaK = s.alphaK; lineWidth = s.lineWidth; } },
    beginPath() { path = []; },
    moveTo(x, y) { path.push([x, y]); },
    lineTo(x, y) { path.push([x, y]); },
    closePath() { if (path.length) path.push(path[0].slice()); },
    set lineWidth(v) { lineWidth = Number(v) || 1; },
    set globalAlpha(v) { alphaK = Math.max(0, Math.min(1, Number(v) || 0)); },
    set strokeStyle(v) {},
    set fillStyle(v) {},
    set lineJoin(v) {},
    set lineCap(v) {},
    fill() { fillPoly(alpha, size, path, Math.round(230 * alphaK)); },
    stroke() { strokePoly(alpha, size, path, lineWidth, Math.round(255 * alphaK)); },
    clearRect() { alpha.fill(0); },
  };
}
function isRing(alpha) {
  const box = bbox(alpha);
  if (!box || box.h < 20) return false;
  const cx = (box.x0 + box.x1) / 2, cy = (box.y0 + box.y1) / 2;
  return at(alpha, cx, cy) < 40 && at(alpha, cx + box.w * 0.38, cy) > 40 && box.h < box.w * 1.25 && box.w < box.h * 1.25;
}
function isLance(alpha) {
  const box = bbox(alpha);
  if (!box || !(box.h > box.w * 1.3)) return false;
  const head = bandWidth(alpha, box, 0.15, 0.4);
  const shaft = bandWidth(alpha, box, 0.7, 0.9);
  return head > shaft * 1.4 && shaft > 2;
}
function isDiamond(alpha) {
  const box = bbox(alpha);
  if (!box) return false;
  const cx = (box.x0 + box.x1) / 2, cy = (box.y0 + box.y1) / 2;
  return at(alpha, cx, cy) > 40 && at(alpha, box.x0 + 2, box.y0 + 2) < 40 && at(alpha, box.x1 - 2, box.y0 + 2) < 40;
}
function halfDrained(full, half) {
  const box = bbox(full);
  if (!box || !half) return false;
  const cx = (box.x0 + box.x1) / 2;
  const up = box.y0 + box.h * 0.22, down = box.y0 + box.h * 0.78;
  return at(full, cx, up) > 40 && at(half, cx, up) < 40 && at(half, cx, down) > 40 && at(half, cx, box.y0 + 1) > 40;
}
function differ(a, b) {
  let diff = 0, union = 0;
  for (let i = 0; i < a.length; i++) {
    const A = a[i] > 40, B = b[i] > 40;
    if (A || B) union++;
    if (A !== B) diff++;
  }
  return union ? diff / union : 0;
}
function bbox(alpha) {
  const n = Math.round(Math.sqrt(alpha.length));
  let x0 = n, y0 = n, x1 = 0, y1 = 0, any = false;
  for (let y = 0; y < n; y++) for (let x = 0; x < n; x++) if (alpha[y * n + x] > 40) {
    any = true; if (x < x0) x0 = x; if (y < y0) y0 = y; if (x > x1) x1 = x; if (y > y1) y1 = y;
  }
  if (!any) return null;
  return { x0, y0, x1, y1, w: x1 - x0 + 1, h: y1 - y0 + 1 };
}
function at(alpha, x, y) {
  const n = Math.round(Math.sqrt(alpha.length));
  const xx = Math.round(x), yy = Math.round(y);
  if (xx < 0 || yy < 0 || xx >= n || yy >= n) return 0;
  return alpha[yy * n + xx];
}
function bandWidth(alpha, box, y0f, y1f) {
  const n = Math.round(Math.sqrt(alpha.length));
  let best = 0;
  const y0 = Math.round(box.y0 + box.h * y0f), y1 = Math.round(box.y0 + box.h * y1f);
  for (let y = y0; y <= y1; y++) {
    let run = 0;
    for (let x = 0; x < n; x++) if (alpha[y * n + x] > 40) run++;
    if (run > best) best = run;
  }
  return best;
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
      for (let x = x0; x <= x1; x++) if (a > alpha[y * size + x]) alpha[y * size + x] = a;
    }
  }
}
function strokePoly(alpha, size, pts, width, a) {
  const r = Math.max(1, width / 2), r2 = r * r;
  const stamp = (x, y) => {
    const x0 = Math.max(0, Math.floor(x - r)), x1 = Math.min(size - 1, Math.ceil(x + r));
    const y0 = Math.max(0, Math.floor(y - r)), y1 = Math.min(size - 1, Math.ceil(y + r));
    for (let yy = y0; yy <= y1; yy++) for (let xx = x0; xx <= x1; xx++) {
      if ((xx - x) * (xx - x) + (yy - y) * (yy - y) <= r2 && a > alpha[yy * size + xx]) alpha[yy * size + xx] = a;
    }
  };
  for (let i = 1; i < pts.length; i++) {
    const p = pts[i - 1], q = pts[i];
    const steps = Math.max(1, Math.ceil(Math.hypot(q[0] - p[0], q[1] - p[1])));
    for (let s = 0; s <= steps; s++) stamp(p[0] + (q[0] - p[0]) * s / steps, p[1] + (q[1] - p[1]) * s / steps);
  }
}
