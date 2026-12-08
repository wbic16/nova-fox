// PREP-LEGS (EE 3274): PIN-PREP-ROW47-* — pre-registered for the serial landing lane.
// runPrepLegs(gameUrl) reads one tree's game3.js and returns { pins: [{ id, ok, note }] }.
// On pristine demo345 every pin below must FAIL; on this tree every pin must PASS.
import { readFileSync } from "node:fs";

export async function runPrepLegs(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note });
  const g = readFileSync(gameUrl, "utf8");
  pin("PIN-PREP-47-1: all four giver sites carry the floater", g.split('coinFloater(giver.name, candLegsSm(47, scentSurfaceClass("collectible")))').length - 1 === 4);
  pin("PIN-PREP-47-2: the record comment count is 4", g.split("PREP-LEGS (EE 3274, row 47 Sm)").length - 1 === 4);

  return { pins };
}
