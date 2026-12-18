// ROW10SMTATI (EE 4186): PIN-R10-* — Portal codes (row 10):
// the missing smell->colour (Sm), taste->shape (Ta) and
// TIME (Ti) legs, pre-registered.
// runRow10SmTaTi(gameUrl) reads one tree's game3.js (+ its
// world.js beside it) and returns { pins: [...] }.
// test3.mjs runs it on this tree (every pin must pass) and
// on pristine demo368 (the base this item builds on).
// On demo368 every leg pin (0-4) must FAIL by name and the
// GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow10SmTaTi(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };

  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }

  let P = null;
  const pure = block("// ROW10SMTATI-BEGIN", "// ROW10SMTATI-END");
  if (pure && H) {
    try {
      P = new Function("shapeRecipe", "scentClassForBlock", "SCENT_CLASSES",
        pure + "\nreturn { ROW10_SMTATI, ROW10_TICK_MS, row10PortalScentClass, row10PortalHex, row10PortalShapeFrame, row10PortalTimeFrame, row10PortalRecord };")(
        H.shapeRecipe, W.scentClassForBlock, W.SCENT_CLASSES);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW10SMTATI-BEGIN");
  pin("PIN-R10-0: game3.js carries the ROW10SMTATI block in the carrier region (after ROW9SMTATI-END, before stepGrains — outside the Q4/Q5 blocks); its record names row 10, legs Sm+Ta+Ti, and the portal-code / doCross site",
    !!P && bi > g.indexOf("// ROW9SMTATI-END") && bi < g.indexOf("function stepGrains(now)") &&
      P.ROW10_SMTATI.row === 10 && P.ROW10_SMTATI.legs === "Sm+Ta+Ti" &&
      /portal/i.test(P.ROW10_SMTATI.site) && /doCross/i.test(P.ROW10_SMTATI.site));

  let sm1 = false, smNote = "";
  if (P) {
    const f = P.row10PortalShapeFrame({ block: "STONE", code: 666 });
    sm1 = P.row10PortalScentClass("STONE") === "S-STONE" &&
      P.row10PortalScentClass("STONE") === W.scentClassForBlock("STONE") &&
      P.row10PortalHex("STONE") === W.SCENT_CLASSES["S-STONE"].hex &&
      P.row10PortalScentClass("WATER") === "S-WATER" &&
      P.row10PortalScentClass("NOPE") === null && P.row10PortalScentClass(null) === null &&
      !!f && f.scentClass === "S-STONE" && f.hex === W.SCENT_CLASSES["S-STONE"].hex;
    smNote = `STONE cls ${P.row10PortalScentClass("STONE")} hex ${P.row10PortalHex("STONE")}`;
  }
  pin("PIN-R10-1: the Sm leg is the portal landing's own GROK-1B class: the ground block the code crossing lands on, read at the landing (the Row 119 derivation), resolves through scentClassForBlock — STONE = S-STONE, WATER = S-WATER — and row10PortalHex takes the hex from SCENT_CLASSES itself (state-marked classes refused, no hand hex, no new block-table row); an unknown block resolves null", sm1, smNote);

  let ta1 = false, taNote = "";
  if (P && H) {
    const a = P.row10PortalShapeFrame({ block: "STONE", code: 314 });
    const b = P.row10PortalShapeFrame({ block: "STONE", code: 666 });
    const c = P.row10PortalShapeFrame({ block: "STONE", code: 539 });
    const rec = H.shapeRecipe("credit", { twelfths: 8 });
    ta1 = !!a && !!b && !!c && !!rec &&
      a.digitSum === 8 && a.twelfths === 8 && Math.abs(a.fill - 8 / 12) < 1e-12 &&
      b.digitSum === 18 && b.twelfths === 6 && Math.abs(b.fill - 6 / 12) < 1e-12 && b.code === 666 &&
      c.digitSum === 17 && c.twelfths === 5 && c.code === 539 && b.digitSum !== c.digitSum && b.twelfths !== c.twelfths &&
      b.family === "ANGULAR" && b.family === rec.family && b.primitive === "shield-hex" && b.primitive === rec.primitive &&
      b.verb === "FILL" && b.filledSegments === b.twelfths && b.segments === 12 &&
      P.row10PortalShapeFrame(null) === null && P.row10PortalShapeFrame({}) === null &&
      P.row10PortalShapeFrame({ block: "STONE" }) === null &&
      P.row10PortalShapeFrame({ block: "NOPE", code: 666 }) === null &&
      P.row10PortalShapeFrame({ block: "STONE", code: "x" }) === null;
    taNote = b ? `666 sum ${b.digitSum} tw ${b.twelfths} fam ${b.family}` : "no frame";
  }
  pin("PIN-R10-2: the Ta frame is the portal code's own quantity, purely read, and its shape resolves through the M6 resolver itself: row10PortalShapeFrame({block, code}) keys shapeRecipe('credit', {twelfths}) — family ANGULAR, primitive shield-hex, verb FILL — with twelfths keyed to the code's own digit sum (314 -> 8, 666 -> 18 read on the twelve-segment dial with wrap, ((sum - 1) mod 12) + 1 = 6 twelfths, EE 4734 — the sum uncapped on the frame, and every named code draws its own fill); invalid input resolves null", ta1, taNote);

  let ti1 = false, tiNote = "";
  if (P) {
    const eeOf = (ms) => 4000 + Math.floor(ms / 1000);
    const t = P.row10PortalTimeFrame(1000, 2, 11000, 15000, eeOf);
    const r1 = P.row10PortalRecord(null, 0, null, 5000);
    const r2 = r1 ? P.row10PortalRecord(r1.openedAt, r1.crossings, r1.crossAt, 9000) : null;
    ti1 = P.ROW10_TICK_MS === 8000 && !!t &&
      t.openedEE === 4001 && t.ageS === 14 && t.crossings === 2 &&
      Math.abs(t.phase - 0.5) < 1e-12 && t.nextS === 4 && t.seamMs === 8000 &&
      !!r1 && r1.openedAt === 5000 && r1.crossings === 1 && r1.crossAt === 5000 &&
      !!r2 && r2.openedAt === 5000 && r2.crossings === 2 && r2.crossAt === 9000 &&
      P.row10PortalTimeFrame(0, 1, 0, 100, eeOf) === null &&
      P.row10PortalTimeFrame(5000, 1, 5000, 4000, eeOf) === null &&
      P.row10PortalRecord(null, 0, null, 0) === null;
    tiNote = t ? `age ${t.ageS} phase ${t.phase} ee ${t.openedEE}` : "no time frame";
  }
  pin("PIN-R10-3: the Ti leg is the portal codes' own session record: row10PortalRecord opens the record at the first code crossing and renews it at each later code crossing (openedAt stands, crossings count, crossAt moves); row10PortalTimeFrame reads that record against the live epoch clock — opening EE named, age in seconds, crossing count, and a phase filling across ROW10_TICK_MS 8000 (DERIVED: the portal-kind arrival toast window in doCross) since the last code crossing began; invalid records resolve null", ti1, tiNote);

  pin("PIN-R10-4: the frames are DRAWN on the portal crossing's own HUD surface, never data-only: row10PortalFire (the ROW10-RUNTIME block) fires in doCross on the line after the shipped m4Touch(10) contact line, beside state.lastPortal's own write; row10StepPortal rides animate() beside row9StepFlight and row10RenderPortal draws the ba2-10 glyph and the ba2-10-time line into #topleft (dataset shapeFamily/shapeVerb/primitive/twelfths/scentClass, fill height = the frame's FILL measure, fill wearing the landing class's own accent through scentUiAccent, and the panel's dataset.row10scent naming the class), and the portalShape10 / portalTime10 play hooks expose both frames",
    g.includes("row10PortalFire(target.code, target.kind, performance.now()); // ROW10") &&
      g.includes("function row10PortalFire(code, kind, now)") && g.includes("function row10StepPortal(now)") &&
      g.includes("function row10RenderPortal(frame, time)") &&
      g.includes("ba2-10-glyph") && g.includes("ba2-10-time") && g.includes("row10scent") &&
      g.includes("portalShape10: () => row10PortalShapeLast || null") &&
      g.includes("portalTime10: () => row10PortalTimeLast || null"));

  pin("PIN-R10-G (GUARD): row 10's shipped legs stand as shipped — M4_ROWS[10] still names the doCross keyed-code entry contact (A4, surface), doCross still writes state.lastPortal {code, kind} and sounds the m4Touch(10) contact beside rows 23/119 on that line, and openRift still keys the code's ticks at OPEN through sfx.travelOpen — this row's new legs ride the same crossing in doCross, never a forced or edited shipped seam",
    g.includes('10: { fam: "M4-F2", feature: "Portal codes from CYOA", action: "A4", mat: "surface", force: 0.4, seam: "doCross: the keyed code\'s entry contact (DERIVED)" }') &&
      g.includes("state.lastPortal = { code: target.code, kind: target.kind };") &&
      g.includes("m4Touch(10, { surface: landingSurfaceMaterial() });") &&
      g.includes("if (target.code) sfx.travelOpen(target.code);"));

  return { pins };
}
