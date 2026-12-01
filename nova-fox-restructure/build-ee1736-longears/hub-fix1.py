import pathlib
base = pathlib.Path.home() / "nf-build-ee1736/builds/demo169"

g = base / "game3.js"; s = g.read_text()
old = '      if (m.kind !== "flicker" && m.kind !== "pillar") cuteMotion(m, mesh, now, dt); // EE 1023 (item 3): charm, when nothing is wrong — THE WHISTLER is exempt: no charm motion, his stillness is the point (F-GAME-90) // THE LONG-EARS is exempt the same way: his body is pillar-still, only the ears and the eyes move (F-GAME-90 slice 4)'
new = '      if (m.kind !== "flicker") cuteMotion(m, mesh, now, dt); // EE 1023 (item 3): charm, when nothing is wrong — THE WHISTLER is exempt: no charm motion, his stillness is the point (F-GAME-90)'
assert s.count(old) == 1; s = s.replace(old, new)
old2 = """function cuteMotion(m, mesh, now, dt) {
  if (m.aggro || m.engaged || state.transit || now < state.introUntil) return;"""
new2 = """function cuteMotion(m, mesh, now, dt) {
  if (m.kind === "pillar") return; // THE LONG-EARS (F-GAME-90 slice 4): no charm motion — his body is pillar-still; only the ears and the eyes move
  if (m.aggro || m.engaged || state.transit || now < state.introUntil) return;"""
assert s.count(old2) == 1; s = s.replace(old2, new2)
g.write_text(s); print("game3 fix1 OK")

t = base / "test3.mjs"; s = t.read_text()
old3 = '  const pb = gameSrc.slice(gameSrc.indexOf("tall and narrow"), gameSrc.indexOf(\'if (kind === "mesa")\'));'
new3 = '  const pb = gameSrc.slice(gameSrc.indexOf("tall and narrow"), gameSrc.indexOf(\'if (kind === "mesa")\', gameSrc.indexOf("tall and narrow")));'
assert s.count(old3) == 1, s.count(old3); s = s.replace(old3, new3)
old4 = """  check("longears: the body is exempt from charm motion — pillar-still, only ears and eyes move (source)",
    gameSrc.includes('m.kind !== "flicker" && m.kind !== "pillar") cuteMotion'));"""
new4 = """  check("longears: the body is exempt from charm motion — pillar-still, only ears and eyes move (source)",
    gameSrc.slice(gameSrc.indexOf("function cuteMotion"), gameSrc.indexOf("function cuteMotion") + 400).includes('if (m.kind === "pillar") return;'));"""
assert s.count(old4) == 1, s.count(old4); s = s.replace(old4, new4)
t.write_text(s); print("test fix1 OK")
