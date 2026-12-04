// ---------- the board fold (F-GAME-139, EE 2296) ---------------------------
// Will (EE 2247 playtest): the board panel is "too busy" — thirteen
// sections stacked as one wall of running text. The board's answer
// is structure: six groups (below, in standing order), of which the
// first is the fox's own state and never folds, and the other five
// present as a header line plus a one-line summary until opened.
//
// This file is the pure half, the way fkeys.js / textscale.js are
// pure: no DOM, no globals beyond its own constants, so tests drive
// it directly. game3.js glue owns the DOM class flips; page3.html
// carries the sections themselves, and the unit suite pins the
// table and the markup against each other so they cannot drift.
//
// fold: "" (never folds — G0), "bfold" (folded by default on every
// surface), "bfold-phone" (folded by default only under the phone /
// coarse-pointer media blocks; open by default on desktop).

export const BOARD_GROUPS = [
  { key: "state", section: null, header: "Your state", fold: "" },
  { key: "scores", section: "bsec-scores", header: "Scores", fold: "bfold-phone" },
  { key: "purse", section: "bsec-purse", header: "Your purse & the written record", fold: "bfold" },
  { key: "carry", section: "bsec-carry", header: "What you carry & the ladder", fold: "bfold" },
  { key: "road", section: "bsec-road", header: "The road ahead & the solver", fold: "bfold" },
  { key: "form", section: "bsec-form", header: "Your form, tellings & saving", fold: "bfold" },
];

// The one fold transition: open becomes closed, closed becomes open.
export function nextFold(open) { return !open; }
