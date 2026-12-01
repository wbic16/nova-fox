import pathlib
p = pathlib.Path("/home/wbic16/nf-ee1427/builds/demo88/test3.mjs")
s = p.read_text()
pin = pathlib.Path("/tmp/pin-fgame61.txt").read_text()
anchor = "console.log(`\\n${pass} passed, ${fail} failed`);"
assert s.count(anchor) == 1, f"anchor count {s.count(anchor)}"
assert "F-GAME-61: the Hall boss fight is a real challenge (proxy pin)" not in s
p.write_text(s.replace(anchor, pin + "\n" + anchor))
print("pin inserted")
