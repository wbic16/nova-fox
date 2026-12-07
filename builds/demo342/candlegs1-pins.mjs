// CAND-LEGS-1 (EE 3007): PIN-CL1-* — the cheap completions, pre-registered.
// runCandLegs1(gameUrl) reads one tree's game3.js (+ its world.js and
// page3.html beside it) and returns { pins: [{ id, ok, note }] }.
// test3.mjs runs it on this tree (every pin must pass) and on pristine
// demo320. There every wired-leg pin must FAIL by name and every GUARD
// pin must PASS.
// Wired-leg pins check two things at each site: the record sits next to
// the shipped vocabulary call, and the vocabulary value is right there.
// GUARD pins check that no already-shipped assignment changed value.
import { readFileSync, existsSync } from "node:fs";

export async function runCandLegs1(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const pageUrl = new URL("./page3.html", gameUrl);
  const page = existsSync(pageUrl) ? readFileSync(pageUrl, "utf8") : "";
  const lineAfter = (anchor) => { const i = g.indexOf(anchor); if (i < 0) return null; const a = g.indexOf("\n", i) + 1; return g.slice(a, g.indexOf("\n", a)); };

  // --- the block itself, extracted and run (resolver stubs from world.js) ---
  const b = g.indexOf("// CANDLEGS1-BEGIN"), e = g.indexOf("// CANDLEGS1-END");
  let M = null;
  if (b >= 0 && e > b) {
    try {
      M = new Function("scentUiAccent", g.slice(b, e) + "\nreturn { CANDLEGS1_ROWS, CANDLEGS1_SEAMS, candLegsSm, candLegsRecallGlow, CANDLEGS1_RECALL_CLASS };")(W.scentUiAccent);
    } catch (err) { M = null; }
  }
  const ROWS = ["12", "108", "111", "109", "28", "54", "29"];
  pin("PIN-CL1-0: game3.js carries the CANDLEGS1 block, and its record table names exactly rows 12, 108, 111, 109, 28, 54, 29",
    M && Object.keys(M.CANDLEGS1_ROWS).sort().join() === ROWS.slice().sort().join());
  pin("PIN-CL1-1: candLegsSm records the row and returns the class UNCHANGED (an assignment record never alters the value it records)",
    M && M.candLegsSm(12, "S-GLIMMER") === "S-GLIMMER" && M.candLegsSm(111, null) === null && M.CANDLEGS1_SEAMS[12] === 1 && M.CANDLEGS1_SEAMS[111] === 1);
  pin("PIN-CL1-2: every wired record names a site; the not-located record (row 29) carries site null and a searched reason; Sm records name a shipped class (or the block resolver), So records name the M5 'own' rule",
    M && ["12", "108", "111", "109"].every((r) => M.CANDLEGS1_ROWS[r].leg === "Sm" && M.CANDLEGS1_ROWS[r].site && (M.CANDLEGS1_ROWS[r].cls === "block" || W.SCENT_CLASSES[M.CANDLEGS1_ROWS[r].cls])) &&
      ["28", "54"].every((r) => M.CANDLEGS1_ROWS[r].leg === "So" && M.CANDLEGS1_ROWS[r].rule === "own" && M.CANDLEGS1_ROWS[r].site) &&
      M.CANDLEGS1_ROWS["29"].site === null && String(M.CANDLEGS1_ROWS["29"].why || "").length > 80);

  // --- row 12: the collectible meeting ---
  pin("PIN-CL1-12: row 12, the record sits on the line after the shipped M3 meeting floater and records scentSurfaceClass('collectible') = S-GLIMMER",
    (lineAfter('coinFloater(meetFloater, scentSurfaceClass("collectible"));') || "").includes('if (meetFloater && typeof candLegsSm === "function") candLegsSm(12, scentSurfaceClass("collectible"));') &&
      W.scentSurfaceClass("collectible") === "S-GLIMMER" && M && M.CANDLEGS1_ROWS["12"].cls === "S-GLIMMER");

  // --- row 108: coin/credit arrival ---
  const credLine = g.indexOf("if (minted.creditsMinted) { coinFloater(");
  const after108 = credLine < 0 ? "" : g.slice(credLine, credLine + 900);
  pin("PIN-CL1-108: row 108, the coin and credit arrival records sit after the shipped mint-arrival floater lines (coinDrop / creditFanfare) and record S-METAL for both",
    after108.includes('  if (minted.tokensMinted) candLegsSm(108, scentSurfaceClass("coin"));') && after108.includes('  if (minted.creditsMinted) candLegsSm(108, scentSurfaceClass("credit"));') &&
      g.indexOf('candLegsSm(108, scentSurfaceClass("coin"))') > g.indexOf("sfx.creditFanfare(); showCreditGet(") &&
      W.scentSurfaceClass("coin") === "S-METAL" && W.scentSurfaceClass("credit") === "S-METAL");

  // --- row 111: the placed block ---
  pin("PIN-CL1-111: row 111, the record sits on the line after tryPlace's shipped scentBlockGlow and records the placed block's own class through scentClassForBlock (STONE S-STONE, DIRT S-EARTH, GRASS S-GROWTH, CRYSTAL S-GLIMMER)",
    (lineAfter("scentBlockGlow(tx, ty, tz, Object.keys(BLOCK).find((k) => BLOCK[k] === block));") || "").includes("candLegsSm(111, scentClassForBlock(Object.keys(BLOCK).find((k) => BLOCK[k] === block)));") &&
      W.scentClassForBlock("STONE") === "S-STONE" && W.scentClassForBlock("DIRT") === "S-EARTH" && W.scentClassForBlock("GRASS") === "S-GROWTH" && W.scentClassForBlock("CRYSTAL") === "S-GLIMMER");

  // --- row 109: the recall key ---
  const glow = M ? M.candLegsRecallGlow() : null;
  pin("PIN-CL1-109a: row 109, the recall key's glow is S-METAL's UI accent at the 0.35 cap, rgba(255, 167, 38, 0.35), and the recall class is S-METAL",
    M && M.CANDLEGS1_RECALL_CLASS === "S-METAL" && glow === "0 0 5px rgba(255, 167, 38, 0.35)" && W.scentUiAccent("S-METAL") === "rgba(255, 167, 38, 0.35)", String(glow));
  pin("PIN-CL1-109b: row 109, #btn-recall wears the glow on the line after its shipped M4b listener, and both renderBar loops (desk slots and the touch mirror) give the recall slot, only that slot, the same glow",
    (lineAfter('$("btn-recall").addEventListener("click", () => { m4bTouch(109, { recall: true }); recallHome(); });') || "").startsWith('$("btn-recall").style.textShadow = candLegsRecallGlow();') &&
      (g.match(/if \(entry && entry\.t === "recall"\) b\.style\.textShadow = candLegsRecallGlow\(\);/g) || []).length === 2 &&
      /function renderBar\(\) \{[\s\S]{0,1600}?candLegsRecallGlow\(\)[\s\S]{0,900}?candLegsRecallGlow\(\)[\s\S]{0,200}?twrap\.appendChild\(b\);/.test(g));

  // --- row 28: the challenge's roar ---
  pin("PIN-CL1-28: row 28, the guardian's roar branch records m5Seam(28, 'own') right after sfx.captainRoar(), with no second sound in the branch",
    g.includes('if (ev.kind === "guardian") { captainRoarAt.set(ev.monsterId, performance.now()); sfx.captainRoar(); m5Seam(28, "own");') &&
      (g.match(/m5Seam\(28,/g) || []).length === 1);

  // --- row 54: the post-boss pull ---
  pin("PIN-CL1-54: row 54, beginSlidersPull records m5Seam(54, 'own') on the line after the shipped sliders rise, inside the same function",
    /function beginSlidersPull\(m\) \{\n[^\n]*\n  sfx\.travelSound\("sliders"\);[^\n]*\n  m5Seam\(54, "own"\);/.test(g) && (g.match(/m5Seam\(54,/g) || []).length === 1);

  // --- the M5 'own' family really is silent (records only) ---
  const m5b = g.indexOf("// M5-BEGIN"), m5e = g.indexOf("// M5-END");
  let ownSilent = false;
  try {
    const calls = [];
    const mock = new Proxy({}, { get: (_, k) => (...a) => { calls.push(k); return {}; } });
    const R = new Function("sfx", "danceUntil", g.slice(m5b, m5e) + "\nreturn { M5_SEAMS, m5Seam };")(mock, 0);
    const r28 = R.m5Seam(28, "own"), r54 = R.m5Seam(54, "own");
    ownSilent = r28 === null && r54 === null && calls.length === 0 && R.M5_SEAMS[28] === 1 && R.M5_SEAMS[54] === 1;
  } catch (err) { ownSilent = false; }
  pin("PIN-CL1-own (GUARD): M5's 'own' family records the row and plays nothing, so rows 28/54 add no sound", ownSilent);

  // --- row 29: named, not forced ---
  const sj = g.indexOf("function stepJoy(now, dt) {"), sje = g.indexOf("\n}\n", sj);
  pin("PIN-CL1-29: row 29 stays unwired. No m5Seam(29) exists anywhere, stepJoy calls no sound, and the record names why",
    sj > 0 && !/m5Seam\(29\b/.test(g) && !/sfx\.|m5Seam\(/.test(g.slice(sj, sje)) && M && M.CANDLEGS1_ROWS["29"].site === null);

  // --- GUARDs: shipped assignments keep their values (pass on baseline too) ---
  pin("PIN-CL1-G1 (GUARD): the M3 vocabulary values these rows ride are as shipped: collectible S-GLIMMER #b8a0ff, coin/credit S-METAL #ffa726, six surface entries, the block table's 19 entries plus the EE 3044 WATER entry (consumer re-pin EE 3058, ship 22: WATER is the named twentieth entry; the guard accepts exactly two byte-accounted states — the baseline's 19, or 20 with SCENT_BLOCK_CLASS.WATER === \"S-WATER\" asserted, so both the fail-on-baseline run and the composed tree are exactly accounted)",
    W.SCENT_CLASSES["S-GLIMMER"].hex === 0xb8a0ff && W.SCENT_CLASSES["S-METAL"].hex === 0xffa726 &&
      Object.keys(W.SCENT_SURFACE_CLASS).length === 6 && ((Object.keys(W.SCENT_BLOCK_CLASS).length === 19) || (Object.keys(W.SCENT_BLOCK_CLASS).length === 20 && W.SCENT_BLOCK_CLASS["WATER"] === "S-WATER")) &&
      W.scentSurfaceClass("collectible") === "S-GLIMMER" && W.scentSurfaceClass("coin") === "S-METAL" && W.scentSurfaceClass("credit") === "S-METAL");
  pin("PIN-CL1-G2 (GUARD): the shipped M3 sites are verbatim: the meeting floater, the purse glyph glow, the mint coin and credit floaters, and the placed-block glow",
    g.includes('if (meetFloater && typeof coinFloater === "function") coinFloater(meetFloater, scentSurfaceClass("collectible")); // M3 (EE 2869, row 12)') &&
      g.includes('const metalGlow = `text-shadow:0 0 5px ${scentUiAccent(scentSurfaceClass("credit"))}`;') &&
      g.includes('if (minted.tokensMinted) { coinFloater(`+${minted.tokensMinted} flux`, scentSurfaceClass("coin")); sfx.coinDrop(minted.tokensMinted); }') &&
      g.includes('if (minted.creditsMinted) { coinFloater(`+${minted.creditsMinted} credit${minted.creditsMinted === 1 ? "" : "s"}`, scentSurfaceClass("credit")); sfx.creditFanfare();') &&
      g.includes("    scentBlockGlow(tx, ty, tz, Object.keys(BLOCK).find((k) => BLOCK[k] === block)); // M3 (EE 2869, row 111)"));
  pin("PIN-CL1-G3 (GUARD): the M4b records and touches for rows 28 / 54 / 109 are verbatim, and the shipped So sounds keep their counts: one captainRoar call site, two sliders travelSound calls",
    g.includes('28: { fam: "M4B-F6", feature: "F-GAME-61 Hall boss challenge", action: "A2", mat: "kind:guardian", force: 0.7,') &&
      g.includes('54: { fam: "M4B-F6", feature: "F-GAME-92 post-boss sequence", action: "A2", mat: "kind:guardian", force: 0.5,') &&
      g.includes('109: { fam: "M4B-F5", feature: "F-key map + action buttons + quick recall", action: "A4", mat: "recallmetal", force: 0.5,') &&
      g.includes("m4bTouch(54, {}); // M4b (EE 2876): row 54") && g.includes("if (!m4bGuardianHitHeld) { m4bGuardianHitHeld = true; m4bTouch(28, {}); }") &&
      g.includes('m4bTouch(109, { recall: entry.t === "recall" });') &&
      (g.match(/sfx\.captainRoar\(\)/g) || []).length === 1 && (g.match(/sfx\.travelSound\("sliders"/g) || []).length === 2);
  pin("PIN-CL1-G4 (GUARD): no vocabulary is added. The Q3_UI table keeps exactly its eleven shipped keys (open … dodge), and the recall key's shipped green box-shadow is untouched in page3.html",
    (() => { const q = g.indexOf("const Q3_UI = {"), qe = g.indexOf("\n};", q); const keys = (g.slice(q, qe).match(/^  ([a-z]+):/gm) || []).map((k) => k.trim().slice(0, -1));
      return q > 0 && keys.join() === "open,close,press,accept,refuse,fold,preview,door,morph,save,dodge"; })() &&
      page.includes("cursor: pointer; box-shadow: 0 0 12px rgba(0, 255, 140, 0.35);"));
  return { pins };
}
