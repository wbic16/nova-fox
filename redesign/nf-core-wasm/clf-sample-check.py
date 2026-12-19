#!/usr/bin/env python3
# CLF sampling-surfaces check (renderer R5, queue 3.5, EE 5673):
# executes the sampling behaviour against the committed WASM
# (clf-sample-test.mjs) and reads the source shape for the
# invariants behaviour cannot see: static material registry and
# glass factor, exactly one clf_sample call site per sampling
# function (two in section G), no probe tracing in the sampling
# path, evidence read from the actual counters, no allocation,
# no draw-state access. FAILS on the pre-R5 base.
# Copyright (c) Phext, Inc.
import pathlib, subprocess, sys
HERE = pathlib.Path(__file__).resolve().parent
src = (HERE / "src" / "lib.rs").read_text()
fails = []
def chk(name, cond):
    print(("PASS " if cond else "FAIL ") + name)
    if not cond: fails.append(name)
start = src.index("// ------------------------------------------------- G. CLF sampling surfaces") if "// ------------------------------------------------- G. CLF sampling surfaces" in src else -1
end = src.index("/// THE snapshot gate") if "/// THE snapshot gate" in src else len(src)
chk("CLF sampling section present in lib.rs", start >= 0)
region = src[start:end] if start >= 0 else ""
chk("static material registry declared", "static mut CLF_MAT_KIND: [u32; CLF_MCAP]" in src and "static mut CLF_MAT_MOD: [f32; CLF_MCAP]" in src)
chk("static glass factor declared", "static mut CLF_GLASS_FACTOR: f32" in src)
chk("static surface counters declared", "static mut CLF_SURF_SAMPLES: u64" in src and "static mut CLF_SURF_TRACED_DELTA: u64" in src)
chk("exactly one clf_sample call site per sampling function (2 in section G)", region.count("clf_sample(cell, phase)") == 2)
chk("material returns sampled light times modulation", "sampled * clf_material_modulation(kind)" in region)
chk("glass glint returns sampled light times glass factor", "sampled * unsafe { CLF_GLASS_FACTOR }" in region)
chk("unregistered material is identity (named default 1.0)", "None => 1.0" in region)
chk("no probe tracing in sampling path", "clf_probe_trace" not in region)
chk("evidence samples read from measured counter", "CLF_SURF_SAMPLES as u32" in region)
chk("evidence reuse read from measured field counter", "CLF_REUSE as u32" in region)
chk("evidence budget flag computed from probe counters", "CLF_PROBE_USED <= CLF_PROBE_BUDGET" in region)
chk("no Vec allocation in CLF sampling path", "Vec::" not in region and "Vec<" not in region)
chk("no heap allocation call in CLF sampling path", ".to_vec(" not in region and "Box::" not in region)
chk("sampling section touches no draw state", "DRAW" not in region and "NDRAW" not in region)
for fn in ["clf_register_material", "clf_material_modulation", "clf_sample_material", "clf_set_glass_factor", "clf_glass_glint", "clf_evidence_samples", "clf_evidence_reuse", "clf_evidence_traced_delta", "clf_evidence_budget_honoured", "clf_evidence_verdict"]:
    chk(f"export present: {fn}", f"pub extern \"C\" fn {fn}" in region)
r = subprocess.run(["node", str(HERE / "clf-sample-test.mjs"), str(HERE / "nf_core_wasm.wasm")], capture_output=True, text=True)
print(r.stdout, end=""); print(r.stderr, end="", file=sys.stderr)
chk("CLF sampling behaviour harness passes on committed WASM", r.returncode == 0)
print(f"CLF-SAMPLE-CHECK {'PASS' if not fails else 'FAIL ' + str(fails)}")
sys.exit(1 if fails else 0)
