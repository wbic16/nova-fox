#!/usr/bin/env python3
import pathlib, sys

ROOT = pathlib.Path.home() / "nf-qg-s6" / "builds" / "demo118"

def rep(fname, old, new):
    p = ROOT / fname
    t = p.read_text(encoding="utf-8")
    n = t.count(old)
    if n != 1:
        print(f"FAIL {fname}: anchor hit {n}x: {old[:70]!r}")
        sys.exit(1)
    p.write_text(t.replace(old, new), encoding="utf-8")
    print(f"OK {fname}")

# game3.js: typeof-guard the collectMeet hook (the collect section is
# eval'd in isolation by the unit harness's mock client, where the
# giver glue does not exist; typeof-guard is the shipped idiom for
# exactly this, cf. narration's typeof state check).
rep("game3.js",
"""  qgNoteOrderedMeet(entry.id); // EE 1586 (S6): a first meeting is Penelope's counter event, in the order it happens""",
"""  if (typeof qgNoteOrderedMeet === "function") qgNoteOrderedMeet(entry.id); // EE 1586 (S6): a first meeting is Penelope's counter event, in the order it happens (typeof-guarded: the collect section also runs standalone in the unit harness's mock client, where the giver glue is absent)""")

# test3.mjs: the seam pin also asserts the guard.
rep("test3.mjs",
"""    meetSeg.includes("qgNoteOrderedMeet(entry.id)") &&
    meetSeg.indexOf('variant !== "first"') < meetSeg.indexOf("qgNoteOrderedMeet(entry.id)"));""",
"""    meetSeg.includes("qgNoteOrderedMeet(entry.id)") &&
    meetSeg.includes('typeof qgNoteOrderedMeet === "function"') &&
    meetSeg.indexOf('variant !== "first"') < meetSeg.indexOf("qgNoteOrderedMeet(entry.id)"));""")
print("GUARD APPLIED")
