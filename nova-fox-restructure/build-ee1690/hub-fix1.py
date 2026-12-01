from pathlib import Path
# world: captain's own gesture clock
p = Path("builds/demo159/world.js"); s = p.read_text(encoding="utf-8")
old = """export function captainGripClose(msSincePhaseChange) {"""
new = """// The Captain's own gesture clock (his legs swing on it; it freezes
// whole in the still phase). His own helper — the Whistler's gesture
// clock is the Whistler's, and none of his measures are reused here.
export function captainGesturePhase(phase, moving, dtS) {
  return moving ? phase + dtS * 7 : phase;
}
export function captainGripClose(msSincePhaseChange) {"""
assert s.count(old) == 1; s = s.replace(old, new); p.write_text(s, encoding="utf-8"); print("ok world")
# game: use it in syncCaptain only
p = Path("builds/demo159/game3.js"); s = p.read_text(encoding="utf-8")
old = "u.captainGesture = whistlerGesturePhase(u.captainGesture || 0, !still && moved > 0.001, dt);"
new = "u.captainGesture = captainGesturePhase(u.captainGesture || 0, !still && moved > 0.001, dt);"
assert s.count(old) == 1; s = s.replace(old, new); p.write_text(s, encoding="utf-8"); print("ok game")
# test: correct the hand-computed constant; pin the own gesture clock
p = Path("builds/demo159/test3.mjs"); s = p.read_text(encoding="utf-8")
old = "523.2511306011972"; assert s.count(old) == 1; s = s.replace(old, "523.2572228346535")
old = "captainGripClose, captainFaceFor,"; assert s.count(old) == 1; s = s.replace(old, "captainGripClose, captainGesturePhase, captainFaceFor,")
old = 'gameSrc.includes("captainGripClose(stillMs)")'; assert s.count(old) == 1
s = s.replace(old, 'gameSrc.includes("captainGripClose(stillMs)") && gameSrc.includes("captainGesturePhase(u.captainGesture || 0")')
p.write_text(s, encoding="utf-8"); print("ok test")
