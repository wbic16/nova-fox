#!/usr/bin/env python3
"""D1 (F-GAME-88, EE 1586): surface the loop's readout.
page3.html: #scoreline/#questline leave the extras gate (class="opt" removed);
  every other .opt element and the gate rule itself untouched.
game3.js: scoreFloaterText helper beside coinFloater; syncHud spawns a
  "+N" coinFloater when totalScore rises since the previous sync.
test3.mjs: D1 pins appended before the final summary."""
import pathlib, sys
root = pathlib.Path("/home/wbic16/nf-d1-ee1586/builds/demo115")

def sub(path, old, new, count=1):
    p = root / path
    t = p.read_text(encoding="utf-8")
    n = t.count(old)
    assert n == count, f"{path}: anchor found {n}x (want {count}): {old[:80]!r}"
    p.write_text(t.replace(old, new), encoding="utf-8")
    print(f"edited {path}: {old[:60]!r} -> ok")

# --- 1. page3.html: ungate the two lines ---
sub("page3.html",
    '<div id="questline" class="opt">',
    '<div id="questline">')
sub("page3.html",
    '<div id="scoreline" class="opt">',
    '<div id="scoreline">')
# the .opt comment names the quest/score lines as tucked away; keep it true
sub("page3.html",
    "standing realm title, the quest/score/sync\n     lines — is an optional component",
    "standing realm title and the sync\n     line — is an optional component")
# header note beside the quest/score CSS is not touched.

# --- 2. game3.js: helper beside coinFloater ---
old_cf = '''function coinFloater(text) {
  const layer = $("coinfloat");
  if (!layer) return;
  const el = document.createElement("div");
  el.className = "coinfloat";
  el.textContent = text;
  layer.appendChild(el);
  setTimeout(() => el.remove(), 2100);
}'''
new_cf = old_cf + '''

// D1 (F-GAME-88, EE 1586): the score readout is felt — when the
// score rises through the inscription log (totalScore reads the
// WAL, so every scoring op lands here), syncHud floats the gain
// at the score line in the coinFloater idiom above: "+N", the
// same rise the material-yield floater taught ("+N material — in
// your pack"). The helper is the whole decision, kept pure so
// the unit suite can drive it: no gain, no floater; the first
// sync of a boot (prev === null) only sets the memory, so a
// loaded score never floats on arrival.
let scoreFloaterPrev = null;
function scoreFloaterText(prev, now) {
  if (prev === null || prev === undefined) return null;
  return now > prev ? `+${now - prev}` : null;
}'''
sub("game3.js", old_cf, new_cf)

# --- 3. game3.js: wire into syncHud at the scoreline ---
old_sl = '''  $("scoreline").textContent = `score ${totalScore(sub)} · best ${Math.max(standings.best, totalScore(sub))}`;'''
new_sl = '''  const scoreNowD1 = totalScore(sub);
  const scoreFloatD1 = scoreFloaterText(scoreFloaterPrev, scoreNowD1);
  if (scoreFloatD1) coinFloater(scoreFloatD1);
  scoreFloaterPrev = scoreNowD1;
  $("scoreline").textContent = `score ${scoreNowD1} · best ${Math.max(standings.best, scoreNowD1)}`;'''
sub("game3.js", old_sl, new_sl)

