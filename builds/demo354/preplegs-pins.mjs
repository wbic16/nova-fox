// PREP-LEGS (EE 3274): PIN-PREP-ROW96-* — pre-registered for the serial landing lane.
// runPrepLegs(gameUrl) reads one tree's game3.js and returns { pins: [{ id, ok, note }] }.
// On pristine demo345 every pin below must FAIL; on this tree every pin must PASS.
import { readFileSync } from "node:fs";

export async function runPrepLegs(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note });
  const g = readFileSync(gameUrl, "utf8");
  pin("PIN-PREP-96-1", g.includes("const smalloneDodgeScentAt = new Map();"));
  pin("PIN-PREP-96-2: both dodge popups wear the shipped-table hex and no bare literal remains", g.split('scentColorFor("smallone")').length - 1 >= 2 && !g.includes('damagePopup(SMALLONE_DODGE_POPUP, "#d8f4ff")'));
  pin("PIN-PREP-96-3", g.includes("row 96 Sm): the Scatter is answered in his"));

  return { pins };
}
