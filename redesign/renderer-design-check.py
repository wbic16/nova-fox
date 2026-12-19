#!/usr/bin/env python3
# Renderer design grounding check (queue item 3.5, R1, EE 5663).
# Verifies redesign/RENDERER-DESIGN.md against the artifacts it cites:
#   1. the form is named (Cultivated Light Field; incremental probe
#      ray tracing over a persistent, phased light field);
#   2. all ten family-4 modules carry a responsibility section;
#   3. every component the design cites by name exists in
#      nova-fox.phext (the design is grounded, not invented);
#   4. the invariants (bounded rays, zero-change zero-trace, drawn
#      set unchanged, measured reuse, no start-state cost) are stated;
#   5. the landing sequence R1-R5 is stated in order.
# Usage: renderer-design-check.py [doc_path] [phext_path]
# Copyright (c) Phext, Inc.
import pathlib, sys
HERE = pathlib.Path(__file__).resolve().parent
REPO = HERE.parent
doc_path = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else REPO / "redesign" / "RENDERER-DESIGN.md"
phext_path = pathlib.Path(sys.argv[2]) if len(sys.argv) > 2 else REPO / "nova-fox.phext"
fails = []
def chk(cond, label):
    print(("PASS " if cond else "FAIL ") + label)
    if not cond: fails.append(label)
if not doc_path.exists():
    print("FAIL design doc missing:", doc_path); sys.exit(1)
doc = doc_path.read_text()
phext = phext_path.read_bytes().decode("utf-8", "replace")
chk("Cultivated Light Field" in doc, "form named: Cultivated Light Field")
chk("incremental probe ray tracing" in doc, "form named: incremental probe ray tracing")
chk("persistent, phased light field" in doc, "form named: persistent, phased light field")
MODULES = ["4.1 Render Core", "4.2 Cull", "4.3 Batch", "4.4 Materials",
           "4.5 Lighting", "4.6 Sparks & Particles", "4.7 Camera",
           "4.8 Three Bridge", "4.9 Visual Bar", "4.10 Glass & Post"]
for m in MODULES:
    chk(f"**{m}**" in doc, f"module responsibility stated: {m}")
CITED = ["lightFor", "lightPhaseFor", "phasedLightFor", "phasedAppliedLight",
         "lampIntensity", "applyLamp", "countStandingLights",
         "sparkCastsLight", "sparksTrailLight", "sparksTrailLightNow",
         "sparkLifeMs", "sparkBrightness", "stepSparks",
         "materialForKind", "renderMaterials",
         "glassGlintFactor", "glassGlintLevel", "visualBarEntry"]
for name in CITED:
    chk(name in doc, f"citation in doc: {name}")
    chk(name in phext, f"citation exists in phext: {name}")
for inv in ["Bounded rays", "Zero-change zero-trace", "Drawn set unchanged", "Reuse is measured", "No start-state cost"]:
    chk(inv in doc, f"invariant stated: {inv}")
seq = [doc.find(f"**R{i} ") for i in range(1, 6)]
chk(all(s >= 0 for s in seq) and seq == sorted(seq), "landing sequence R1-R5 stated in order")
print(f"RENDERER-DESIGN-CHECK {'PASS' if not fails else 'FAIL'} ({len(fails)} failures)")
sys.exit(1 if fails else 0)
