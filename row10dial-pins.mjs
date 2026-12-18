// ROW-10 Ta presence (EE 4734): PIN-R10D-* — every named portal code draws
// its own glyph. Shipped (EE 4186), the Ta frame's twelfths were the code's
// digit sum capped at 12, so 666 (18), 867 (21), 539 (17) and 168 (15) all
// drew the same full ba2-10 glyph — four of the five codes indistinguishable
// on the crossing's own surface. row10PortalShapeFrame now reads the sum on
// the twelve-segment dial with wrap: ((sum - 1) mod 12) + 1.
// runRow10Dial(gameUrl) reads one tree's game3.js (+ world.js beside it).
// test3.mjs runs it on this tree (all pass) and on pristine demo368, where
// every leg pin (0-1) must FAIL by name and the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow10Dial(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  const pure = block("// ROW10SMTATI-BEGIN", "// ROW10SMTATI-END");

  pin("PIN-R10D-0: the Ta frame reads the code's digit sum on the twelve-segment dial with wrap (never capped): row10PortalShapeFrame keys twelfths = ((digitSum - 1) mod 12) + 1",
    !!pure && pure.includes("const twelfths = ((digitSum - 1) % 12 + 12) % 12 + 1;") && !pure.includes("Math.min(12, digitSum)"));

  let H = null, P = null;
  try { const i = g.indexOf("const Q4_MUFFIN_STAGES"), j = g.indexOf("// Q4-END"); if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")(); } catch (e) { H = null; }
  if (pure && H) {
    try {
      P = new Function("shapeRecipe", "scentClassForBlock", "SCENT_CLASSES", pure + "\nreturn { row10PortalShapeFrame };")(H.shapeRecipe, W.scentClassForBlock, W.SCENT_CLASSES);
    } catch (e) { P = null; }
  }
  let d1 = false, note = "no block";
  if (P) {
    const frames = W.PORTAL_CODES.map((p) => P.row10PortalShapeFrame({ block: "STONE", code: p.code, kind: p.kind }));
    const tw = frames.map((f) => f && f.twelfths);
    d1 = frames.length === 5 && frames.every((f) => f && f.verb === "FILL" && f.family === "ANGULAR" && f.twelfths >= 1 && f.twelfths <= 12 &&
        Math.abs(f.fill - f.twelfths / 12) < 1e-12 && f.filledSegments === f.twelfths) &&
      new Set(tw).size === 5 && JSON.stringify(tw) === JSON.stringify([6, 9, 5, 8, 3]) &&
      frames.every((f, i) => f.digitSum === String(W.PORTAL_CODES[i].code).split("").reduce((a, c) => a + +c, 0));
    note = `twelfths ${JSON.stringify(tw)}`;
  }
  pin("PIN-R10D-1: run every named code in world.js PORTAL_CODES (666 blade-guide, 867 call, 539 weave, 314 round, 168 workshop) through row10PortalShapeFrame: each resolves ANGULAR / FILL and fills its own twelfths — 6, 9, 5, 8, 3, five distinct glyphs (shipped, four of them stood at a full 12) — with the uncapped digit sum still on the frame",
    d1, note);

  pin("PIN-R10D-G (GUARD): the codes this reads stand — world.js PORTAL_CODES still names 666 / 867 / 539 / 314 / 168 with their kinds blade-guide / call / weave / round / workshop",
    JSON.stringify(W.PORTAL_CODES.map((p) => [p.code, p.kind])) === JSON.stringify([[666, "blade-guide"], [867, "call"], [539, "weave"], [314, "round"], [168, "workshop"]]));
  return { pins };
}
