// ---------- the menu fold (F-GAME-140, EE 2306) ---------------------------
// Will (EE 2247 playtest): the menu button row is "too busy" — eleven
// ghost buttons presented at once in the #bottomright HUD row. The
// row's answer is the touch dock's own shape: the four world doors
// stand (menu, board, realms, Joy), a "more" expander keeps the rest,
// and the seven folded verbs are one click away, in their standing
// order. On a phone nothing changes: F-GAME-130's hide rule already
// collapses the row to the menu button alone, and this fold adds no
// rule to any phone, coarse, or short-height block.
//
// This file is the pure half, the way fkeys.js / textscale.js /
// boardfold.js are pure: no DOM, no globals beyond its own constants,
// so tests drive it directly. game3.js glue owns the DOM class flip;
// page3.html carries the buttons themselves, and the unit suite pins
// the tables and the markup against each other so they cannot drift.

export const MENU_PRIMARY = ["btn-menu", "btn-board", "btn-realms", "btn-guide"];

export const MENU_MORE = ["btn-dial", "btn-keys", "btn-sound", "btn-extras", "btn-log", "btn-console", "btn-speedrun"];

// The one fold transition: open becomes closed, closed becomes open.
export function nextMenuFold(open) { return !open; }
