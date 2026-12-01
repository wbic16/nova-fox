import pathlib
p = pathlib.Path.home() / "nf-build-ee1773/builds/demo175/test3.mjs"
s = p.read_text()
anchor = """  check("prince: ear flicks 0.5 s after their causing sound",
    PRINCE_EAR_FLICK_DELAY_MS === 500 && princeEarFlickAt(1000) === 1500 &&
    princeEarFlickDue(1000, 1499) === false && princeEarFlickDue(1000, 1500) === true && princeEarFlickDue(null, 9999) === false);
"""
assert s.count(anchor) == 1, s.count(anchor)
new_pins = """  check("prince: ear-flick writer — a connecting spit writes the sound ledger (stepFightEvents)",
    (() => { const i = gameSrcP.indexOf("sfx.noise({ peak: 0.18, decay: 0.14, freq: 1500 })");
      return i >= 0 && gameSrcP.slice(i - 120, i + 260).includes('ev.action === "spit"') &&
        gameSrcP.slice(i - 120, i + 260).includes("m._lastSoundAt = performance.now();"); })());
  check("prince: ear-flick writer — a landed strike writes the sound ledger (applyStrikeHit)",
    (() => { const i = gameSrcP.indexOf("function applyStrikeHit");
      return i >= 0 && gameSrcP.slice(i, i + 2500).includes("sfx.monsterHurt(m.kind)") &&
        gameSrcP.slice(i, i + 2500).includes("m._lastSoundAt = performance.now();"); })());
  check("prince: ear-flick writer — a landed strike writes the sound ledger (tryStrike, best form)",
    (() => { const i = gameSrcP.indexOf("function tryStrike");
      return i >= 0 && gameSrcP.slice(i, i + 8000).includes("sfx.monsterHurt(best.kind)") &&
        gameSrcP.slice(i, i + 8000).includes("best._lastSoundAt = performance.now();"); })());
  check("prince: ear-flick writers are mesa-gated at every site",
    (() => { const a = gameSrcP.indexOf("sfx.noise({ peak: 0.18, decay: 0.14, freq: 1500 })");
      const b = gameSrcP.indexOf("function applyStrikeHit");
      const c = gameSrcP.indexOf("function tryStrike");
      return a >= 0 && b >= 0 && c >= 0 &&
        gameSrcP.slice(a - 120, a + 260).includes('if (m.kind === "mesa") m._lastSoundAt = performance.now();') &&
        gameSrcP.slice(b, b + 2500).includes('if (m.kind === "mesa") m._lastSoundAt = performance.now();') &&
        gameSrcP.slice(c, c + 8000).includes('if (best.kind === "mesa") best._lastSoundAt = performance.now();'); })());
  check("prince: ear-flick writers use the performance.now() clock — never Date.now() or the audio clock",
    gameSrcP.includes("m._lastSoundAt = performance.now();") && gameSrcP.includes("best._lastSoundAt = performance.now();") &&
    (gameSrcP.match(/_lastSoundAt = performance\\.now\\(\\);/g) || []).length === 3 &&
    !gameSrcP.includes("_lastSoundAt = Date.now()") && !gameSrcP.includes("_lastSoundAt = sfx.ctx.currentTime"));
"""
p.write_text(s.replace(anchor, anchor + new_pins))
print("test pins inserted")
