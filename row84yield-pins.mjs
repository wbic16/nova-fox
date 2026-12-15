// ROW-84-SM presence (EE 4728): PIN-R84Y-* — the struck Bouncer's halo is
// row 84's own while its flash lasts. Before this item a landed strike on the
// Bouncer drew two additive S-METAL disks on the same body at once (Row 55's
// generic struck halo, tier 0.6 / 700 ms, and Row 84's own, tier 0.75 /
// 450 ms SHRINK): they stacked past SCENT_HALO_CAP and Row 55's steady disk
// masked Row 84's shrink. row84StepHalo now hides Row 55's halo while Row 84's
// flash is live (Row 55's code untouched) and records the drawn state for
// the struck84 play hook.
// runRow84Yield(gameUrl) reads one tree's game3.js (+ world.js beside it).
// test3.mjs runs it on this tree (all pass) and on pristine demo368, where
// every leg pin (0-2) must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow84Yield(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  const pure = block("// ROW84-SM-BEGIN", "// ROW84-SM-END");
  const rt = block("// ROW84-RUNTIME-BEGIN", "// ROW84-RUNTIME-END") || "";

  pin("PIN-R84Y-0: the yield and the hook are in the tree: row84StepHalo hides Row 55's struck halo on the same body while Row 84's flash is drawn (one line, after the row's own halo is set), records row84StruckLast, and NOVA_FOX3.struck84 exposes it beside chirp83",
    /u\.strikeShape84 = frame;\n(?:  \/\/[^\n]*\n)*  if \(u\.row55Halo\) u\.row55Halo\.visible = false;\n  row84StruckLast = \{/.test(rt) &&
      /var row84StruckLast = null;/.test(rt) &&
      g.includes("  chirp83: () => row83ChirpLast || null,\n  struck84: () => row84StruckLast || null,"));

  let shapeRecipe = null;
  try {
    const qi = g.indexOf("const Q4_MUFFIN_STAGES"), qj = g.indexOf("// Q4-END");
    if (qi >= 0 && qj > qi) shapeRecipe = new Function(g.slice(qi, qj) + "; return shapeRecipe;")();
  } catch (err) { shapeRecipe = null; }
  let P = null;
  if (pure) {
    try {
      P = new Function("scentClassFor", "SCENT_CLASSES", "scentHaloK", "shapeRecipe",
        pure + "\nreturn { ROW84_FLASH_MS, ROW84_HALO_Y, ROW84_HALO_SIZE, row84StruckAt, row84FlashHex, row84FlashK, row84StruckScent, row84StrikeShapeFrame, row84StrikeHaloScale };")(
        W.scentClassFor, W.SCENT_CLASSES, W.scentHaloK, shapeRecipe);
    } catch (err) { P = null; }
  }
  let R = null, dist = 3;
  if (P && rt.includes("row84StruckLast")) {
    try {
      class Sprite { constructor(mt) { this.material = mt; this.position = { set: (x, y, z) => { this.p = [x, y, z]; } }; this.scale = { setScalar: (s) => { this.s = s; } }; this.visible = true; this.userData = {}; } }
      class SpriteMaterial { constructor(o) { Object.assign(this, o); } }
      const THREE = { Sprite, SpriteMaterial, CanvasTexture: class { constructor(c) { this.c = c; } }, AdditiveBlending: 2 };
      const document = { createElement: () => ({ getContext: () => ({ createRadialGradient: () => ({ addColorStop() {} }), fillRect() {}, set fillStyle(v) {} }) }) };
      R = new Function("THREE", "document", "state", "monsterDistFor", "monsterWorldPos", "row84StruckAt", "row84FlashK", "row84FlashHex", "ROW84_FLASH_MS", "ROW84_HALO_Y", "ROW84_HALO_SIZE", "row84StrikeShapeFrame", "row84StrikeHaloScale",
        rt + "\nreturn { row84StepHalo, last: () => row84StruckLast };")(THREE, document, { pos: { x: 0, y: 0, z: 0 } }, () => dist, () => ({ x: dist, y: 0, z: 0 }),
        P.row84StruckAt, P.row84FlashK, P.row84FlashHex, P.ROW84_FLASH_MS, P.ROW84_HALO_Y, P.ROW84_HALO_SIZE, P.row84StrikeShapeFrame, P.row84StrikeHaloScale);
    } catch (err) { R = null; }
  }

  let y1 = false, y1Note = "no runtime";
  if (R) {
    try {
      const r55 = { visible: true, material: { opacity: 0.6, color: W.SCENT_CLASSES["S-METAL"].hex } };
      const mesh = { userData: { mats: [], row55Halo: r55 }, add() {} };
      const m = { id: 77, kind: "bouncer" };
      P.row84StruckAt.delete(m.id);
      R.row84StepHalo(m, mesh, 0);
      const restUntouched = r55.visible === true && R.last() === null;
      P.row84StruckScent(m, 1000);
      r55.visible = true; // Row 55's step ran first this frame and lit its halo
      R.row84StepHalo(m, mesh, 1000);
      const h = mesh.userData.row84Halo;
      const L = R.last();
      const owns = !!h && h.visible === true && r55.visible === false &&
        !!L && L.id === 77 && L.scentClass === "S-METAL" && L.hex === W.SCENT_CLASSES["S-METAL"].hex &&
        L.row55Yielded === true && L.frame && L.frame.verb === "SHRINK" && L.k > 0;
      r55.visible = true;
      R.row84StepHalo(m, mesh, 1000 + P.ROW84_FLASH_MS / 2);
      const midOwns = r55.visible === false && h.visible === true;
      r55.visible = true; // Row 55's 700 ms flash still lit after Row 84's 450 ms is spent
      R.row84StepHalo(m, mesh, 1000 + P.ROW84_FLASH_MS);
      const tailBack = r55.visible === true && h.visible === false;
      y1 = restUntouched && owns && midOwns && tailBack;
      y1Note = JSON.stringify({ restUntouched, owns, midOwns, tailBack });
    } catch (err) { y1 = false; y1Note = String(err && err.message); }
  }
  pin("PIN-R84Y-1: run the real row84StepHalo (fake THREE) on a Bouncer whose Row 55 struck halo is lit: before a strike Row 55's halo is untouched and nothing is recorded; at the landed strike and mid-flash Row 84's brass halo is shown and Row 55's is hidden on that body; struck84's record names the body, S-METAL and its hex from SCENT_CLASSES, the SHRINK frame and the yield; once Row 84's 450 ms flash is spent Row 55's halo is left to show its own tail",
    y1, y1Note);

  let y2 = false, y2Note = "no runtime";
  if (R) {
    try {
      const out = [];
      let ok = true;
      for (const d of [0.5, 1, 2, 3, 5, 8, 16]) {
        dist = d;
        const r55 = { visible: true, material: { opacity: Math.min(W.SCENT_HALO_CAP, W.scentHaloK(0.6, d)) } };
        const mesh = { userData: { mats: [], row55Halo: r55 }, add() {} };
        const m = { id: 100 + d * 10, kind: "bouncer" };
        P.row84StruckScent(m, 2000);
        R.row84StepHalo(m, mesh, 2000);
        const drawn = (mesh.userData.row84Halo.visible ? mesh.userData.row84Halo.material.opacity : 0) + (r55.visible ? r55.material.opacity : 0);
        const before = mesh.userData.row84Halo.material.opacity + r55.material.opacity;
        out.push([d, +drawn.toFixed(3), +before.toFixed(3)]);
        if (!(drawn <= W.SCENT_HALO_CAP + 1e-9)) ok = false;
        P.row84StruckAt.delete(m.id);
      }
      y2 = ok && out.some(([, , b]) => b > W.SCENT_HALO_CAP + 1e-9);
      y2Note = JSON.stringify(out);
    } catch (err) { y2 = false; y2Note = String(err && err.message); }
  }
  pin("PIN-R84Y-2: color must not lie, brightness included: at the landed strike the brass drawn on the struck Bouncer stays within SCENT_HALO_CAP (0.85) at every strike distance (0.5..16 blocks) — where the two halos stacked (Row 55's 0.6 tier + Row 84's 0.75) the sum ran past the cap, and the yield brings the drawn brass back to Row 84's own k",
    y2, y2Note);

  pin("PIN-R84Y-G (GUARD): the vocabulary this rides stands — GROK-1B gives the Bouncer S-METAL #ffa726 (scentClassFor('bouncer')), SCENT_HALO_CAP is 0.85, and S-DANGER stays a state class (never resting)",
    W.scentClassFor("bouncer") === "S-METAL" && W.SCENT_CLASSES["S-METAL"].hex === 0xffa726 &&
      W.SCENT_HALO_CAP === 0.85 && W.SCENT_CLASSES["S-DANGER"].state === true);
  return { pins };
}
