#!/usr/bin/env python3
"""EE 1060 BUILD Item #2 G1: patch demo37 forms.js + test3.mjs hub-side.
Exact-string replacements; every anchor must occur exactly once."""
import pathlib, sys
root = pathlib.Path("/home/wbic16/nf-repo/builds/demo37")
forms = root / "forms.js"
test = root / "test3.mjs"

src = forms.read_text(encoding="utf-8")

# ---- 1. insert svgContentBounds after svgNaturalSize ----
anchor = "\n// ---------- turtle: a page of short commands draws the frame -------------------"
assert src.count(anchor) == 1, "turtle anchor count"
new_code = r'''
// ---------- svg content bounds: the render, not the canvas -------------------
// G1 (EE 1059 design): an svg frame's fit is judged on its
// RENDERED bounds — the bounds of what is actually drawn — not
// on the declared canvas (svgNaturalSize above, kept unchanged
// as the fallback). The measure reads each drawable element's
// own geometry: rect / image (x, y, width, height), circle
// (cx, cy, r), ellipse (cx, cy, rx, ry), line (x1, y1, x2, y2),
// polygon / polyline (points), path (coordinate data: M L H V
// C S Q T Z, absolute and relative; curve bounds are the
// control-point hull, which contains the curve), and text,
// whose extent no text-less measure can know — a text element
// counts as its anchor point only, an approximation named
// here, never hidden. HONESTY RULE: anything this measure
// cannot read — an element kind outside that list (use, arc
// commands in a path, unknown elements), a transform
// attribute, a percentage or otherwise unreadable number, a
// missing geometry attribute, or no drawable element at
// all — makes the WHOLE measure return null, and the caller
// falls back to the declared size. Never a silent pass.
const SVG_CONTENT_SKIP = new Set([
  "defs", "title", "desc", "metadata", "style",
  "lineargradient", "radialgradient", "stop", "pattern",
  "marker", "symbol", "clippath",
]);
function svgAttrs(src) {
  const attrs = {};
  const re = /([a-zA-Z_:][\w:.-]*)\s*=\s*("([^"]*)"|'([^']*)'|([^\s"'=<>`]+))/g;
  let m;
  while ((m = re.exec(src)) !== null) {
    attrs[m[1].toLowerCase()] =
      m[3] !== undefined ? m[3] : m[4] !== undefined ? m[4] : m[5];
  }
  return attrs;
}
const SVG_NUM_RE = /^[+-]?(?:\d+\.?\d*|\.\d+)(?:e[+-]?\d+)?(px)?$/i;
function svgNum(attrs, name, def) {
  if (!(name in attrs)) return def;
  const v = String(attrs[name]).trim();
  if (!SVG_NUM_RE.test(v)) return null;
  const n = parseFloat(v);
  return Number.isFinite(n) ? n : null;
}
function svgNumList(raw) {
  const parts = String(raw).trim().split(/[\s,]+/).filter((p) => p !== "");
  if (!parts.length) return null;
  const out = [];
  for (const p of parts) {
    if (!SVG_NUM_RE.test(p)) return null;
    const n = parseFloat(p);
    if (!Number.isFinite(n)) return null;
    out.push(n);
  }
  return out;
}
// Path coordinate data -> bounds, or null when unreadable.
// Arc commands (A) return null: an arc's endpoints and radii
// do not bound its bulge, and this measure does not guess.
function svgPathBounds(d) {
  const tokenRe = /[a-zA-Z]|[+-]?(?:\d+\.?\d*|\.\d+)(?:e[+-]?\d+)?/g;
  const tokens = String(d).match(tokenRe);
  if (!tokens) return null;
  if (String(d).replace(tokenRe, "").replace(/[\s,]/g, "") !== "") return null;
  let minX = Infinity, minY = Infinity, maxX = -Infinity, maxY = -Infinity;
  const grow = (x, y) => {
    minX = Math.min(minX, x); minY = Math.min(minY, y);
    maxX = Math.max(maxX, x); maxY = Math.max(maxY, y);
  };
  const isCmd = (t) => /^[a-zA-Z]$/.test(t);
  let i = 0, cmd = null, cx = 0, cy = 0, sx = 0, sy = 0, any = false;
  const num = () => {
    if (i >= tokens.length || isCmd(tokens[i])) return null;
    return parseFloat(tokens[i++]);
  };
  while (i < tokens.length) {
    if (isCmd(tokens[i])) cmd = tokens[i++];
    if (!cmd) return null;
    const rel = cmd === cmd.toLowerCase();
    const C = cmd.toUpperCase();
    if (C === "Z") { cx = sx; cy = sy; cmd = null; continue; }
    if (C === "A") return null;
    if (C === "M") {
      const x = num(), y = num();
      if (x === null || y === null) return null;
      cx = rel ? cx + x : x; cy = rel ? cy + y : y;
      sx = cx; sy = cy; grow(cx, cy); any = true;
      cmd = rel ? "l" : "L";
    } else if (C === "L") {
      const x = num(), y = num();
      if (x === null || y === null) return null;
      cx = rel ? cx + x : x; cy = rel ? cy + y : y;
      grow(cx, cy); any = true;
    } else if (C === "H") {
      const x = num();
      if (x === null) return null;
      cx = rel ? cx + x : x; grow(cx, cy); any = true;
    } else if (C === "V") {
      const y = num();
      if (y === null) return null;
      cy = rel ? cy + y : y; grow(cx, cy); any = true;
    } else if (C === "C") {
      for (let k = 0; k < 3; k++) {
        const x = num(), y = num();
        if (x === null || y === null) return null;
        const px = rel ? cx + x : x, py = rel ? cy + y : y;
        grow(px, py);
        if (k === 2) { cx = px; cy = py; }
      }
      any = true;
    } else if (C === "S" || C === "Q") {
      for (let k = 0; k < 2; k++) {
        const x = num(), y = num();
        if (x === null || y === null) return null;
        const px = rel ? cx + x : x, py = rel ? cy + y : y;
        grow(px, py);
        if (k === 1) { cx = px; cy = py; }
      }
      any = true;
    } else if (C === "T") {
      const x = num(), y = num();
      if (x === null || y === null) return null;
      cx = rel ? cx + x : x; cy = rel ? cy + y : y;
      grow(cx, cy); any = true;
    } else {
      return null;
    }
  }
  return any ? { x: minX, y: minY, w: maxX - minX, h: maxY - minY } : null;
}
export function svgContentBounds(svg) {
  const src = String(svg)
    .replace(/<!--[\s\S]*?-->/g, "")
    .replace(/<\?[\s\S]*?\?>/g, "")
    .replace(/<!DOCTYPE[\s\S]*?>/gi, "");
  let minX = Infinity, minY = Infinity, maxX = -Infinity, maxY = -Infinity;
  let measured = 0;
  const grow = (x0, y0, x1, y1) => {
    minX = Math.min(minX, x0); minY = Math.min(minY, y0);
    maxX = Math.max(maxX, x1); maxY = Math.max(maxY, y1);
    measured++;
  };
  const tagRe = /<([a-zA-Z][\w:-]*)\b([^>]*)>/g;
  let m;
  while ((m = tagRe.exec(src)) !== null) {
    const el = m[1].toLowerCase();
    const attrs = svgAttrs(m[2] || "");
    if ("transform" in attrs) return null;
    if (el === "svg" || SVG_CONTENT_SKIP.has(el) || el === "g") continue;
    if (el === "rect" || el === "image") {
      const x = svgNum(attrs, "x", 0), y = svgNum(attrs, "y", 0);
      const w = svgNum(attrs, "width", null), h = svgNum(attrs, "height", null);
      if (x === null || y === null || w === null || h === null || w < 0 || h < 0) return null;
      grow(x, y, x + w, y + h);
    } else if (el === "circle") {
      const cx = svgNum(attrs, "cx", 0), cy = svgNum(attrs, "cy", 0);
      const r = svgNum(attrs, "r", null);
      if (cx === null || cy === null || r === null || r < 0) return null;
      grow(cx - r, cy - r, cx + r, cy + r);
    } else if (el === "ellipse") {
      const cx = svgNum(attrs, "cx", 0), cy = svgNum(attrs, "cy", 0);
      const rx = svgNum(attrs, "rx", null), ry = svgNum(attrs, "ry", null);
      if (cx === null || cy === null || rx === null || ry === null || rx < 0 || ry < 0) return null;
      grow(cx - rx, cy - ry, cx + rx, cy + ry);
    } else if (el === "line") {
      const x1 = svgNum(attrs, "x1", 0), y1 = svgNum(attrs, "y1", 0);
      const x2 = svgNum(attrs, "x2", 0), y2 = svgNum(attrs, "y2", 0);
      if (x1 === null || y1 === null || x2 === null || y2 === null) return null;
      grow(Math.min(x1, x2), Math.min(y1, y2), Math.max(x1, x2), Math.max(y1, y2));
    } else if (el === "polygon" || el === "polyline") {
      if (!("points" in attrs)) return null;
      const pts = svgNumList(attrs.points);
      if (!pts || pts.length < 4 || pts.length % 2 !== 0) return null;
      let x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity;
      for (let k = 0; k < pts.length; k += 2) {
        x0 = Math.min(x0, pts[k]); x1 = Math.max(x1, pts[k]);
        y0 = Math.min(y0, pts[k + 1]); y1 = Math.max(y1, pts[k + 1]);
      }
      grow(x0, y0, x1, y1);
    } else if (el === "path") {
      if (!("d" in attrs)) return null;
      const b = svgPathBounds(attrs.d);
      if (!b) return null;
      grow(b.x, b.y, b.x + b.w, b.y + b.h);
    } else if (el === "text") {
      // Anchor point only — the glyph extent is not readable
      // without a text engine; named approximation, see header.
      const x = svgNum(attrs, "x", 0), y = svgNum(attrs, "y", 0);
      if (x === null || y === null) return null;
      grow(x, y, x, y);
    } else {
      return null;
    }
  }
  return measured
    ? { x: minX, y: minY, w: maxX - minX, h: maxY - minY }
    : null;
}
'''
src = src.replace(anchor, new_code + anchor, 1)

