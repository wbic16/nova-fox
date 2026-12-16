// ROW24-SOTOSMTA (EE 4742): PIN-R24-* — F-GAME-51 monster
// acceleration (row 24): the missing sound (So), touch->sound (To),
// smell->color (Sm) and taste->shape (Ta) legs, all keyed to the
// striking body's speed at the contact strike (checkMonsterContact).
// runRow24SoToSmTa(gameUrl) reads one tree's game3.js (+ its
// world.js beside it) and returns { pins: [{ id, ok, note }] }.
// test3.mjs runs it on this tree (every pin must pass) and on
// pristine demo368 (the base). On demo368 every leg pin (0-5)
// must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow24SoToSmTa(gameUrl) {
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
    if (i >= 0 && j > i) IMP = new Function(g.slice(i, j) + "; return { materialForKind };")();
  } catch (err) { IMP = null; }

  let P = null;
  const pure = block("// ROW24SOTOSMTA-BEGIN", "// ROW24SOTOSMTA-END");
  if (pure && H && IMP) {
    try {
      P = new Function("shapeRecipe", "scentClassFor", "SCENT_CLASSES", "SCENT_UI_ALPHA_MAX", "materialForKind", "WHISTLE_SEMITONES", "WHISTLE_BASE_HZ",
        pure + "\nreturn { ROW24_SOTOSMTA, ROW24_TOUCH, row24ContactSpeed, row24ScentClass, row24VoiceHz, row24ContactFrame, playRow24Voice, playRow24Touch };")(
        H.shapeRecipe, W.scentClassFor, W.SCENT_CLASSES, W.SCENT_UI_ALPHA_MAX, IMP.materialForKind, W.WHISTLE_SEMITONES, W.WHISTLE_BASE_HZ);
    } catch (err) { P = null; }
  }
  const C = W.MONSTER_CEILING_NORMAL;

  const bi = g.indexOf("// ROW24SOTOSMTA-BEGIN");
  pin("PIN-R24-0: game3.js carries the ROW24SOTOSMTA pure block in the carrier region (after ROW103SOTO-END, before ROW104TOTA-BEGIN); its record names row 24, legs So+To+Sm+Ta, and the contact strike in checkMonsterContact (the speed read before _monsterStepBack, against MONSTER_SPEED_CEILING) as the site",
    !!P && bi > g.indexOf("// ROW103SOTO-END") && bi < g.indexOf("// ROW104TOTA-BEGIN") &&
      P.ROW24_SOTOSMTA.row === 24 && P.ROW24_SOTOSMTA.legs === "So+To+Sm+Ta" &&
      /checkMonsterContact/.test(P.ROW24_SOTOSMTA.site) && /_monsterStepBack/.test(P.ROW24_SOTOSMTA.site) && /MONSTER_SPEED_CEILING/.test(P.ROW24_SOTOSMTA.site));

  // the quantity
  let q = false, qNote = "";
  if (P) {
    const f0 = P.row24ContactFrame("husk", 0, C, 0, 0), fh = P.row24ContactFrame("husk", C / 2, C, 1, 0), f1 = P.row24ContactFrame("husk", C, C, 0, 1), fo = P.row24ContactFrame("husk", C * 3, C, 0, 1);
    q = P.row24ContactSpeed({ vx: 3, vy: 4 }) === 5 && P.row24ContactSpeed({ vx: NaN, vy: 1 }) === 0 && P.row24ContactSpeed(null) === 0 &&
      !!f0 && !!fh && !!f1 && !!fo &&
      f0.frac === 0 && f0.twelfths === 0 && fh.twelfths === 6 && f1.twelfths === 12 && fo.frac === 1 && fo.twelfths === 12 &&
      P.row24ContactFrame("husk", 1, 0, 0, 0) === null && P.row24ContactFrame("husk", -1, C, 0, 0) === null && P.row24ContactFrame("husk", NaN, C, 0, 0) === null &&
      P.row24ContactFrame("nobody", 1, C, 0, 0) === null;
    qNote = `ceiling ${C} twelfths 0/${fh && fh.twelfths}/${f1 && f1.twelfths}`;
  }
  pin("PIN-R24-1: the one quantity is the striking body's speed: row24ContactSpeed(m) = |(m.vx, m.vy)| (F-GAME-51's own continuous velocity, cells per tick; garbage reads 0) and row24ContactFrame measures it against the active ceiling — frac = min(1, speed/ceiling), twelfths = round(12 x frac): rest 0, half 6, ceiling 12, over-ceiling clamped 12; a non-positive ceiling, negative/NaN speed or unknown kind resolves null", q, qNote);

  let so = false, soNote = "";
  if (P) {
    const calls = [];
    const kit = { ctx: {}, muted: false, stats: {}, tone: (hz, o) => calls.push([hz, o]) };
    const slow = P.row24ContactFrame("flicker", C * 0.1, C, 1, 0), fast = P.row24ContactFrame("flicker", C, C, 1, 0);
    P.playRow24Voice(kit, slow); P.playRow24Voice(kit, fast);
    const muted = { ctx: {}, muted: true, stats: {}, tone: () => {} };
    P.playRow24Voice(muted, fast);
    so = calls.length === 2 && calls[0][0] < calls[1][0] && calls[0][1].peak < calls[1][1].peak && calls[0][1].decay < calls[1][1].decay &&
      calls[1][1].slide < calls[0][1].slide && calls[1][1].slide < 0 &&
      Math.abs(P.row24VoiceHz(0) - W.WHISTLE_BASE_HZ / 4) < 1e-9 && Math.abs(P.row24VoiceHz(5) - W.WHISTLE_BASE_HZ / 2) < 1e-9 &&
      kit.stats.accelVoices24 === 2 && !muted.stats.accelVoices24 && P.playRow24Voice(null, fast) === null && P.playRow24Voice(kit, null) === null &&
      !/contactNoise|sfx\.hurt|m5Seam|m4Touch|m4bTouch|playBeat/.test(pure.replace(/\/\/.*$/gm, ""));
    soNote = `hz ${calls.map((c) => c[0].toFixed(1)).join(" < ")}`;
  }
  pin("PIN-R24-2: the So leg is the speed's own voice: playRow24Voice plays a falling swish through the shipped kit.tone, pitched on the realm WHISTLE table extended through octaves from WHISTLE_BASE_HZ/4 at degree = twelfths, so a faster contact is higher, louder, longer and falls further than a slower one; counted in sfx.stats.accelVoices24 (not when muted); no contactNoise / hurt / m4Touch / m5Seam / playBeat is re-labelled", so, soNote);

  let to = false, toNote = "";
  if (P && IMP) {
    const calls = [];
    const kit = { ctx: {}, muted: false, stats: {}, impactSound: (...a) => { calls.push(a); return { ok: 1 }; } };
    const slow = P.row24ContactFrame("bouncer", 0, C, 0, 0), fast = P.row24ContactFrame("bouncer", C, C, 0, 0);
    P.playRow24Touch(kit, slow); P.playRow24Touch(kit, fast);
    to = calls.length === 2 && calls[0][0] === IMP.materialForKind("bouncer") && calls[0][0] === "M4" && calls[0][1] === "A1" && calls[1][1] === "A1" &&
      Math.abs(calls[0][2] - 0.15) < 1e-9 && Math.abs(calls[1][2] - 0.75) < 1e-9 &&
      kit.stats.r24AccelTouches === 2 && P.ROW24_TOUCH.row === 24 && P.ROW24_TOUCH.action === "A1" &&
      P.playRow24Touch(null, fast) === null;
    toNote = `calls ${JSON.stringify(calls.map((c) => c.slice(0, 3)))}`;
  }
  pin("PIN-R24-3: the To leg is the row's own record ROW24_TOUCH (M4_ROWS[24] stays seam:null): the shipped strike envelope A1 on the striking kind's material (materialForKind — bouncer M4) at force 0.15 + 0.6 x frac (0.15 at rest, 0.75 at the ceiling), counted in sfx.stats.r24AccelTouches", to, toNote);

  let st = false, stNote = "";
  if (P && H) {
    const f = P.row24ContactFrame("husk", C / 2, C, 3, 4), fm = P.row24ContactFrame("moss", C, C, 0, 0);
    st = !!f && !!fm && f.family === "BEAST" && H.m6FamilyOf("monster:husk") === "BEAST" && f.classId === "monster:husk" && f.verb === "FILL" && f.segments === 12 &&
      f.silhouetteKey === H.shapeRecipe("monster:husk", {}).silhouetteKey &&
      f.scentClass === "S-EMBER" && f.scentClass === W.scentClassFor("husk") && f.hex === W.SCENT_CLASSES["S-EMBER"].hex && f.alpha === W.SCENT_UI_ALPHA_MAX &&
      fm.scentClass === "S-GROWTH" && Math.abs(f.dirX - 0.6) < 1e-9 && Math.abs(f.dirZ - 0.8) < 1e-9 &&
      ["guardian", "flicker", "smallone", "pale", "bloom"].every((k) => P.row24ScentClass(k) === W.scentClassFor(k)) &&
      P.row24ScentClass("nobody") === null && !/0x[0-9a-f]{6}|#[0-9a-f]{6}/i.test(pure);
    stNote = f ? `husk ${f.scentClass} ${f.family} ${f.verb} tw ${f.twelfths}` : "no frame";
  }
  pin("PIN-R24-4: the Sm + Ta legs: the class is what the acceleration is — scentClassFor(striking kind) through GROK-1B (husk S-EMBER, moss S-GROWTH; state-marked refused, unknown null, hex only from SCENT_CLASSES, no hex literal); the shape is shapeRecipe('monster:' + kind) -> family BEAST with its own silhouette key, verb FILL over 12 segments measured by the speed's twelfths; the frame carries the unit velocity direction for the streak", st, stNote);

  const rt = block("// ROW24-RUNTIME-BEGIN", "// ROW24-RUNTIME-END");
  const cmi = g.indexOf("function checkMonsterContact() {");
  const cmc = cmi >= 0 ? g.slice(cmi, g.indexOf("\n}\n", cmi) + 3) : null;
  const sync = g.slice(g.indexOf("function syncMonsterMeshes(dt) {"));
  pin("PIN-R24-5: the legs are wired at the row's own strike and drawn on the striking body's own mesh: checkMonsterContact samples the body's ARRIVAL speed (row24Arrive: |(m.vx, m.vy)| at the touch that opens the 350 ms dwell, before the bubble-pressed integrator zeroes it and before hurtPlayer / _monsterStepBack) and calls row24Contact with it in the landed-blow branch; row24Contact plays the voice and the touch against MONSTER_SPEED_CEILING; syncMonsterMeshes steps row24StepStreak(m, mesh, now) beside the facing write; the streak is a child of the monster mesh, aimed against the velocity, coloured with the frame hex, the first twelfths lit at the frame alpha, fading over one MONSTER_TICK_MS and hidden after; readable in play (accelShape24 hook)",
    !!rt && !!cmc &&
      cmc.includes("if (dwellSince === undefined) { contactDwell.set(m.id, performance.now()); if (typeof row24Arrive === \"function\") row24Arrive(m); continue; }") &&
      cmc.indexOf("row24Arrival.get(m.id)") >= 0 && cmc.indexOf("row24Arrival.get(m.id)") < cmc.indexOf("hurtPlayer(monsterActionDamage(m, 2)") &&
      cmc.indexOf("hurtPlayer(monsterActionDamage(m, 2)") < cmc.indexOf("sub._monsterStepBack(m, away)") &&
      cmc.indexOf("row24Contact(m, r24A ? r24A.speed : 0, r24A ? r24A.vx : 0, r24A ? r24A.vy : 0)") > cmc.indexOf("if (state.hp < before) {") &&
      rt.includes("row24Arrival.set(m.id, { speed: row24ContactSpeed(m), vx: Number(m.vx) || 0, vy: Number(m.vy) || 0 })") &&
      rt.includes("row24ContactFrame(m.kind, speed, MONSTER_SPEED_CEILING") && rt.includes("playRow24Voice(kit, f)") && rt.includes("playRow24Touch(kit, f)") &&
      rt.includes("mesh.add(u.row24Streak)") && rt.includes("Math.atan2(tx, tz) - mesh.rotation.y") &&
      rt.includes("segs[i].material.color.setHex(f.hex)") && rt.includes("i < f.twelfths ? f.alpha") && rt.includes("age >= MONSTER_TICK_MS") &&
      sync.indexOf("row24StepStreak(m, mesh, now)") > 0 && sync.indexOf("row24StepStreak(m, mesh, now)") < sync.indexOf("mesh.rotation.z = sfPose.tilt;") &&
      g.includes("accelShape24: () => row24ContactLast || null"));

  pin("PIN-R24-G (GUARD): row 24's shipped legs stand as shipped — M4_ROWS[24] keeps seam:null (the own-record route, never a forced M4 seam), the integrator still clamps every body to MONSTER_SPEED_CEILING (the ceiling stands at 0.65 x FOX_RUN_SPEED_CELLS), checkMonsterContact still lands the blow through hurtPlayer, recoils through _monsterStepBack and sounds the Q2 contactNoise (untouched), and the view still reads the continuous position (Si/Ti)",
    g.includes('24: { fam: "M4-F1", feature: "F-GAME-51 monster acceleration motion", seam: null') &&
      Math.abs(W.MONSTER_CEILING_NORMAL - 0.65 * W.FOX_RUN_SPEED_CELLS) < 1e-12 &&
      /m\.vx \*= MONSTER_SPEED_CEILING \/ vm; m\.vy \*= MONSTER_SPEED_CEILING \/ vm;/.test(readFileSync(new URL("./world.js", gameUrl), "utf8")) &&
      g.includes("sub._monsterStepBack(m, away); // EE 1034 (item 3)") &&
      g.includes("else { sfx.contactNoise(m.kind);") &&
      g.includes("// F-GAME-51: the view reads the continuous position when present"));

  return { pins };
}
