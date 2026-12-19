#!/usr/bin/env python3
# CLF field check (renderer R2, queue 3.5, EE 5666): executes the
# field behaviour against the committed WASM (clf-field-test.mjs)
# and reads the source shape for the invariants behaviour cannot
# see: static field storage, no allocation in the field path.
# FAILS on the pre-R2 base (no CLF exports / no field code).
# Copyright (c) Phext, Inc.
import pathlib, subprocess, sys
HERE = pathlib.Path(__file__).resolve().parent
src = (HERE / "src" / "lib.rs").read_text()
fails = []
def chk(name, cond):
    print(("PASS " if cond else "FAIL ") + name)
    if not cond: fails.append(name)
start = src.index("// ------------------------------------------------- D. CLF field") if "// ------------------------------------------------- D. CLF field" in src else -1
chk("CLF field section present in lib.rs", start >= 0)
region = src[start:] if start >= 0 else ""
chk("static CLF_BASE field storage declared", "static mut CLF_BASE: [f32; FCAP * NPHASE]" in src)
chk("static CLF_EXCESS field storage declared", "static mut CLF_EXCESS: [f32; FCAP]" in src)
chk("no Vec allocation in CLF field path", "Vec::" not in region and "Vec<" not in region)
chk("no heap allocation call in CLF field path", ".to_vec(" not in region and "Box::" not in region)
for fn in ["clf_deposit_lamp", "clf_deposit_spark", "clf_sample", "clf_decay", "clf_set_baseline"]:
    chk(f"export present: {fn}", f"pub extern \"C\" fn {fn}" in region)
r = subprocess.run(["node", str(HERE / "clf-field-test.mjs"), str(HERE / "nf_core_wasm.wasm")], capture_output=True, text=True)
print(r.stdout, end=""); print(r.stderr, end="", file=sys.stderr)
chk("CLF behaviour harness passes on committed WASM", r.returncode == 0)
print(f"CLF-FIELD-CHECK {'PASS' if not fails else 'FAIL ' + str(fails)}")
sys.exit(1 if fails else 0)
