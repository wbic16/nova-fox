// ROW117-SOTOSMTI (EE 4750): PIN-R117-* — F-GAME-141 the EE pill,
// never covered (row 117): the missing sound (So), touch->sound (To),
// smell->color (Sm) and TIME (Ti) legs on #ee-line itself.
// runRow117SoToSmTi(gameUrl) reads one tree's game3.js (+ its
// world.js beside it) and returns { pins: [{ id, ok, note }] }.
// test3.mjs runs it on this tree (every pin must pass) and on
// pristine demo368 (the base). On demo368 every leg pin (0-5)
// must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow117SoToSmTi(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };

  let IMP = null;
  try {
    const i = g.indexOf("const IMPACT_MATERIALS");
    const j = g.indexOf("function impactRecipe");
    if (i >= 0 && j > i) IMP = new Function(g.slice(i, j) + "; return { materialForBlockName };")();
  } catch (err) { IMP = null; }
  let BA = null;
  try {
    const i = g.indexOf("function ba2PartClass(age) {");
    const j = i >= 0 ? g.indexOf("\n}\n", i) : -1;
    if (i >= 0 && j > i) BA = new Function(g.slice(i, j + 3) + "; return { ba2PartClass };")();
  } catch (err) { BA = null; }

  let P = null;
  const pure = block("// ROW117SOTOSMTI-BEGIN", "// ROW117SOTOSMTI-END");
  if (pure && IMP && BA) {
    try {
      P = new Function("ba2PartClass", "SCENT_CLASSES", "SCENT_BLOCK_CLASS", "materialForBlockName", "epochEE", "EE_EPOCH_UNIX", "EE_SECONDS",
        pure + "\nreturn { ROW117_SOTOSMTI, ROW117_TOUCH, row117AgeClass, row117ClassBlock, row117PillFrame, row117PillEvent, playRow117 };")(
        BA.ba2PartClass, W.SCENT_CLASSES, W.SCENT_BLOCK_CLASS, IMP.materialForBlockName, W.epochEE, W.EE_EPOCH_UNIX, W.EE_SECONDS);
    } catch (err) { P = null; }
  }
  const msAt = (ee, intoS) => ((ee - 1) * W.EE_SECONDS + W.EE_EPOCH_UNIX + intoS) * 1000;

  const bi = g.indexOf("// ROW117SOTOSMTI-BEGIN");
  pin("PIN-R117-0: game3.js carries the ROW117SOTOSMTI pure block in the carrier region (after ROW103SOTO-END, before ROW104TOTA-BEGIN); its record names row 117, legs So+To+Sm+Ti, and #ee-line with the animate() step and the re-fired m5Seam(117) as the site",
    !!P && bi > g.indexOf("// ROW103SOTO-END") && bi < g.indexOf("// ROW104TOTA-BEGIN") &&
      P.ROW117_SOTOSMTI.row === 117 && P.ROW117_SOTOSMTI.legs === "So+To+Sm+Ti" &&
      /#ee-line/.test(P.ROW117_SOTOSMTI.site) && /m5Seam\(117\)/.test(P.ROW117_SOTOSMTI.site) && /animate\(\)/.test(P.ROW117_SOTOSMTI.site));

  let ti = false, tiNote = "";
  if (P) {
    const ship = 4517;
    const a = P.row117PillFrame(msAt(4600, 0), ship), b = P.row117PillFrame(msAt(4600, 34.9), ship), c = P.row117PillFrame(msAt(4600, 35), ship),
      d = P.row117PillFrame(msAt(4600, 419), ship), e = P.row117PillFrame(msAt(4601, 1), ship);
    ti = !!a && !!b && !!c && !!d && !!e && a.ee === 4600 && a.twelfths === 1 && b.twelfths === 1 && c.twelfths === 2 && d.twelfths === 12 &&
      e.ee === 4601 && e.twelfths === 1 && a.age === 83 && a.past === true &&
      P.row117PillFrame(msAt(4517, 10), ship).past === false && P.row117PillFrame(msAt(4517, 10), ship).age === 0 &&
      P.row117PillFrame(NaN, ship) === null && P.row117PillFrame(msAt(4600, 0), NaN) === null;
    tiNote = `tw ${a && a.twelfths}/${c && c.twelfths}/${d && d.twelfths} -> rollover ${e && e.twelfths}`;
  }
  pin("PIN-R117-1: the Ti leg is the live epoch itself: row117PillFrame(now, SHIP_EE) reads epochEE(now) and the current epoch's 420 s (EE_SECONDS) window — the mark fills one twelfth per 35 s (1 at the epoch's start, 2 at 35 s, 12 near its end) and turns over to 1 at the rollover; age = epochs since the ship EE (0 at it, past = false); garbage resolves null", ti, tiNote);

  let sm = false, smNote = "";
  if (P && BA) {
    const ship = 4517;
    const f0 = P.row117PillFrame(msAt(4517, 5), ship), f1 = P.row117PillFrame(msAt(4600, 5), ship), f5 = P.row117PillFrame(msAt(5100, 5), ship), f10 = P.row117PillFrame(msAt(5600, 5), ship);
    sm = f0.scentClass === "S-COLD" && f1.scentClass === "S-GROWTH" && f5.scentClass === "S-EARTH" && f10.scentClass === "S-STONE" &&
      [f0, f1, f5, f10].every((f) => f.scentClass === BA.ba2PartClass(f.age) && f.hex === W.SCENT_CLASSES[f.scentClass].hex) &&
      !/0x[0-9a-f]{6}|#[0-9a-f]{6}/i.test(pure);
    smNote = `age 0 ${f0.scentClass}, 83 ${f1.scentClass}, 583 ${f5.scentClass}, 1083 ${f10.scentClass}`;
  }
  pin("PIN-R117-2: the Sm class is the build's age on the live epoch clock through the shipped age-class route ba2PartClass(age) (Row 14's parts section: age 0 S-COLD, 83 S-GROWTH, 583 S-EARTH, 1083 S-STONE — the same age wears the same class in both places), state-marked refused, hex only from SCENT_CLASSES, no hex literal", sm, smNote);

  let to = false, toNote = "";
  if (P && IMP) {
    const blocks = ["S-COLD", "S-GROWTH", "S-EARTH", "S-STONE"].map((c) => P.row117ClassBlock(c));
    const firstOf = (c) => Object.keys(W.SCENT_BLOCK_CLASS).find((k) => W.SCENT_BLOCK_CLASS[k] === c);
    const f = P.row117PillFrame(msAt(4517, 5), 4517), fs = P.row117PillFrame(msAt(5600, 5), 4517);
    to = blocks.every((b, i) => b === firstOf(["S-COLD", "S-GROWTH", "S-EARTH", "S-STONE"][i])) && blocks[0] === "GLASS" && blocks[3] === "STONE" &&
      f.material === IMP.materialForBlockName("GLASS") && fs.material === IMP.materialForBlockName("STONE") && fs.material === "M3" &&
      P.ROW117_TOUCH.row === 117 && P.ROW117_TOUCH.action === "A4" && P.row117ClassBlock("nothing") === "";
    toNote = `blocks ${blocks.join(",")} materials ${f.material}/${fs.material}`;
  }
  pin("PIN-R117-3: the To leg is the row's own record ROW117_TOUCH (A4, 0.3; M4_ROWS[117] stays seam:null) on the material that agrees with the class: the FIRST block in GROK-1B's own block table (SCENT_BLOCK_CLASS, table order) wearing it, through materialForBlockName (S-COLD -> GLASS, S-STONE -> STONE M3)", to, toNote);

  let so = false, soNote = "";
  if (P) {
    const ship = 4517;
    const f = P.row117PillFrame(msAt(4600, 5), ship), f2 = P.row117PillFrame(msAt(4601, 5), ship);
    const E = P.row117PillEvent;
    const evOk = E(null, false, false, f) === null && E(null, false, true, f) === "first" && E(4600, true, true, f) === null &&
      E(4600, true, true, f2) === "rollover" && E(4600, true, false, f2) === null && E(null, true, true, f) === null;
    const seams = [], calls = [];
    const kit = { ctx: {}, muted: false, stats: {}, impactSound: (...a) => { calls.push(a); return { ok: 1 }; } };
    P.playRow117(kit, f, (...a) => seams.push(a));
    const at = P.row117PillFrame(msAt(4517, 5), ship); P.playRow117(kit, at, (...a) => seams.push(a));
    so = evOk && seams.length === 2 && seams[0][0] === 117 && seams[0][1] === "ui" && seams[0][2] === "preview" && seams[0][3].value === 0.8 && seams[1][3].value === 0.4 &&
      calls.length === 2 && calls[0][1] === "A4" && calls[0][2] === 0.3 &&
      kit.stats.eePillVoices117 === 2 && kit.stats.r117PillTouches === 2 && P.playRow117(null, f, () => {}) === null;
    soNote = `seams ${JSON.stringify(seams.map((s) => [s[0], s[2], s[3].value]))}`;
  }
  pin("PIN-R117-4: the So leg sounds where it can be heard: row117PillEvent fires 'first' on the first frame with an audio context (after unlock — never before), and 'rollover' at each epoch change thereafter, never otherwise; playRow117 re-fires the row's own seam m5Seam(117, 'ui', 'preview', {value}) with the shipped value (0.8 past the ship EE, 0.4 at it) beside the A4 touch, counted in sfx.stats.eePillVoices117 / r117PillTouches", so, soNote);

  const rt = block("// ROW117-RUNTIME-BEGIN", "// ROW117-RUNTIME-END");
  const an = block("function animate() {", "humTick(now);");
  pin("PIN-R117-5: the legs are wired on #ee-line: animate() steps row117StepPill(now); the runtime reads row117PillFrame(Date.now(), Number(SHIP_EE)), gates sound on sfx.ctx through row117PillEvent and plays playRow117(kit, f, m5Seam); it draws on #ee-line itself — the class underline (scentUiAccent) and a child epoch mark whose fill width = the frame's twelfths — touching the DOM only when the epoch, the twelfth or the class changes; readable in play (eePill117 hook)",
    !!rt && !!an && an.includes("row117StepPill(now)") &&
      rt.includes("row117PillFrame(Date.now(), Number(SHIP_EE))") && rt.includes("row117PillEvent(row117SeenEE, row117Heard, !!(kit && kit.ctx), f)") &&
      rt.includes("playRow117(kit, f, m5Seam)") && rt.includes('$("ee-line")') && rt.includes("line.style.borderBottom = acc") &&
      rt.includes("line.appendChild(row117Mark)") && rt.includes("Math.round(f.fill * 100)") && rt.includes("if (key === row117DrawnKey) return f;") &&
      g.includes("eePill117: () => row117PillLast || null"));

  pin("PIN-R117-G (GUARD): row 117's shipped legs stand as shipped — #ee-line still shows `EE ${SHIP_EE}` with the Q4 ee-pill ' ◆' when the live epoch is past the ship EE (Si/Ta), the load-time m5Seam(117, 'ui', 'preview') call and the data-shape attribute stand, M4_ROWS[117] stays seam:null, and the NF_SHIP_EE stamp is read, never minted",
    g.includes('$("ee-line").textContent = `EE ${SHIP_EE}`;') &&
      g.includes('const q4pill = shapeRecipe("ee-pill", { shipEE: Number(SHIP_EE)') &&
      g.includes('if (q4pill && q4pill.pulse) $("ee-line").textContent += " ◆";') &&
      g.includes('m5Seam(117, "ui", "preview", { value: q4pill && q4pill.pulse ? 0.8 : 0.4 });') &&
      g.includes('$("ee-line").dataset.shape = q4pill ? q4pill.primitive : "";') &&
      g.includes('117: { fam: "M4-F3", feature: "F-GAME-141 EE pill", seam: null') &&
      (g.match(/NF_SHIP_EE:\d+/g) || []).length === 1);

  return { pins };
}