# ---- 2. parseForm: svg frame bounds = content bounds or fallback ----
old = """        frame.svg = sanitizeSvg(raw);
        const { w, h } = svgNaturalSize(raw);
        frame.bounds = { x: 0, y: 0, w, h };"""
assert src.count(old) == 1, "parseForm svg bounds anchor count"
new = """        frame.svg = sanitizeSvg(raw);
        // G1 (EE 1059 design): fit is judged on the rendered
        // content, not the declared canvas — the content
        // bounds when every drawable element was measurable,
        // else the declared size, exactly as before. Never a
        // silent pass: svgContentBounds returns null for
        // anything it cannot read.
        const cb = svgContentBounds(frame.svg);
        if (cb) {
          frame.bounds = cb;
        } else {
          const { w, h } = svgNaturalSize(raw);
          frame.bounds = { x: 0, y: 0, w, h };
        }"""
src = src.replace(old, new, 1)
forms.write_text(src, encoding="utf-8")
print("forms.js patched, bytes", len(src.encode()))

# ---- test3.mjs ----
t = test.read_text(encoding="utf-8")
old_imp = "  sanitizeSvg, svgNaturalSize,\n"
assert t.count(old_imp) == 1, "import anchor"
t = t.replace(old_imp, "  sanitizeSvg, svgNaturalSize, svgContentBounds,\n", 1)

