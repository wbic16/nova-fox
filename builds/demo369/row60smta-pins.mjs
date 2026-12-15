// ROW-60-SMTA (EE 4025): PIN-R60-* — Modularization step 1
// (row 60): the missing smell->colour (Sm) and taste->shape
// (Ta) legs, pre-registered. runRow60SmTa(gameUrl) reads one
// tree's game3.js (+ its world.js beside it) and returns
// { pins: [{ id, ok, note }] }. test3.mjs runs it on this tree
// (every pin must pass) and on pristine demo368 (the base).
// On demo368 every leg pin (0-4) must FAIL by name and the
// GUARD must PASS.
import { readFileSync } from "node:fs";
import { restoreSenseVocab } from "./extract1-pins.mjs"; // EXTRACT-1 (EE 4872) named re-pin: the sense-vocab seam restored to the literals it replaced (PIN-EX1-2 proves them equal)

export async function runRow60SmTa(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = restoreSenseVocab("game3.js", readFileSync(gameUrl, "utf8"));
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  const funcBody = (name) => { const i = g.indexOf("function " + name + "("); if (i < 0) return ""; const j = g.indexOf("\n}\n", i); return j < 0 ? "" : g.slice(i, j + 2); };

  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }

  let SR = null;
  try {
    const i = g.indexOf("// Q6-BEGIN"), j = g.indexOf("// Q6-END");
    if (i >= 0 && j > i) SR = new Function(g.slice(i, j) + "; return { surfaceRecipe };")().surfaceRecipe;
  } catch (err) { SR = null; }
  const descOf = (f) => { try { return SR ? SR("modules", f) : null; } catch (e) { return null; } };
  const modsSample = [{ name: "music", label: "Piece music", present: true }, { name: "world", label: "Piece world", present: false }, { name: "economy", label: "Piece economy", present: true }, { name: "glass", label: "Piece glass", present: true }];

  let P = null;
  const pure = block("// ROW60SMTA-BEGIN", "// ROW60SMTA-END");
  if (pure && H) {
    try {
      P = new Function("scentClassForBlock", "SCENT_CLASSES", "shapeRecipe",
        pure + "\nreturn { ROW60_SMTA, ROW60_MODULE_BLOCK, row60ModulesScentClass, row60ModulesHex, row60ModulesShapeFrame };")(
        W.scentClassForBlock, W.SCENT_CLASSES, H.shapeRecipe);
    } catch (err) { P = null; }
  }

  const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
  const bi = g.indexOf("// ROW60SMTA-BEGIN");
  pin("PIN-R60-0: game3.js carries the ROW60SMTA block inside the Q4/M6 region (after ROW59SMTA-END, before Q4-END); its record names row 60, legs Sm+Ta, kind modules, and the ba2RenderWorld / #menu-world site",
    !!P && bi > qi && bi < qj && bi > g.indexOf("// ROW59SMTA-END") &&
      P.ROW60_SMTA.row === 60 && P.ROW60_SMTA.legs === "Sm+Ta" && P.ROW60_SMTA.kind === "modules" &&
      /ba2RenderWorld/.test(P.ROW60_SMTA.site) && /menu-world/.test(P.ROW60_SMTA.site));

  let sm1 = false, smNote = "";
  const dMods = descOf({ modules: modsSample, bar: null });
  if (P) {
    sm1 = P.ROW60_MODULE_BLOCK === "CRYSTAL" &&
      P.row60ModulesScentClass() === "S-GLIMMER" && P.row60ModulesScentClass() === W.scentClassForBlock("CRYSTAL") &&
      P.row60ModulesHex() === W.SCENT_CLASSES["S-GLIMMER"].hex && P.row60ModulesHex() === 0xb8a0ff &&
      !W.SCENT_CLASSES["S-GLIMMER"].state &&
      g.includes('CRYSTAL: "M8"') &&
      !!dMods && Array.isArray(dMods.rows) && dMods.rows.length === 4 &&
      dMods.rows.every((r) => r.scent === "S-GLIMMER" && r.scent === P.row60ModulesScentClass()) &&
      dMods.rows[0].module === "music" && dMods.rows[1].module === "world" &&
      dMods.musicTint === null && dMods.accent === "S-GLIMMER" &&
      !/#[0-9a-fA-F]{3,8}\b|0x[0-9a-fA-F]{6}/.test(JSON.stringify(dMods));
    smNote = `class ${P.row60ModulesScentClass()} hex ${P.row60ModulesHex()}`;
  }
  pin("PIN-R60-1: the Sm frame's colour comes from GROK-1B's own codified chain for the modules' own stuff: the modules recipe's touch material is M8 (glimmer); IMPACT_BLOCK_MATERIAL names CRYSTAL as the M8 block and SCENT_BLOCK_CLASS names CRYSTAL S-GLIMMER, so touch and smell agree — row60ModulesScentClass() = scentClassForBlock('CRYSTAL') = S-GLIMMER, row60ModulesHex() = SCENT_CLASSES[cls].hex (anchor #b8a0ff), never a hand-written hex in the descriptor, never a state-marked class, and the modules descriptor itself stays hex-free with musicTint null (the GROK-1B music-tint bar honoured) while every module row carries the resolved class name", sm1, smNote);

  let ta1 = false, taNote = "";
  if (P && H) {
    const all = Array.from({ length: 23 }, (_, i) => ({ name: "m" + i, present: true }));
    const half = [{ name: "a", present: true }, { name: "b", present: true }, { name: "c", present: false }, { name: "d", present: false }];
    const none = [{ name: "a", present: false }, { name: "b", present: false }];
    const fAll = P.row60ModulesShapeFrame({ modules: all });
    const fHalf = P.row60ModulesShapeFrame({ modules: half });
    const fNone = P.row60ModulesShapeFrame({ modules: none });
    const fig = H.shapeRecipe("figure", { id: "modules" });
    ta1 = !!fAll && !!fHalf && !!fNone && !!fig &&
      fig.family === "FIGURE" && fig.primitive === "figure" &&
      fAll.verb === "FILL" && fAll.family === "FIGURE" && fAll.family === fig.family &&
      fAll.primitive === "figure" && fAll.primitive === fig.primitive &&
      fAll.archetype === fig.archetype && JSON.stringify(fAll.appendages) === JSON.stringify(fig.appendages) &&
      fAll.total === 23 && fAll.present === 23 && fAll.filledSegments === 12 && fAll.fill === 1 && fAll.segments === 12 &&
      fHalf.total === 4 && fHalf.present === 2 && fHalf.filledSegments === 6 && fHalf.fill === 0.5 &&
      fNone.present === 0 && fNone.filledSegments === 0 && fNone.fill === 0 &&
      fAll.scentClass === "S-GLIMMER" && fAll.hex === 0xb8a0ff &&
      P.row60ModulesShapeFrame(null) === null && P.row60ModulesShapeFrame({}) === null &&
      P.row60ModulesShapeFrame({ modules: [] }) === null && P.row60ModulesShapeFrame({ modules: [7, null] }) === null &&
      P.row60ModulesShapeFrame(42) === null &&
      !!dMods && dMods.rows[0].glyph === "FILL" && dMods.rows[0].verb === "place" &&
      dMods.rows[1].glyph === "SPLIT" && dMods.rows[1].verb === "break" &&
      dMods.rows[2].glyph === "FILL" && dMods.rows[3].glyph === "FILL";
    taNote = fAll ? `all ${fAll.present}/${fAll.total} filled ${fAll.filledSegments} prim ${fAll.primitive}` : "no frame";
  }
  pin("PIN-R60-2: the Ta frame resolves through the M6 resolver itself: row60ModulesShapeFrame({modules}) keys shapeRecipe('figure', {id:'modules'}) — family FIGURE (the section's own shapeFamily), primitive figure, the descriptor's archetype and appendages — verb FILL, keyed to the feature's own liveness measure (pieces standing / pieces listed, in credit twelfths: 23/23 -> 12, 2/4 -> 6, 0 -> 0), the frame carries the row's Sm class and hex, garbage answers null, and each module row carries its shape-state mark through BA2_VERB_GLYPH (standing = place/FILL, not found = break/SPLIT, the parts rows' own idiom)", ta1, taNote);

  pin("PIN-R60-3: the Sm leg is rendered on the module rows and the section glyph, not data-only and not fixed chrome. ba2AppendSection's shipped row branch draws each module row's border from scentUiAccent(row.scent) with dataset.scent, and row60RenderSection fills the drawn figure glyph with scentUiAccent(frame.scentClass) at the UI-accent cap, called from ba2AppendSection for the modules section",
    g.includes("function row60RenderSection(sec, desc)") &&
      g.includes('if (desc.section === "modules") row60RenderSection(sec, desc);') &&
      g.includes("const acc = scentUiAccent(frame.scentClass);") &&
      g.includes("fillEl.style.background = acc;") &&
      funcBody("ba2AppendSection").includes("const a = scentUiAccent(row.scent);") &&
      funcBody("ba2AppendSection").includes("d.dataset.scent = row.scent;"));

  pin("PIN-R60-4: the Ta leg is rendered and recorded, not data-only. row60RenderSection draws the figure glyph (head, body and appendage arms from the frame) whose rise fills by the frame's FILL measure, sets the glyph's dataset shapeFamily/shapeVerb/archetype/scent, records the frame in row60ModulesShapeLast, and the play hook exposes the recorded frame",
    g.includes("row60ModulesShapeLast = frame;") &&
      g.includes("g.dataset.shapeFamily = frame.family;") &&
      g.includes("g.dataset.shapeVerb = frame.verb;") &&
      g.includes("fillEl.style.height = `${Math.round(frame.fill * 100)}%`;") &&
      g.includes("modulesShape60: () => row60ModulesShapeLast || null"));

  pin("PIN-R60-G (GUARD): row 60's shipped legs stand as shipped — the module table still lists its 23 pieces with their liveness checks and ba2ModulesFacts still reads music.barGrid() (the row's Si), the #menu-world click still opens the section and ba2WorldChannels still sounds uiSound('open') (the row's So), ba2WorldChannels still fires the modules descriptor's impactSound M8/A8 touch and the recipe still names touch M8/A8/0.2 (the row's To), and setInterval(ba2PollWorld, 250) still re-renders while open with the descriptor's musicTint still null and its accent still S-GLIMMER (the row's Ti and the music-tint bar)",
    (g.match(/\{ name: "/g) || []).length >= 23 &&
      funcBody("ba2ModulesFacts").includes("music.barGrid()") &&
      g.includes('$("menu-world").addEventListener("click", () => { ba2RenderWorld();') &&
      funcBody("ba2WorldChannels").includes("sfx.uiSound(mods.sound.arg);") &&
      funcBody("ba2WorldChannels").includes("sfx.impactSound(mods.touch.material, mods.touch.action, mods.touch.force);") &&
      g.includes('touch: { material: "M8", action: "A8", force: 0.2 }') &&
      /setInterval\(ba2PollWorld, 250\)/.test(g) &&
      !!dMods && dMods.musicTint === null && dMods.accent === "S-GLIMMER" &&
      funcBody("ba2PollWorld").includes("ba2RenderWorld()"));

  return { pins };
}
