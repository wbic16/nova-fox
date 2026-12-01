#!/usr/bin/env python3
import re, pathlib
p = pathlib.Path.home() / "nf-env/areas/demo35/audio/narration-audio-joy/MANIFEST.md"
t = p.read_text(encoding="utf-8")
new = {
    "BEAT-guardian-contact": "5.42",
    "BEAT-strike-kill": "1.20",
    "BEAT-guardian-kill": "9.00",
    "BEAT-death": "5.66",
}
for beat, dur in new.items():
    pat = re.compile(r"(\| " + re.escape(beat) + r" \| [\w.-]+\.mp3 \| )[\d.]+( s \|)")
    t, n = pat.subn(r"\g<1>" + dur + r"\g<2>", t)
    assert n == 1, f"{beat}: {n} rows updated"
note = """
## Re-recorded EE 1047 (demo35, EE 1037 feedback item 5)

Will (EE 1037): "joy needs more concern and joy in her voice during
fight scenes." Four fight beats re-recorded with directed delivery —
same voice (Voice 1, `avocado_v2:vdc_11859`), same verbatim script
text, same stage-direction treatment (BEAT-guardian-kill's
"(Winds of Change)" again NOT fed to the voice). The TTS is
deterministic at the original settings (the speed-100 takes decode
identical to the 2026-11-26 set), so direction was carried by
pacing: BEAT-guardian-contact at speed 104 (5.42 s; ~2.4 dB more
present, same rising contour onto "Strike, now!"),
BEAT-strike-kill at speed 90 (1.20 s; firm, decaying tail — quiet
triumph), BEAT-guardian-kill at speed 105 (9.00 s; breath kept —
4 measured pauses — pace lifted into the joy), BEAT-death at
speed 93 (5.66 s; slower, the ending still falling away on
"please"). Takes were selected on measured pacing, energy contour,
and pause placement against the written direction; the rejected
takes and their measurements are recorded in
FEEDBACK-1037-REPORT.md (demo35). The 2026-11-26 takes remain in
git history.
"""
if "Re-recorded EE 1047" not in t:
    t = t.rstrip() + "\n" + note
p.write_text(t, encoding="utf-8")
rows = re.findall(r"\| (BEAT-[\w-]+|N-\d+(?:-WASD|-AWEF)?) \| ([\w.-]+\.mp3) \| ([\d.]+) s \|", t)
print(f"manifest rows parsed by build regex: {len(rows)}")
for b, f, d in rows:
    if b in new:
        print(b, f, d)
