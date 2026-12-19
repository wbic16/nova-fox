# Nova Fox redesign - merged-output body-fidelity check.
# Copyright (c) Phext, Inc.
#
# The unit gate's original scroll check counted section headers in the
# merged monolith. A count proves sections exist; it does not prove the
# bodies survived the merge. This check proves the bodies, the way the
# review panel's correctness lens verified them: explode nova-fox.phext,
# walk dist/nova-fox-merged.js along the expected coordinate sequence,
# and compare the multiset of per-body SHA-256 hashes between the phext
# and the monolith. Multiset equality - not a set, not a count - so a
# duplicated body cannot mask a missing one. Any mismatch is loud: the
# walk asserts every expected section header in order, so a body that
# swallowed a header fails here instead of passing silently.
import hashlib, json, pathlib, sys
from collections import Counter

HERE = pathlib.Path(__file__).resolve().parent
REPO = HERE.parent
LEVEL = [0x01, 0x1F, 0x1E, 0x1D, 0x1C, 0x1A, 0x19, 0x18, 0x17]

def explode(data):
    scrolls = {}; coord = [1] * 9; cur = bytearray()
    lvl_of = {b: i for i, b in enumerate(LEVEL)}
    for b in data:
        if b in lvl_of:
            scrolls[tuple(coord)] = bytes(cur); cur = bytearray()
            lvl = lvl_of[b]; coord[lvl] += 1
            for j in range(lvl + 1, 9): coord[j] = 1
        else:
            cur.append(b)
    scrolls[tuple(coord)] = bytes(cur)
    return scrolls

def cstr(coord):
    return (".".join(str(x) for x in coord[:3]) + "/" +
            ".".join(str(x) for x in coord[3:6]) + "/" +
            ".".join(str(x) for x in coord[6:]))

def is_data(coord):
    return coord[8] in (2, 3) or coord == (1,1,1,1,1,1,1,1,1)

def main():
    blob = (REPO / "nova-fox.phext").read_bytes()
    nonempty = {k: v for k, v in explode(blob).items() if v}
    mono = (HERE / "dist" / "nova-fox-merged.js").read_bytes().decode()
    marker = "// === Components (nova-fox.phext, coordinate order) ===\n"
    if marker not in mono:
        print("FAIL body fidelity: components marker not found in merged monolith")
        return 1
    pos = mono.index(marker) + len(marker)
    coords = sorted(nonempty)
    bodies = []
    for i, coord in enumerate(coords):
        if is_data(coord):
            hdr = f"\n// --- {cstr(coord)} data ---\n"
            if not mono.startswith(hdr, pos):
                print(f"FAIL body fidelity: data section header for {cstr(coord)} not at expected position {pos}")
                return 1
            start = pos + len(hdr)
            prefix = f'__NF_DATA__["{cstr(coord)}"] = "'
            if not mono.startswith(prefix, start):
                print(f"FAIL body fidelity: data assignment for {cstr(coord)} not at expected position {start}")
                return 1
            vstart = start + len(prefix)
            vend = mono.find('";', vstart)
            if vend < 0:
                print(f"FAIL body fidelity: data assignment for {cstr(coord)} unterminated")
                return 1
            bodies.append(json.loads('"' + mono[vstart:vend] + '"').encode())
            pos = vend + 2
            continue
        hdr = f"\n// --- {cstr(coord)} ---\n"
        if not mono.startswith(hdr, pos):
            print(f"FAIL body fidelity: section header for {cstr(coord)} not at expected position {pos}")
            return 1
        start = pos + len(hdr)
        if i + 1 < len(coords):
            ncoord = coords[i + 1]
            nhdrs = [f"\n// --- {cstr(ncoord)} data ---\n"] if is_data(ncoord) else [f"\n// --- {cstr(ncoord)} ---\n"]
            end = mono.find(nhdrs[0], start)
            if end < 0:
                print(f"FAIL body fidelity: next section header ({cstr(coords[i + 1])}) not found after {cstr(coord)}")
                return 1
        else:
            end = len(mono)
        bodies.append(mono[start:end].encode())
        pos = end
    phext_ms = Counter(hashlib.sha256(v).hexdigest() for v in nonempty.values())
    merged_ms = Counter(hashlib.sha256(b).hexdigest() for b in bodies)
    if phext_ms != merged_ms:
        only_phext = phext_ms - merged_ms
        only_merged = merged_ms - phext_ms
        print(f"FAIL body fidelity: body-hash multisets differ "
              f"({sum(only_phext.values())} bodies only in phext, "
              f"{sum(only_merged.values())} only in merged)")
        for h in list(only_phext)[:3]:
            print(f"  phext-only  {h} x{only_phext[h]}")
        for h in list(only_merged)[:3]:
            print(f"  merged-only {h} x{only_merged[h]}")
        return 1
    total = sum(phext_ms.values())
    print(f"PASS body fidelity: {len(bodies)} sections walked in coordinate order, "
          f"body-hash multisets equal ({total} bodies, {len(phext_ms)} distinct hashes)")
    return 0

if __name__ == "__main__":
    sys.exit(main())
