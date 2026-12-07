// ---------- the text scale (F-GAME-138, EE 2289) ---------------------------
// Will (EE 2247 playtest): "font is too small - make text 40% larger".
// One factor, stated once per surface kind: in CSS the --nf-text token
// on :root carries it (every font-size declaration in page3.html and
// lite.html is calc(<base>px * var(--nf-text))); here the same factor
// serves the canvas surfaces (the status-board texture and the
// nameplates in game3.js), which CSS cannot reach.
//
// This file is the pure half, the way fkeys.js is pure: no DOM, no
// globals beyond its own constants, so tests drive it directly.
//
// The factor composes with SETTINGS.uiScale (F6/F7) multiplicatively
// and underneath it: uiScale zooms only the six .hudscale clusters, on
// top of the grown base; panels are not .hudscale, so for them the
// effective factor is exactly TEXT_SCALE at every uiScale step. At the
// default uiScale of 1 the played surface is exactly x1.40 everywhere.

export const TEXT_SCALE = 1.4;

// The scaled size for a base size. The multiplication is cleaned at
// 1e10 so binary representation error never leaks into a size
// (34 * 1.4 is 47.599999999999994 in doubles; the authored size is
// 47.6). This is not rounding of authored values: every base in the
// tree is a multiple of 0.5px, so every product is exact at one
// decimal place, far inside the cleaning grid.
export function textPx(base) {
  return Math.round(base * TEXT_SCALE * 1e10) / 1e10;
}

// A canvas font string at the scaled size: canvasFont(700, 34,
// "sans-serif") is "700 47.6px sans-serif". An empty weight yields the
// plain form: canvasFont("", 24, "sans-serif") is "33.6px sans-serif".
export function canvasFont(weight, base, family) {
  const w = weight === "" || weight === null || weight === undefined ? "" : String(weight) + " ";
  return w + textPx(base) + "px " + family;
}

// The effective rendered size of a base size on a surface: on a
// .hudscale cluster the player's uiScale zoom applies on top of the
// grown base; on a panel surface there is no zoom, so callers pass
// the default 1 and the effective size is textPx(base) exactly.
export function effectiveTextPx(base, uiScale = 1) {
  return Math.round(textPx(base) * uiScale * 1e10) / 1e10;
}
