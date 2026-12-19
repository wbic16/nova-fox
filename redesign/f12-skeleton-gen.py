#!/usr/bin/env python3
# F12 skeleton-families manifest generator (panel fix F12 / debt #9, EE 5675).
# Enumerates the skeleton families inscribed in the phext home: the
# sub-module data scrolls (kind 3) carry, under a "# skeleton families
# in this sub-module" heading, one line per alpha-equivalence family:
#   family <skeleton-hash> x<size>: <member>, <member>, ...
# (the same lines redesign/complexity-gate.py counts for its M4
# inscribed_family_lines measure). Before F12 no artifact enumerated
# the families themselves, so "did this round shrink the backlog?" was
# unanswerable. This generator emits the manifest of record from one
# parse of the phext; redesign/f12-skeleton-check.py re-derives it and
# prints the must-not-rise counter (families + excess copies).
# Cross-check (EE 5565 placement v2 census, NOT the source of record):
# that census listed 25 large candidate families (sizes 7..61, member
# names sampled to 8) before inscription; the phext inscription of
# record (EE 5569 measurement) carries 18 families - the measured
# truth from the phext is what this manifest records.
# Deterministic: byte-identical output on re-run over the same tree.
# Copyright (c) Phext, Inc.
import hashlib, json, pathlib, re
HERE = pathlib.Path(__file__).resolve().parent
REPO = HERE.parent
GENERATED_EE = 5675
LEVEL = [0x01, 0x1F, 0x1E, 0x1D, 0x1C, 0x1A, 0x19, 0x18, 0x17]
FAM_LINE = re.compile(r"^family (\S+) x(\d+): (.+)$", re.M)
HDR = re.compile(r"^# (\d+\.\d+\.\d+) data scroll .*\(sub-module of (\d+\.\d+) (.+)\)", re.M)
def explode(d):
    s = {}; c = [1]*9; cur = bytearray(); lvl = {b: i for i, b in enumerate(LEVEL)}
    for b in d:
        if b in lvl:
            s[tuple(c)] = bytes(cur); cur = bytearray(); l = lvl[b]; c[l] += 1
            for j in range(l+1, 9): c[j] = 1
        else: cur.append(b)
    s[tuple(c)] = bytes(cur); return s
def cstr(k): return ".".join(map(str, k[:3])) + "/" + ".".join(map(str, k[3:6])) + "/" + ".".join(map(str, k[6:]))
def families_from_phext(blob):
    sc = explode(blob)
    fams = []
    for k in sorted(sc):
        if not sc[k]: continue
        if k[8] != 3 or k[0] > 10: continue
        text = sc[k].decode("utf-8", "replace")
        found = FAM_LINE.findall(text)
        if not found: continue
        h = HDR.search(text)
        sub = h.group(1) if h else None
        module = (h.group(2) + " " + h.group(3)) if h else None
        for skel, size_s, members_s in found:
            members = [m.strip() for m in members_s.split(",")]
            size = int(size_s)
            assert len(members) == size, (cstr(k), skel, size, members)
            fams.append({"coord": cstr(k), "sub_module": sub, "module": module,
                         "skeleton": skel, "size": size, "members": members,
                         "excess": size - 1})
    fams.sort(key=lambda e: (e["coord"], e["skeleton"]))
    return fams
def main():
    blob = (REPO / "nova-fox.phext").read_bytes()
    fams = families_from_phext(blob)
    total_members = sum(e["size"] for e in fams)
    total_excess = sum(e["excess"] for e in fams)
    manifest = {
        "fix": "F12 skeleton-families manifest (panel fix F12 / technical-debt #9)",
        "generated_ee": GENERATED_EE,
        "phext_sha256": hashlib.sha256(blob).hexdigest(),
        "source": "nova-fox.phext sub-module data scrolls (kind 3): 'family <skeleton-hash> x<size>: <members>' lines inscribed EE 5569",
        "counter": {"families": len(fams), "total_members": total_members,
                    "total_excess": total_excess,
                    "rule": "must-not-rise: families and excess copies may only fall as families are parameterized into one template + data; any rise fails redesign/f12-skeleton-check.py"},
        "families": fams,
    }
    out = HERE / "f12-skeleton-manifest.json"
    out.write_text(json.dumps(manifest, indent=1) + "\n")
    print(f"F12-GEN families={len(fams)} total_members={total_members} total_excess={total_excess}")
    return 0
if __name__ == "__main__":
    raise SystemExit(main())