old_fx = """    `<svg viewBox="${vb}" xmlns="http://www.w3.org/2000/svg"><rect width="10" height="10" fill="#fff"/></svg>`,"""
assert t.count(old_fx) == 1, "svgFormOf fixture anchor"
new_fx = """    // G1 fixture note: the drawing fills its whole canvas, so
    // the declared-size fit checks below judge the same extent
    // now that fit is measured on the rendered content.
    (() => { const [vx, vy, vw, vh] = vb.split(/\\s+/).map(Number);
      return `<svg viewBox="${vb}" xmlns="http://www.w3.org/2000/svg"><rect x="${vx}" y="${vy}" width="${vw}" height="${vh}" fill="#fff"/></svg>`; })(),"""
t = t.replace(old_fx, new_fx, 1)

anchor2 = "  // per type: renders (compiles), fits, oversize refused\n"
assert t.count(anchor2) == 1, "per-type anchor"
g1 = """  // G1 (EE 1059 design): svg fit is judged on the rendered
  // content's bounds, not on the declared canvas.
  const svgContentFormOf = (vb, inner) => [
    "1.1.1/1.1.1/1.1.1", "name: Content", "",
    "1.1.1/1.1.1/1.1.2", "type: svg",
    `<svg viewBox="${vb}" xmlns="http://www.w3.org/2000/svg">${inner}</svg>`,
  ].join("\\n");
  check("form: G1 a wide canvas with a small central drawing fits at baseline (content bounds, not canvas)",
    (() => { const s = formStanding(svgContentFormOf("0 0 240 360",
        '<rect x="60" y="10" width="120" height="340" fill="#fff"/>'));
      const b = s.parsed.frames[0].bounds;
      return s.parsed.ok && !s.refused && !s.leeway &&
        b.x === 60 && b.w === 120 && b.h === 340 &&
        frameNeed(s.parsed.frames[0]) === 1; })());
  check("form: G1 a narrow canvas with a spilling drawing is judged by its spill",
    (() => { const s = formStanding(svgContentFormOf("0 0 120 360",
        '<rect x="0" y="0" width="200" height="100" fill="#fff"/>'));
      const b = s.parsed.frames[0].bounds;
      return b.w === 200 && b.h === 100 && s.refused &&
        s.fit.frames[0].need > L.boxScaleCeiling; })());
  check("form: G1 an unmeasurable element falls back to the declared size, never a silent pass",
    (() => { const inner = '<rect x="0" y="0" width="10" height="10" fill="#fff"/><use href="#elsewhere"/>';
      const s = formStanding(svgContentFormOf("0 0 240 360", inner));
      const b = s.parsed.frames[0].bounds;
      return svgContentBounds(`<svg viewBox="0 0 240 360">${inner}</svg>`) === null &&
        b.x === 0 && b.y === 0 && b.w === 240 && b.h === 360 && s.refused; })());
"""
t = t.replace(anchor2, g1 + anchor2, 1)
test.write_text(t, encoding="utf-8")
print("test3.mjs patched, bytes", len(t.encode()))
print("PATCH_OK")
