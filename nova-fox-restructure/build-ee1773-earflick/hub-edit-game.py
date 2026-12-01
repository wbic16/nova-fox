import pathlib
p = pathlib.Path.home() / "nf-build-ee1773/builds/demo175/game3.js"
s = p.read_text()
edits = [
  ('      if (ev.action === "spit" || ev.action === "shadow-spit") sfx.noise({ peak: 0.18, decay: 0.14, freq: 1500 });',
   '      if (ev.action === "spit" || ev.action === "shadow-spit") { sfx.noise({ peak: 0.18, decay: 0.14, freq: 1500 }); if (m.kind === "mesa") m._lastSoundAt = performance.now(); }'),
  ('  if ((m.hurtSeq || 0) > hurtBefore) sfx.monsterHurt(m.kind);',
   '  if ((m.hurtSeq || 0) > hurtBefore) { sfx.monsterHurt(m.kind); if (m.kind === "mesa") m._lastSoundAt = performance.now(); }'),
  ('  if ((best.hurtSeq || 0) > hurtBefore) sfx.monsterHurt(best.kind); // A2-MONSTER: the hurt noise, on a landed strike only',
   '  if ((best.hurtSeq || 0) > hurtBefore) { sfx.monsterHurt(best.kind); if (best.kind === "mesa") best._lastSoundAt = performance.now(); } // A2-MONSTER: the hurt noise, on a landed strike only'),
]
for old, new in edits:
    assert s.count(old) == 1, (old, s.count(old))
    s = s.replace(old, new)
p.write_text(s)
print("game edits applied: 3")
