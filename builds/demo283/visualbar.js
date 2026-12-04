// ---------- the visual bar: the standing played check (F-GAME-63) ----------
// Will (EE 1440, F-GAME-63): "graphics are aged for 2027
// standards". The fixture's bar is a played judgment — in Will's
// played judgment on a shipping build, the game's visuals read
// as current for 2027, not aged — and Graphics #7 (EE 2376) gives
// that bar a standing per-ship check instead of a one-off
// verdict: every consumer ship report carries one VISUAL-BAR
// line, rendered here, from a played record over the six
// surfaces below. This file is the record machinery only: the
// checklist, the verdict vocabulary, completeness, and the line.
// It renders nothing, judges nothing, and — by construction —
// can never close the fixture: visualBarOutcome reports
// closesFixture false for every record, and closure stays a
// coordinator act on Will's own played verdict.
//
// Screenshots are not an accepted evidence class. A record whose
// entries carry an evidence field other than "played" is
// incomplete here, mechanically — a producer-medium capture does
// not become a played verdict by being filed as one. (The
// F-GAME-125 CDP leg was re-based off captured images in the
// same item, onto probe-surface state reads.)
//
// Pure, in the feedback.js / shiplog.js idiom: no DOM, no
// storage, no clock, no network — tests drive it directly, and
// build3.py inlines it so the checklist's definition of record
// travels with the build it judges. The checklist and the
// vocabulary live under short internal names; the exported
// names below are the public form the suite and the build pin.

const BAR_SURFACES = ["light", "atmosphere", "sky", "ground", "frames", "surface"];
const BAR_VERDICTS = ["current", "aged", "not-seen"];

export const VISUAL_BAR_SURFACES = BAR_SURFACES;
export const VISUAL_BAR_VERDICTS = BAR_VERDICTS;

// One surface's verdict and evidence class, whichever shape the
// entry carries: a bare verdict string ("current"), or a record
// ({ verdict, evidence }). Anything else reads as no verdict.
function visualBarEntry(entry) {
  if (typeof entry === "string") return { verdict: entry, evidence: undefined };
  if (entry && typeof entry === "object") {
    return { verdict: entry.verdict, evidence: entry.evidence };
  }
  return { verdict: undefined, evidence: undefined };
}

// A record is complete only when the played pass really walked
// the whole bar: well-formed, a positive-integer ship epoch, a
// named player, every surface verdicted in the vocabulary, no
// surface not-seen, and no evidence class other than "played"
// anywhere on the record. Anything less renders as not-run.
export function visualBarComplete(record) {
  if (!record || typeof record !== "object") return false;
  if (!Number.isInteger(record.shipEE) || record.shipEE <= 0) return false;
  if (typeof record.playedBy !== "string" || record.playedBy.length === 0) return false;
  if (record.evidence !== undefined && record.evidence !== "played") return false;
  const surfaces = record.surfaces;
  if (!surfaces || typeof surfaces !== "object") return false;
  for (const name of BAR_SURFACES) {
    if (!(name in surfaces)) return false;
    const { verdict, evidence } = visualBarEntry(surfaces[name]);
    if (!BAR_VERDICTS.includes(verdict)) return false;
    if (verdict === "not-seen") return false;
    if (evidence !== undefined && evidence !== "played") return false;
  }
  return true;
}

// The summary a ship report may carry. closesFixture is false
// for every record, complete or not: this machinery supports
// the fixture's evidence, it never satisfies it — F-GAME-63
// closes only on Will's played verdict, recorded by the
// coordinator, never by a checklist promoting itself.
export function visualBarOutcome(record) {
  const complete = visualBarComplete(record);
  const agedSurfaces = [];
  if (complete) {
    for (const name of BAR_SURFACES) {
      if (visualBarEntry(record.surfaces[name]).verdict === "aged") {
        agedSurfaces.push(name);
      }
    }
  }
  return { complete, agedSurfaces, closesFixture: false };
}

// The one line a consumer ship report carries for the bar,
// exactly one of three forms: the not-run form (no record, or
// an incomplete one — never a partial verdict line), the played
// form with every surface current, or the played form naming
// the aged surfaces in the headline, never averaged away.
export function visualBarLine(record, shipEE) {
  const ee = Number.isInteger(shipEE) ? shipEE
    : record && Number.isInteger(record.shipEE) ? record.shipEE : 0;
  if (!visualBarComplete(record)) {
    return `VISUAL-BAR: not-run (EE ${ee}) — no complete played visual-bar record for this ship; graphics claim UNVERIFIED`;
  }
  const outcome = visualBarOutcome(record);
  if (outcome.agedSurfaces.length > 0) {
    return `VISUAL-BAR: played (EE ${ee}) — AGED on: ${outcome.agedSurfaces.join(", ")}; played by ${record.playedBy}`;
  }
  return `VISUAL-BAR: played (EE ${ee}) — all six surfaces read current; played by ${record.playedBy}`;
}
