// ROW63-TOSMTA (EE 4741): PIN-R63-* — F-GAME-105 the dance emote
// (row 63): the missing touch->sound (To), smell->color (Sm) and
// taste->shape (Ta) legs on the dance's own seam (the DANCE_MS
// window and the hop-bob the render steps the dancer through).
// runRow63ToSmTa(gameUrl) reads one tree's game3.js (+ its
// world.js beside it) and returns { pins: [{ id, ok, note }] }.
// test3.mjs runs it on this tree (every pin must pass) and on
// pristine demo368 (the base). On demo368 every leg pin (0-4)
// must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow63ToSmTa(gameUrl) {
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
  // The shipped impact vocabulary + block table, extracted verbatim (IMPACT_MATERIALS .. impactRecipe).
  let IMP = null;
  try {
    const i = g.indexOf("const IMPACT_MATERIALS");
    const j = g.indexOf("function impactRecipe");
    const k = j >= 0 ? g.indexOf("\n}\n", j) : -1;
    if (i >= 0 && j > i && k > j) IMP = new Function("WHISTLE_SEMITONES", "whistleNoteHz",
      g.slice(i, k + 3) + "; return { impactRecipe, materialForBlockName, IMPACT_MATERIALS };")(W.WHISTLE_SEMITONES, W.whistleNoteHz);
  } catch (err) { IMP = null; }
  const dm = /const DANCE_MS = (\d+);/.exec(g);
  const DANCE_MS = dm ? Number(dm[1]) : null;

  let P = null;
  const pure = block("// ROW63TOSMTA-BEGIN", "// ROW63TOSMTA-END");
  if (pure && H && IMP && DANCE_MS) {
    try {
      P = new Function("shapeRecipe", "scentClassForBlock", "SCENT_CLASSES", "SCENT_UI_ALPHA_MAX", "materialForBlockName", "impactRecipe", "DANCE_MS",
        pure + "\nreturn { ROW63_TOSMTA, ROW63_TOUCH, row63HopPhase, row63HopLanded, row63ScentClass, row63TouchResolve, playRow63Touch, row63DanceFrame };")(
        H.shapeRecipe, W.scentClassForBlock, W.SCENT_CLASSES, W.SCENT_UI_ALPHA_MAX, IMP.materialForBlockName, IMP.impactRecipe, DANCE_MS);
    } catch (err) { P = null; }
  }

  const bi = g.indexOf("// ROW63TOSMTA-BEGIN");
  pin("PIN-R63-0: game3.js carries the ROW63TOSMTA pure block in the carrier region (after ROW103SOTO-END, before ROW104TOTA-BEGIN); its record names row 63, legs To+Sm+Ta, and the dance seam (DANCE_MS window, hop landings, m5DanceEdge / mpSyncMeshes) as the site",
    !!P && bi > g.indexOf("// ROW103SOTO-END") && bi < g.indexOf("// ROW104TOTA-BEGIN") &&
      P.ROW63_TOSMTA.row === 63 && P.ROW63_TOSMTA.legs === "To+Sm+Ta" &&
      /m5DanceEdge/.test(P.ROW63_TOSMTA.site) && /mpSyncMeshes/.test(P.ROW63_TOSMTA.site) && /DANCE_MS/.test(P.ROW63_TOSMTA.site));

  let to = false, toNote = "";
  if (P && IMP) {
    const L = P.row63HopLanded;
    // the drawn hop |sin(2 pi dph)| is 0 exactly at dph 0 and 0.5: those are the landings
    const hop = (ph) => Math.abs(Math.sin(ph * Math.PI * 2)) * 0.35;
    let landings = 0, prev = null;
    for (let t = 0; t <= DANCE_MS; t += 16) { const ph = P.row63HopPhase(t + 5); /* one full cycle, through the wrap */ if (L(prev, ph)) landings++; prev = ph; }
    const calls = [];
    const kit = { ctx: {}, muted: false, stats: {}, impactSound: (...a) => { calls.push(a); return { ok: 1 }; } };
    const r1 = P.playRow63Touch(kit, "STONE"), r2 = P.playRow63Touch(kit, "GRASS"), r3 = P.playRow63Touch(kit, "WATER");
    const muted = { ctx: {}, muted: true, stats: {}, impactSound: () => ({ ok: 1 }) };
    P.playRow63Touch(muted, "STONE");
    to = hop(0) < 1e-12 && hop(0.5) < 1e-12 && hop(0.25) > 0.3 &&
      L(0.49, 0.51) && L(0.97, 0.02) && !L(0.1, 0.3) && !L(0.6, 0.9) && !L(null, 0.6) && !L(0.4, NaN) &&
      landings === 2 && P.row63HopPhase(DANCE_MS * 3 + DANCE_MS / 2) === 0.5 &&
      !!r1 && !!r2 && !!r3 && calls.length === 3 &&
      calls[0][0] === IMP.materialForBlockName("STONE") && calls[0][1] === "A5" && calls[0][2] === 0.3 &&
      calls[1][0] === IMP.materialForBlockName("GRASS") && calls[2][0] === IMP.materialForBlockName("WATER") &&
      kit.stats.r63DanceLandings === 3 && !muted.stats.r63DanceLandings &&
      P.playRow63Touch(null, "STONE") === null &&
      !/playBeat|giverVoice|m5Seam/.test(pure.replace(/\/\/.*$/gm, ""));
    toNote = `landings/window ${landings} calls ${JSON.stringify(calls.map((c) => c.slice(0, 3)))}`;
  }
  pin("PIN-R63-1: the To leg is the dance's own contact: the drawn hop |sin(2 pi x dph)| x 0.35 meets the ground at dph 0 and 0.5, and row63HopLanded detects exactly those crossings (two landings per DANCE_MS); each landing plays the shipped landing envelope A5 at 0.3 on the ground under the dancer through the shipped block table (materialForBlockName), counted in sfx.stats.r63DanceLandings (not when muted); no playBeat / giverVoice / m5Seam is re-labelled", to, toNote);

  let sm = false, smNote = "";
  if (P) {
    const names = ["STONE", "GRASS", "DIRT", "WATER", "CRYSTAL", "EMBER", "GLASS"];
    sm = names.every((n) => P.row63ScentClass(n) === W.scentClassForBlock(n) && !!P.row63ScentClass(n)) &&
      P.row63ScentClass("STONE") === "S-STONE" && P.row63ScentClass("GRASS") === "S-GROWTH" &&
      P.row63ScentClass("nothing") === null && P.row63ScentClass(null) === null &&
      names.every((n) => P.row63DanceFrame("x", n, 100).hex === W.SCENT_CLASSES[W.scentClassForBlock(n)].hex) &&
      !/0x[0-9a-f]{6}|#[0-9a-f]{6}/i.test(pure);
    smNote = `STONE ${P.row63ScentClass("STONE")} GRASS ${P.row63ScentClass("GRASS")}`;
  }
  pin("PIN-R63-2: the Sm class resolves through the GROK-1B table, never by hand: row63ScentClass(block) = scentClassForBlock(the block under the dancer) — the same block the To leg's material reads (touch and smell agree), state-marked refused, unknown null; the frame's hex is SCENT_CLASSES[cls].hex and no hex literal stands in the block", sm, smNote);

  let ta = false, taNote = "";
  if (P && H) {
    const rec = H.shapeRecipe("figure", { id: "nova" });
    const f0 = P.row63DanceFrame("nova", "STONE", 0), fm = P.row63DanceFrame("nova", "STONE", DANCE_MS / 2), fe = P.row63DanceFrame("nova", "STONE", DANCE_MS - 1);
    ta = !!rec && rec.family === "FIGURE" && H.m6FamilyOf("figure") === "FIGURE" && !!f0 && !!fm && !!fe &&
      f0.classId === "figure" && f0.family === "FIGURE" && f0.primitive === "figure" && f0.verb === "FILL" && f0.segments === 12 &&
      f0.twelfths === 1 && fm.twelfths === 7 && fe.twelfths === 12 && fe.fill === 1 &&
      f0.scentClass === "S-STONE" && f0.alpha === W.SCENT_UI_ALPHA_MAX &&
      P.row63DanceFrame("nova", "STONE", DANCE_MS) === null && P.row63DanceFrame("nova", "STONE", -1) === null &&
      P.row63DanceFrame("nova", "STONE", NaN) === null;
    taNote = f0 ? `tw ${f0.twelfths}/${fm && fm.twelfths}/${fe && fe.twelfths} family ${f0.family} verb ${f0.verb}` : "no frame";
  }
  pin("PIN-R63-3: the Ta frame is the dancer's own form through the M6 resolver: shapeRecipe('figure', {id}) -> family FIGURE (a person), verb FILL (one of GROK-1C's five) in twelfths of the dance's own DANCE_MS window (1 at the start, 7 at mid-window, 12 at its end), 12 segments; outside the window or on garbage it resolves null", ta, taNote);

  const rt = block("// ROW63-RUNTIME-BEGIN", "// ROW63-RUNTIME-END");
  const ms = block("function mpSyncMeshes(now) {", "// Strength in numbers");
  const an = block("function animate() {", "humTick(now);");
  pin("PIN-R63-4: the legs are wired on the dance's own surface: animate() steps row63StepLocal(now) beside m5DanceEdge(now) (the local DANCE_MS window); mpSyncMeshes steps row63StepRemote on each remote fox right after its hop-bob branch; the runtime sounds playRow63Touch on row63HopLanded, adds the 12-segment ring to the remote dancer's own mesh (counter-set against the hop), colours it with the frame hex, lights the first twelfths at the frame alpha, hides it when the dance ends; the frame is readable in play (danceShape63 hook)",
    !!rt && !!ms && !!an &&
      an.includes("m5DanceEdge(now); // M5 (EE 2869) row 63") && an.includes("row63StepLocal(now)") &&
      ms.indexOf("row63StepRemote(mesh, e.id, s, now") > ms.indexOf("mesh.rotation.y += Math.sin(dph * Math.PI * 4) * 0.6;") &&
      rt.includes("if (row63HopLanded(") && rt.includes("playRow63Touch(") &&
      rt.includes("mesh.add(u.row63Ring)") && rt.includes("0.04 - (hopY || 0)") &&
      rt.includes("segs[i].material.color.setHex(f.hex)") && rt.includes("i < f.twelfths ? f.alpha") &&
      rt.includes("ring.visible = false") &&
      g.includes("danceShape63: () => row63DanceShapeLast || null"));

  pin("PIN-R63-G (GUARD): row 63's shipped legs stand as shipped — tryDance still opens the DANCE_MS 2400 window with playBeat('BEAT-dance') and its toast (So/Si), m5DanceEdge still voices the close in Joy's register (So), the remote hop-bob + sway on the shared clock is unchanged (Si/Ti), the mp state still tags 'dance' while danceUntil holds, and M4_ROWS[63] stays seam:null (the own-record route, never a forced M4 seam)",
    g.includes("const DANCE_MS = 2400;") &&
      /function tryDance\(now\) \{\s*if \(state\.dead\) return false;\s*danceUntil = now \+ DANCE_MS;\s*playBeat\("BEAT-dance"\);\s*toast\(BEAT_LINES\["BEAT-dance"\], 4000\);/.test(g) &&
      g.includes('if (m5DanceWas && !dancing) m5Seam(63, "giver", ["joi", "complete"]);') &&
      g.includes("mesh.position.y += Math.abs(Math.sin(dph * Math.PI * 2)) * 0.35;") &&
      g.includes("mesh.rotation.y += Math.sin(dph * Math.PI * 4) * 0.6;") &&
      g.includes('now < danceUntil ? "dance" : (state.swingT < 1 ? "strike" : "")') &&
      g.includes('63: { fam: "M4-F4", feature: "F-GAME-105 dance emote", seam: null'));

  return { pins };
}
