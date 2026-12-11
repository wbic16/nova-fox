// rowb1-ta-pins.mjs — ROW-B1-TA (EE 4047 sequential) pins PIN-RB1-1..6.
// Row B-1, Gameplay #5, dopamine D2+D3: the missing taste->shape
// leg. The row's own floaters gain a shape glyph drawn from the
// M6 family table: the defeat floater takes the defeated kind's
// silhouette (shapeRecipe("monster:"+kind) -> family BEAST, the
// kind's silhouette key, its monster-<kind> primitive; unclassed
// kinds fall back to the flux disc, family ROUND), the meeting
// floater its own keyed shape (shapeRecipe("collect:"+id) ->
// family FIGURE, the met character's archetype), and both
// perform GROK-1C's FILL verb as the count lands — the credit
// recipe's twelfths read of the whole flux minted (defeat) or
// of the brought-home share of the collect total (meet). The
// glyph is rendered inside coinFloater (span.coinfloat-glyph,
// family clip form, bottom-up gold fill) and the frame is
// carried on the floater element's dataset.
//
// Behavioural where the code allows it: the tree's OWN Q4/M6
// block (Q4_MUFFIN_STAGES through // Q4-END, which contains
// shapeRecipe, the M6 resolver and the ROWB1 frame + glyph
// functions — definitions only) is lifted and run directly.
// Wiring pins are source pins, stated as such (the row102
// pattern).
//
// rowb1TaPins(treeUrl) -> { pins: [{ id, ok, note }], failed: [ids] }

import { readFileSync } from "node:fs";

