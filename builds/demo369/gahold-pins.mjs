// GAHOLD (EE 5426) -- pins PIN-GH-* for the G-again Correction toast hold.
// Lumora's HOLD on head abeaed9 (EE 5425, QC-HANDOFF-SHELLY-LUMORA v1.2,
// Shelly amendment 1): the G-again toast-hold claim carried fail-on-base
// (Jenkins builds #8/#12 fail, #26 pass) but no targeted mutant. These
// pins are the named check: they drive the tree's real toast() with a
// fake #comms element -- Correction first, then the ordinary guide toast
// that overwrote it in the wild ("It is done.") -- and assert the
// Correction is still the text a reader meets.
//   PIN-GH-1  hold: an ordinary toast never overwrites a held Correction.
//   PIN-GH-2  replace: a fresh Correction supersedes a held Correction.
//   PIN-GH-G  guard (baseline-invariant): a critical beat supersedes the
//               hold on both trees (the hold is a refusal, not a freeze).
// The spans below are written HERE, never read from the tree under test;
// the tree supplies only its real prose/toast bodies.
import { readFileSync } from "node:fs";

function loadToast(g) {
  const a = g.indexOf("function proseDeferToast");
  const b = g.indexOf("function realmName");
  if (a < 0 || b < 0 || b < a) return null;
  const prelude = `
    const el = { textContent: "", style: {} };
    function $(id) { return el; }
    const BEAT_LINES = {};
  `;
  try {
    return new Function(prelude + g.slice(a, b) + "\nreturn { toast, el };")();
  } catch { return null; }
}

const CORR1 = "Correction \u2014 the down you just left is restored. That was the same shift, undone; the day's shift is spent.";
const CORR2 = "Correction \u2014 a second shift refused; the day's shift is spent.";
const GUIDE = "It is done.";
const CRITICAL = "The telling door. It opens only for the one who was told.";

export async function runGaHold(gameUrl) {
  let g = "";
  try { g = readFileSync(gameUrl, "utf8"); } catch { g = ""; }
  const pins = [];
  const P = (id, ok, note) => pins.push({ id, ok: !!ok, note: note || "" });

  {
    let ok = false, note = "toast code absent";
    const T = loadToast(g);
    if (T) {
      T.toast(CORR1, 6000);
      T.toast(GUIDE, 4000);
      ok = T.el.textContent === CORR1;
      note = "comms after guide toast: " + JSON.stringify(T.el.textContent.slice(0, 40));
    }
    P("PIN-GH-1: a held Correction toast is still present when an ordinary guide toast lands after it", ok, note);
  }
  {
    let ok = false, note = "toast code absent";
    const T = loadToast(g);
    if (T) {
      T.toast(CORR1, 6000);
      T.toast(GUIDE, 4000);
      T.toast(CORR2, 6000);
      ok = T.el.textContent === CORR2;
      note = "comms after fresh Correction: " + JSON.stringify(T.el.textContent.slice(0, 40));
    }
    P("PIN-GH-2: a fresh Correction supersedes a held Correction", ok, note);
  }
  {
    let ok = false, note = "toast code absent";
    const T = loadToast(g);
    if (T) {
      T.toast(CORR1, 6000);
      T.toast(CRITICAL, 6500);
      ok = T.el.textContent === CRITICAL;
      note = "comms after critical beat: " + JSON.stringify(T.el.textContent.slice(0, 40));
    }
    P("PIN-GH-G: a critical beat supersedes the hold (guard, baseline-invariant)", ok, note);
  }
  return { pins };
}
