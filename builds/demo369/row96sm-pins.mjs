// ROW-96-SM (EE 3911): PIN-R96-* — The Scatter's smell->colour leg, pre-registered.
// runRow96Sm(gameUrl) reads one tree's game3.js (+ its world.js beside it) and
// returns { pins: [{ id, ok, note }] }. test3.mjs runs it on this tree (every
// pin must pass) and on pristine demo368 (the base). On demo368 every leg pin
// (0-5) must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow96Sm(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };

  // --- the pure block, extracted and run against the real world.js vocabulary ---
  const pure = block("// ROW96SM-BEGIN", "// ROW96SM-END");
  let shapeRecipe = null;
  try {
    const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
    if (qi >= 0 && qj > qi) shapeRecipe = new Function(g.slice(qi, qj) + "; return shapeRecipe;")();
  } catch (err) { shapeRecipe = null; }
  let P = null;
  if (pure) {
    try {
      P = new Function("scentClassFor", "SCENT_CLASSES", "scentHaloK", "scentSurfaceTint", "shapeRecipe",
        pure + "\nreturn { ROW96_SM, ROW96_FLASH_MS, ROW96_FLASH_TIER, ROW96_HALO_Y, ROW96_HALO_SIZE, ROW96_SEAMS, row96ScatterAt, scatterScentClass, scatterScentHex, scatterPopupCss, scatterFlashK, scatterDodgeScent, row96ScatterShapeFrame: typeof row96ScatterShapeFrame === \"function\" ? row96ScatterShapeFrame : null, row96ScatterHaloScale: typeof row96ScatterHaloScale === \"function\" ? row96ScatterHaloScale : null };")(
        W.scentClassFor, W.SCENT_CLASSES, W.scentHaloK, W.scentSurfaceTint, shapeRecipe);
    } catch (err) { P = null; }
  }
  pin("PIN-R96-0: game3.js carries the ROW96SM block; its record names row 96, leg Sm, kind smallone, and a dodge site",
    P && P.ROW96_SM.row === 96 && P.ROW96_SM.leg === "Sm" && P.ROW96_SM.kind === "smallone" && /dodge/.test(P.ROW96_SM.site));

  // --- the colour comes from GROK-1B's table, never a hand hex; it is not danger ---
  const others = ["guardian", "surface", "husk", "bracehold", "flicker", "undercut", "stratum", "thicket", "withe", "bloom", "reach", "pale", "pillar", "mesa", "bouncer", "wisp", "fox", "", null];
  const expectCss = P ? "#" + (W.scentSurfaceTint(0xd8f4ff, "S-GLIMMER") >>> 0).toString(16).padStart(6, "0") : null;
  pin("PIN-R96-1: the Small One answers in his own GROK-1B class: scatterScentClass('smallone') = scentClassFor('smallone') = S-GLIMMER, flash hex = SCENT_CLASSES['S-GLIMMER'].hex (#b8a0ff), popup colour = the shipped pale lerped to the class anchor by scentSurfaceTint (not the literal #d8f4ff, not STRUCK_AIR_SCENT); every other kind answers null",
    P && P.scatterScentClass("smallone") === "S-GLIMMER" && W.scentClassFor("smallone") === "S-GLIMMER" &&
      P.scatterScentHex("smallone") === W.SCENT_CLASSES["S-GLIMMER"].hex && P.scatterScentHex("smallone") === 0xb8a0ff &&
      P.scatterScentHex("smallone") !== W.STRUCK_AIR_SCENT &&
      P.scatterPopupCss("smallone") === expectCss && expectCss !== "#d8f4ff" &&
      others.every((k) => P.scatterScentClass(k) === null && P.scatterScentHex(k) === null && P.scatterPopupCss(k) === null),
    P ? String(P.scatterPopupCss("smallone")) : "no block");

  // --- the event: a dodge by the Small One records the row, arms the flash, returns the colour ---
  let ev = false;
  if (P) {
    const r1 = P.scatterDodgeScent({ kind: "husk", id: 3 }, 500);
    const r2 = P.scatterDodgeScent({ kind: "smallone", id: 7 }, 1000);
    const r3 = P.scatterDodgeScent(null, 1200);
    ev = r1 === null && r2 === expectCss && r3 === null && P.ROW96_SEAMS[96] === 1 &&
      P.row96ScatterAt.get(7) === 1000 && !P.row96ScatterAt.has(3) && P.row96ScatterAt.size === 1;
  }
  pin("PIN-R96-2: scatterDodgeScent fires only for the Small One: it records row 96 once, arms the flash at that monster's id, and returns the class popup colour; a husk or no monster records nothing and returns null", ev);

  // --- time: the flash peaks at the dodge and is spent by ROW96_FLASH_MS ---
  let ti = false, tiNote = "";
  if (P) {
    const L = P.ROW96_FLASH_MS, ks = [];
    for (let a = 0; a < L; a += 15) ks.push(P.scatterFlashK(a, 10));
    const dec = ks.every((k, i) => i === 0 || k < ks[i - 1]);
    ti = Math.abs(P.scatterFlashK(0, 10) - 0.6) < 1e-9 && P.ROW96_FLASH_TIER === 0.6 && dec &&
      P.scatterFlashK(L, 10) === 0 && P.scatterFlashK(L + 500, 10) === 0 && P.scatterFlashK(-1, 10) === 0 &&
      P.scatterFlashK(0, 60) === 0 && Math.abs(P.scatterFlashK(0, 0) - W.scentHaloK(0.6, 0)) < 1e-9 &&
      ks.every((k) => k <= W.SCENT_HALO_CAP) && L === 600;
    tiNote = `peak ${P.scatterFlashK(0, 10)} life ${L}`;
  }
  pin("PIN-R96-3: the flash strength is the derived tier (0.6) under M3's distance law and 0.85 cap: 0.6 at the dodge (10 blocks), strictly falling, 0 at ROW96_FLASH_MS (600) and after, 0 before the dodge and past 48 blocks", ti, tiNote);

  // --- wiring: both dodge sites fire it beside the row's So record; syncSmallOne draws it ---
  const sites =
    (g.match(/scatterDodgeScent\(m, performance\.now\(\)\)/g) || []).length === 1 &&
    (g.match(/scatterDodgeScent\(best, performance\.now\(\)\)/g) || []).length === 1 &&
    (g.match(/m5Seam\(96, "ui", "dodge"\)/g) || []).length === 2 &&
    (g.match(/damagePopup\(SMALLONE_DODGE_POPUP, \(typeof scatterDodgeScent/g) || []).length === 2;
  const ss = g.indexOf("function syncSmallOne(m, mesh, now, dt) {"), sse = ss >= 0 ? g.indexOf("\n}\n", ss) : -1;
  const drawn = ss >= 0 && /row96StepScatter\(m, mesh, now\);/.test(g.slice(ss, sse)) &&
    /if \(m\.kind === "smallone"\) syncSmallOne\(m, mesh, now, dt\);/.test(g) &&
    g.includes("row96ScatterAt.delete(id); // ROW-96-SM");
  pin("PIN-R96-4: the leg is wired to play. Both dodge branches (applyStrikeHit on m, tryStrike on best) call scatterDodgeScent beside m5Seam(96,\"ui\",\"dodge\") and feed its colour to damagePopup(SMALLONE_DODGE_POPUP, ...); syncMonsterMeshes' smallone branch runs syncSmallOne, which calls row96StepScatter; the flash record clears on mesh removal",
    sites && drawn);

  // --- the runtime, run with a fake THREE: seen in play, no light, outside the body mats ---
  const rt = block("// ROW96-RUNTIME-BEGIN", "// ROW96-RUNTIME-END");
  let run = false, runNote = "no runtime block";
  if (P && rt) {
    try {
      class Sprite { constructor(mt) { this.material = mt; this.position = { set: (x, y, z) => { this.p = [x, y, z]; } }; this.scale = { setScalar: (s) => { this.s = s; } }; this.visible = true; this.userData = {}; } }
      class SpriteMaterial { constructor(o) { Object.assign(this, o); } }
      class BufferAttribute { constructor(array, itemSize) { this.array = array; this.itemSize = itemSize; } }
      class BufferGeometry { constructor() { this.attributes = {}; } setAttribute(name, attr) { this.attributes[name] = attr; } }
      class MeshBasicMaterial { constructor(opts) { Object.assign(this, opts || {}); this.userData = {}; } }
      class Mesh {
        constructor(geo, mat) {
          this.geometry = geo; this.material = mat; this.userData = {}; this.children = []; this.visible = true; this.renderOrder = 0;
          this.position = { set(x, y, z) { this.x = x; this.y = y; this.z = z; } };
          this.scale = { setScalar(v) { this.s = v; } };
        }
        add(c) { c.parent = this; this.children.push(c); }
        remove(c) { const i = this.children.indexOf(c); if (i >= 0) this.children.splice(i, 1); }
      }
      class Group extends Mesh { constructor() { super(null, null); } }
      const THREE = { Sprite, SpriteMaterial, Group, Mesh, BufferGeometry, BufferAttribute, MeshBasicMaterial, CanvasTexture: class { constructor(c) { this.c = c; } }, AdditiveBlending: 2, NormalBlending: 1,
        PointLight: class { constructor() { throw new Error("light made"); } }, SpotLight: class { constructor() { throw new Error("light made"); } } };
      const document = { createElement: () => ({ getContext: () => ({ createRadialGradient: () => ({ addColorStop() {} }), fillRect() {}, set fillStyle(v) {} }) }) };
      const state = { pos: { x: 0, y: 0, z: 0 } };
      const monsterDistFor = () => 10, monsterWorldPos = () => ({ x: 10, y: 0, z: 0 });
      const R = new Function("THREE", "document", "state", "monsterDistFor", "monsterWorldPos", "row96ScatterAt", "scatterFlashK", "scatterScentHex", "ROW96_FLASH_MS", "ROW96_HALO_Y", "ROW96_HALO_SIZE", "row96ScatterShapeFrame", "row96ScatterHaloScale",
        rt + "\nreturn { row96StepScatter };")(THREE, document, state, monsterDistFor, monsterWorldPos, P.row96ScatterAt, P.scatterFlashK, P.scatterScentHex, P.ROW96_FLASH_MS, P.ROW96_HALO_Y, P.ROW96_HALO_SIZE, P.row96ScatterShapeFrame, P.row96ScatterHaloScale);
      const mats = [{ tag: "body" }];
      const kids = [];
      const mesh = { userData: { mats }, add: (o) => kids.push(o) };
      const m = { id: 41, kind: "smallone" };
      P.row96ScatterAt.delete(m.id);
      R.row96StepScatter(m, mesh, 0);
      const quiet = kids.length === 0 && !mesh.userData.row96Halo;
      P.scatterDodgeScent(m, 1000);
      R.row96StepScatter(m, mesh, 1000);
      const h = mesh.userData.row96Halo;
      const frame0 = P.row96ScatterShapeFrame(0);
      const scale0 = frame0 ? P.row96ScatterHaloScale(frame0) : null;
      const fig = mesh.userData.row96Figure;
      const ears = !!(fig && fig.userData && fig.userData.row96Parts && fig.userData.row96Parts.indexOf("ear") >= 0 && fig.userData.row96Flat && fig.userData.row96Flat.length > 60);
      const lit = !!h && kids.length === 2 && ears && h.visible === true && Math.abs(h.material.opacity - 0.6) < 1e-9 &&
        h.material.color === 0xb8a0ff && h.material.blending === THREE.AdditiveBlending && h.material.depthWrite === false &&
        h.p && h.p[1] === P.ROW96_HALO_Y && mats.length === 1 &&
        !!frame0 && frame0.verb === "SHRINK" && frame0.family === "BEAST" && frame0.primitive === "monster-smallone" &&
        scale0 !== null && Math.abs(h.s - scale0) < 1e-9 &&
        mesh.userData.scatterShape96 && mesh.userData.scatterShape96.fill === frame0.fill;
      R.row96StepScatter(m, mesh, 1000 + P.ROW96_FLASH_MS / 2);
      const frameMid = P.row96ScatterShapeFrame(P.ROW96_FLASH_MS / 2);
      const scaleMid = frameMid ? P.row96ScatterHaloScale(frameMid) : null;
      const mid = h && h.visible && h.material.opacity > 0 && h.material.opacity < 0.6 &&
        scaleMid !== null && scaleMid < scale0 && Math.abs(h.s - scaleMid) < 1e-9 &&
        mesh.userData.scatterShape96 && mesh.userData.scatterShape96.filledSegments === frameMid.filledSegments;
      R.row96StepScatter(m, mesh, 1000 + P.ROW96_FLASH_MS);
      const spent = h && h.visible === false && !P.row96ScatterAt.has(m.id) && fig && fig.visible === false;
      P.scatterDodgeScent(m, 5000);
      R.row96StepScatter(m, mesh, 5000);
      const again = h && h.visible && kids.length === 2 && mesh.userData.row96Figure === fig;
      const other = { userData: { mats: [] }, add: () => { throw new Error("added"); } };
      R.row96StepScatter({ id: 42, kind: "husk" }, other, 5000);
      run = quiet && lit && mid && spent && again;
      runNote = JSON.stringify({ quiet, lit, mid, spent, again });
    } catch (err) { run = false; runNote = String(err && err.message); }
  }
  pin("PIN-R96-5: in the runtime (fake THREE), nothing is drawn before a dodge; a dodge draws the Small One's own figure (family BEAST, primitive monster-smallone, ears in the geometry) beside the S-GLIMMER (#b8a0ff) additive halo at the body centre at k 0.6, outside the body's mats; the halo's scale is still that shape frame (full at the dodge, smaller at half the flash); the figure hides with the flash at ROW96_FLASH_MS, the one sprite and the one figure are re-used on the next dodge, and nothing makes a light", run, runNote);

  // --- GUARD: the row's shipped legs and the popup word are unchanged ---
  pin("PIN-R96-G (GUARD): row 96's shipped legs stand as shipped — the dodge word is exact, both sites record So m5Seam(96,\"ui\",\"dodge\") and To m4Touch(96,...), and syncSmallOne's swing-keyed startle stands",
    g.includes('const SMALLONE_DODGE_POPUP = "he scatters — the blow finds air";') &&
      (g.match(/m5Seam\(96, "ui", "dodge"\)/g) || []).length === 2 &&
      (g.match(/m4Touch\(96, \{ kind: (m|best)\.kind \}\)/g) || []).length === 2 &&
      g.includes("function syncSmallOne(m, mesh, now, dt) {") &&
      g.includes("sfx.smallOneVoice();"));

  return { pins };
}
