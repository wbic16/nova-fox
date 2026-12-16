// ROW97-SOTOSMTA (EE 4748): PIN-R97-* — F-GAME-127 enemies walk,
// never teleport (row 97): the missing sound (So), touch->sound (To),
// smell->color (Sm) and taste->shape (Ta) legs, keyed to an enemy's
// step along its interpolated walk (syncMonsterMeshes).
// runRow97SoToSmTa(gameUrl) reads one tree's game3.js (+ its
// world.js beside it) and returns { pins: [{ id, ok, note }] }.
// test3.mjs runs it on this tree (every pin must pass) and on
// pristine demo368 (the base). On demo368 every leg pin (0-5)
// must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow97SoToSmTa(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };

  let H = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe, m6FamilyOf };")();
  } catch (err) { H = null; }
  let IMP = null;
  try {
    const i = g.indexOf("const IMPACT_MATERIALS");
    const j = g.indexOf("function impactRecipe");
    if (i >= 0 && j > i) IMP = new Function(g.slice(i, j) + "; return { IMPACT_MATERIALS, IMPACT_ACTIONS, materialForKind, materialForBlockName };")();
  } catch (err) { IMP = null; }

  let P = null;
  const pure = block("// ROW97SOTOSMTA-BEGIN", "// ROW97SOTOSMTA-END");
  if (pure && H && IMP) {
    try {
      P = new Function("shapeRecipe", "scentClassFor", "SCENT_CLASSES", "SCENT_UI_ALPHA_MAX", "IMPACT_MATERIALS", "IMPACT_ACTIONS", "materialForKind", "materialForBlockName",
        pure + "\nreturn { ROW97_SOTOSMTA, ROW97_TOUCH, ROW97_STRIDE_CELLS, ROW97_REST_MS, ROW97_MARK_MS, row97Walks, row97Advance, row97Accumulate, row97StepFrame, playRow97Footfall, playRow97Touch };")(
        H.shapeRecipe, W.scentClassFor, W.SCENT_CLASSES, W.SCENT_UI_ALPHA_MAX, IMP.IMPACT_MATERIALS, IMP.IMPACT_ACTIONS, IMP.materialForKind, IMP.materialForBlockName);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW97SOTOSMTA-BEGIN");
  pin("PIN-R97-0: game3.js carries the ROW97SOTOSMTA pure block in the carrier region (after ROW103SOTO-END, before ROW104TOTA-BEGIN); its record names row 97, legs So+To+Sm+Ta, and the interpolated walk in syncMonsterMeshes (ip127, MONSTER_SNAP_CELLS) as the site",
    !!P && bi > g.indexOf("// ROW103SOTO-END") && bi < g.indexOf("// ROW104TOTA-BEGIN") &&
      P.ROW97_SOTOSMTA.row === 97 && P.ROW97_SOTOSMTA.legs === "So+To+Sm+Ta" &&
      /syncMonsterMeshes/.test(P.ROW97_SOTOSMTA.site) && /ip127/.test(P.ROW97_SOTOSMTA.site) && /MONSTER_SNAP_CELLS/.test(P.ROW97_SOTOSMTA.site));

  // the step: walk a body along an interpolated path frame by frame
  let st = false, stNote = "";
  if (P) {
    let acc = 0, steps = 0, prev = { px: 0, py: 0 };
    for (let k = 1; k <= 100; k++) { const cur = { px: k * 0.05, py: 0 }; const d = P.row97Advance(prev, cur, W.MONSTER_SNAP_CELLS); const r = P.row97Accumulate(acc, d); acc = r.acc; if (r.stepped) steps++; prev = cur; }
    const snap = P.row97Advance({ px: 0, py: 0 }, { px: W.MONSTER_SNAP_CELLS + 0.5, py: 0 }, W.MONSTER_SNAP_CELLS);
    st = steps === 5 && snap === null && P.row97Advance(null, { px: 0, py: 0 }, 2) === null &&
      P.row97Advance({ px: 0, py: 0 }, { px: NaN, py: 0 }, 2) === null &&
      P.ROW97_STRIDE_CELLS === 1 && P.ROW97_REST_MS === 2 * W.MONSTER_TICK_MS && P.ROW97_MARK_MS === 2 * W.MONSTER_TICK_MS &&
      ["husk", "flicker", "moss", "bouncer", "smallone", "mesa"].every((k) => P.row97Walks(k)) &&
      !P.row97Walks("wisp") && !P.row97Walks("guardian") && !P.row97Walks("nobody");
    stNote = `5 cells walked -> ${steps} steps; snap jump -> ${snap}`;
  }
  pin("PIN-R97-1: the step is read off the walk itself: the distance walked along the interpolated path accumulates and every ROW97_STRIDE_CELLS (1 cell) crossed is one step (5 cells walked in 100 frames -> 5 steps); a frame jump over MONSTER_SNAP_CELLS is a re-placement and is never a step; the rest gap and the print's life are two MONSTER_TICK_MS; every walking kind steps, the wisp (stationary) and the guardian (his stride's own captainPegStrike seam) do not", st, stNote);

  let so = false, soNote = "";
  if (P && IMP) {
    const calls = [];
    const kit = { ctx: {}, muted: false, stats: {}, noise: (o) => calls.push(o) };
    const fh = P.row97StepFrame("husk", "STONE", 1, 1), fb = P.row97StepFrame("bouncer", "STONE", 1, 0.5), ff = P.row97StepFrame("husk", "STONE", 1, 0);
    P.playRow97Footfall(kit, fh); P.playRow97Footfall(kit, fb); const silent = P.playRow97Footfall(kit, ff);
    const mh = IMP.IMPACT_MATERIALS[IMP.materialForKind("husk")], mb = IMP.IMPACT_MATERIALS[IMP.materialForKind("bouncer")];
    so = calls.length === 2 && silent === null &&
      calls[0].freq === mh.baseFreq / 2 && calls[0].type === mh.filterType && calls[1].freq === mb.baseFreq / 2 && calls[1].type === mb.filterType &&
      calls[0].freq !== calls[1].freq && Math.abs(calls[0].peak - 0.06) < 1e-9 && Math.abs(calls[1].peak - 0.03) < 1e-9 &&
      Math.abs(calls[0].decay - IMP.IMPACT_ACTIONS.A8.decay * 2) < 1e-9 &&
      kit.stats.footfalls97 === 2 && P.playRow97Footfall(null, fh) === null &&
      !/captainPegStrike\(|honeybear|m5Seam|signatureVoice/.test(pure.replace(/\/\/.*$/gm, ""));
    soNote = `husk ${calls[0] && calls[0].freq}Hz ${calls[0] && calls[0].type}, bouncer ${calls[1] && calls[1].freq}Hz ${calls[1] && calls[1].type}`;
  }
  pin("PIN-R97-2: the So leg is each walker's own footfall: a burst through the shipped kit.noise filtered at its own body material (materialForKind -> IMPACT_MATERIALS filterType at baseFreq/2 — husk and bouncer differ), the A8 step envelope's decay x 2, level by the distance ramp (silent beyond it), counted in sfx.stats.footfalls97; not the Captain's peg strike, not a signature voice", so, soNote);

  let to = false, toNote = "";
  if (P && IMP) {
    const calls = [];
    const kit = { ctx: {}, muted: false, stats: {}, impactSound: (...a) => { calls.push(a); return { ok: 1 }; } };
    P.playRow97Touch(kit, P.row97StepFrame("moss", "GRASS", 3, 1)); P.playRow97Touch(kit, P.row97StepFrame("moss", "STONE", 3, 0.5));
    const silent = P.playRow97Touch(kit, P.row97StepFrame("moss", "STONE", 3, 0));
    to = calls.length === 2 && silent === null &&
      calls[0][0] === IMP.materialForBlockName("GRASS") && calls[1][0] === IMP.materialForBlockName("STONE") && calls[1][0] === "M3" &&
      calls[0][1] === "A8" && Math.abs(calls[0][2] - 0.35) < 1e-9 && Math.abs(calls[1][2] - 0.25) < 1e-9 &&
      kit.stats.r97StepTouches === 2 && P.ROW97_TOUCH.row === 97 &&
      g.includes('97: { fam: "M4-F6", feature: "F-GAME-127 enemies walk", seam: null');
    toNote = `calls ${JSON.stringify(calls.map((c) => c.slice(0, 3)))}`;
  }
  pin("PIN-R97-3: the To leg is the row's own record ROW97_TOUCH (M4_ROWS[97] stays seam:null): the shipped step envelope A8 on the GROUND the walker steps on (materialForBlockName of the block under it — grass and stone differ), force 0.15 + 0.2 x ramp, counted in sfx.stats.r97StepTouches; silent beyond the ramp", to, toNote);

  let smta = false, smNote = "";
  if (P && H) {
    const f1 = P.row97StepFrame("husk", "STONE", 1, 1), f7 = P.row97StepFrame("moss", "STONE", 7, 1), f20 = P.row97StepFrame("flicker", "STONE", 20, 1);
    smta = !!f1 && !!f7 && !!f20 &&
      f1.family === "BEAST" && H.m6FamilyOf("monster:husk") === "BEAST" && f1.verb === "FILL" && f1.classId === "monster:husk" &&
      f1.silhouetteKey === H.shapeRecipe("monster:husk", {}).silhouetteKey &&
      f1.twelfths === 1 && f7.twelfths === 7 && f20.twelfths === 12 && Math.abs(f20.sweep - 2 * Math.PI) < 1e-9 && Math.abs(f1.sweep - Math.PI / 6) < 1e-9 &&
      f1.scentClass === "S-EMBER" && f1.scentClass === W.scentClassFor("husk") && f1.hex === W.SCENT_CLASSES["S-EMBER"].hex && f1.alpha === W.SCENT_UI_ALPHA_MAX &&
      f7.scentClass === "S-GROWTH" && f20.scentClass === "S-COLD" &&
      P.row97StepFrame("wisp", "STONE", 1, 1) === null && !/0x[0-9a-f]{6}|#[0-9a-f]{6}/i.test(pure);
    smNote = f7 ? `husk ${f1.scentClass} moss ${f7.scentClass} tw 1/7/12` : "no frame";
  }
  pin("PIN-R97-4: the Sm + Ta legs: the print wears the walker's own kind class through GROK-1B (scentClassFor — husk S-EMBER, moss S-GROWTH, flicker S-COLD; state-marked refused; hex only from SCENT_CLASSES at the SCENT_UI_ALPHA_MAX cap; no hex literal); the shape is shapeRecipe('monster:' + kind) -> BEAST with its own silhouette key, verb FILL: the walk's steps in twelfths (1, 7, 12 capped), the print's ring sweeping twelfths/12 of a turn", smta, smNote);

  const rt = block("// ROW97-RUNTIME-BEGIN", "// ROW97-RUNTIME-END");
  const sync = g.slice(g.indexOf("function syncMonsterMeshes(dt) {"));
  const setLine = "      mesh.position.set(target3.x, target3.y, target3.z); // F-GAME-127: the interpolated base, set directly";
  const si = sync.indexOf(setLine), wi = sync.indexOf("row97StepWalk(m, mesh, ip127, p, now);");
  pin("PIN-R97-5: the legs are wired on the walk's own render: syncMonsterMeshes calls row97StepWalk(m, mesh, ip127, p, now) on the line right after the mesh takes its interpolated position, and fades the prints (row97StepMarks) at its head; the runtime reads MONSTER_SNAP_CELLS, gates voices by ROW97_VOICE_GAP_MS, plays the footfall and the touch, drops a RingGeometry print of the frame's sweep in the frame's hex on the ground under the walker, fading over ROW97_MARK_MS; readable in play (walkStep97 hook)",
    !!rt && si > 0 && wi > si && sync.slice(si, wi).split("\n").length === 2 &&
      sync.indexOf("row97StepMarks(performance.now());") > 0 && sync.indexOf("row97StepMarks(performance.now());") < sync.indexOf("for (const m of sub.monsters)") &&
      rt.includes("row97Advance(prev, ip, MONSTER_SNAP_CELLS)") && rt.includes("now - row97LastVoiceAt >= ROW97_VOICE_GAP_MS") &&
      rt.includes("playRow97Footfall(kit, f)") && rt.includes("playRow97Touch(kit, f)") &&
      rt.includes("new THREE.RingGeometry(0.16, 0.3, 12, 1, 0, f.sweep)") && rt.includes("mk.mesh.material.color.setHex(f.hex)") &&
      rt.includes("mk.alpha * (1 - age / ROW97_MARK_MS)") &&
      g.includes("walkStep97: () => row97WalkLast || null"));

  pin("PIN-R97-G (GUARD): row 97's shipped legs stand as shipped — the mesh still takes the interpolated position directly (interpMonsterPos at monsterRenderAlpha, Si/Ti), MONSTER_SNAP_CELLS is still 2.0 and MONSTER_TICK_MS 650, M4_ROWS[97] stays seam:null, the Captain's peg strike still rides his own stride seam, and world.js carries no ROW97 code",
    g.includes("const alpha127 = monsterRenderAlpha(now);") && g.includes("const ip127 = interpMonsterPos(m, alpha127);") &&
      g.includes(setLine) && W.MONSTER_SNAP_CELLS === 2.0 && W.MONSTER_TICK_MS === 650 &&
      g.includes('97: { fam: "M4-F6", feature: "F-GAME-127 enemies walk", seam: null') &&
      g.includes("captainStrideIsPeg(stride)) sfx.captainPegStrike();") &&
      !/ROW97|row97/.test(readFileSync(new URL("./world.js", gameUrl), "utf8")));

  return { pins };
}
