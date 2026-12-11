// ROW-2-SM (EE 4053): PIN-R2SM-* unit section. Port of the EE 3272
// producer pins (demo346) onto demo369.
// runRow2Sm(dirUrl, baseDirUrl) reads one tree's game3.js (+ world.js) and
// returns { pins: [{ id, ok, note }] }. test3.mjs runs it on this tree
// (every pin must pass) and on pristine demo368, the immediate predecessor
// tree. There the leg pins must FAIL by name and the GUARDs must PASS.
// PIN-R2SM-2 executes the real ROW2SM block (extracted from game3.js)
// against the real world.js vocabulary and a mocked 2D context.
import { readFileSync } from "node:fs";

const BEGIN = "// ROW2SM-BEGIN\n", END = "// ROW2SM-END\n";

export async function runRow2Sm(dirUrl, baseDirUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note });
  const g = readFileSync(new URL("./game3.js", dirUrl), "utf8");
  const W = await import(new URL("./world.js", dirUrl).href);
  const b0 = g.indexOf(BEGIN), b1 = g.indexOf(END);
  const block = b0 >= 0 && b1 > b0 ? g.slice(b0, b1 + END.length) : null;

  // PIN-R2SM-1: the class is a RESTING GROK-1B class, and it is the class the
  // vocabulary already gives small bright magic (the rift), so the same smell
  // means the same kind of thing. Never S-DANGER.
  const cm = block && /const FORM_SCENT_CLASS = "([A-Z-]+)";/.exec(block);
  const cls = cm ? cm[1] : null;
  const c = cls && W.SCENT_CLASSES[cls];
  pin("PIN-R2SM-1: a worn form's scent class is a resting GROK-1B class (in SCENT_CLASSES, not the S-DANGER state) and the same class the vocabulary gives the rift (small bright magic): S-GLIMMER",
    !!c && !c.state && cls === "S-GLIMMER" && W.scentSurfaceClass("rift") === cls, `cls=${cls}`);

  // PIN-R2SM-2: the mechanism, executed. Rest 0.15 with no apply; an apply
  // flares at the 0.35 cap and settles monotonically to rest by 1200 ms, then
  // holds; clearing returns rest; never above the UI cap; the underline is the
  // class hex drawn behind the figure.
  let ok2 = false, n2 = "";
  try {
    let now = 1000;
    const calls = [];
    const ctx = { save() { calls.push("save"); }, restore() { calls.push("restore"); },
      set globalCompositeOperation(v) { calls.push("gco:" + v); }, set fillStyle(v) { calls.push("fill:" + v); },
      fillRect(x, y, w, h) { calls.push(`rect:${x},${y},${w},${h}`); } };
    const mk = new Function("SCENT_UI_ALPHA_MAX", "scentUiAccent", "performance",
      block + "\nreturn { formScentAlpha, formScentFire, formScentClear, formScentUnderline, fires: () => formScentFires };");
    const R = mk(W.SCENT_UI_ALPHA_MAX, W.scentUiAccent, { now: () => now });
    const rest0 = R.formScentAlpha();
    R.formScentFire();
    const peak = R.formScentAlpha();
    const samples = [];
    for (let t = 0; t <= 1600; t += 100) samples.push(R.formScentAlpha(1000 + t));
    const mono = samples.every((v, i) => i === 0 || v <= samples[i - 1] + 1e-12);
    const settled = Math.abs(R.formScentAlpha(2200) - 0.15) < 1e-9 && Math.abs(R.formScentAlpha(99999) - 0.15) < 1e-9;
    const mid = R.formScentAlpha(1600);
    const capped = samples.every((v) => v <= W.SCENT_UI_ALPHA_MAX + 1e-12 && v >= 0.15 - 1e-12);
    R.formScentClear();
    const restAfter = R.formScentAlpha();
    R.formScentUnderline(ctx, 10, 716, 100, 4, 0.35);
    const drew = calls.join("|") === "save|gco:destination-over|fill:rgba(184, 160, 255, 0.35)|rect:10,716,100,4|restore";
    ok2 = rest0 === 0.15 && Math.abs(peak - 0.35) < 1e-9 && mono && settled && mid > 0.15 && mid < 0.35 && capped && restAfter === 0.15 && R.fires() === 1 && drew;
    n2 = JSON.stringify({ rest0, peak, mid: +mid.toFixed(4), mono, settled, capped, restAfter, drew });
  } catch (e) { n2 = String(e && e.message); }
  pin("PIN-R2SM-2: the scent mechanism runs: resting 0.15 while worn, an apply flares at the 0.35 UI cap and settles monotonically to 0.15 over 1200 ms (Ti), clearing returns rest, never above the cap; the underline is the S-GLIMMER hex drawn behind the figure", ok2, n2);

  // PIN-R2SM-3: the wiring. Both apply answers (the board's Apply button and
  // the formApply handle) fire it after r.ok and before the surfaces redraw;
  // both clears clear it; the sprite and the portrait draw it; formStep keeps
  // redrawing while the flare settles.
  const after = (hay, a, bb, from = 0) => { const i = hay.indexOf(a, from); const j = i < 0 ? -1 : hay.indexOf(bb, i); return i >= 0 && j > i; };
  const btn = g.indexOf('$("btn-form-apply").addEventListener("click"');
  const btnEnd = g.indexOf('$("btn-form-clear")', btn);
  const btnSrc = btn >= 0 ? g.slice(btn, btnEnd) : "";
  const hnd = g.indexOf("  formApply: (text) => {");
  const hndSrc = hnd >= 0 ? g.slice(hnd, g.indexOf("  formClear:", hnd)) : "";
  const clrSrc = g.slice(btnEnd, g.indexOf('$("form-pages")', btnEnd));
  const hclr = g.indexOf("  formClear: () => {");
  const hclrSrc = hclr >= 0 ? g.slice(hclr, g.indexOf("  formState:", hclr)) : "";
  const fire = "formScentFire();";
  const wired = {
    button: btnSrc.indexOf("if (!r.ok)") >= 0 && btnSrc.indexOf(fire) > btnSrc.indexOf("if (!r.ok)") && after(btnSrc, fire, "refreshFormSurfaces();"),
    handle: after(hndSrc, "if (r.ok) {", fire) && after(hndSrc, fire, "refreshFormSurfaces();"),
    clearBtn: clrSrc.includes("formScentClear();"),
    clearHandle: hclrSrc.includes("formScentClear();"),
    sprite: /function drawFormSpriteFrame\(fc, idx\) \{[\s\S]*?formScentUnderline\(g,[\s\S]*?formSpriteTex\.needsUpdate = true;\n\}/.test(g),
    portrait: /function _drawFoxPortrait\(g\) \{[\s\S]*?scentUiAccent\(FORM_SCENT_CLASS, formScentAlpha\(\)\)[\s\S]*?g\.drawImage\(fcv/.test(g),
    settle: g.includes("if (idx !== formFrameIdx || Math.abs(formScentAlpha() - formScentDrawn) > 0.004) {"),
    handleOut: g.includes("  formScent: () => ({ cls: FORM_SCENT_CLASS,"),
  };
  pin("PIN-R2SM-3: wired to the row's own event and surfaces: both apply answers fire it after r.ok and before the surfaces redraw, both clears clear it, the in-world sprite and the HUD portrait draw it, formStep redraws while it settles",
    Object.values(wired).every(Boolean), JSON.stringify(wired));

  // PIN-R2SM-4 (GUARD): this item's edits are self-contained. Reverting
  // them (the ROW2SM block out, the scent lines out, the formStep condition
  // restored) leaves a game3.js text with no formScent / FORM_SCENT /
  // ROW2SM reference at all, and no other file carries one: world.js,
  // forms.js and page3.html hold no scent-form reference on either tree.
  // (EE 4053 port note: the EE 3272 form of this guard compared the
  // reverted text byte-for-byte against demo345, demo346's parent tree.
  // demo369 has no pristine sibling tree — demo368 is a different build —
  // so the guard is stated in its self-containment form here; the
  // fail-on-baseline run against demo368 carries the baseline comparison.)
  let ok4 = false, n4 = "";
  try {
    let r = block ? g.replace(block, "") : g;
    r = r.split("\n").filter((l) => !/^\s*formScent(Fire|Clear)\(\); \/\/ ROW-2-SM/.test(l) && !l.includes("// ROW-2-SM (EE 4053): the worn form's S-GLIMMER underline") && !l.startsWith("  if (fcv) { formScentDrawn = formScentAlpha();") && !l.includes("// ROW-2-SM (EE 4053): the portrait's underline") && !l.startsWith("  formScent: () => ({ cls: FORM_SCENT_CLASS,")).join("\n");
    r = r.replace("if (idx !== formFrameIdx || Math.abs(formScentAlpha() - formScentDrawn) > 0.004) { // ROW-2-SM (EE 4053): the apply's flare settles frame by frame", "if (idx !== formFrameIdx) {");
    const clean = !/formScent|FORM_SCENT|ROW2SM/.test(r);
    const others = {};
    for (const f of ["world.js", "forms.js", "page3.html"]) others[f] = !/formScent|ROW2SM/.test(readFileSync(new URL("./" + f, dirUrl), "utf8"));
    ok4 = clean && Object.values(others).every(Boolean);
    n4 = `reverted-clean:${clean} ${JSON.stringify(others)}`;
  } catch (e) { n4 = String(e && e.message); }
  pin("PIN-R2SM-4 (GUARD): nothing else moves. This item's edits are self-contained in game3.js: reverting them leaves no scent-form reference, and world.js (the GROK-1B vocabulary), forms.js and page3.html carry no scent-form reference", ok4, n4);

  // PIN-R2SM-5 (GUARD): row 2's five shipped legs stand as shipped.
  const count = (s) => g.split(s).length - 1;
  const legs = {
    So: count('m5Seam(2, "ui", "morph");') === 2,
    To: count("m4bTouch(2, {});") === 3,
    Si: g.includes("function ensureFormSprite() {") && g.includes("drawFrameOnStage(g, fc.frames[idx]);"),
    Ti: g.includes("const idx = frameIndexAt(fc.parsed, formAnimT);"),
    Ta: g.includes("function formCanvases(text) {"),
  };
  pin("PIN-R2SM-5 (GUARD): row 2's shipped Si/So/To/Ta/Ti legs stand unchanged (the sprite, m5Seam(2,\"ui\",\"morph\") x2, m4bTouch(2) x3, the authored silhouette, frameIndexAt)",
    Object.values(legs).every(Boolean), JSON.stringify(legs));
  return { pins };
}
