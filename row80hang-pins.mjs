// ROW80 (audit follow-up): PIN-R80-* — the Bouncer bounce arc's own
// sound and touch at the hang, distinct from the chirp (row 83).
// runRow80Hang(gameUrl) reads one tree's game3.js and returns { pins }.
import { readFileSync } from "node:fs";

export async function runRow80Hang(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const i = g.indexOf("// ROW80-BEGIN");
  const j = g.indexOf("// ROW80-END");
  const pure = i >= 0 && j > i ? g.slice(i, j) : "";
  let P = null;
  if (pure) {
    try {
      P = new Function(pure + "\nreturn { ROW80_HANG, ROW80_SO, row80HangEdge };")();
    } catch (err) { P = null; }
  }
  const syncAt = g.indexOf("function syncBouncer(");
  const sync = syncAt >= 0 ? g.slice(syncAt, g.indexOf("\n}\n", syncAt)) : "";

  pin("PIN-R80-0: game3.js carries the ROW80 hang block and M4_ROWS[80] names the hang seam, action A5, the bouncer's own kind",
    !!P && P.ROW80_HANG.row === 80 && P.ROW80_HANG.legs === "So+To" &&
      /80:\s*\{[^}]*action:\s*"A5"[^}]*mat:\s*"kind"[\s\S]{0,220}hang edge/.test(g));

  pin("PIN-R80-1: the hang is the rising edge only — a held hang does not re-fire, and a fall does not fire",
    !!P && P.row80HangEdge(false, true) === true && P.row80HangEdge(undefined, true) === true &&
      P.row80HangEdge(true, true) === false && P.row80HangEdge(true, false) === false &&
      P.row80HangEdge(false, false) === false);

  pin("PIN-R80-2: the So leg is the held material hum (A10), not the spring twang, and row80HangFire plays that recipe then records m5Seam(80, \"own\")",
    !!P && P.ROW80_SO.action === "A10" && P.ROW80_SO.force > 0 && P.ROW80_SO.force < 0.5 &&
      /impactSound\(sound\.material,\s*sound\.action,\s*sound\.force/.test(pure) &&
      /m5Seam\(80,\s*"own"\)/.test(pure) && !/bouncerSpring\(/.test(pure));

  pin("PIN-R80-3: the To leg is m4Touch(80) at the hang, and syncBouncer calls row80HangFire on the arc it just read",
    /m4Touch\(80,\s*\{\s*kind:\s*"bouncer"/.test(pure) &&
      /row80HangFire\(m,\s*arc\)/.test(sync));

  pin("PIN-R80-G: the chirp is untouched — syncBouncer still sounds sfx.bouncerSpring and still calls m4Touch(83) on the spring-due gate",
    /sfx\.bouncerSpring\(\)/.test(sync) && /m4Touch\(83,\s*\{\s*kind:\s*"bouncer"\s*\}\)/.test(sync));

  return { pins };
}
