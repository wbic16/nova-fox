import pathlib
root = pathlib.Path.home() / "nf-hum-ee1611" / "builds" / "demo128"
game = root / "game3.js"; test = root / "test3.mjs"
def sub(path, old, new):
    s = path.read_text(); assert s.count(old) == 1, (path.name, old[:50], s.count(old))
    path.write_text(s.replace(old, new)); print("OK", path.name, old[:40])
# restore the F-1 pin's exact skip wiring; hush rides its own listener on the same surface
sub(game,
 '$("guide-lines").addEventListener("click", () => { humHush(); narration.skipLine(); });',
 '$("guide-lines").addEventListener("click", () => { narration.skipLine(); });\n$("guide-lines").addEventListener("click", () => { humHush(); });')
sub(test,
 """  check("F-GAME-92 pin: guide-line click (narration-skip idiom) also hushes", game.includes('$("guide-lines").addEventListener("click", () => { humHush(); narration.skipLine(); });'));""",
 """  check("F-GAME-92 pin: guide-line click (narration-skip idiom) also hushes, F-1 skip wiring verbatim", game.includes('$("guide-lines").addEventListener("click", () => { narration.skipLine(); });') && game.includes('$("guide-lines").addEventListener("click", () => { humHush(); });'));""")
sub(test,
 """  check("F-GAME-92 pin: hum ladder untouched (step 9 is the top B, step 10 wraps to root)", Math.abs(humNoteHz(9) - 293.66 * 2) < 0.5 && Math.abs(humNoteHz(10) - humNoteHz(0)) < 0.01);""",
 """  check("F-GAME-92 pin: hum ladder untouched (step 5 the octave, step 9 the top B, step 10 wraps to root)", Math.abs(humNoteHz(5) - 293.66 * 2) < 0.5 && Math.abs(humNoteHz(9) - 987) < 1 && Math.abs(humNoteHz(10) - humNoteHz(0)) < 0.01);""")
print("DONE")
