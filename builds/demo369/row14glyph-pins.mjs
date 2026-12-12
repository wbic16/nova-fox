// ROW14 (audit follow-up): PIN-R14G-* — the parts section's own
// class glyph, shape measure and seam phase. The recipe's lines,
// glyphs and classes stay as PIN-R14-1..3 already grade them.
import { readFileSync } from "node:fs";

export async function runRow14Glyph(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };

  let H = null, recipe = null;
  try {
    const i = g.indexOf("const Q4_MUFFIN_STAGES");
    const j = g.indexOf("// Q4-END");
    if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")();
  } catch (err) { H = null; }
  try {
    const q = block("// Q6-BEGIN", "// Q6-END");
    if (q) recipe = new Function(q + "; return { surfaceRecipe };")().surfaceRecipe;
  } catch (err) { recipe = null; }

  let P = null;
  const pure = block("// ROW14-GLYPH-BEGIN", "// ROW14-GLYPH-END");
  if (pure && H) {
    try {
      P = new Function("SCENT_CLASSES", "shapeRecipe",
        pure + "\nreturn { ROW14_GLYPH, row14PartShapeFrame };")(W.SCENT_CLASSES, H.shapeRecipe);
    } catch (err) { P = null; }
  }
  const renderAt = g.indexOf("function row14RenderSection(");
  const render = renderAt >= 0 ? g.slice(renderAt, g.indexOf("\n}\n", renderAt)) : "";

  pin("PIN-R14G-0: game3.js carries ROW14_GLYPH, naming the parts section and the 250 ms redraw",
    !!P && !!recipe && P.ROW14_GLYPH.row === 14 && P.ROW14_GLYPH.legs === "Sm+Ta+Ti" && /row14RenderSection/.test(P.ROW14_GLYPH.site) && /ba2PollWorld/.test(g));

  const now = recipe ? recipe("parts", { buildEE: 3153, nowEE: 3153, parts: ["world"], seam: 0 }) : null;
  const mid = recipe ? recipe("parts", { buildEE: 3153, nowEE: 4353, parts: ["world"], seam: 3, sinceMs: 10000 }) : null;
  const full = recipe ? recipe("parts", { buildEE: 3153, nowEE: 4353, parts: ["world"], seam: 3, sinceMs: 20000 }) : null;
  const live = P && now ? P.row14PartShapeFrame(now) : null;
  const half = P && mid ? P.row14PartShapeFrame(mid) : null;
  const done = P && full ? P.row14PartShapeFrame(full) : null;
  const credit = H ? H.shapeRecipe("credit", { twelfths: 6 }) : null;
  pin("PIN-R14G-1: smell, shape and time are one frame. A build in its own epoch is FILL in S-COLD with an empty seam; a build 1200 epochs behind is NOTCH in S-STONE, and the credit's fill is the seam phase (half the seam is 6 twelfths, the whole seam is 12)",
    !!live && !!half && !!done && !!credit &&
      live.verb === "FILL" && live.scentClass === "S-COLD" && live.hex === W.SCENT_CLASSES["S-COLD"].hex &&
      live.phase === 0 && live.fill === 0 && live.filledSegments === 0 &&
      half.verb === "NOTCH" && half.scentClass === "S-STONE" && half.hex === W.SCENT_CLASSES["S-STONE"].hex &&
      half.phase === 0.5 && half.filledSegments === 6 && half.fill === credit.fill && half.fill === 0.5 &&
      half.family === credit.family && half.primitive === credit.primitive &&
      done.fill === 1 && done.phase === 1 &&
      now.rows[0].glyph === "FILL" && mid.rows[0].glyph === "NOTCH" &&
      P.row14PartShapeFrame(null) === null && P.row14PartShapeFrame({ row: 60 }) === null);

  pin("PIN-R14G-2: the frame is drawn on the parts section. The fill's height is the frame's fill, its colour is scentUiAccent of the class, a NOTCH cuts the glyph, and ba2AppendSection calls row14RenderSection only for the parts section",
    /scentUiAccent\(frame\.scentClass\)/.test(render) &&
      /fillEl\.style\.height = `\$\{Math\.round\(frame\.fill \* 100\)\}%`;/.test(render) &&
      /frame\.verb === "NOTCH"/.test(render) &&
      g.includes('if (desc.section === "parts") row14RenderSection(sec, desc);') &&
      /function ba2PollWorld\(\)[\s\S]{0,240}ba2RenderWorld\(\)/.test(g));

  let domOk = false, domNote = "no render";
  if (P && render && W.scentUiAccent) {
    try {
      const made = [];
      function el() {
        const e = { children: [], style: {}, dataset: {}, className: "", appendChild(c) { this.children.push(c); return c; } };
        made.push(e);
        return e;
      }
      const document = { createElement: el };
      const renderFn = g.slice(renderAt, g.indexOf("\n}\n", renderAt) + 2);
      const api = new Function("document", "scentUiAccent", "row14PartShapeFrame",
        "var row14PartShapeLast;\n" + renderFn + "\nreturn { row14RenderSection, last: () => row14PartShapeLast };")(
        document, W.scentUiAccent, P.row14PartShapeFrame);
      const empty = api.row14RenderSection(el(), null);
      const secFill = el();
      const drawnFill = api.row14RenderSection(secFill, now);
      const secNotch = el();
      const drawnNotch = api.row14RenderSection(secNotch, mid);
      const fillBox = secFill.children[0];
      const fillEl = fillBox && fillBox.children.find((c) => c.className === "ba2-14-fill");
      const notchBox = secNotch.children[0];
      const notchFill = notchBox && notchBox.children.find((c) => c.className === "ba2-14-fill");
      const notchCut = notchBox && notchBox.children.find((c) => c.className === "ba2-14-notch");
      const fillHasCut = fillBox && fillBox.children.some((c) => c.className === "ba2-14-notch");
      domOk = empty === null && drawnFill && drawnNotch &&
        fillBox.className === "ba2-14-glyph" && fillBox.dataset.scent === "S-COLD" && fillBox.dataset.shapeVerb === "FILL" &&
        fillEl && fillEl.style.height === "0%" && fillEl.style.background === W.scentUiAccent("S-COLD") && !fillHasCut &&
        notchBox.dataset.scent === "S-STONE" && notchBox.dataset.shapeVerb === "NOTCH" &&
        notchFill && notchFill.style.height === "50%" && notchFill.style.background === W.scentUiAccent("S-STONE") && !!notchCut &&
        api.last() && api.last().verb === "NOTCH";
      domNote = JSON.stringify({
        empty: empty === null, fillH: fillEl && fillEl.style.height, notchH: notchFill && notchFill.style.height,
        fillBg: fillEl && fillEl.style.background, notch: !!notchCut,
      });
    } catch (err) { domOk = false; domNote = String(err && err.message); }
  }
  pin("PIN-R14G-3: row14RenderSection draws the parts glyph. A live epoch is a FILL box in S-COLD with no cut; a build behind the epoch is a NOTCH box in S-STONE, the fill height is the frame's fill, the fill colour is scentUiAccent of that class, and a missing descriptor draws nothing",
    domOk, domNote);

  // RE-PINNED EE 4239 (DIAG-PIN-COLLISIONS): the original G restated
  // leg behaviour — the mid-epoch aging read (S-STONE / NOTCH /
  // marker.frac 0.5) and a NOTCH literal inside the ba2AppendSection
  // slice — none of which exists on the pristine demo368 baseline
  // (the aging behaviour is PIN-R14-2's leg, graded there), so G
  // could never pass on demo368 and PIN-R14G-BG could never pass.
  // Rewritten to baseline-true shipped surfaces only: the now read
  // (scent S-COLD, glyph FILL) plus recipe/section presence, each
  // verified identical on demo368 and on the current tree.
  // (Re-applied by pinfix2, EE 4251, on base abba834, composed UNDER
  // PR #50's added PIN-R14G-3 pin, which is kept intact above.)
  pin("PIN-R14G-G: the shipped parts recipe stands — a build in its own epoch still reads scent S-COLD with glyph FILL, and the parts recipe and its section renderer still stand (RE-PINNED EE 4239: baseline-true clauses, see above)",
    !!recipe && !!now && now.rows[0].scent === "S-COLD" && now.rows[0].glyph === "FILL" &&
      g.includes("function ba2AppendSection(") && g.includes("function ba2RenderWorld("));

  return { pins };
}
