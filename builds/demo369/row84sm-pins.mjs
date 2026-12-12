// ROW-84-SM (EE 4068): PIN-R84-* — F-GAME-122's smell->colour leg, pre-registered.
// runRow84Sm(gameUrl) reads one tree's game3.js (+ its world.js beside it) and
// returns { pins: [{ id, ok, note }] }. test3.mjs runs it on this tree (every
// pin must pass) and on pristine demo368 (the base). On demo368 every leg pin
// (0-5) must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow84Sm(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };

  // --- the pure block, extracted and run against the real world.js vocabulary ---
  const pure = block("// ROW84-SM-BEGIN", "// ROW84-SM-END");
  let shapeRecipe = null;
  try {
    const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
    if (qi >= 0 && qj > qi) shapeRecipe = new Function(g.slice(qi, qj) + "; return shapeRecipe;")();
  } catch (err) { shapeRecipe = null; }
  let P = null;
  if (pure) {
    try {
      P = new Function("scentClassFor", "SCENT_CLASSES", "scentHaloK", "shapeRecipe",
        pure + "\nreturn { ROW84_SM, ROW84_FLASH_MS, ROW84_FLASH_TIER, ROW84_HALO_Y, ROW84_HALO_SIZE, ROW84_SEAMS, row84StruckAt, row84ScentClass, row84FlashHex, row84FlashK, row84StruckScent, row84StrikeShapeFrame: typeof row84StrikeShapeFrame === \"function\" ? row84StrikeShapeFrame : null, row84StrikeHaloScale: typeof row84StrikeHaloScale === \"function\" ? row84StrikeHaloScale : null };")(
        W.scentClassFor, W.SCENT_CLASSES, W.scentHaloK, shapeRecipe);
    } catch (err) { P = null; }
  }
  pin("PIN-R84-0: game3.js carries the ROW84-SM block; its record names row 84, leg Sm, kind bouncer, and a landed-strike site",
    P && P.ROW84_SM.row === 84 && P.ROW84_SM.leg === "Sm" && P.ROW84_SM.kind === "bouncer" && /landed-strike/.test(P.ROW84_SM.site));

  // --- the colour comes from GROK-1B's table, never a hand hex; it is not danger ---
  const others = ["guardian", "surface", "husk", "bracehold", "flicker", "undercut", "stratum", "thicket", "withe", "bloom", "reach", "pale", "pillar", "mesa", "moss", "smallone", "wisp", "fox", "", null];
  pin("PIN-R84-1: the struck Bouncer answers in his own GROK-1B class: row84ScentClass('bouncer') = scentClassFor('bouncer') = S-METAL, flash hex = SCENT_CLASSES['S-METAL'].hex (#ffa726), which is not STRUCK_AIR_SCENT; every other kind answers null",
    P && P.row84ScentClass("bouncer") === "S-METAL" && W.scentClassFor("bouncer") === "S-METAL" &&
      P.row84FlashHex("bouncer") === W.SCENT_CLASSES["S-METAL"].hex && P.row84FlashHex("bouncer") === 0xffa726 &&
      P.row84FlashHex("bouncer") !== W.STRUCK_AIR_SCENT && others.every((k) => P.row84ScentClass(k) === null && P.row84FlashHex(k) === null),
    P ? (P.row84FlashHex("bouncer") || 0).toString(16) : "no block");

  // --- the event: a landed strike on the Bouncer records the row and arms the flash ---
  let ev = false;
  if (P) {
    const r1 = P.row84StruckScent({ kind: "husk", id: 3 }, 500);
    const r2 = P.row84StruckScent({ kind: "bouncer", id: 7 }, 1000);
    const r3 = P.row84StruckScent(null, 1200);
    ev = r1 === null && r2 === "S-METAL" && r3 === null && P.ROW84_SEAMS[84] === 1 &&
      P.row84StruckAt.get(7) === 1000 && !P.row84StruckAt.has(3) && P.row84StruckAt.size === 1;
  }
  pin("PIN-R84-2: row84StruckScent fires only for the Bouncer: it records row 84 once and arms the flash at that monster's id; a husk or no monster records nothing", ev);

  // --- time: the flash peaks at the strike and is spent by ROW84_FLASH_MS ---
  let ti = false, tiNote = "";
  if (P) {
    const L = P.ROW84_FLASH_MS, ks = [];
    for (let a = 0; a < L; a += 15) ks.push(P.row84FlashK(a, 10));
    const dec = ks.every((k, i) => i === 0 || k < ks[i - 1]);
    ti = Math.abs(P.row84FlashK(0, 10) - 0.75) < 1e-9 && P.ROW84_FLASH_TIER === 0.75 && dec &&
      P.row84FlashK(L, 10) === 0 && P.row84FlashK(L + 500, 10) === 0 && P.row84FlashK(-1, 10) === 0 &&
      P.row84FlashK(0, 60) === 0 && Math.abs(P.row84FlashK(0, 0) - W.scentHaloK(0.75, 0)) < 1e-9 &&
      ks.every((k) => k <= W.SCENT_HALO_CAP) && L > 0 && L < 700;
    tiNote = `peak ${P.row84FlashK(0, 10)} life ${L}`;
  }
  pin("PIN-R84-3: the flash strength is GROK-1B's peak tier (0.75) under M3's distance law and 0.85 cap: 0.75 at the strike (10 blocks), strictly falling, 0 at ROW84_FLASH_MS and after, 0 before the strike and past 48 blocks; it is shorter than the 700 ms S-DANGER heat", ti, tiNote);

  // --- wiring: both landed-strike blocks fire it; syncBouncer draws it ---
  const m5w = block("// M5-BEGIN", "// M5-END") || "";
  const sitesOk =
    /function m5LandedStrikeRows\(m\) \{\n[^\n]*\n  if \(m && m\.kind === "bouncer"\) m5Seam\(84, "own"\);\n  if \(typeof row84StruckScent === "function"\) row84StruckScent\(m, /.test(m5w) &&
    (g.match(/row84StruckScent\(m, typeof performance/g) || []).length === 1 &&
    /if \(\(m\.hurtSeq \|\| 0\) > hurtBefore\) \{[^\n]*\n(?:[^\n]*\n){0,5}    m5LandedStrikeRows\(m\);/.test(g) &&
    /if \(\(best\.hurtSeq \|\| 0\) > hurtBefore\) \{[^\n]*\n(?:[^\n]*\n){0,5}    m5LandedStrikeRows\(best\);/.test(g);
  const sb = g.indexOf("function syncBouncer(m, mesh, now, dt) {"), sbe = sb >= 0 ? g.indexOf("\n}\n", sb) : -1;
  const drawn = sb >= 0 && /row84StepHalo\(m, mesh, now\);/.test(g.slice(sb, sbe)) &&
    /if \(m\.kind === "bouncer"\) syncBouncer\(m, mesh, now, dt\);/.test(g);
  pin("PIN-R84-4: the leg is wired to play. m5LandedStrikeRows calls row84StruckScent on the line after row 84's So record (one call site in all), and applyStrikeHit and tryStrike call m5LandedStrikeRows only inside their landed-strike branch, so a glance or dodge never fires it; syncMonsterMeshes' bouncer branch runs syncBouncer, which calls row84StepHalo",
    sitesOk && drawn);

  // --- the runtime, run with a fake THREE: seen in play, apart from the danger heat, no light ---
  const rt = block("// ROW84-RUNTIME-BEGIN", "// ROW84-RUNTIME-END");
  let run = false, runNote = "no runtime block";
  if (P && rt) {
    try {
      class Sprite { constructor(mt) { this.material = mt; this.position = { set: (x, y, z) => { this.p = [x, y, z]; } }; this.scale = { setScalar: (s) => { this.s = s; } }; this.visible = true; this.userData = {}; } }
      class SpriteMaterial { constructor(o) { Object.assign(this, o); } }
      const THREE = { Sprite, SpriteMaterial, CanvasTexture: class { constructor(c) { this.c = c; } }, AdditiveBlending: 2, NormalBlending: 1,
        PointLight: class { constructor() { throw new Error("light made"); } }, SpotLight: class { constructor() { throw new Error("light made"); } } };
      const document = { createElement: () => ({ getContext: () => ({ createRadialGradient: () => ({ addColorStop() {} }), fillRect() {}, set fillStyle(v) {} }) }) };
      const state = { pos: { x: 0, y: 0, z: 0 } };
      const monsterDistFor = () => 10, monsterWorldPos = () => ({ x: 10, y: 0, z: 0 });
      const R = new Function("THREE", "document", "state", "monsterDistFor", "monsterWorldPos", "row84StruckAt", "row84FlashK", "row84FlashHex", "ROW84_FLASH_MS", "ROW84_HALO_Y", "ROW84_HALO_SIZE", "row84StrikeShapeFrame", "row84StrikeHaloScale",
        rt + "\nreturn { row84StepHalo };")(THREE, document, state, monsterDistFor, monsterWorldPos, P.row84StruckAt, P.row84FlashK, P.row84FlashHex, P.ROW84_FLASH_MS, P.ROW84_HALO_Y, P.ROW84_HALO_SIZE, P.row84StrikeShapeFrame, P.row84StrikeHaloScale);
      const mats = [{ tag: "body" }];
      const kids = [];
      const mesh = { userData: { mats }, add: (o) => kids.push(o) };
      const m = { id: 41, kind: "bouncer" };
      P.row84StruckAt.delete(m.id);
      R.row84StepHalo(m, mesh, 0);
      const quiet = kids.length === 0 && !mesh.userData.row84Halo;
      P.row84StruckScent(m, 1000);
      R.row84StepHalo(m, mesh, 1000);
      const h = mesh.userData.row84Halo;
      const frame0 = P.row84StrikeShapeFrame(0);
      const scale0 = frame0 ? P.row84StrikeHaloScale(frame0) : null;
      const lit = !!h && kids.length === 1 && h.visible === true && Math.abs(h.material.opacity - 0.75) < 1e-9 &&
        h.material.color === 0xffa726 && h.material.blending === THREE.AdditiveBlending && h.material.depthWrite === false &&
        h.p && h.p[1] === P.ROW84_HALO_Y && mats.length === 1 &&
        !!frame0 && frame0.verb === "SHRINK" && scale0 !== null && Math.abs(h.s - scale0) < 1e-9 &&
        mesh.userData.strikeShape84 && mesh.userData.strikeShape84.fill === frame0.fill;
      R.row84StepHalo(m, mesh, 1000 + P.ROW84_FLASH_MS / 2);
      const frameMid = P.row84StrikeShapeFrame(P.ROW84_FLASH_MS / 2);
      const scaleMid = frameMid ? P.row84StrikeHaloScale(frameMid) : null;
      const mid = h && h.visible && h.material.opacity > 0 && h.material.opacity < 0.75 &&
        scaleMid !== null && scaleMid < scale0 && Math.abs(h.s - scaleMid) < 1e-9 &&
        mesh.userData.strikeShape84 && mesh.userData.strikeShape84.filledSegments === frameMid.filledSegments;
      R.row84StepHalo(m, mesh, 1000 + P.ROW84_FLASH_MS);
      const spent = h && h.visible === false && !P.row84StruckAt.has(m.id);
      P.row84StruckScent(m, 5000);
      R.row84StepHalo(m, mesh, 5000);
      const again = h && h.visible && kids.length === 1;
      const other = { userData: { mats: [] }, add: () => { throw new Error("added"); } };
      R.row84StepHalo({ id: 42, kind: "husk" }, other, 5000);
      run = quiet && lit && mid && spent && again;
      runNote = JSON.stringify({ quiet, lit, mid, spent, again });
    } catch (err) { run = false; runNote = String(err && err.message); }
  }
  pin("PIN-R84-5: in the runtime (fake THREE), nothing is drawn before a strike; a landed strike shows a brass (#ffa726) additive halo at the body centre at k 0.75, outside the body's mats (the danger loop never sees it); the harness supplies row84StrikeShapeFrame and row84StrikeHaloScale, so the disk's scale is that frame (full at the strike, smaller at half the flash) rather than the constant fallback; it fades mid-flash, hides and clears its record at ROW84_FLASH_MS, re-uses its one sprite on the next strike, and makes no light", run, runNote);

  // --- GUARD: the shared S-DANGER heat and the row's So record are unchanged ---
  const m5 = block("// M5-BEGIN", "// M5-END") || "";
  pin("PIN-R84-G (GUARD): the shared S-DANGER hit-heat is as shipped (RED_HOT = STRUCK_AIR_SCENT #ff2418, the 0.55/0.85 lerps on the 700 ms heat) and m5LandedStrikeRows still records row 84's So leg as 'own' for a Bouncer",
    g.includes("const RED_HOT = new THREE.Color(STRUCK_AIR_SCENT);") && W.STRUCK_AIR_SCENT === 0xff2418 &&
      g.includes("mt.color.copy(mt.userData.baseColor).lerp(RED_HOT, heat * 0.55 * dangerBreath);") &&
      g.includes("mt.emissive.copy(mt.userData.baseEmissive).lerp(RED_HOT, heat * 0.85 * dangerBreath);") &&
      g.includes("const heat = Math.max(hitAge < 700 ? 1 - hitAge / 700 : 0, m.aggro ? 0.38 : 0);") &&
      m5.includes('if (m && m.kind === "bouncer") m5Seam(84, "own");'));

  return { pins };
}
