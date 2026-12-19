#!/usr/bin/env python3
# CLF cull/batch check (renderer R4, queue 3.5, EE 5670): executes
# the cull/batch behaviour against the committed WASM
# (clf-cull-batch-test.mjs) and reads the source shape for the
# invariants behaviour cannot see: static cull/batch storage, the
# precomputed-key pattern (key computed once, stored, read by the
# comparator and the fill), no allocation in the cull/batch path.
# FAILS on the pre-R4 base (no cull/batch exports).
# Copyright (c) Phext, Inc.
import pathlib, subprocess, sys
HERE = pathlib.Path(__file__).resolve().parent
src = (HERE / "src" / "lib.rs").read_text()
fails = []
def chk(name, cond):
    print(("PASS " if cond else "FAIL ") + name)
    if not cond: fails.append(name)
start = src.index("// ------------------------------------------------- F. CLF cull/batch") if "// ------------------------------------------------- F. CLF cull/batch" in src else -1
end = src.index("/// THE snapshot gate") if "/// THE snapshot gate" in src else len(src)
chk("CLF cull/batch section present in lib.rs", start >= 0)
region = src[start:end] if start >= 0 else ""
chk("static precomputed-key buffer declared", "static mut CLF_CKEY: [f32; FCAP]" in src)
chk("static cull buffer declared", "static mut CLF_CULL_CELL: [i32; FCAP]" in src and "static mut CLF_CULL_LIGHT: [f32; FCAP]" in src)
chk("static batch buffers declared", "static mut CLF_BATCH_CELL: [i32; ECAP]" in src and "static mut CLF_BATCH_COUNT: [u32; ECAP]" in src)
chk("static entity-cell assignment declared", "static mut CLF_ECELL: [i32; ECAP]" in src)
chk("distance key computed exactly once in cull path", region.count("CLF_CKEY[j] = (d * d) as f32") == 1)
chk("comparator reads precomputed keys (CLF_CKEY[a]/CLF_CKEY[b])", "CLF_CKEY[a].partial_cmp(&CLF_CKEY[b])" in region)
chk("cull decision guard present (radius + non-zero light)", "let keep = (d * d) <= r2 && light > 0.0;" in region)
chk("batch grouping key is (cell, material)", "CLF_BATCH_CELL[b] == cell && CLF_BATCH_MAT[b] == mat" in region)
chk("no Vec allocation in CLF cull/batch path", "Vec::" not in region and "Vec<" not in region)
chk("no heap allocation call in CLF cull/batch path", ".to_vec(" not in region and "Box::" not in region)
for fn in ["clf_assign_cell", "clf_cull_cells", "clf_cull_count", "clf_culled_count", "clf_batch_field", "clf_batch_count", "clf_batch_samples"]:
    chk(f"export present: {fn}", f"pub extern \"C\" fn {fn}" in region)
r = subprocess.run(["node", str(HERE / "clf-cull-batch-test.mjs"), str(HERE / "nf_core_wasm.wasm")], capture_output=True, text=True)
print(r.stdout, end=""); print(r.stderr, end="", file=sys.stderr)
chk("CLF cull/batch behaviour harness passes on committed WASM", r.returncode == 0)
print(f"CLF-CULL-BATCH-CHECK {'PASS' if not fails else 'FAIL ' + str(fails)}")
sys.exit(1 if fails else 0)
