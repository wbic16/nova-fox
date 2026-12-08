// PREP-LEGS (EE 3274): PIN-PREP-ROW64-* — pre-registered for the serial landing lane.
// runPrepLegs(gameUrl) reads one tree's game3.js and returns { pins: [{ id, ok, note }] }.
// On pristine demo345 every pin below must FAIL; on this tree every pin must PASS.
import { readFileSync } from "node:fs";

export async function runPrepLegs(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note });
  const g = readFileSync(gameUrl, "utf8");
  pin("PIN-PREP-64-1: the BA-3 verb-mark table exists, reusing the BA-2 glyphs", g.includes('const BA3_VERB_MARK = { FILL:'));
  pin("PIN-PREP-64-2: the panel host carries a #sandwork-verb element", g.includes('verb.id = "sandwork-verb";'));
  pin("PIN-PREP-64-3: ba3RenderSandWork renders the glyph at every render", g.includes('verbEl.textContent = desc.shapeVerb ? (BA3_VERB_MARK[desc.shapeVerb] || "") : "";'));

  return { pins };
}
