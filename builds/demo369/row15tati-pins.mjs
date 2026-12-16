// ROW-15-TATI (EE 3927): PIN-R15-* — the BA-1 proving report's touch
// section ("By hand on the glass", kind provingtouch, row 15): the
// missing taste->shape (Ta) and TIME (Ti) legs, pre-registered.
// runRow15TaTi(gameUrl) reads one tree's game3.js (+ its world.js beside
// it) and returns { pins: [{ id, ok, note }] }. test3.mjs runs it on this
// tree (every pin must pass) and on pristine demo368 (the base). On
// demo368 every leg pin (0-6) must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";
import { restoreTuning } from "./extract3-pins.mjs"; // EXTRACT-3 (EE 4877) named re-pin: the tuning seam restored to the literals it replaced (PIN-EX3-2 proves them equal)

export async function runRow15TaTi(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = restoreTuning("game3.js", readFileSync(gameUrl, "utf8"));
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  const funcBody = (name) => { const i = g.indexOf("function " + name + "("); if (i < 0) return ""; const j = g.indexOf("\n}\n", i); return j < 0 ? "" : g.slice(i, j + 2); };

  // --- Pure block, lifted with the tree's own Q4/M6 region (Row 1 idiom) ---
  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) {
      H = new Function(g.slice(i, j) +
        "; return { shapeRecipe, row15ProvingShapeFrame, row15TouchTimeFrame, ROW15_TATI, ROW15_SEAM_MS };")();
    }
  } catch (err) { H = null; }

  pin("PIN-R15-0: game3.js carries the ROW15TATI block inside the Q4/M6 region; its record names row 15, legs Ta+Ti, kind provingtouch, family FIGURE, verb FILL, and the standing seam is the shipped 20000 ms poll",
    !!H && !!block("// ROW15TATI-BEGIN", "// ROW15TATI-END") &&
      H.ROW15_TATI.row === 15 && H.ROW15_TATI.legs === "Ta+Ti" && H.ROW15_TATI.kind === "provingtouch" &&
      H.ROW15_TATI.family === "FIGURE" && H.ROW15_TATI.verb === "FILL" && H.ROW15_SEAM_MS === 20000 &&
      g.includes("}, 20000); // BA-1 (EE 2972): the proving report re-reads on the standing poll"));

  // --- Ta: the resolver's own figure, FILL keyed to the hand's reach ---
  let ta1 = false, taNote = "";
  if (H) {
    const f = H.row15ProvingShapeFrame({ touchWoke: true, crossings: 3 });
    const fig = H.shapeRecipe("figure", { id: "provingtouch" });
    ta1 = !!f && !!fig && f.family === "FIGURE" && f.family === fig.family && f.primitive === "figure" &&
      f.primitive === fig.primitive && f.archetype === fig.archetype &&
      JSON.stringify(f.proportions) === JSON.stringify(fig.proportions) &&
      f.appendages.join(",") === fig.appendages.join(",") &&
      g.includes('provingtouch: { row: 15, title: "By hand on the glass", accent: "S-METAL", shapeFamily: "FIGURE"');
    taNote = f ? `family ${f.family} archetype ${f.archetype}` : "no frame";
  }
  pin("PIN-R15-1: the Ta frame is the M6 resolver's own figure for this section: shapeRecipe('figure',{id:'provingtouch'}) supplies family FIGURE (the family BA-1's spec names for provingtouch), primitive 'figure', the descriptor's proportions, appendages and archetype — nothing freehand", ta1, taNote);

  let ta2 = false, ta2Note = "";
  if (H) {
    const un = H.row15ProvingShapeFrame({ touchWoke: false, crossings: 9 });
    const w0 = H.row15ProvingShapeFrame({ touchWoke: true, crossings: 0 });
    const w6 = H.row15ProvingShapeFrame({ touchWoke: true, crossings: 6 });
    const w12 = H.row15ProvingShapeFrame({ touchWoke: true, crossings: 12 });
    const w99 = H.row15ProvingShapeFrame({ touchWoke: true, crossings: 99 });
    let mono = true, prev = -1;
    for (let c = 0; c <= 12; c++) {
      const f = H.row15ProvingShapeFrame({ touchWoke: true, crossings: c });
      if (!f || f.fill < prev) { mono = false; break; }
      prev = f.fill;
    }
    ta2 = !!un && un.fill === 0 && un.filledSegments === 0 &&
      !!w0 && w0.fill === 0 && !!w6 && w6.fill === 0.5 && w6.filledSegments === 6 && w6.segments === 12 &&
      !!w12 && w12.fill === 1 && !!w99 && w99.fill === 1 && w99.crossings === 99 &&
      mono && w6.fill === H.shapeRecipe("credit", { twelfths: 6 }).fill &&
      H.row15ProvingShapeFrame(null) === null && H.row15ProvingShapeFrame("touch") === null;
    ta2Note = w6 ? `6 crossings fill ${w6.fill}` : "no frame";
  }
  pin("PIN-R15-2: the verb is FILL, keyed through the credit resolver's twelfths to the row's own subject: an unwoken hand fills nothing (0 even at 9 crossings); once touch has woken, each door crossed this visit fills one twelfth (6 crossings = 6/12 = the resolver's own fill 0.5), twelve or more fill the figure whole, the fill never falls as crossings rise, and garbage input returns null", ta2, ta2Note);

  const taWired =
    funcBody("ba1RenderProving").includes('if (kind === "provingtouch") row15RenderSection(sec, facts);') &&
    funcBody("row15RenderSection").includes('document.createElement("div")') &&
    funcBody("row15RenderSection").includes('g.className = "prov15-glyph";') &&
    funcBody("row15RenderSection").includes("g.dataset.shapeFamily = frame.family;") &&
    funcBody("row15RenderSection").includes("g.dataset.shapeVerb = frame.verb;") &&
    funcBody("row15RenderSection").includes("fillEl.style.height = `${Math.round(frame.fill * 100)}%`;") &&
    funcBody("row15RenderSection").includes("row15ProvingShapeFrame(facts");
  pin("PIN-R15-3: the Ta leg is rendered, not data-only. ba1RenderProving calls row15RenderSection for the provingtouch section; it builds a DOM figure (prov15-glyph) from row15ProvingShapeFrame, stamps the resolver's family and the FILL verb on the element, and sets the fill layer's height from the frame's own fill fraction", taWired);

  // --- Ti: the section's own session record, read on the live EE clock ---
  let ti1 = false, tiNote = "";
  if (H) {
    const T0 = 1796976000000; // an arbitrary visit moment, ms
    const ee = (ms) => W.epochEE(ms);
    const f0 = H.row15TouchTimeFrame(T0, 0, T0, T0, ee);
    const f1 = H.row15TouchTimeFrame(T0, 3, T0 + 40000, T0 + 50000, ee);
    const f2 = H.row15TouchTimeFrame(T0, 3, T0 + 40000, T0 + 61000, ee);
    ti1 = !!f0 && f0.ageS === 0 && f0.phase === 0 && f0.nextS === 20 && f0.openedEE === ee(T0) &&
      !!f1 && f1.ageS === 50 && f1.ticks === 3 && Math.abs(f1.phase - 0.5) < 1e-9 && f1.nextS === 10 &&
      !!f2 && f2.phase === 1 && f2.nextS === 0 &&
      H.row15TouchTimeFrame(null, 0, null, T0, ee) === null &&
      H.row15TouchTimeFrame(T0, 0, T0, T0 - 1, ee) === null;
    tiNote = f1 ? `age ${f1.ageS}s phase ${f1.phase} openedEE ${f1.openedEE}` : "no frame";
  }
  pin("PIN-R15-4: the Ti frame reads the section's own record against the live epoch clock (world.js epochEE): null before the report is opened and for a backwards clock; at the opening the age is 0, the seam phase 0 and the next renewal 20 s out; the age advances with the clock (50 s at +50 s), the phase fills across the 20 s seam (0.5 halfway, clamped at 1), and the renewal count is the record's own", ti1, tiNote);

  // --- Ti on the descriptor: the recipe speaks the record's numbers ---
  let ti2 = false, ti2Note = "";
  try {
    const b6 = g.indexOf("// Q6-BEGIN"), e6 = g.indexOf("// Q6-END");
    const Q6 = b6 >= 0 && e6 > b6 ? new Function(g.slice(b6, e6) + "; return { surfaceRecipe };")() : null;
    if (Q6) {
      const base = { checks: null, touchWoke: true, crossings: 2 };
      const d0 = Q6.surfaceRecipe("provingtouch", base);
      const d1 = Q6.surfaceRecipe("provingtouch", { ...base, touchTime: { openedEE: 3927, ageS: 65, ticks: 3, phase: 0.5, nextS: 10 } });
      ti2 = !!d0 && !!d1 && d0.lines[0] === "The way has not been checked yet this visit." &&
        d1.lines[0] === d0.lines[0] && d1.lines.length === d0.lines.length + 2 &&
        d1.lines.some((l) => l.includes("65") && l.includes("3927")) &&
        d1.lines.some((l) => l.includes("3 times") && l.includes("10 seconds")) &&
        !d0.lines.some((l) => l.includes("renewed this section"));
      ti2Note = d1 ? d1.lines.slice(-2).join(" | ") : "no descriptor";
    }
  } catch (err) { ti2 = false; }
  pin("PIN-R15-5: the descriptor speaks the section's own time: with a touchTime record the provingtouch lines gain exactly the age/epoch line (65 seconds, epoch 3927) and the renewal line (renewed 3 times, next in 10 seconds), the honest-empty first line stands unchanged (no outside check is claimed), and without the record no such lines appear", ti2, ti2Note);

  const tiWired =
    funcBody("ba1ProvingFacts").includes("ba1TouchNoteOpen(now15);") &&
    funcBody("ba1ProvingFacts").includes("touchTime: ba1TouchTime(now15)") &&
    funcBody("ba1PollProving").includes("ba1TouchRenew(Date.now());") &&
    funcBody("ba1TouchRenew").includes("ba1TouchSeams = (Number.isFinite(ba1TouchSeams) ? ba1TouchSeams : 0) + 1;") &&
    funcBody("row15RenderSection").includes('bar.className = "ba1phase";') &&
    funcBody("row15RenderSection").includes("bar.style.width = `${Math.round(tt.phase * 100)}%`;");
  pin("PIN-R15-6: the Ti leg is wired to play. ba1ProvingFacts notes the first opening and reads the record into the provingtouch facts (touchTime); the standing poll's ba1PollProving renews the record (ba1TouchRenew: one tick per poll) before it re-reads the report; row15RenderSection draws the seam-phase bar at the record's own phase width", tiWired);

  // --- GUARD: the section's shipped legs stand as shipped ---
  pin("PIN-R15-G (GUARD): row 15's shipped legs stand as shipped — ba1CheckRecord still answers null for this way (restated behaviourally at EE 4193: only the door's way keeps a record), the provingtouch spec line stands verbatim (S-METAL, FIGURE, ui/open, M2/A8/0.3), the So/To seam still sounds uiSound + the M2 impact at the menu-proving opening, the Sm border still rides scentUiAccent at the render, and dataset.family still carries the family as data beside the new glyph",
    ((src) => { try { const f = new Function("row62DoorCheckRecord", src + "\nreturn ba1CheckRecord;")(() => ({ passed: 1 })); return f("touch") === null; } catch (e) { return false; } })((() => { const i = g.indexOf("function ba1CheckRecord(system)"); return i < 0 ? "" : g.slice(i, g.indexOf("\n", i)); })()) && // ROW62 (EE 4193): restated behaviourally -- this way still answers null; only the door's way keeps a record now
      g.includes('provingtouch: { row: 15, title: "By hand on the glass", accent: "S-METAL", shapeFamily: "FIGURE",') &&
      g.includes('sound: { family: "ui", arg: "open" }, touch: { material: "M2", action: "A8", force: 0.3 } },') &&
      funcBody("ba1ProvingChannels").includes("sfx.uiSound(s.arg)") &&
      funcBody("ba1ProvingChannels").includes("sfx.impactSound(ba1TouchMaterial(t.material), t.action, t.force)") &&
      funcBody("ba1RenderProving").includes("sec.style.borderLeft = `3px solid ${accent}`;") &&
      funcBody("ba1RenderProving").includes("sec.dataset.family = desc.shapeFamily;") &&
      g.includes('$("menu-proving").addEventListener("click"'));

  return { pins };
}
