// ROW70SMTATI (EE 4763): PIN-R70-* — the historic-variants registry
// regeneration (row 70): the regenerated registry's own smell->colour
// (Sm), taste->shape (Ta) and TIME (Ti) on the splash, pre-registered.
// runRow70(gameUrl) reads one tree's game3.js and page3.html (+ world.js)
// and returns { pins }. On pristine demo368 every leg pin (0-3) must FAIL
// by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow70(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const page = readFileSync(new URL("./page3.html", gameUrl), "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = i >= 0 ? g.indexOf(b, i + a.length) : -1; return i >= 0 && j > i ? g.slice(i, j) : null; };
  let PINS = null;
  try { const m = page.match(/var PINS = (\[[^\n]*\]);/); PINS = m ? JSON.parse(m[1]) : null; } catch (err) { PINS = null; }
  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES"), j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }
  let BA = null;
  try { const s = block("function ba2PartClass(age) {", "\n}\n"); BA = s ? new Function(s + "\n}\nreturn ba2PartClass;")() : null; } catch (err) { BA = null; }
  let P = null;
  const pure = block("// ROW70SMTATI-BEGIN", "// ROW70SMTATI-END");
  if (pure && H && BA) {
    try {
      P = new Function("shapeRecipe", "ba2PartClass", "SCENT_CLASSES",
        pure + "\nreturn { ROW70_SMTATI, ROW70_STAGES, ROW70_STAGE_MS, row70RegistryFrame };")(H.shapeRecipe, BA, W.SCENT_CLASSES);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW70SMTATI-BEGIN");
  pin("PIN-R70-0: game3.js carries the ROW70SMTATI block in the carrier region (after ROW75SOTOSMTATI-END, before stepGrains); its record names row 70, legs Sm+Ta+Ti, and the NF_VARIANT_HOST.pins registry site",
    !!P && bi > g.indexOf("// ROW75SOTOSMTATI-END") && bi < g.indexOf("function stepGrains(now)") &&
      P.ROW70_SMTATI.row === 70 && P.ROW70_SMTATI.legs === "Sm+Ta+Ti" && /NF_VARIANT_HOST\.pins/.test(P.ROW70_SMTATI.site));

  let sm = false, smNote = "";
  if (P && PINS) {
    const f = P.row70RegistryFrame(PINS, 4517, 0), young = P.row70RegistryFrame([{ ee: "4300" }], 4517, 0), mid = P.row70RegistryFrame([{ ee: "3900" }], 4517, 0);
    sm = PINS.length >= 1 && !!f && f.newest === Math.max(...PINS.map((p) => Number(p.ee))) && f.age === 4517 - f.newest &&
      f.scentClass === BA(f.age) && f.scentClass === "S-STONE" && f.hex === W.SCENT_CLASSES["S-STONE"].hex &&
      !!young && young.scentClass === "S-GROWTH" && !!mid && mid.scentClass === "S-EARTH" && !W.SCENT_CLASSES[f.scentClass].state;
    smNote = `newest ${f && f.newest} age ${f && f.age} -> ${f && f.scentClass}`;
  }
  pin("PIN-R70-1: the Sm leg is the registry's own: its newest regenerated pin's age (SHIP_EE - pin EE) through BA-2's shipped build-age route ba2PartClass — the emitted pins (1659, 1405) at ship 4517: age 2858 -> S-STONE; a 217-epoch pin S-GROWTH, a 617-epoch pin S-EARTH — hex from SCENT_CLASSES", sm, smNote);

  let tati = false, tNote = "";
  if (P && H && PINS) {
    const pill = H.shapeRecipe("ee-pill", { shipEE: 1659, epoch: 4517 });
    const a = P.row70RegistryFrame(PINS, 4517, 0), b = P.row70RegistryFrame(PINS, 4517, 900), c = P.row70RegistryFrame(PINS, 4517, 1800), d = P.row70RegistryFrame(PINS, 4517, 99999);
    const oldest = Math.min(...PINS.map((p) => Number(p.ee)));
    const tw = Math.round((4517 - oldest) / 4517 * 12);
    tati = P.ROW70_STAGES === 12 && P.ROW70_STAGE_MS === 150 && !!pill && !!a &&
      a.verb === "NOTCH" && a.family === pill.family && a.family === "ROUND" && a.primitive === "pill-notched" && a.primitive === pill.primitive &&
      a.oldest === oldest && a.twelfths === tw && tw === 8 && a.stage === 0 && a.shown === 0 &&
      !!b && b.stage === 6 && Math.abs(b.shown - tw / 24) < 1e-12 && !!c && c.risen === true && Math.abs(c.shown - tw / 12) < 1e-12 && !!d && d.stage === 12 &&
      P.row70RegistryFrame([], 4517, 0) === null && P.row70RegistryFrame(PINS, 1000, 0) === null && P.row70RegistryFrame(PINS, 4517, -1) === null;
    tNote = `reach tw ${a && a.twelfths} (oldest ${oldest}), rise ${[a, b, c].map((x) => x && x.stage)}`;
  }
  pin("PIN-R70-2: Ta + Ti — a pin is a build the world has moved past: shapeRecipe('ee-pill', {shipEE: newest pin, epoch: SHIP_EE}) -> ROUND pill-notched, verb NOTCH, cut to the registry's reach (SHIP_EE - oldest pin) / SHIP_EE in twelfths (1405 at 4517 -> 8/12); the notch deepens in twelve 150 ms stages of seen time while the drop-down stands and holds; invalid input resolves null", tati, tNote);

  pin("PIN-R70-3: the legs are DRAWN on the registry's own splash surface, before any choice, never data-only: row70StepRegistry(now, dt) rides animate() beside row69StepForm, runs only while #variants stands rendered (seen time resets when it is gone), reads NF_VARIANT_HOST.pins (not the chosen option) and SHIP_EE, and draws the variants70 mark under the 'Earlier Nova Foxes' head (age-class accent via scentUiAccent, notch width = the deepening reach, dataset shapeFamily/shapeVerb/primitive/twelfths/scentClass/stage, the 'n builds kept, back to EE oldest' line); the registry70 hook exposes the frame",
    /row69StepForm\(now\);[^\n]*\n  row70StepRegistry\(now, dt\); \/\/ ROW70/.test(g) &&
      g.includes("const f = row70RegistryFrame(host && host.pins, SHIP_EE, row70Seen);") &&
      g.includes('if (!shown) { row70Seen = 0; return null; }') && g.includes("variants70-notch") &&
      g.includes('box.querySelector(".variants-head")') && g.includes(" kept, back to EE ${f.oldest}`") &&
      !/variant-pick|pick\.value/.test((block("// ROW70-RUNTIME-BEGIN", "// ROW70-RUNTIME-END") || "").replace(/^\/\/.*$/gm, "")) &&
      g.includes("registry70: () => row70RegistryLast || null"));

  pin("PIN-R70-G (GUARD): row 70's shipped surface stands — page3.html still emits the PINS registry into NF_VARIANT_HOST, renders each pin as an 'EE <ee> — <name>' option under 'Earlier Nova Foxes', and keeps the shared #variant-go press; the registry is not regenerated by this unit",
    !!PINS && PINS.length >= 1 && page.includes("root.NF_VARIANT_HOST = { pins: PINS,") &&
      page.includes('o.textContent = "EE " + PINS[i].ee + " — " + PINS[i].name;') &&
      page.includes('<div class="variants-head">Earlier Nova Foxes</div>') && page.includes('id="variant-go"'));

  return { pins };
}
