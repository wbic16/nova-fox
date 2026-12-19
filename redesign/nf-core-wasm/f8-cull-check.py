#!/usr/bin/env python3
# F8 cull shape check (panel fix F8, EE 5655): the cull path must not
# allocate per frame and must not recompute distances. Behaviour tests
# cannot see either defect, so this check reads the cull_batch source
# shape directly. It FAILS on the pre-F8 base (per-frame Vec + dist2
# recomputation in the comparator and the DRAW fill) and on either
# mutant: restoring the Vec allocation, or restoring a dist2 call
# inside cull_batch.
# Copyright (c) Phext, Inc.
import pathlib, sys
src = pathlib.Path(__file__).with_name("src").joinpath("lib.rs").read_text()
start = src.index("pub extern \"C\" fn cull_batch")
end = src.index("/// THE snapshot gate")
cull = src[start:end]
fails = []
def chk(name, cond):
    print(("PASS " if cond else "FAIL ") + name)
    if not cond: fails.append(name)
chk("static VIS scratch buffer declared", "static mut VIS: [usize; ECAP]" in src)
chk("static DKEY distance-key buffer declared", "static mut DKEY: [f32; ECAP]" in src)
chk("no Vec allocation in cull_batch", "Vec::" not in cull)
chk("no dist2 call in cull_batch", "dist2(" not in cull)
chk("distance computed exactly once in cull_batch", cull.count("dx * dx + dy * dy + dz * dz") == 1)
chk("key stored per visible entity (DKEY[i] = d2)", "DKEY[i] = d2" in cull)
chk("comparator reads precomputed keys (DKEY[a]/DKEY[b])", "DKEY[a].partial_cmp(&DKEY[b])" in cull)
chk("DRAW fill reuses the key (DKEY[i].sqrt())", "DKEY[i].sqrt()" in cull)
chk("no dist2 helper remains in lib.rs", "fn dist2" not in src)
print(f"F8-CULL-CHECK {'PASS' if not fails else 'FAIL ' + str(fails)}")
sys.exit(1 if fails else 0)
