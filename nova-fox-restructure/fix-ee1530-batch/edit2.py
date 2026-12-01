import pathlib
D = pathlib.Path.home()/"nf-ee1522/builds/demo101"
w = (D/"world.js").read_text()
anchor = "export function joyAnchor(pos, yaw) {"
add = """// ---------- the breakthrough popup cap (F-GAME-71) ---------------------------
// Will (EE 1522 playtest, verbatim): "\\"broken through - for good\\" only
// show this effect twice per game session". The shaping strike's
// breakthrough popup (game3.js) may SHOW at most this many times per
// game session; the break itself, its yield, and every other feedback
// are uncapped. A game session is one load of the game: game3.js
// keeps the shown-count in a module-level counter, the same scoping
// idiom as its other per-session state (e.g. collectBeaten, "played
// this session"), so a fresh load resets the allowance by
// construction. Pure predicate, pinned by the suite.
export const BREAKTHROUGH_POPUP_CAP = 2;
export function breakthroughPopupAllowed(shownCount) {
  return (shownCount || 0) < BREAKTHROUGH_POPUP_CAP;
}

"""
assert anchor in w; w = w.replace(anchor, add + anchor, 1)
# export for test import: test imports named; world exports are named in file, test import list must add names
(D/"world.js").write_text(w)

g = (D/"game3.js").read_text()
old = """    if (broke) {
      damagePopup(broke > 1 ? `broken through ×${broke} — for good` : "broken through — for good",
        "#ff9d5c");
    } else {"""
new = """    if (broke) {
      // F-GAME-71: the breakthrough popup SHOWS at most
      // BREAKTHROUGH_POPUP_CAP times per game session (this module's
      // load is the session — breakthroughPopupsShown is module
      // state, reset by a fresh load like collectBeaten). The break,
      // its yield, and the noise above are unchanged; only the
      // popup's repetitions are capped.
      if (breakthroughPopupAllowed(breakthroughPopupsShown)) {
        breakthroughPopupsShown++;
        damagePopup(broke > 1 ? `broken through ×${broke} — for good` : "broken through — for good",
          "#ff9d5c");
      }
    } else {"""
assert old in g; g = g.replace(old, new)
# declare counter near collectBeaten (per-session state idiom)
old2 = "const collectBeaten = new Map();        // id -> beat variant played this session"
new2 = old2 + "\nlet breakthroughPopupsShown = 0; // F-GAME-71: breakthrough popups shown this session (module load = session; a fresh load resets it)"
assert old2 in g; g = g.replace(old2, new2)
(D/"game3.js").write_text(g)

t = (D/"test3.mjs").read_text()
oldi = "  joyAnchor, JOY_ANCHOR_AHEAD, JOY_ANCHOR_SIDE, JOY_ANCHOR_UP, JOY_FOLLOW_RATE,"
newi = oldi + "\n  BREAKTHROUGH_POPUP_CAP, breakthroughPopupAllowed,"
assert oldi in t; t = t.replace(oldi, newi)
pins = r'''
// --- F-GAME-71: "broken through — for good" shows at most twice a session ---
{
  console.log("\n== F-GAME-71: breakthrough popup cap ==");
  check("F-GAME-71: the cap is 2 and the predicate admits exactly the first two showings",
    BREAKTHROUGH_POPUP_CAP === 2 &&
    breakthroughPopupAllowed(0) === true && breakthroughPopupAllowed(1) === true &&
    breakthroughPopupAllowed(2) === false && breakthroughPopupAllowed(3) === false &&
    breakthroughPopupAllowed(99) === false);
  const game = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
  check("F-GAME-71: the shaping popup is gated by the session counter (3rd+ qualifying strike shows no popup)",
    game.includes("breakthroughPopupAllowed(breakthroughPopupsShown)") &&
    game.includes("breakthroughPopupsShown++") &&
    game.includes("let breakthroughPopupsShown = 0"));
  check("F-GAME-71: the counter is per-session module state (a fresh load resets it — declared once, never persisted)",
    !game.includes('LS.set("nova-phox-breakthrough') &&
    (game.match(/let breakthroughPopupsShown = 0/g) || []).length === 1);
  check("F-GAME-71: the chisel path's different copy is untouched by the cap",
    game.includes('damagePopup("shaping strike — broken through", "#ff9d5c")') &&
    !game.slice(game.indexOf('damagePopup("shaping strike — broken through"') - 400,
      game.indexOf('damagePopup("shaping strike — broken through"')).includes("breakthroughPopupAllowed"));
}

'''
anchor2 = 'console.log(`\\n${pass} passed, ${fail} failed`);'
assert anchor2 in t; t = t.replace(anchor2, pins + anchor2)
(D/"test3.mjs").write_text(t)
print("edit2 ok")
