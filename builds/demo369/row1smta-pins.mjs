// ROW-1-SMTA (EE 3921): PIN-R1-* — the telling door's smell->colour (Sm)
// and taste->shape (Ta) legs, pre-registered.
// runRow1SmTa(gameUrl) reads one tree's game3.js (+ its world.js beside it)
// and returns { pins: [{ id, ok, note }] }. test3.mjs runs it on this tree
// (every pin must pass) and on pristine demo368 (the base). On demo368 every
// leg pin (0-8) must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow1SmTa(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };

  // --- Sm pure block, extracted and run against the real world.js vocabulary ---
  const pure = block("// ROW1SM-BEGIN", "// ROW1SM-END");
  let P = null;
  if (pure) {
    try {
      P = new Function("scentSurfaceClass", "SCENT_CLASSES", "scentHaloK", "scentSurfaceTint",
        pure + "\nreturn { ROW1_SM, ROW1_FLASH_MS, ROW1_FLASH_TIER, ROW1_GLOW_BASE, ROW1_SEAMS, row1DoorScentClass, row1DoorScentHex, row1GlowHex, row1GlowCss, row1FlashK, row1DoorOpened, row1DoorScentAtMs };")(
        W.scentSurfaceClass, W.SCENT_CLASSES, W.scentHaloK, W.scentSurfaceTint);
    } catch (err) { P = null; }
  }
  pin("PIN-R1-0: game3.js carries the ROW1SM block; its record names row 1, leg Sm, surface frame, and the panel-open site",
    P && P.ROW1_SM.row === 1 && P.ROW1_SM.leg === "Sm" && P.ROW1_SM.surface === "frame" && /toggleIdeas/.test(P.ROW1_SM.site));

  const expectHex = P ? W.scentSurfaceTint(0xffb84d, "S-GLIMMER") : null;
  const expectCss = P ? "#" + (expectHex >>> 0).toString(16).padStart(6, "0") : null;
  pin("PIN-R1-1: the door answers in its own BA-1 class: row1DoorScentClass() = scentSurfaceClass('frame') = S-GLIMMER (the accent BA1_PROVING_SPEC.provingdoor names for this door), hex = SCENT_CLASSES['S-GLIMMER'].hex (#b8a0ff), glow colour = the shipped warm pane 0xffb84d lerped to the class anchor by scentSurfaceTint (not the literal warm, not a state class)",
    P && P.row1DoorScentClass() === "S-GLIMMER" && W.scentSurfaceClass("frame") === "S-GLIMMER" &&
      P.row1DoorScentHex() === W.SCENT_CLASSES["S-GLIMMER"].hex && P.row1DoorScentHex() === 0xb8a0ff &&
      P.row1GlowHex() === expectHex && expectHex !== 0xffb84d && P.row1GlowCss() === expectCss &&
      g.includes('provingdoor: { row: 62, title: "The telling door", accent: "S-GLIMMER", shapeFamily: "POINTED"'),
    P ? String(P.row1GlowCss()) : "no block");

  let ev = false;
  if (P) {
    const r1 = P.row1DoorOpened(1000);
    const at1 = P.row1DoorScentAtMs();
    ev = r1 === expectCss && at1 === 1000 && P.ROW1_SEAMS[1] === 1;
  }
  pin("PIN-R1-2: row1DoorOpened fires at the panel-open event: it records row 1 once, arms the flash at that time, and returns the class glow colour", ev);

  let ti = false, tiNote = "";
  if (P) {
    const L = P.ROW1_FLASH_MS, ks = [];
    for (let a = 0; a < L; a += 15) ks.push(P.row1FlashK(a, 10));
    const dec = ks.every((k, i) => i === 0 || k < ks[i - 1]);
    ti = Math.abs(P.row1FlashK(0, 10) - 0.6) < 1e-9 && P.ROW1_FLASH_TIER === 0.6 && dec &&
      P.row1FlashK(L, 10) === 0 && P.row1FlashK(L + 500, 10) === 0 && P.row1FlashK(-1, 10) === 0 &&
      P.row1FlashK(0, 60) === 0 && Math.abs(P.row1FlashK(0, 0) - W.scentHaloK(0.6, 0)) < 1e-9 &&
      ks.every((k) => k <= W.SCENT_HALO_CAP) && L === 900;
    tiNote = `peak ${P.row1FlashK(0, 10)} life ${L}`;
  }
  pin("PIN-R1-3: the flash strength is the derived tier (0.6) under M3's distance law and 0.85 cap: 0.6 at the opening (10 blocks), strictly falling, 0 at ROW1_FLASH_MS (900) and after, 0 before the opening and past 48 blocks", ti, tiNote);

  // --- Sm wiring + runtime: source pins, stated as such ---
  const smWired =
    g.includes('if (show && !m5DoorWas) m5Seam(1, "ui", "door");') &&
    g.includes('if (show && !m5DoorWas) row1DoorOpened(performance.now());') &&
    /function doorStep\(\)[\s\S]{0,2600}row1StepDoorGlow\(d, performance\.now\(\)\)/.test(g) &&
    g.includes("function row1StepDoorGlow(dist, now) {") &&
    g.includes("tellingDoorGlow.material.color.setHex(row1GlowHex())") &&
    g.includes("tellingDoorGlow.material.color.setHex(ROW1_GLOW_BASE)");
  pin("PIN-R1-4: the Sm leg is wired to play. toggleIdeas' panel-open edge calls row1DoorOpened beside m5Seam(1,\"ui\",\"door\"); doorStep runs row1StepDoorGlow, which recolours the door's own glow pane (tellingDoorGlow) to the class-tinted hex while the flash lives and restores the shipped warm base when it is spent", smWired);

  // --- Ta pure frame, lifted with the tree's own Q4/M6 block ---
  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) {
      H = new Function(g.slice(i, j) +
        "; return { shapeRecipe, row1DoorShapeFrame, ROW1_TA, ROW1_SILHOUETTE_KEY, ROW1_APEX_H, ROW1_GABLE_HALF };")();
    }
  } catch (err) { H = null; }
  pin("PIN-R1-5: game3.js carries the ROW1TA frame inside the Q4/M6 block; its record names row 1, leg Ta, family POINTED (the family BA-1 named for this door), and the buildTellingDoor site",
    H && H.ROW1_TA.row === 1 && H.ROW1_TA.leg === "Ta" && H.ROW1_TA.family === "POINTED" && /buildTellingDoor/.test(H.ROW1_TA.site));

  let ta1 = false, taNote = "";
  if (H) {
    const f0 = H.row1DoorShapeFrame({ told: 0, inWorld: 0 });
    const fAll = H.row1DoorShapeFrame({ told: 4, inWorld: 4 });
    const fHalf = H.row1DoorShapeFrame({ told: 4, inWorld: 2 });
    ta1 = f0 && f0.verb === "FILL" && f0.family === "POINTED" && f0.silhouetteKey === H.ROW1_SILHOUETTE_KEY &&
      f0.primitive === "pointed-gable-frame" && f0.fill === 0 && f0.filledSegments === 0 && Math.abs(f0.apexScale - 0.55) < 1e-9 &&
      fAll && fAll.fill === 1 && fAll.filledSegments === 12 && fAll.apexScale === 1 &&
      fHalf && fHalf.fill === 0.5 && fHalf.filledSegments === 6 && Math.abs(fHalf.apexScale - 0.775) < 1e-9 &&
      f0.proportions.apex === H.ROW1_APEX_H && H.ROW1_APEX_H === 0.52 && H.ROW1_GABLE_HALF === 1.08 &&
      f0.appendages.join(",") === "gable-left,gable-right,posts,lintel,step";
    taNote = fHalf ? `half fill ${fHalf.fill} apexScale ${fHalf.apexScale}` : "no frame";
  }
  pin("PIN-R1-6: the shape frame is GROK-1C's FILL verb keyed through the M6 resolver itself (shapeRecipe('credit') twelfths): the gable's rise fills with the share of tellings that are in the world — 0 of 0 fills 0 (apex at its 0.55 rest), 4 of 4 fills 12/12 (apex whole), 2 of 4 fills 6/12; proportions carry the apex height 0.52 over the lintel's half-span 1.08", ta1, taNote);

  let ta2 = false;
  if (H) {
    let mono = true, prev = -1;
    for (let w = 0; w <= 8; w++) {
      const f = H.row1DoorShapeFrame({ told: 8, inWorld: w });
      if (!f || f.fill < prev) { mono = false; break; }
      prev = f.fill;
    }
    const clamped = H.row1DoorShapeFrame({ told: 2, inWorld: 9 });
    ta2 = mono && clamped && clamped.inWorld === 2 && clamped.fill === 1 &&
      H.row1DoorShapeFrame(null) === null && H.row1DoorShapeFrame("door") === null &&
      H.row1DoorShapeFrame({}) !== null && H.row1DoorShapeFrame({}).fill === 0 &&
      H.shapeRecipe("credit", { twelfths: 6 }).fill === 0.5;
  }
  pin("PIN-R1-7: gating + resolver parity + monotonicity: the fill never falls as more tellings land, an over-count clamps to the told count, garbage input returns null, an empty chart returns the resting frame, and the fill is the resolver's own credit read", ta2);

  // --- Ta wiring: rendered geometry, not data-only ---
  const taWired =
    g.includes("tellingDoorGable = new THREE.Group();") &&
    g.includes("row1DoorShapeFrame({ told: r1rows.length, inWorld: r1rows.filter((r) => r.status === \"shipped\").length })") &&
    g.includes("tellingDoorGable.scale.y = r1frame.apexScale;") &&
    g.includes("tellingDoor.add(tellingDoorGable);") &&
    (g.match(/new THREE\.Mesh\(gableGeo, frameMat\)/g) || []).length === 1 &&
    g.includes("bar.rotation.z = -side * ROW1_GABLE_ANG;");
  pin("PIN-R1-8: the Ta leg is rendered, not data-only. buildTellingDoor builds a two-bar pointed gable (tellingDoorGable) in the door's frame material from the recipe's proportions and adds it to the door group; doorStep re-reads the frame from the chart read back (BACKEND.ideaRows: told vs shipped) and scales the gable's rise by the frame's apexScale", taWired);

  // --- GUARD: the row's shipped legs stand as shipped ---
  pin("PIN-R1-G (GUARD): row 1's shipped legs stand as shipped — So m5Seam(1,\"ui\",\"door\") at the panel-open edge, To m4Touch(1,{block:\"WOOD\"}) at the aimed click, the glow pane's shipped warm base 0xffb84d and 0.5 opacity, the idea lifecycle labels told/taken up/in the world, and the door's hover line",
    g.includes('m5Seam(1, "ui", "door")') &&
      g.includes('if (tellingDoorAimed()) { m4Touch(1, { block: "WOOD" }); toggleIdeas(true); return true; }') &&
      g.includes("color: 0xffb84d, transparent: true, opacity: 0.5") &&
      g.includes('submitted: "told"') && g.includes('picked: "taken up"') && g.includes('shipped: "in the world"') &&
      g.includes('"the telling door — leave an idea for the world"'));

  return { pins };
}