# --- 4. test3.mjs: D1 pins before the final summary ---
old_tail = '''console.log(`\\n${pass} passed, ${fail} failed`);
process.exit(fail ? 1 : 0);'''
pins = '''// === D1 (F-GAME-88, EE 1586): surface the loop's readout ===
// Design: DOPAMINE-LOOP-DESIGN.md \\u00a71 + \\u00a77/D1. The score line
// and the quest line leave the extras gate; a score rise floats
// "+N" at the score line in the coinFloater idiom; nothing else
// about the gate or the economy moves.
{
  const d1Page = readFileSync(new URL("./page3.html", import.meta.url), "utf8");
  const d1Game = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
  const tagOf = (id) => (d1Page.match(new RegExp(`<div id="${id}"[^>]*>`)) || [""])[0];
  // (a) scoreline + questline render in a default boot: neither
  // carries .opt, and the gate rule itself still stands.
  check("D1 pin (a): #scoreline is not extras-gated (no .opt class), so a default boot renders it",
    tagOf("scoreline") !== "" && !/\\bclass="[^"]*\\bopt\\b/.test(tagOf("scoreline")));
  check("D1 pin (a): #questline is not extras-gated (no .opt class), so a default boot renders it",
    tagOf("questline") !== "" && !/\\bclass="[^"]*\\bopt\\b/.test(tagOf("questline")));
  check("D1 pin (a): the extras gate rule itself is untouched",
    d1Page.includes("body:not(.extras) .opt { display: none !important; }"));
  // (d) the other .opt elements keep their extras behavior:
  // #syncline stands as the representative.
  check("D1 pin (d): other .opt elements remain extras-gated (#syncline representative still carries .opt)",
    /\\bclass="[^"]*\\bopt\\b/.test(tagOf("syncline")));
  check("D1 pin (d): #realm-big remains extras-gated too",
    /\\bclass="[^"]*\\bopt\\b/.test(tagOf("realm-big")));
  // (b)+(c) the floater decision, driven behaviorally: the pure
  // helper is extracted from game3.js and run, not just grepped.
  const fnAt = d1Game.indexOf("function scoreFloaterText(");
  const fnSrc = fnAt >= 0 ? d1Game.slice(fnAt, d1Game.indexOf("}", fnAt) + 1) : "";
  const scoreFloaterText = fnSrc
    ? new Function(`${fnSrc}; return scoreFloaterText;`)() : null;
  check("D1 pin (b): a score inscription of N floats exactly \\"+N\\" (defeat +50, pickup +40, giver +75)",
    !!scoreFloaterText && scoreFloaterText(0, 50) === "+50" &&
    scoreFloaterText(50, 90) === "+40" && scoreFloaterText(90, 165) === "+75");
  check("D1 pin (b): stacked inscriptions in one span float their sum (the Heart's 500+250 reads +750)",
    !!scoreFloaterText && scoreFloaterText(0, 750) === "+750");
  check("D1 pin (c): no score change \\u2192 no floater",
    !!scoreFloaterText && scoreFloaterText(50, 50) === null && scoreFloaterText(0, 0) === null);
  check("D1 pin (c): the first sync of a boot floats nothing (a loaded score never floats on arrival)",
    !!scoreFloaterText && scoreFloaterText(null, 500) === null);
  check("D1 pin (c): a score drop floats nothing (no negative floater)",
    !!scoreFloaterText && scoreFloaterText(500, 0) === null);
  // Wiring: syncHud \\u2014 the scoreline's own updater, on the
  // inscription path (totalScore reads the WAL) \\u2014 is where the
  // floater spawns, through the existing coinFloater machinery.
  const hudAt = d1Game.indexOf("function syncHud()");
  const hud = hudAt >= 0 ? d1Game.slice(hudAt, hudAt + 6000) : "";
  check("D1 pin: syncHud spawns the score floater through the existing coinFloater idiom at the scoreline",
    hud.includes("scoreFloaterText(scoreFloaterPrev, scoreNowD1)") &&
    hud.includes("if (scoreFloatD1) coinFloater(scoreFloatD1);") &&
    hud.includes("scoreFloaterPrev = scoreNowD1;") &&
    hud.indexOf("coinFloater(scoreFloatD1)") < hud.indexOf('("scoreline")'));
  check("D1 pin: the material-yield floater idiom the pattern follows is untouched",
    d1Game.includes("coinFloater(`+${yielded[b]} ${def.name} \\u2014 in your pack`)"));
}

''' + old_tail
sub("test3.mjs", old_tail, pins)
print("all edits applied")
