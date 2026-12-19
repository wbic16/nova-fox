#!/usr/bin/env python3
# CLF probe check (renderer R3, queue 3.5, EE 5668): executes the
# probe behaviour against the committed WASM (clf-probe-test.mjs)
# and reads the source shape for the invariants behaviour cannot
# see: static probe/bridge storage, the budget guard, no allocation
# in the probe path. FAILS on the pre-R3 base (no probe exports).
# Copyright (c) Phext, Inc.
import pathlib, subprocess, sys
HERE = pathlib.Path(__file__).resolve().parent
src = (HERE / "src" / "lib.rs").read_text()
fails = []
def chk(name, cond):
    print(("PASS " if cond else "FAIL ") + name)
    if not cond: fails.append(name)
start = src.index("// ------------------------------------------------- E. CLF probe") if "// ------------------------------------------------- E. CLF probe" in src else -1
end = src.index("/// THE snapshot gate") if "/// THE snapshot gate" in src else len(src)
chk("CLF probe section present in lib.rs", start >= 0)
region = src[start:end] if start >= 0 else ""
chk("static probe budget storage declared", "static mut CLF_PROBE_BUDGET: u32" in src)
chk("static bridge buffer declared", "static mut CLF_BRIDGE_CELL: [i32; FCAP]" in src and "static mut CLF_BRIDGE_LIGHT: [f32; FCAP]" in src)
chk("bounded budget guard present in probe path", "if CLF_PROBE_USED >= CLF_PROBE_BUDGET {" in region)
chk("no Vec allocation in CLF probe path", "Vec::" not in region and "Vec<" not in region)
chk("no heap allocation call in CLF probe path", ".to_vec(" not in region and "Box::" not in region)
for fn in ["clf_probe_trace", "clf_probe_set_budget", "clf_probe_traced", "clf_probe_skipped", "clf_bridge_cell_at", "clf_bridge_light_at"]:
    chk(f"export present: {fn}", f"pub extern \"C\" fn {fn}" in region)
r = subprocess.run(["node", str(HERE / "clf-probe-test.mjs"), str(HERE / "nf_core_wasm.wasm")], capture_output=True, text=True)
print(r.stdout, end=""); print(r.stderr, end="", file=sys.stderr)
chk("CLF probe behaviour harness passes on committed WASM", r.returncode == 0)
print(f"CLF-PROBE-CHECK {'PASS' if not fails else 'FAIL ' + str(fails)}")
sys.exit(1 if fails else 0)
