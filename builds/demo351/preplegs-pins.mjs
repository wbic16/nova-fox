// PREP-LEGS (EE 3274): PIN-PREP-ROW12-* — pre-registered for the serial landing lane.
// runPrepLegs(gameUrl) reads one tree's game3.js and returns { pins: [{ id, ok, note }] }.
// On pristine demo345 every pin below must FAIL; on this tree every pin must PASS.
import { readFileSync } from "node:fs";

export async function runPrepLegs(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note });
  const g = readFileSync(gameUrl, "utf8");
  pin("PIN-PREP-12-1: game3.js carries collectBobPhase, the per-character phase helper", g.includes('function collectBobPhase(id)'));
  pin("PIN-PREP-12-2: syncCollectMeshes applies the breath bob to the standing figure's height", g.includes('mesh.position.y += Math.sin(performance.now() / 1400 + collectBobPhase(p.id)) * 0.035;'));
  pin("PIN-PREP-12-3: the row 12 Ti record comment sits at the site", g.includes('PREP-LEGS (EE 3274, row 12 Ti): the standing figures breathe'));

  return { pins };
}
