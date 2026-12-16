// ROW77SOTOSMTA (EE 4745): PIN-R77-* — F-GAME-114 guardian never
// enters the wall (row 77): the wall-stop's own sound (So), touch
// (To), scent (Sm) and shape (Ta), pre-registered. runRow77(gameUrl)
// reads one tree's game3.js (+ world.js) and returns { pins }. On
// pristine demo368 every leg pin (0-4) must FAIL by name and the
// GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow77(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  let H = null, Q2 = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES"), j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }
  try {
    const q = block("// Q2-IMPACT-BEGIN", "// Q2-IMPACT-END");
    if (q) Q2 = new Function("whistleNoteHz", "WHISTLE_SEMITONES", "WHISTLE_BASE_HZ", q + "; return { materialForBlockName, IMPACT_ACTIONS, M4_ROWS: typeof M4_ROWS !== 'undefined' ? M4_ROWS : null, m4Resolve: typeof m4Resolve === 'function' ? m4Resolve : null };")(() => 440, [0], 440);
  } catch (err) { Q2 = null; }
  let P = null;
  const pure = block("// ROW77SOTOSMTA-BEGIN", "// ROW77SOTOSMTA-END");
  if (pure && H && Q2) {
    try {
      P = new Function("shapeRecipe", "scentClassForBlock", "SCENT_CLASSES", "materialForBlockName",
        pure + "\nreturn { ROW77_SOTOSMTA, ROW77_PROBE_CELLS, ROW77_WALL_BLOCK, ROW77_HOLD, ROW77_STAGES, ROW77_MARK_MS, row77ProbeDir, row77StopEdge, row77StopFrame };")(
        H.shapeRecipe, W.scentClassForBlock, W.SCENT_CLASSES, Q2.materialForBlockName);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW77SOTOSMTA-BEGIN");
  pin("PIN-R77-0: game3.js carries the ROW77SOTOSMTA block in the carrier region (after ROW75SOTOSMTATI-END, before stepGrains); its record names row 77, legs So+To+Sm+Ta, and the _guardianBodyClearAt wall-stop site",
    !!P && bi > g.indexOf("// ROW75SOTOSMTATI-END") && bi < g.indexOf("function stepGrains(now)") &&
      P.ROW77_SOTOSMTA.row === 77 && P.ROW77_SOTOSMTA.legs === "So+To+Sm+Ta" && /_guardianBodyClearAt/.test(P.ROW77_SOTOSMTA.site));

  let ev = false, evNote = "";
  if (P) {
    const d = P.row77ProbeDir(10, 10, 13, 14), nearby = P.row77ProbeDir(10, 10, 10.5, 10.5);
    ev = P.ROW77_PROBE_CELLS === 0.2 && !!d && Math.abs(d.ux - 0.6) < 1e-12 && Math.abs(d.uy - 0.8) < 1e-12 && nearby === null &&
      P.row77StopEdge(false, true) === true && P.row77StopEdge(true, true) === false && P.row77StopEdge(true, false) === false && P.row77StopEdge(false, false) === false &&
      /sweptClear|Math\.ceil\(d \/ 0\.2\)/.test(readFileSync(new URL("./world.js", gameUrl), "utf8"));
    evNote = JSON.stringify(d);
  }
  pin("PIN-R77-1: the stop is the world's own wall test, read: row77ProbeDir points the probe at the quarry (none when on top of it), one sweep sample of 0.2 cells (the move pass's own sample), and row77StopEdge fires only on the false->true edge of 'clear here, refused at the next sample'", ev, evNote);

  let tosm = false, tNote = "";
  if (P && Q2) {
    const rec = Q2.M4_ROWS && Q2.M4_ROWS["77"];
    const r = Q2.m4Resolve ? Q2.m4Resolve(77, { block: "BRICK" }) : null;
    const f = P.row77StopFrame("BRICK", 1), fs = P.row77StopFrame("STONE", 1), fd = P.row77StopFrame(null, 1);
    tosm = !!rec && rec.seam && rec.action === "A3" && rec.mat === "block" && rec.force === 0.5 &&
      !!r && r.material === "M3" && r.material === Q2.materialForBlockName("BRICK") && r.action === "A3" &&
      P.ROW77_HOLD.action === "A10" && Q2.IMPACT_ACTIONS.A10.name === "hold" && P.ROW77_HOLD.force === 0.3 &&
      !!f && f.scentClass === "S-STONE" && f.scentClass === W.scentClassForBlock("BRICK") && f.hex === W.SCENT_CLASSES["S-STONE"].hex && f.material === "M3" &&
      !!fs && fs.scentClass === W.scentClassForBlock("STONE") && !!fd && fd.block === "BRICK" && P.ROW77_WALL_BLOCK === "BRICK";
    tNote = r ? `${r.material}/${r.action} ${f && f.scentClass}` : "unseamed";
  }
  pin("PIN-R77-2: To + So + Sm are the stopping wall's own: M4_ROWS[77] seamed A3 / mat 'block' / 0.5, so m4Resolve(77, {block: 'BRICK'}) plays M3 stone; the wall's hold is A10 at 0.3 on the same material; the class is scentClassForBlock(block) — BRICK = S-STONE, hex from SCENT_CLASSES; past the interior span the perimeter wall, BRICK", tosm, tNote);

  let ta = false, taNote = "";
  if (P && H) {
    const rec = H.shapeRecipe("block");
    const f1 = P.row77StopFrame("BRICK", 1), f6 = P.row77StopFrame("BRICK", 6), f20 = P.row77StopFrame("BRICK", 20);
    ta = P.ROW77_STAGES === 12 && P.ROW77_MARK_MS === 1500 && !!rec && !!f1 && !!f6 && !!f20 &&
      f1.twelfths === 1 && f6.twelfths === 6 && Math.abs(f6.fill - 0.5) < 1e-12 && f20.twelfths === 12 && f20.fill === 1 && f20.stops === 20 &&
      f6.verb === "FILL" && f6.family === "ANGULAR" && f6.family === rec.family && f6.primitive === "cube" &&
      P.row77StopFrame("BRICK", -1) === null && P.row77StopFrame("BRICK", "x") === null;
    taNote = `tw ${[f1, f6, f20].map((x) => x && x.twelfths)}`;
  }
  pin("PIN-R77-3: the Ta frame is the stop's own measure: shapeRecipe('block') (ANGULAR / cube), verb FILL (the wall stands whole), one twelfth per stop this visit, full at twelve; invalid counts resolve null", ta, taNote);

  pin("PIN-R77-4: the legs are WIRED at the stop and DRAWN at the wall, never data-only: row77StepWall rides animate() beside row69StepForm, probes through sub._guardianBodyClearAt for the chasing guardian, and on the edge sounds m4Touch(77, {block}) and row77WallHold (sfx.impactSound, counted r77WallHolds) and stands the row77 stop mark — a sprite on the wall face between his body and the wall, filled in the block class's accent through scentUiAccent — for ROW77_MARK_MS; the wallStop77 / wallStops77 hooks expose the frame",
    /row69StepForm\(now\);[^\n]*\n  row77StepWall\(now\); \/\/ ROW77/.test(g) &&
      g.includes("sub._guardianBodyClearAt(g, px, py) && !sub._guardianBodyClearAt(g, qx, qy)") &&
      g.includes("  m4Touch(77, { block });\n  row77WallHold(block);") &&
      g.includes("sfx.stats.r77WallHolds = (sfx.stats.r77WallHolds || 0) + 1;") &&
      g.includes("scene.add(row77Mark);") && g.includes("row77MarkUntil = now + ROW77_MARK_MS;") &&
      g.includes("wallStop77: () => row77StopLast || null"));

  pin("PIN-R77-G (GUARD): row 77's shipped legs stand — world.js still holds the guardian body half-extent at 0.8 and the swept body-clear test refuses a guardian step that enters Hall geometry (_guardianBodyClearAt), and the Hall's walls and pillars are still BRICK",
    W.GUARDIAN_BODY_HALF_BLOCKS === 0.8 &&
      readFileSync(new URL("./world.js", gameUrl), "utf8").includes("_guardianBodyClearAt(m, px, py) {") &&
      readFileSync(new URL("./world.js", gameUrl), "utf8").includes("if (y > D.floorY && y <= D.ceilY + 1) return BLOCK.BRICK; // hall walls"));

  return { pins };
}
