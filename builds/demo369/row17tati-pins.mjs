// ROW-17-TATI (EE 3933): PIN-R17-* — the BA-1 proving report's ladder
// section ("The ladder and the purse", kind provingladder, row 17): the
// missing taste->shape (Ta) and TIME (Ti) legs, pre-registered.
// runRow17TaTi(gameUrl) reads one tree's game3.js (+ its world.js beside
// it) and returns { pins: [{ id, ok, note }] }. test3.mjs runs it on this
// tree (every pin must pass) and on pristine demo368 (the base). On
// demo368 every leg pin (0-6) must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";
import { restoreTuning } from "./extract3-pins.mjs"; // EXTRACT-3 (EE 4877) named re-pin: the tuning seam restored to the literals it replaced (PIN-EX3-2 proves them equal)

export async function runRow17TaTi(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = restoreTuning("game3.js", readFileSync(gameUrl, "utf8"));
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  const funcBody = (name) => { const i = g.indexOf("function " + name + "("); if (i < 0) return ""; const j = g.indexOf("\n}\n", i); return j < 0 ? "" : g.slice(i, j + 2); };

  // --- Pure block, lifted with the tree's own Q4/M6 region (Row 15 idiom) ---
  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) {
      H = new Function(g.slice(i, j) +
        "; return { shapeRecipe, row17LadderShapeFrame, row17LadderTimeFrame, ROW17_TATI, ROW17_SEAM_MS };")();
    }
  } catch (err) { H = null; }

  pin("PIN-R17-0: game3.js carries the ROW17TATI block inside the Q4/M6 region; its record names row 17, legs Ta+Ti, kind provingladder, family ANGULAR, verb FILL, and the standing seam is the shipped 20000 ms poll",
    !!H && !!block("// ROW17TATI-BEGIN", "// ROW17TATI-END") &&
      H.ROW17_TATI.row === 17 && H.ROW17_TATI.legs === "Ta+Ti" && H.ROW17_TATI.kind === "provingladder" &&
      H.ROW17_TATI.family === "ANGULAR" && H.ROW17_TATI.verb === "FILL" && H.ROW17_SEAM_MS === 20000 &&
      g.includes("}, 20000); // BA-1 (EE 2972): the proving report re-reads on the standing poll"));

  // --- Ta: the resolver's own ANGULAR shape, FILL keyed to the ladder climbed ---
  let ta1 = false, taNote = "";
  if (H) {
    const f = H.row17LadderShapeFrame({ rungs: 21, rungsTotal: 42, ladderSpent: 300 });
    const cred = H.shapeRecipe("credit", { twelfths: 6 });
    ta1 = !!f && !!cred && f.family === "ANGULAR" && f.family === cred.family && f.primitive === "shield-hex" &&
      f.primitive === cred.primitive &&
      JSON.stringify(f.proportions) === JSON.stringify(cred.proportions) &&
      f.appendages.join(",") === cred.appendages.join(",") &&
      g.includes('provingladder: { row: 17, title: "The ladder and the purse", accent: "S-METAL", shapeFamily: "ANGULAR",');
    taNote = f ? `family ${f.family} primitive ${f.primitive}` : "no frame";
  }
  pin("PIN-R17-1: the Ta frame is the M6 resolver's own ANGULAR shape for this section: shapeRecipe('credit',{twelfths}) supplies family ANGULAR (the family BA-1's spec names for provingladder), primitive 'shield-hex', the descriptor's proportions and facet-ring appendage — nothing freehand", ta1, taNote);

  let ta2 = false, ta2Note = "";
  if (H) {
    const un = H.row17LadderShapeFrame({ rungs: 0, rungsTotal: 42, ladderSpent: 500 });
    const w0 = H.row17LadderShapeFrame({ rungs: 0, rungsTotal: 42, ladderSpent: 0 });
    const w21 = H.row17LadderShapeFrame({ rungs: 21, rungsTotal: 42, ladderSpent: 300 });
    const w42 = H.row17LadderShapeFrame({ rungs: 42, rungsTotal: 42, ladderSpent: 900 });
    const w99 = H.row17LadderShapeFrame({ rungs: 99, rungsTotal: 42, ladderSpent: 900 });
    let mono = true, prev = -1;
    for (let r = 0; r <= 42; r++) {
      const f = H.row17LadderShapeFrame({ rungs: r, rungsTotal: 42, ladderSpent: r * 10 });
      if (!f || f.fill < prev) { mono = false; break; }
      prev = f.fill;
    }
    ta2 = !!un && un.fill === 0 && un.filledSegments === 0 && un.earned === false &&
      !!w0 && w0.fill === 0 && !!w21 && w21.fill === 0.5 && w21.filledSegments === 6 && w21.segments === 12 &&
      !!w42 && w42.fill === 1 && !!w99 && w99.fill === 1 && w99.rungs === 42 &&
      mono && w21.fill === H.shapeRecipe("credit", { twelfths: 6 }).fill &&
      H.row17LadderShapeFrame(null) === null && H.row17LadderShapeFrame("ladder") === null &&
      H.row17LadderShapeFrame({ rungs: 5, rungsTotal: 0, ladderSpent: 10 }).fill === 0;
    ta2Note = w21 ? `21 of 42 rungs fill ${w21.fill}` : "no frame";
  }
  pin("PIN-R17-2: the verb is FILL, keyed through the credit resolver's twelfths to the row's own subject: no rung yours fills nothing (0 even with credits spent); each twelfth of the ladder climbed fills one twelfth (21 of 42 rungs = 6/12 = the resolver's own fill 0.5), the whole ladder fills the glyph whole, rungs past the top clamp to the top, the fill never falls as rungs rise, and garbage input returns null", ta2, ta2Note);

  const taWired =
    funcBody("ba1RenderProving").includes('if (kind === "provingladder") row17RenderSection(sec, facts);') &&
    funcBody("row17RenderSection").includes('document.createElement("div")') &&
    funcBody("row17RenderSection").includes('g.className = "prov17-glyph";') &&
    funcBody("row17RenderSection").includes("g.dataset.shapeFamily = frame.family;") &&
    funcBody("row17RenderSection").includes("g.dataset.shapeVerb = frame.verb;") &&
    funcBody("row17RenderSection").includes("fillEl.style.height = `${Math.round(frame.fill * 100)}%`;") &&
    funcBody("row17RenderSection").includes("row17LadderShapeFrame(facts");
  pin("PIN-R17-3: the Ta leg is rendered, not data-only. ba1RenderProving calls row17RenderSection for the provingladder section; it builds a DOM ladder (prov17-glyph) from row17LadderShapeFrame, stamps the resolver's family and the FILL verb on the element, and sets the fill layer's height from the frame's own fill fraction", taWired);

  // --- Ti: the section's own session record, read on the live EE clock ---
  let ti1 = false, tiNote = "";
  if (H) {
    const T0 = 1796976000000; // an arbitrary visit moment, ms
    const ee = (ms) => W.epochEE(ms);
    const f0 = H.row17LadderTimeFrame(T0, 0, T0, T0, ee);
    const f1 = H.row17LadderTimeFrame(T0, 3, T0 + 40000, T0 + 50000, ee);
    const f2 = H.row17LadderTimeFrame(T0, 3, T0 + 40000, T0 + 61000, ee);
    ti1 = !!f0 && f0.ageS === 0 && f0.phase === 0 && f0.nextS === 20 && f0.openedEE === ee(T0) &&
      !!f1 && f1.ageS === 50 && f1.ticks === 3 && Math.abs(f1.phase - 0.5) < 1e-9 && f1.nextS === 10 &&
      !!f2 && f2.phase === 1 && f2.nextS === 0 &&
      H.row17LadderTimeFrame(null, 0, null, T0, ee) === null &&
      H.row17LadderTimeFrame(T0, 0, T0, T0 - 1, ee) === null;
    tiNote = f1 ? `age ${f1.ageS}s phase ${f1.phase} openedEE ${f1.openedEE}` : "no frame";
  }
  pin("PIN-R17-4: the Ti frame reads the section's own record against the live epoch clock (world.js epochEE): null before the report is opened and for a backwards clock; at the opening the age is 0, the seam phase 0 and the next renewal 20 s out; the age advances with the clock (50 s at +50 s), the phase fills across the 20 s seam (0.5 halfway, clamped at 1), and the renewal count is the record's own", ti1, tiNote);

  // --- Ti on the descriptor: the recipe speaks the record's numbers ---
  let ti2 = false, ti2Note = "";
  try {
    const b6 = g.indexOf("// Q6-BEGIN"), e6 = g.indexOf("// Q6-END");
    const Q6 = b6 >= 0 && e6 > b6 ? new Function(g.slice(b6, e6) + "; return { surfaceRecipe };")() : null;
    if (Q6) {
      const base = { checks: null, credits: 13, rungs: 2, rungsTotal: 9, ladderSpent: 11 };
      const d0 = Q6.surfaceRecipe("provingladder", base);
      const d1 = Q6.surfaceRecipe("provingladder", { ...base, ladderTime: { openedEE: 3933, ageS: 65, ticks: 3, phase: 0.5, nextS: 10 } });
      ti2 = !!d0 && !!d1 && d0.lines[0] === "The way has not been checked yet this visit." &&
        d1.lines[0] === d0.lines[0] && d1.lines.length === d0.lines.length + 2 &&
        d1.lines.some((l) => l.includes("65") && l.includes("3933")) &&
        d1.lines.some((l) => l.includes("3 times") && l.includes("10 seconds")) &&
        !d0.lines.some((l) => l.includes("renewed this section"));
      ti2Note = d1 ? d1.lines.slice(-2).join(" | ") : "no descriptor";
    }
  } catch (err) { ti2 = false; }
  pin("PIN-R17-5: the descriptor speaks the section's own time: with a ladderTime record the provingladder lines gain exactly the age/epoch line (65 seconds, epoch 3933) and the renewal line (renewed 3 times, next in 10 seconds), the honest-empty first line stands unchanged (no outside check is claimed), and without the record no such lines appear", ti2, ti2Note);

  const tiWired =
    funcBody("ba1ProvingFacts").includes("ba1LadderNoteOpen(now17);") &&
    funcBody("ba1ProvingFacts").includes("ladderTime: ba1LadderTime(now17)") &&
    funcBody("ba1PollProving").includes("ba1LadderRenew(Date.now());") &&
    funcBody("ba1LadderRenew").includes("ba1LadderSeams = (Number.isFinite(ba1LadderSeams) ? ba1LadderSeams : 0) + 1;") &&
    funcBody("row17RenderSection").includes('bar.className = "ba1phase";') &&
    funcBody("row17RenderSection").includes("bar.style.width = `${Math.round(lt.phase * 100)}%`;");
  pin("PIN-R17-6: the Ti leg is wired to play. ba1ProvingFacts notes the first opening and reads the record into the provingladder facts (ladderTime); the standing poll's ba1PollProving renews the record (ba1LadderRenew: one tick per poll) before it re-reads the report; row17RenderSection draws the seam-phase bar at the record's own phase width", tiWired);

  // --- GUARD: the section's shipped legs stand as shipped ---
  pin("PIN-R17-G (GUARD): row 17's shipped legs stand as shipped — ba1CheckRecord still answers null for this way (restated behaviourally at EE 4193: only the door's way keeps a record), the provingladder spec line stands verbatim (S-METAL, ANGULAR, coin 1, M4/A7/0.35), the So/To seam still sounds coinDrop + the M4 impact at the menu-proving opening, the Sm border still rides scentUiAccent at the render, and dataset.family still carries the family as data beside the new glyph",
    ((src) => { try { const f = new Function("row62DoorCheckRecord", src + "\nreturn ba1CheckRecord;")(() => ({ passed: 1 })); return f("ladder") === null; } catch (e) { return false; } })((() => { const i = g.indexOf("function ba1CheckRecord(system)"); return i < 0 ? "" : g.slice(i, g.indexOf("\n", i)); })()) && // ROW62 (EE 4193): restated behaviourally -- this way still answers null; only the door's way keeps a record now
      g.includes('provingladder: { row: 17, title: "The ladder and the purse", accent: "S-METAL", shapeFamily: "ANGULAR",') &&
      g.includes('sound: { family: "coin", arg: 1 }, touch: { material: "M4", action: "A7", force: 0.35 } },') &&
      funcBody("ba1ProvingChannels").includes("sfx.coinDrop(s.arg)") &&
      funcBody("ba1ProvingChannels").includes("sfx.impactSound(ba1TouchMaterial(t.material), t.action, t.force)") &&
      funcBody("ba1RenderProving").includes("sec.style.borderLeft = `3px solid ${accent}`;") &&
      funcBody("ba1RenderProving").includes("sec.dataset.family = desc.shapeFamily;") &&
      g.includes('$("menu-proving").addEventListener("click"'));

  return { pins };
}
