// ROW30-SOSMTA (EE 4737): PIN-R30-* — F-GAME-44 no dead zone in
// the bubble (row 30): the missing sound (So), smell->color (Sm)
// and taste->shape (Ta) legs at the bubble's admission edge (the
// engaged/aggro edge where m4bTouch(30) sounds).
// runRow30SoSmTa(gameUrl) reads one tree's game3.js (+ its
// world.js beside it) and returns { pins: [{ id, ok, note }] }.
// test3.mjs runs it on this tree (every pin must pass) and on
// pristine demo368 (the base). On demo368 every leg pin (0-4)
// must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow30SoSmTa(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };

  // The shipped M6 resolver, extracted verbatim from this tree's Q4 block.
  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe, m6FamilyOf };")();
  } catch (err) { H = null; }
  // The shipped kind->material resolver, extracted verbatim (IMPACT_KIND_MATERIAL + materialForKind).
  let MK = null;
  try {
    const i = g.indexOf("const IMPACT_KIND_MATERIAL");
    const j = g.indexOf("function materialForKind(kind)");
    const k = j >= 0 ? g.indexOf("\n}\n", j) : -1;
    if (i >= 0 && j > i && k > j) MK = new Function(g.slice(i, k + 3) + "; return { materialForKind };")();
  } catch (err) { MK = null; }

  let P = null;
  const pure = block("// ROW30SOSMTA-BEGIN", "// ROW30SOSMTA-END");
  if (pure && H && MK) {
    try {
      P = new Function("shapeRecipe", "scentClassFor", "SCENT_CLASSES", "SCENT_UI_ALPHA_MAX", "materialForKind",
        pure + "\nreturn { ROW30_SOSMTA, ROW30_NEIGHBOUR_CELLS, row30BubbleScentClass, row30BubbleHex, row30BubbleTwelfths, row30BubbleFrame, playRow30Voice };")(
        H.shapeRecipe, W.scentClassFor, W.SCENT_CLASSES, W.SCENT_UI_ALPHA_MAX, MK.materialForKind);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW30SOSMTA-BEGIN");
  pin("PIN-R30-0: game3.js carries the ROW30SOSMTA pure block in the carrier region (after ROW103SOTO-END, before ROW104TOTA-BEGIN); its record names row 30, legs So+Sm+Ta, and the bubble's admission edge beside m4bTouch(30) as the site",
    !!P && bi > g.indexOf("// ROW103SOTO-END") && bi < g.indexOf("// ROW104TOTA-BEGIN") &&
      P.ROW30_SOSMTA.row === 30 && P.ROW30_SOSMTA.legs === "So+Sm+Ta" && /admission/.test(P.ROW30_SOSMTA.site) && /m4bTouch\(30\)/.test(P.ROW30_SOSMTA.site));

  let sm = false, smNote = "";
  if (P) {
    const kinds = ["husk", "guardian", "mesa", "pale", "moss", "flicker", "smallone", "bloom", "wisp"];
    sm = kinds.every((k) => P.row30BubbleScentClass(k) === W.scentClassFor(k) && P.row30BubbleHex(k) === W.SCENT_CLASSES[W.scentClassFor(k)].hex) &&
      P.row30BubbleScentClass("husk") === "S-EMBER" && P.row30BubbleHex("husk") === 0xff5a00 &&
      P.row30BubbleScentClass("nobody") === null && P.row30BubbleHex(null) === null &&
      kinds.every((k) => P.row30BubbleScentClass(k) !== "S-DANGER") &&
      !/0x[0-9a-f]{6}|#[0-9a-f]{6}/i.test(pure) && !/S-DANGER["']\s*[,;)]/.test(pure.replace(/\/\/.*$/gm, ""));
    smNote = `husk ${P.row30BubbleScentClass("husk")} moss ${P.row30BubbleScentClass("moss")}`;
  }
  pin("PIN-R30-1: the Sm class resolves through the GROK-1B table, never by hand: row30BubbleScentClass(kind) = scentClassFor(kind) (what came into the bubble is what it smells of — the same kind the To leg's ctxkind material reads), state-marked S-DANGER refused, an unknown kind null; the hex comes from SCENT_CLASSES and no hex literal stands in the block", sm, smNote);

  let ta = false, taNote = "";
  if (P && H) {
    const rec = H.shapeRecipe("block", {});
    const f1 = P.row30BubbleFrame("husk", 1), f4 = P.row30BubbleFrame("moss", 4), f8 = P.row30BubbleFrame("mesa", 8), f9 = P.row30BubbleFrame("mesa", 11);
    ta = !!rec && rec.family === "ANGULAR" && H.m6FamilyOf("block") === "ANGULAR" && !!f1 && !!f4 && !!f8 && !!f9 &&
      f1.classId === "block" && f1.family === "ANGULAR" && f1.primitive === "cube" && f1.verb === "FILL" && f1.segments === 12 &&
      f1.twelfths === 2 && f4.twelfths === 6 && f8.twelfths === 12 && f9.twelfths === 12 && f9.count === 8 && f8.fill === 1 &&
      P.ROW30_NEIGHBOUR_CELLS === 8 &&
      f1.scentClass === "S-EMBER" && f1.hex === 0xff5a00 && f1.alpha === W.SCENT_UI_ALPHA_MAX && f4.scentClass === "S-GROWTH" &&
      P.row30BubbleFrame("husk", 0) === null && P.row30BubbleFrame("husk", -2) === null && P.row30BubbleFrame("husk", NaN) === null &&
      P.row30BubbleTwelfths(3) === 5;
    taNote = f1 ? `tw ${f1.twelfths}/${f4 && f4.twelfths}/${f8 && f8.twelfths} family ${f1.family} verb ${f1.verb}` : "no frame";
  }
  pin("PIN-R30-2: the Ta frame is the bubble's own cell through the M6 resolver: shapeRecipe('block') -> family ANGULAR (hold, guard), primitive cube, verb FILL (one of GROK-1C's five) in 12 perimeter segments, twelfths = ceil(12 x pressure / 8) of the 8 neighbour cells (1 body -> 2, 3 -> 5, 4 -> 6, 8+ -> 12); the frame carries the admitted kind's class at the SCENT_UI_ALPHA_MAX cap; no body -> null", ta, taNote);

  let so = false, soNote = "";
  if (P && MK) {
    const calls = [];
    const kit = { ctx: {}, muted: false, stats: {}, impactSound: (...a) => { calls.push(a); return { ok: 1 }; } };
    const r1 = P.playRow30Voice(kit, "husk", 1), r8 = P.playRow30Voice(kit, "mesa", 9), r0 = P.playRow30Voice(kit, "husk", 0);
    const muted = { ctx: {}, muted: true, stats: {}, impactSound: () => ({ ok: 1 }) };
    P.playRow30Voice(muted, "husk", 1);
    so = !!r1 && !!r8 && r0 === null && calls.length === 2 &&
      calls[0][0] === MK.materialForKind("husk") && calls[0][1] === "A10" && Math.abs(calls[0][2] - 0.25) < 1e-9 &&
      calls[1][0] === MK.materialForKind("mesa") && calls[1][1] === "A10" && Math.abs(calls[1][2] - 0.6) < 1e-9 &&
      kit.stats.bubbleAdmits30 === 2 && !muted.stats.bubbleAdmits30 &&
      P.playRow30Voice(null, "husk", 1) === null &&
      !/m5Seam|"press"/.test(pure.replace(/\/\/.*$/gm, ""));
    soNote = `calls ${JSON.stringify(calls)}`;
  }
  pin("PIN-R30-3: the So leg is the bubble's own voice, keyed to its own state: playRow30Voice(kit, kind, count) plays the shipped held envelope A10 (E-HOLD: the bubble holds) on the admitted kind's material (materialForKind, the M4B row 30 ctxkind rule) at a force keyed to the bubble's pressure (0.25 at one body, 0.6 at a full 8-cell edge), counted in sfx.stats.bubbleAdmits30 (not when muted); no body or no kit sounds nothing; Row 56's press (m5Seam) is not used", so, soNote);

  const sm2 = block("function syncMonsterMeshes(dt,frameNow) {", "if (syncHpBarSprite(m)) barSeen.add(m.id);");
  const rt = block("// ROW30-RUNTIME-BEGIN", "// ROW30-RUNTIME-END");
  pin("PIN-R30-4: the legs are wired at the row's own event and drawn on the bubble's own surface: the admission line calls row30BubbleAdmit(m.kind) right after m4bTouch(30, { kind: m.kind }) inside the same first-admission branch; syncMonsterMeshes steps row30StepBubble each frame; the runtime places the 12-segment outline at the fox's own cell (cellOfBlock, 2-block cell centre), colours each segment with the frame's hex, lights the first twelfths at the frame's alpha, hides it when no admitted body stands; the frame is readable in play (bubbleShape30 hook)",
    !!sm2 && !!rt &&
      sm2.includes("m4bAdmitted.add(m.id); m4bTouch(30, { kind: m.kind }); if (typeof row30BubbleAdmit === \"function\") row30BubbleAdmit(m.kind); }") &&
      sm2.indexOf("row30StepBubble()") >= 0 && sm2.indexOf("row30StepBubble()") < sm2.indexOf("for (const m of sub.monsters)") &&
      rt.includes("cellOfBlock(Math.floor(state.pos.x))") && rt.includes("cx * 2 + 1") &&
      rt.includes("segs[i].material.color.setHex(f.hex)") && rt.includes("i < f.twelfths ? f.alpha") &&
      rt.includes("row30BubbleMesh.visible = false") && rt.includes("playRow30Voice(kit, kind, row30AdmittedCount())") &&
      g.includes("bubbleShape30: () => row30BubbleShapeLast || null"));

  pin("PIN-R30-G (GUARD): row 30's shipped legs stand as shipped — M4B_ASSIGN[30] keeps its A7 ctxkind record at the admission seam, the admission still sounds m4bTouch(30, { kind: m.kind }) once per admission and releases on the falling edge, Row 56's aggro press m5Seam(56, 'ui', 'press') still stands on its own line (untouched), world.js _monsterEnterable still refuses the fox's cell (Si), and shapeRecipe('block') is still the codified cube",
    g.includes('30: { fam: "M4B-F1", feature: "F-GAME-44 no dead zone in the bubble", action: "A7", mat: "ctxkind", force: 0.4, seam: "syncMonsterMeshes') &&
      g.includes("m4bAdmitted.add(m.id); m4bTouch(30, { kind: m.kind });") &&
      g.includes("else if (!adm && m4bAdmitted.has(m.id)) m4bAdmitted.delete(m.id);") &&
      g.includes('if (m.aggro && !m._m5Aggro) { m._m5Aggro = true; m5Seam(56, "ui", "press"); }') &&
      typeof W.Subspace === "function" &&
      /_monsterEnterable\(m, cx, cy\) \{\s*if \(this\._playerCell && cx === this\._playerCell\.x && cy === this\._playerCell\.y\) return false;/.test(readFileSync(new URL("./world.js", gameUrl), "utf8")) &&
      g.includes('case "block": // codified at the table level only'));

  return { pins };
}
