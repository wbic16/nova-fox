// ROW86-TOSMTATI (EE 4746): PIN-R86-* — F-GAME-124 the Nova Heart
// fully heals (row 86): the missing touch->sound (To), smell->color
// (Sm), taste->shape (Ta) and TIME (Ti) legs at the collection
// itself (animate()'s checkQuest-true branch, the Deep Stone taken).
// FIXTURE: hp is full IMMEDIATELY at collection — PIN-R86-6 runs the
// branch and checks it; the Ti leg is presentation only.
// runRow86ToSmTaTi(gameUrl) reads one tree's game3.js (+ its
// world.js beside it) and returns { pins: [{ id, ok, note }] }.
// test3.mjs runs it on this tree (every pin must pass) and on
// pristine demo368 (the base). On demo368 every leg pin (0-5)
// must FAIL by name and the GUARD (G) and the fixture pin (6) must PASS.
import { readFileSync } from "node:fs";

export async function runRow86ToSmTaTi(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };

  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe, m6FamilyOf, row86HealShape: typeof row86HealShape === \"function\" ? row86HealShape : undefined };")();
  } catch (err) { H = null; }
  let IMP = null;
  try {
    const i = g.indexOf("const IMPACT_MATERIALS");
    const j = g.indexOf("function impactRecipe");
    if (i >= 0 && j > i) IMP = new Function(g.slice(i, j) + "; return { materialForBlockName };")();
  } catch (err) { IMP = null; }

  let P = null;
  const pure = block("// ROW86TOSMTATI-BEGIN", "// ROW86TOSMTATI-END");
  if (pure && H && IMP) {
    try {
      P = new Function("row86HealShape", "scentClassForBlock", "SCENT_CLASSES", "materialForBlockName",
        pure + "\nreturn { ROW86_TOSMTATI, ROW86_TOUCH, ROW86_STAGES, ROW86_STEP_MS, ROW86_HOLD_MS, row86ScentClass, row86HealFrame, playRow86Touch };")(
        H.row86HealShape, W.scentClassForBlock, W.SCENT_CLASSES, IMP.materialForBlockName);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW86TOSMTATI-BEGIN");
  pin("PIN-R86-0: game3.js carries the ROW86TOSMTATI pure block in the carrier region (after ROW103SOTO-END, before ROW104TOTA-BEGIN); its record names row 86, legs To+Sm+Ta+Ti, and animate()'s checkQuest-true branch (the Deep Stone, the piece of the Nova Heart) as the site",
    !!P && bi > g.indexOf("// ROW103SOTO-END") && bi < g.indexOf("// ROW104TOTA-BEGIN") &&
      P.ROW86_TOSMTATI.row === 86 && P.ROW86_TOSMTATI.legs === "To+Sm+Ta+Ti" &&
      /checkQuest/.test(P.ROW86_TOSMTATI.site) && /Deep Stone/.test(P.ROW86_TOSMTATI.site));

  let to = false, toNote = "";
  if (P && IMP) {
    const calls = [];
    const kit = { ctx: {}, muted: false, stats: {}, impactSound: (...a) => { calls.push(a); return { ok: 1 }; } };
    P.playRow86Touch(kit, P.row86HealFrame(1, 10, 0)); P.playRow86Touch(kit, P.row86HealFrame(10, 10, 0));
    const muted = { ctx: {}, muted: true, stats: {}, impactSound: () => ({ ok: 1 }) };
    P.playRow86Touch(muted, P.row86HealFrame(1, 10, 0));
    to = calls.length === 2 && calls[0][0] === IMP.materialForBlockName("DEEPSTONE") && calls[0][0] === "M3" && calls[0][1] === "A7" &&
      Math.abs(calls[0][2] - 0.75) < 1e-9 && Math.abs(calls[1][2] - 0.3) < 1e-9 &&
      kit.stats.r86HeartTouches === 2 && !muted.stats.r86HeartTouches && P.ROW86_TOUCH.row === 86 && P.playRow86Touch(null, P.row86HealFrame(1, 10, 0)) === null &&
      !/^\s*86:/m.test(block("const M4_ROWS", "function m4Resolve") || "") && !/^\s*86:/m.test(block("const M4B_ASSIGN", "function m4bResolve") || "");
    toNote = `calls ${JSON.stringify(calls.map((c) => c.slice(0, 3)))}`;
  }
  pin("PIN-R86-1: the To leg is the row's own record ROW86_TOUCH (no M4/M4B row 86 entry exists or is added): the shipped pickup envelope A7 on the Heart's setting materialForBlockName('DEEPSTONE') = M3, force 0.3 + 0.5 x restored/maxHp (0.75 from 1 of 10, 0.3 when already whole), counted in sfx.stats.r86HeartTouches (not when muted)", to, toNote);

  let sm = false, smNote = "";
  if (P) {
    const f = P.row86HealFrame(1, 10, 0);
    sm = P.row86ScentClass() === "S-STONE" && P.row86ScentClass() === W.scentClassForBlock("DEEPSTONE") && !W.SCENT_CLASSES["S-STONE"].state &&
      !!f && f.hex === W.SCENT_CLASSES["S-STONE"].hex && !/0x[0-9a-f]{6}|#[0-9a-f]{6}/i.test(pure);
    smNote = `class ${P.row86ScentClass()}`;
  }
  pin("PIN-R86-2: the Sm class is what was collected, through GROK-1B's block rows: scentClassForBlock('DEEPSTONE') = S-STONE (touch and smell agree: M3 / S-STONE), not state-marked; the hex comes from SCENT_CLASSES and no hex literal stands in the block", sm, smNote);

  let ta = false, taNote = "";
  if (P && H) {
    const f = P.row86HealFrame(1, 10, 0), fw = P.row86HealFrame(10, 10, 0), fz = P.row86HealFrame(0, 10, 0);
    const q4 = block("// Q4-BEGIN", "// Q4-END") || "";
    const shapeInQ4 = q4.includes("function row86HealShape(arcFraction) {\n  return shapeRecipe(\"heart-piece\", { arcFraction });\n}") &&
      H.row86HealShape(0.4).primitive === "heart-arc" && H.row86HealShape(0.4).fill === 0.4;
    ta = shapeInQ4 && !!f && !!fw && !!fz && f.classId === "heart-piece" && f.family === "ROUND" && H.m6FamilyOf("heart-piece") === "ROUND" &&
      f.primitive === "heart-arc" && f.verb === "FILL" &&
      f.restored === 9 && f.restoredTwelfths === 11 && fw.restored === 0 && fw.restoredTwelfths === 0 && fz.restoredTwelfths === 12 &&
      Math.abs(f.fill - (0.1 + 0.9 / 6)) < 1e-9 && fw.fill === 1 &&
      P.row86HealFrame(1, 0, 0) === null && P.row86HealFrame(NaN, 10, 0) === null && P.row86HealFrame(1, 10, -1) === null;
    taNote = f ? `restored ${f.restored} tw ${f.restoredTwelfths} stage0 fill ${f.fill.toFixed(3)}` : "no frame";
  }
  pin("PIN-R86-3: the Ta frame is the heal itself through the M6 resolver: row86HealShape (standing in the Q4/M6 resolver region beside Row 19's heart-arc disc) resolves shapeRecipe('heart-piece', {arcFraction}) -> family ROUND (give, heal, carry), primitive heart-arc, verb FILL; the arc starts at the hp the fox had and fills to whole; restored twelfths = round(12 x restored/maxHp) (1 of 10 -> 11, already whole -> 0, from 0 -> 12); garbage resolves null", ta, taNote);

  let ti = false, tiNote = "";
  if (P) {
    const S = P.ROW86_STAGES, T = P.ROW86_STEP_MS, Hd = P.ROW86_HOLD_MS;
    const fills = []; for (let s = 0; s < S; s++) fills.push(P.row86HealFrame(1, 10, s * T + 1).fill);
    const hold0 = P.row86HealFrame(1, 10, S * T), holdMid = P.row86HealFrame(1, 10, S * T + Hd / 2);
    ti = S === 6 && T === 250 && Hd === 1500 &&
      fills.every((v, i) => i === 0 || v > fills[i - 1]) && Math.abs(fills[S - 1] - 1) < 1e-9 &&
      P.row86HealFrame(1, 10, 0).stage === 0 && P.row86HealFrame(1, 10, 3 * T + 5).stage === 3 &&
      !!hold0 && hold0.settling === false && hold0.fill === 1 && Math.abs(hold0.opacity - 1) < 1e-9 &&
      !!holdMid && Math.abs(holdMid.opacity - 0.5) < 1e-9 && P.row86HealFrame(1, 10, S * T + Hd) === null &&
      P.row86HealFrame(1, 10, 0).hpNow === 10 && P.row86HealFrame(1, 10, 2 * T).hpNow === 10;
    tiNote = `fills ${fills.map((v) => v.toFixed(2)).join(",")}`;
  }
  pin("PIN-R86-4: the Ti leg is a staged PRESENTATION: ROW86_STAGES 6 x ROW86_STEP_MS 250 ms, the mark's arc rising at every stage from the old hp to whole (whole at the last stage), then held whole and faded over ROW86_HOLD_MS 1500 ms (opacity 0.5 half-way), then gone; every frame records hpNow = maxHp — the presentation settles, the hp does not", ti, tiNote);

  const rt = block("// ROW86-RUNTIME-BEGIN", "// ROW86-RUNTIME-END");
  const qi = g.indexOf("    if (sub.checkQuest(bx, Math.floor(state.pos.y), bz) ||");
  const qb = qi >= 0 ? g.slice(qi, g.indexOf("  questWasDone = sub.questDone;", qi)) : "";
  const an = block("function animate() {", "humTick(now);");
  pin("PIN-R86-5: the legs are wired at the collection and drawn on the row's own surface: the quest branch reads const r86Before = state.hp BEFORE state.hp = state.maxHp and calls row86Collect(r86Before, state.maxHp, ...) after syncHud; animate() steps row86StepHeal(now); the runtime plays playRow86Touch and draws the heal mark beside #hearts (fill height = the frame's arc fill, background = scentUiAccent of the class, opacity = the frame's fade), hidden when the presentation ends; readable in play (heartHeal86 hook)",
    !!rt && !!an && qb.length > 0 &&
      qb.indexOf("const r86Before = state.hp;") >= 0 && qb.indexOf("const r86Before = state.hp;") < qb.indexOf("state.hp = state.maxHp;") &&
      qb.indexOf("row86Collect(r86Before, state.maxHp, performance.now())") > qb.indexOf("syncHud();") &&
      an.includes("row86StepHeal(now)") &&
      rt.includes("playRow86Touch(") && rt.includes('$("hearts")') && rt.includes("insertBefore(row86Mark, hearts.nextSibling)") &&
      rt.includes("Math.round(f.fill * 100)") && rt.includes("scentUiAccent(f.scentClass)") && rt.includes("row86Mark.style.opacity = String(f.opacity)") &&
      rt.includes('row86Mark.style.display = "none"') &&
      g.includes("heartHeal86: () => row86HealLast || null"));

  // FIXTURE pin: execute the quest branch (lifted verbatim) with stubs — a fox at 1 hp reads full hp right after it.
  let fx = false, fxNote = "";
  try {
    const head = "    if (sub.checkQuest(bx, Math.floor(state.pos.y), bz) ||";
    const a = g.indexOf(head);
    let i = g.indexOf("{", a), depth = 0;
    for (; i < g.length; i++) { if (g[i] === "{") depth++; else if (g[i] === "}" && --depth === 0) break; }
    const branch = g.slice(a, i + 1);
    const state = { hp: 1, maxHp: 10, pos: { y: 5 }, gravDir: 1 };
    const noop = () => {};
    const seen = [];
    const run = new Function("state", "sub", "bx", "bz", "PHEIGHT", "recordSnapshot", "playBeat", "banterFire", "banterHallEnterAt", "performance", "sfx", "flashPortal", "toast", "BEAT_LINES", "beginSlidersPull", "guideNotify", "syncHud", "syncReadout",
      branch);
    run(state, { checkQuest: () => true }, 0, 0, 1.6, () => seen.push(state.hp), noop, noop, 0, { now: () => 0 }, { chime: noop, melody: noop }, noop, noop, {}, noop, noop, () => seen.push(state.hp), noop);
    fx = state.hp === 10 && seen.length === 2 && seen.every((v) => v === 10);
    fxNote = `hp after ${state.hp}, at snapshot/hud ${seen.join(",")}`;
  } catch (err) { fx = false; fxNote = String(err && err.message); }
  pin("PIN-R86-6 (FIXTURE, passes on both trees): F-GAME-124 / Will EE 1856 — the quest branch, executed with a fox at 1 hp, leaves hp FULL immediately (10 of 10), already full at its recordSnapshot and its syncHud; nothing this row adds stages or delays the hp", fx, fxNote);

  pin("PIN-R86-G (GUARD): row 86's shipped legs stand as shipped — the quest branch still heals as its first effect (state.hp = state.maxHp before recordSnapshot('quest')), still plays BEAT-quest, sfx.chime and the quest fanfare melody (So), flashes the portal and toasts the beat (Si), still arms beginSlidersPull, and the heart-piece class is still the codified ROUND heart-arc",
    qb.indexOf("state.hp = state.maxHp;") >= 0 && qb.indexOf("state.hp = state.maxHp;") < qb.indexOf('recordSnapshot("quest")') &&
      qb.includes('playBeat("BEAT-quest")') && qb.includes("sfx.chime();") && qb.includes("sfx.melody([1, 4, 9, 11, 9], { gap: 130 });") &&
      qb.includes("flashPortal();") && qb.includes('toast(BEAT_LINES["BEAT-quest"], 9000);') && qb.includes("beginSlidersPull();") &&
      !qb.includes("if (state.hp") && !qb.includes("state.hp +") && !qb.includes("state.hp = Math.min") &&
      g.includes('case "heart-piece": {'));

  return { pins };
}