export async function rowb1TaPins(treeUrl) {
  const game = readFileSync(new URL("./game3.js", treeUrl), "utf8");
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note });
  const safe = (fn) => { try { return !!fn(); } catch { return false; } };

  let H = null;
  safe(() => {
    const i = game.indexOf("const Q4_MUFFIN_STAGES");
    const j = game.indexOf("// Q4-END");
    if (i < 0 || j < i) return false;
    H = new Function(game.slice(i, j) +
      "; return { shapeRecipe, m6FloaterShapeFrame, m6FloaterGlyph, M6_FLOATER_FALLBACK_KEY };")();
    return true;
  });

  pin("PIN-RB1-1", safe(() => {
    if (!H) return false;
    const f = H.m6FloaterShapeFrame({ source: "defeat", kind: "guardian", wholeMinted: 2 });
    const rec = H.shapeRecipe("monster:guardian");
    return f && f.verb === "FILL" && f.family === "BEAST" &&
      f.silhouetteKey === rec.silhouetteKey && f.silhouetteKey === "bulk, belly, peg leg, fills a door" &&
      f.primitive === "monster-guardian" && f.filledSegments === 2 && f.segments === 12 &&
      f.fill === 2 / 12 && f.wholeMinted === 2 && f.kind === "guardian";
  }), "pure defeat frame (guardian, 2 whole flux landed): verb FILL, family BEAST, the kind's own silhouette key and primitive from the M6 resolver; the fill is the credit twelfths read of the landed count (2/12)");

  pin("PIN-RB1-2", safe(() => {
    if (!H) return false;
    const f = H.m6FloaterShapeFrame({ source: "meet", id: "joi", broughtHome: 42, total: 609 });
    const rec = H.shapeRecipe("collect:joi");
    return f && f.verb === "FILL" && f.family === "FIGURE" &&
      f.primitive === "figure" && f.archetype === rec.archetype && !!f.archetype &&
      f.filledSegments === 1 && f.fill === 1 / 12 &&
      f.broughtHome === 42 && f.total === 609 &&
      f.silhouetteKey.includes(f.archetype);
  }), "pure meet frame (42 of 609 brought home): family FIGURE via the collect descriptor, the met character's own archetype in the key, FILL at the brought-home share in twelfths (round(42/609*12) = 1)");

  pin("PIN-RB1-3", safe(() => {
    if (!H) return false;
    const fb = H.m6FloaterShapeFrame({ source: "defeat", kind: "nosuchkind", wholeMinted: 1 });
    const frac = H.m6FloaterShapeFrame({ source: "defeat", kind: "husk", wholeMinted: 0 });
    const noTotal = H.m6FloaterShapeFrame({ source: "meet", id: "joi", broughtHome: 3, total: 0 });
    return fb && fb.family === "ROUND" && fb.primitive === "disc" &&
      fb.silhouetteKey === H.M6_FLOATER_FALLBACK_KEY && fb.filledSegments === 1 &&
      frac && frac.family === "BEAST" && frac.filledSegments === 0 && frac.fill === 0 &&
      noTotal && noTotal.family === "FIGURE" && noTotal.filledSegments === 0 &&
      H.m6FloaterShapeFrame(null) === null && H.m6FloaterShapeFrame("defeat") === null &&
      H.m6FloaterShapeFrame({ source: "other" }) === null &&
      H.m6FloaterShapeFrame({ source: "meet" }) === null;
  }), "fallback + gating: an unclassed kind falls back to the flux disc (ROUND, the pay itself — where the scent accent falls back to coin); a fraction-only defeat still stands BEAST with zero fill; a meet with no total fills zero; garbage input and unknown sources get no frame");

  pin("PIN-RB1-4", safe(() => {
    if (!H) return false;
    const beast = H.m6FloaterGlyph(H.m6FloaterShapeFrame({ source: "defeat", kind: "wisp", wholeMinted: 12 }));
    const fig = H.m6FloaterGlyph(H.m6FloaterShapeFrame({ source: "meet", id: "joi", broughtHome: 609, total: 609 }));
    const round = H.m6FloaterGlyph(H.m6FloaterShapeFrame({ source: "defeat", kind: "nosuchkind", wholeMinted: 6 }));
    return beast && beast.fillPct === 100 && beast.clipPath.includes("22%") &&
      fig && fig.fillPct === 100 && fig.clipPath !== beast.clipPath &&
      round && round.borderRadius === "50%" && round.clipPath === "none" && round.fillPct === 50 &&
      H.m6FloaterGlyph(null) === null && H.m6FloaterGlyph({ family: "NOPE", fill: 1 }) === null;
  }), "glyph forms (pure): each family draws its own form (BEAST spiked, FIGURE standing, ROUND the disc at 50% radius), the fill paints to the frame's measure (full count = 100%), and no glyph exists for garbage");

  pin("PIN-RB1-5", safe(() => {
    const d = game.slice(game.indexOf("function onMonsterDefeated"), game.indexOf("function onMonsterDefeated") + 1400);
    const m = game.slice(game.indexOf("function collectMeet"), game.indexOf("function collectMeet") + 2600);
    const cf = game.slice(game.indexOf("function coinFloater"), game.indexOf("function coinFloater") + 2400);
    return d.includes('setNextFloaterShapeB1(m6FloaterShapeFrame({ source: "defeat", kind: m.kind, wholeMinted: r.wholeMinted }))') &&
      m.includes('setNextFloaterShapeB1(typeof m6FloaterShapeFrame === "function" ? m6FloaterShapeFrame({ source: "meet", id: entry.id, broughtHome: Object.keys(collectState.grants).length + 1, total: BACKEND.collectTotal }) : null)') &&
      game.includes("const shapeFrame = nextFloaterShapeB1; nextFloaterShapeB1 = null;") &&
      cf.includes('gl.className = "coinfloat-glyph"') &&
      cf.includes("el.dataset.shapeFamily = shapeFrame.family") &&
      cf.includes("el.dataset.silhouetteKey = shapeFrame.silhouetteKey") &&
      cf.includes("lastFloaterShapeB1 = shapeFrame");
  }), "rendered wiring (source pin): onMonsterDefeated keys the frame off the defeat's own kind + wholeMinted, collectMeet off the met id + brought-home count + collect total (typeof-guarded), and coinFloater draws the glyph span, stamps the frame on the floater's dataset and records it — the shape is on the floater the player sees, not data-only");

  pin("PIN-RB1-6", safe(() => {
    return game.includes("if (r.credited > 0) sfx.coinDrop(1);") &&
      game.includes('if (r.credited > 0) sfx.impactSound("M4", "A7", 0.5);') &&
      game.includes('coinFloater(defeatFluxFloaterText(r), scentClassFor(m.kind) || scentSurfaceClass("coin")') &&
      game.includes('if (typeof sfx !== "undefined" && sfx && typeof sfx.chime === "function") sfx.chime();');
  }), "GUARD economy + shipped legs untouched: the D2 coinDrop and Q2 coin-contact lines, the defeat floater's text + scent expression, and the D3 meet chime are byte-identical — no economy number moved (the D2 rate stays DERIVED/unruled), shape only (holds on the baseline tree too)");

  return { pins, failed: pins.filter((p) => !p.ok).map((p) => p.id) };
}
