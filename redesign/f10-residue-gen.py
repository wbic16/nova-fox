#!/usr/bin/env python3
# F10 residue reconciliation generator (panel fix F10 / debt #6, EE 5661).
# Reconciles the two residue records of record:
#   (a) the phext's own family-11 residue set - kind-4 scrolls, each
#       self-describing via its component header (name, source file+pos,
#       kind, bytes, stamp), bodies verified against builds/demo369
#       source slices; and
#   (b) the placement-v2 residue list (36 entries, EE 5565) inscribed at
#       redesign/f10-placement-v2-residue.json.
# Finding (EE 5661, verified from the artifacts): the two lists record
# two different placement passes, not one set with missing records -
# 4 entries are residue in both, 32 v2 entries are PLACED in the
# current phext (dispositions below name the module coordinate), and
# the remaining 56 phext residue entries were placed under v2's rules
# but are unplaced under the phext pass's rules. Union 92, shared 4.
# Context recovery: every residue entry carries its demo369 context -
# the enclosing component where one exists (2 of 60; extracted spans
# are disjoint) plus the nearest named components before and after it
# in source order, each named with its phext coordinate - recovered
# while game3.js still exists, per debt #6's retirement.
# Deterministic: byte-identical output on re-run over the same tree.
# Copyright (c) Phext, Inc.
import hashlib, json, pathlib, re
HERE = pathlib.Path(__file__).resolve().parent
REPO = HERE.parent
RECONCILED_EE = 5661
LEVEL = [0x01, 0x1F, 0x1E, 0x1D, 0x1C, 0x1A, 0x19, 0x18, 0x17]
PAT1 = re.compile(r"// nova-fox component (.+)\n// module (.+?) \u00b7 slot (\d+) \u00b7 placed by (.+)\n// source (\S+?)@(\d+) kind=(\w+) bytes=(\d+) stamp=([0-9a-f]+)")
PAT4 = re.compile(r"// component (.+?) \u00b7 source (\S+?)@(\d+) kind=(\w+) bytes=(\d+) stamp=([0-9a-f]+)")
def explode(d):
    s = {}; c = [1]*9; cur = bytearray(); lvl = {b: i for i, b in enumerate(LEVEL)}
    for b in d:
        if b in lvl:
            s[tuple(c)] = bytes(cur); cur = bytearray(); l = lvl[b]; c[l] += 1
            for j in range(l+1, 9): c[j] = 1
        else: cur.append(b)
    s[tuple(c)] = bytes(cur); return s
def cstr(k): return ".".join(map(str, k[:3])) + "/" + ".".join(map(str, k[3:6])) + "/" + ".".join(map(str, k[6:]))
def main():
    blob = (REPO / "nova-fox.phext").read_bytes()
    sc = explode(blob)
    comps = []
    for k in sorted(sc):
        if not sc[k]: continue
        txt = sc[k].decode("utf-8", "replace")
        m = PAT1.search(txt)
        if m:
            comps.append({"coord": cstr(k), "placed": True, "name": m.group(1), "module": m.group(2),
                          "file": m.group(5), "pos": int(m.group(6)), "kind": m.group(7),
                          "bytes": int(m.group(8)), "stamp": m.group(9)})
            continue
        m = PAT4.search(txt)
        if m:
            comps.append({"coord": cstr(k), "placed": False, "name": m.group(1), "module": None,
                          "file": m.group(2), "pos": int(m.group(3)), "kind": m.group(4),
                          "bytes": int(m.group(5)), "stamp": m.group(6)})
    residue = [c for c in comps if not c["placed"]]
    placed_by_key = {(c["name"], c["pos"]): c for c in comps if c["placed"]}
    residue_by_key = {(c["name"], c["pos"]): c for c in residue}
    def enclosing(r):
        best = None
        for c in comps:
            if c is r or c["file"] != r["file"]: continue
            if c["pos"] <= r["pos"] and c["pos"] + c["bytes"] >= r["pos"] + r["bytes"]:
                if best is None or c["bytes"] < best["bytes"]: best = c
        if best is None: return None
        return {"name": best["name"], "coord": best["coord"], "module": best["module"]}
    def named(c): return not c["name"].startswith("<")
    def brief(c): return {"name": c["name"], "coord": c["coord"], "module": c["module"], "pos": c["pos"]}
    def context(r):
        # Context recovery (debt #6): extracted spans are disjoint, so an
        # enclosing component exists for only 2 of 60; the usable context
        # is source order - the nearest named components before and after
        # this span in demo369 game3.js, named with their coordinates.
        same = sorted((c for c in comps if c["file"] == r["file"]), key=lambda c: c["pos"])
        prev = nxt = None
        for c in same:
            if c is r: continue
            if named(c) and c["pos"] < r["pos"]: prev = c
            if named(c) and c["pos"] > r["pos"] and nxt is None: nxt = c
        return {"enclosing": enclosing(r),
                "prev_named": brief(prev) if prev else None,
                "next_named": brief(nxt) if nxt else None}
    res_entries = []
    for r in sorted(residue, key=lambda c: c["coord"]):
        res_entries.append({"coord": r["coord"], "name": r["name"], "file": r["file"], "pos": r["pos"],
                            "kind": r["kind"], "bytes": r["bytes"], "stamp": r["stamp"],
                            "context": context(r)})
    v2 = json.loads((HERE / "f10-placement-v2-residue.json").read_text())
    v2_entries = []; still = placed_n = absent = 0
    for v in v2:
        key = (v["name"], v["pos"])
        if key in residue_by_key:
            disp, coord, mod = "residue", residue_by_key[key]["coord"], None; still += 1
        elif key in placed_by_key:
            p = placed_by_key[key]; disp, coord, mod = "placed", p["coord"], p["module"]; placed_n += 1
        else:
            disp, coord, mod = "absent", None, None; absent += 1
        v2_entries.append({"name": v["name"], "file": v["file"], "pos": v["pos"], "kind": v["kind"],
                           "disposition": disp, "coord": coord, "module": mod})
    shared = still
    manifest = {
        "fix": "F10 residue reconciliation (panel fix F10 / technical-debt #6)",
        "reconciled_ee": RECONCILED_EE,
        "phext_sha256": hashlib.sha256(blob).hexdigest(),
        "finding": "The phext residue set and the placement-v2 residue list record two different placement passes. "
                   "Every v2 entry is accounted for in the current phext (still residue, or placed at a named "
                   "coordinate); the phext residue set is the current worklist and the record of record.",
        "arithmetic": {"phext_residue": len(res_entries), "shared": shared,
                       "phext_only": len(res_entries) - shared,
                       "v2_total": len(v2_entries), "v2_still_residue": still,
                       "v2_placed_in_phext": placed_n, "v2_absent": absent,
                       "union": len(res_entries) + len(v2_entries) - shared},
        "residue": res_entries,
        "placement_v2": {"source": "ee5565 placement v2 (nf-placement-v2-residue.json), inscribed at redesign/f10-placement-v2-residue.json",
                         "entries": v2_entries},
    }
    out = HERE / "f10-residue-manifest.json"
    out.write_text(json.dumps(manifest, indent=1) + "\n")
    print(f"F10-GEN residue={len(res_entries)} v2={len(v2_entries)} still={still} placed={placed_n} absent={absent} shared={shared} phext_only={len(res_entries)-shared}")
    return 0
if __name__ == "__main__":
    raise SystemExit(main())
