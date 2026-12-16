// ROW-61-SMTA (EE 4046): PIN-R61-* — F-GAME-98 license-key
// dialog (row 61): the missing smell->colour (Sm) and
// taste->shape (Ta) legs, pre-registered. runRow61SmTa(gameUrl)
// reads one tree's game3.js (+ its world.js beside it) and
// returns { pins: [{ id, ok, note }] }. test3.mjs runs it on
// this tree (every pin must pass) and on pristine demo368
// (the base). On demo368 every leg pin (0-4) must FAIL by
// name and the GUARD must PASS.
import { readFileSync } from "node:fs";
import { restoreSenseVocab } from "./extract1-pins.mjs"; // EXTRACT-1 (EE 4872) named re-pin: the sense-vocab seam restored to the literals it replaced (PIN-EX1-2 proves them equal)

export async function runRow61SmTa(gameUrl) {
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

  let P = null;
  const pure = block("// ROW61SMTA-BEGIN", "// ROW61SMTA-END");
  if (pure && H) {
    try {
      P = new Function("scentSurfaceClass", "SCENT_CLASSES", "shapeRecipe",
        pure + "\nreturn { ROW61_SMTA, ROW61_KEY_SURFACE, row61LicenseScentClass, row61LicenseHex, row61LicenseShapeFrame };")(
        W.scentSurfaceClass, W.SCENT_CLASSES, H.shapeRecipe);
    } catch (err) { P = null; }
  }

  const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
  const bi = g.indexOf("// ROW61SMTA-BEGIN");
  pin("PIN-R61-0: game3.js carries the ROW61SMTA block inside the Q4/M6 region (after ROW60SMTA-END, before Q4-END); its record names row 61, legs Sm+Ta, kind license-key, and the presentLicenseKey / #authprompt site",
    !!P && bi > qi && bi < qj && bi > g.indexOf("// ROW60SMTA-END") &&
      P.ROW61_SMTA.row === 61 && P.ROW61_SMTA.legs === "Sm+Ta" && P.ROW61_SMTA.kind === "license-key" &&
      /presentLicenseKey/.test(P.ROW61_SMTA.site) && /authprompt/.test(P.ROW61_SMTA.site));

  let sm1 = false, smNote = "";
  if (P) {
    sm1 = P.ROW61_KEY_SURFACE === "coin" &&
      P.row61LicenseScentClass() === "S-METAL" && P.row61LicenseScentClass() === W.scentSurfaceClass("coin") &&
      P.row61LicenseHex() === W.SCENT_CLASSES["S-METAL"].hex && P.row61LicenseHex() === 0xffa726 &&
      !W.SCENT_CLASSES["S-METAL"].state &&
      g.includes('61: { fam: "M4-F4"') && g.includes('mat: "fixed:M4"') && g.includes("the key is metal") &&
      g.includes('M4: { name: "metal"');
    smNote = `class ${P.row61LicenseScentClass()} hex ${P.row61LicenseHex()}`;
  }
  pin("PIN-R61-1: the Sm frame's colour comes from GROK-1B's own codified chain for the key's own stuff: the row's own M4 entry names its material fixed:M4 — metal (IMPACT_MATERIALS.M4, 'the key is metal', DERIVED) — and GROK-1B's surface table names the metal purse (coin/credit) S-METAL, the M4B note holding that the coin and the license in hand are metal; so row61LicenseScentClass() = scentSurfaceClass('coin') = S-METAL, row61LicenseHex() = SCENT_CLASSES[cls].hex (anchor #ffa726), never a hand-written hex, never a state-marked class, and no new surface-table row added (SCENT_SURFACE_CLASS stays six)", sm1, smNote);

  let ta1 = false, taNote = "";
  if (P && H) {
    const fPaid = P.row61LicenseShapeFrame({ paid: true, source: "gumroad" });
    const fGift = P.row61LicenseShapeFrame({ paid: true, source: "gift" });
    const fFree = P.row61LicenseShapeFrame({ paid: false, source: null });
    const rec = H.shapeRecipe("credit", { twelfths: 12 });
    ta1 = !!fPaid && !!fGift && !!fFree && !!rec &&
      rec.family === "ANGULAR" && rec.primitive === "shield-hex" &&
      fPaid.verb === "FILL" && fPaid.family === "ANGULAR" && fPaid.family === rec.family &&
      fPaid.primitive === "shield-hex" && fPaid.primitive === rec.primitive &&
      JSON.stringify(fPaid.appendages) === JSON.stringify(rec.appendages) &&
      fPaid.paid === true && fPaid.source === "gumroad" && fPaid.filledSegments === 12 && fPaid.fill === 1 && fPaid.segments === 12 &&
      fGift.source === "gift" && fGift.filledSegments === 12 && fGift.fill === 1 &&
      fFree.paid === false && fFree.filledSegments === 0 && fFree.fill === 0 &&
      fPaid.scentClass === "S-METAL" && fPaid.hex === 0xffa726 &&
      P.row61LicenseShapeFrame(null) === null && P.row61LicenseShapeFrame({}) === null &&
      P.row61LicenseShapeFrame({ paid: "yes" }) === null && P.row61LicenseShapeFrame(42) === null;
    taNote = fPaid ? `paid filled ${fPaid.filledSegments} prim ${fPaid.primitive}` : "no frame";
  }
  pin("PIN-R61-2: the Ta frame resolves through the M6 resolver itself: row61LicenseShapeFrame({paid, source}) keys shapeRecipe('credit', {twelfths}) — family ANGULAR, primitive shield-hex, the facet-ring appendage — verb FILL, keyed to the feature's own quantity: the gateway's paid answer itself, the key taken in hand (paid -> 12/12, the token stands filled; unpaid -> 0/12, it stands unfilled), the frame carries the row's Sm class and hex, and garbage (no boolean paid) answers null", ta1, taNote);

  pin("PIN-R61-3: the Sm leg is rendered on the license card at the row's own event, not data-only. row61RenderLicense draws the glyph's fill from scentUiAccent(frame.scentClass) and is called from presentLicenseKey's paid branch, beside the shipped uiSound('accept') and m4Touch(61)",
    g.includes("function row61RenderLicense(ans)") &&
      g.includes("const acc = scentUiAccent(frame.scentClass);") &&
      g.includes("fillEl.style.background = acc;") &&
      funcBody("presentLicenseKey").includes("row61RenderLicense(ans);") &&
      funcBody("presentLicenseKey").includes('sfx.uiSound("accept")') &&
      funcBody("presentLicenseKey").includes("m4Touch(61, {})"));

  pin("PIN-R61-4: the Ta leg is rendered and recorded, not data-only. row61RenderLicense draws the shield-hex glyph (clipped hex outline, facet ring) whose fill height is the frame's FILL measure, sets the glyph's dataset shapeFamily/shapeVerb/primitive/scent, appends it to the #authprompt card, records the frame in row61LicenseShapeLast, and the play hook exposes the recorded frame",
    g.includes("row61LicenseShapeLast = frame;") &&
      g.includes("g.dataset.shapeFamily = frame.family;") &&
      g.includes("g.dataset.shapeVerb = frame.verb;") &&
      g.includes("g.dataset.primitive = frame.primitive;") &&
      g.includes("fillEl.style.height = `${Math.round(frame.fill * 100)}%`;") &&
      g.includes('$("authprompt")') &&
      g.includes("licenseShape61: () => row61LicenseShapeLast || null"));

  pin("PIN-R61-G (GUARD): row 61's shipped legs stand as shipped — the #authprompt card stands in the page and maybeShowAuthPrompt presents it on the splash (the row's Si), presentLicenseKey's paid branch still sounds uiSound('accept') (the row's So) and still fires m4Touch(61, {}) with the M4 record naming fixed:M4 metal (the row's To), and the standing 20 s poll still re-presents the key through presentLicenseKey (the row's Ti, thin as the census found it)",
    g.includes("function maybeShowAuthPrompt()") &&
      g.includes('$("authprompt")') &&
      funcBody("presentLicenseKey").includes('sfx.uiSound("accept")') &&
      funcBody("presentLicenseKey").includes("m4Touch(61, {})") &&
      g.includes('61: { fam: "M4-F4"') && g.includes('mat: "fixed:M4"') &&
      /setInterval\(\(\) => \{[^}]*presentLicenseKey\(\)/.test(g) && g.includes("20000"));

  return { pins };
}
