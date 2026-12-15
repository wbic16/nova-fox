// ROW11PLATE (EE 4735): PIN-R11P-* — G-12 portraits (row 11): the
// portrait PLATES' own touch (To), scent (Sm) and time (Ti),
// pre-registered. runRow11Plate(gameUrl) reads one tree's game3.js
// (+ world.js) and returns { pins }. On pristine demo368 every leg
// pin (0-4) must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow11Plate(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  let Q2 = null;
  try {
    const q = block("// Q2-IMPACT-BEGIN", "function impactRecipe(");
    if (q) Q2 = new Function(q + "; return { materialForKind };")();
  } catch (err) { Q2 = null; }
  let P = null;
  const base11 = block("// ROW11TOSMTI-BEGIN", "// ROW11TOSMTI-END");
  const pure = block("// ROW11PLATE-BEGIN", "// ROW11PLATE-END");
  if (base11 && pure && Q2) {
    try {
      P = new Function("scentClassFor", "SCENT_CLASSES", "materialForKind",
        base11 + "\n" + pure + "\nreturn { ROW11_PLATE, ROW11_PLATE_TOUCH, ROW11_PLATE_STAGES, ROW11_TICK_MS, row11PlateTouchResolve, row11PlateStageFrame };")(
        W.scentClassFor, W.SCENT_CLASSES, Q2.materialForKind);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW11PLATE-BEGIN");
  pin("PIN-R11P-0: game3.js carries the ROW11PLATE block immediately after ROW11TOSMTI-END; its record names row 11, the plate legs, and the #portrait click / #intro-portrait site",
    !!P && bi === g.indexOf("// ROW11TOSMTI-END") + "// ROW11TOSMTI-END\n\n".length &&
      P.ROW11_PLATE.row === 11 && /plate/.test(P.ROW11_PLATE.legs) && /#portrait/.test(P.ROW11_PLATE.site) && /#intro-portrait/.test(P.ROW11_PLATE.site));

  let to = false, toNote = "";
  if (P) {
    const f = P.row11PlateTouchResolve("fox"), h = P.row11PlateTouchResolve("husk");
    to = !!f && f.material === Q2.materialForKind("fox") && f.action === "A7" && f.force === 0.3 && f.kind === "fox" && f.row === "11" &&
      !!h && h.material === Q2.materialForKind("husk") && P.row11PlateTouchResolve("") === null && P.row11PlateTouchResolve(null) === null;
    toNote = f ? `fox ${f.material}/${f.action}/${f.force}` : "none";
  }
  pin("PIN-R11P-1: the To leg is the touched portrait's own contact: row11PlateTouchResolve(kind) resolves the subject's material through materialForKind (fox -> its own flesh, the kind:fox route), action A7, force 0.3, keyed to the kind touched; invalid kinds resolve null", to, toNote);

  let smti = false, stNote = "";
  if (P) {
    const s0 = P.row11PlateStageFrame("husk", 1000, 1000, 0.35), sH = P.row11PlateStageFrame("husk", 1000, 2050, 0.35),
      sF = P.row11PlateStageFrame("husk", 1000, 3100, 0.35), sL = P.row11PlateStageFrame("husk", 1000, 60000, 0.35);
    smti = P.ROW11_TICK_MS === 2100 && P.ROW11_PLATE_STAGES === 12 &&
      !!s0 && s0.stage === 0 && s0.alpha === 0 && !!sH && sH.stage === 6 && sH.alpha === 0.175 &&
      !!sF && sF.stage === 12 && sF.alpha === 0.35 && sF.risen === true && !!sL && sL.stage === 12 &&
      sH.scentClass === "S-EMBER" && sH.scentClass === W.scentClassFor("husk") && sH.hex === W.SCENT_CLASSES["S-EMBER"].hex &&
      P.row11PlateStageFrame("fox", 1000, 2000, 0.35) === null && P.row11PlateStageFrame("husk", 0, 10, 0.35) === null &&
      P.row11PlateStageFrame("husk", 5000, 4000, 0.35) === null;
    stNote = `stages ${[s0, sH, sF].map((x) => x && `${x.stage}@${x.alpha}`)}`;
  }
  pin("PIN-R11P-2: Sm + Ti on the intro plate itself — row11PlateStageFrame resolves the shown subject's GROK-1B class (husk = S-EMBER, hex from SCENT_CLASSES; a classless subject such as the fox resolves null, never a lent class) and rises its alpha in twelve stages across ROW11_TICK_MS 2100 (0 at the showing, cap/2 at half, the cap at the window's end, held after)", smti, stNote);

  pin("PIN-R11P-3: the plate legs are WIRED and DRAWN on the plates, never data-only: #portrait (the fox's HUD plate) has a click handler sounding row11PlateTouch('fox'); row11StepPlate rides animate() beside row11StepPortrait and draws the class glow on #intro-portrait at the stage alpha through scentUiAccent (dataset row11plate / plateStage); row11PlateTouch plays sfx.impactSound and counts r11PlateTouches; the plateTouch11 / plateStage11 hooks expose the frames",
    g.includes('$("portrait").addEventListener("click", () => row11PlateTouch("fox")); // ROW11') &&
      /row11StepPortrait\(now\);[^\n]*\n  row11StepPlate\(now\); \/\/ ROW11/.test(g) &&
      g.includes('const plate = typeof $ === "function" ? $("intro-portrait") : null;') &&
      g.includes("plate.dataset.row11plate = f.scentClass;") && g.includes("if (acc) plate.style.boxShadow = `0 0 10px 2px ${acc}`;") &&
      g.includes("sfx.stats.r11PlateTouches = (sfx.stats.r11PlateTouches || 0) + 1;") &&
      g.includes("plateTouch11: () => row11PlateTouchLast || null") && g.includes("plateStage11: () => row11PlateStageLast || null"));

  pin("PIN-R11P-4: the plates' shipped drawing is untouched and the time carrier is row 11's own: drawPortrait still draws the fox plate through drawPortraitFor, and row11StepPlate reads only the row's own showing record (row11PortraitShownAt / row11PortraitKind) — never formAnimT (row 2's clock) or Joy's state",
    g.includes('function drawPortrait() {\n  drawPortraitFor("fox", $("portrait"));\n}') &&
      (() => { const i = g.indexOf("function row11StepPlate(now)"); const j = i >= 0 ? g.indexOf("\n}\n", i) : -1; const b = i >= 0 && j > i ? g.slice(i, j) : "";
        return b.includes("row11PortraitShownAt") && b.includes("row11PortraitKind") && !/formAnimT|_joyPortraitKey|joySpeaking/.test(b); })());

  pin("PIN-R11P-G (GUARD): row 11's shipped portrait legs stand — drawPortrait draws the fox's HUD plate through drawPortraitFor, the intro card canvas #intro-portrait stands in the page, and M4_ROWS[11] is still recorded",
    g.includes('function drawPortrait() {\n  drawPortraitFor("fox", $("portrait"));\n}') &&
      readFileSync(new URL("./page3.html", gameUrl), "utf8").includes('<canvas id="intro-portrait" width="72" height="72"></canvas>') &&
      /\n  11: \{ fam: "M4-F\d"/.test(g));

  return { pins };
}
