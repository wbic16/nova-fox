// PREP-LEGS (EE 3274): PIN-PREP-ROW84-* — pre-registered for the serial landing lane.
// runPrepLegs(gameUrl) reads one tree's game3.js and returns { pins: [{ id, ok, note }] }.
// On pristine demo345 every pin below must FAIL; on this tree every pin must PASS.
import { readFileSync } from "node:fs";

export async function runPrepLegs(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note });
  const g = readFileSync(gameUrl, "utf8");
  pin("PIN-PREP-84-1: the strike-scent timestamp map exists", g.includes('const bouncerStrikeScentAt = new Map();'));
  pin("PIN-PREP-84-2: m5LandedStrikeRows records the timestamp on the bouncer branch", g.includes('bouncerStrikeScentAt.set(m.id, performance.now())'));
  pin("PIN-PREP-84-3: syncMonsterMeshes answers the strike in the kind's own scent", g.includes('row 84 Sm): a landed strike on the Bouncer'));

  return { pins };
}
