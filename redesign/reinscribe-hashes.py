#!/usr/bin/env python3
"""Nova Fox hash-fidelity re-inscribe (F1 step 2, EE 5766).

Copyright (c) Phext, Inc.

Recomputes the `exact=` and `stamp=` header values of every inscribed
component in nova-fox.phext from the component's STORED BODY, under the
repo's own definitions (imported verbatim from redesign/complexity-gate.py):

  exact := sha256(norm_ws(body))[:16]
  stamp := sha256(norm_stamp(strip_noise(body)))[:16]
  body  := the scroll text after its first three lines
  header:= the `// source <file>@<off> kind=<k> bytes=<n> stamp=<s>
           exact=<e>` line in the scroll's first 600 chars

Why: before this pass the header values carried the EE 5569 extraction's
function-span hashes, computed over a different segmentation of the same
source than the v2 marker/window bodies actually stored — 1,276/3,263
exact= and 1,514/3,263 stamp= recomputed from the stored bodies at exo
be8c1ea (Lumora's hash-fidelity analysis, EE 5739-5740). Nothing in the
build reads exact=/stamp=; the bodies are authoritative. After this pass
both fields fingerprint the body they sit on and recompute 3,263/3,263;
the complexity gate's diag line becomes a real guard. The EE 5569 values
remain in git history at the redesign landing commit 2009ee4.
`off`/`bytes=` remain the v2 extraction's source-span record, unchanged.

The pass rewrites ONLY the stamp=/exact= values inside header lines.
No body byte changes: the script verifies, before writing, that
  * explode -> assemble round-trips the original phext byte-for-byte,
  * every old and new header value is 16 chars (total byte size fixed),
  * every modified scroll differs from its original only on its header
    line, and every other scroll is byte-identical,
  * after the rewrite, exact= and stamp= recompute for every component.

It also runs the span check (stored body vs builds/demo369/<file> at the
recorded char span, allowing the scroll's trailing newline) and, with
--write-provenance, writes redesign/REINSCRIBE-PROVENANCE.md naming the
span-differing components — the only places the span record itself does
not match the stored body.

Usage:
  python3 redesign/reinscribe-hashes.py [--dry-run] [--write-provenance]
"""

import hashlib
import importlib.util
import re
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = HERE.parent
PHEXT = REPO / "nova-fox.phext"
EE_EPOCH_UNIX = 1795327200  # EE 1 = 2026-11-22 00:00 CST; EE = 7 minutes

spec = importlib.util.spec_from_file_location(
    "complexity_gate", HERE / "complexity-gate.py")
gate = importlib.util.module_from_spec(spec)
spec.loader.exec_module(gate)

LEVEL = gate.LEVEL
HOME = gate.HOME
HDR = gate.HDR


def ee_now():
    return (int(time.time()) - EE_EPOCH_UNIX) // 420 + 1


def assemble(order, scrolls):
    """Inverse of gate.explode for scrolls in encounter order."""
    out = bytearray()
    prev = None
    for coord in order:
        if prev is not None:
            lvl = None
            for i in range(9):
                if coord[i] == prev[i] + 1 and coord[:i] == prev[:i] \
                        and all(c == 1 for c in coord[i + 1:]):
                    lvl = i
                    break
            if lvl is None:
                raise ValueError(f"no phext transition {prev} -> {coord}")
            out.append(LEVEL[lvl])
        out += scrolls[coord]
        prev = coord
    return bytes(out)


def coord_str(coord):
    return ".".join(str(x) for x in coord[:3]) + "/" + \
        ".".join(str(x) for x in coord[3:6]) + "/" + \
        ".".join(str(x) for x in coord[6:])


def main():
    dry_run = "--dry-run" in sys.argv
    write_prov = "--write-provenance" in sys.argv
    ee = ee_now()

    blob = PHEXT.read_bytes()
    scrolls = gate.explode(blob)
    order = list(scrolls.keys())
    assert assemble(order, scrolls) == blob, \
        "explode/assemble round-trip failed; refusing to touch the phext"

    sources = {}

    def source_text(fname):
        if fname not in sources:
            sources[fname] = (REPO / "builds" / "demo369" / fname) \
                .read_text(errors="replace")
        return sources[fname]

    comps = []          # gate-set components (kind 1, not HOME, fam <= 10)
    hdr_outside = 0     # header-bearing scrolls outside the gate's set
    for coord in order:
        rawb = scrolls[coord]
        if not rawb:
            continue
        text = rawb.decode(errors="replace")
        mh = HDR.search(text[:600])
        if coord[8] == 1 and coord != HOME and coord[0] <= 10:
            if not mh:
                continue
            body = text.split("\n", 3)[3] if text.count("\n") >= 3 else ""
            comps.append({
                "coord": coord, "text": text, "mh": mh, "body": body,
                "name": text.split("\n", 1)[0]
                        .replace("// nova-fox component ", "").strip(),
                "file": mh.group(1), "off": int(mh.group(2)),
                "bytes": int(mh.group(4)),
                "stamp_hdr": mh.group(5), "exact_hdr": mh.group(6),
            })
        elif mh:
            hdr_outside += 1

    for c in comps:
        assert len(c["stamp_hdr"]) == 16 and len(c["exact_hdr"]) == 16, \
            f"non-16-char header value at {coord_str(c['coord'])}"
        c["exact_new"] = gate.H(gate.norm_ws(c["body"]))[:16]
        c["stamp_new"] = gate.H(gate.norm_stamp(
            gate.strip_noise(c["body"])))[:16]

    n = len(comps)
    exact_before = sum(1 for c in comps if c["exact_hdr"] == c["exact_new"])
    stamp_before = sum(1 for c in comps if c["stamp_hdr"] == c["stamp_new"])
    changed = sum(1 for c in comps
                  if c["exact_hdr"] != c["exact_new"]
                  or c["stamp_hdr"] != c["stamp_new"])
    print(f"components (gate set): {n}; header scrolls outside set: "
          f"{hdr_outside}")
    print(f"BEFORE: exact= recomputes {exact_before}/{n}; "
          f"stamp= recomputes {stamp_before}/{n}; headers to change: "
          f"{changed}")

    # ---- span check: stored body vs recorded demo369 span ----
    span_diff = []
    for c in comps:
        src = source_text(c["file"])
        span = src[c["off"]:c["off"] + c["bytes"]]
        if c["body"] != span and c["body"] != span + "\n":
            span_diff.append(c)
    print(f"span check: {n - len(span_diff)}/{n} bodies match their "
          f"recorded span (exact or + trailing newline); "
          f"{len(span_diff)} differ")

    # ---- rewrite headers only ----
    new_scrolls = dict(scrolls)
    for c in comps:
        if c["stamp_hdr"] == c["stamp_new"] \
                and c["exact_hdr"] == c["exact_new"]:
            continue
        mh = c["mh"]
        text = c["text"]
        head = text[:600]
        # Splice the two 16-char values in place by group span (exact
        # first, the later span, so the stamp span stays valid); every
        # other byte of the header line is preserved as inscribed.
        s, e = mh.start(6), mh.end(6)
        head = head[:s] + c["exact_new"] + head[e:]
        s, e = mh.start(5), mh.end(5)
        head = head[:s] + c["stamp_new"] + head[e:]
        assert len(head) == len(text[:600]), \
            f"header length changed at {coord_str(c['coord'])}"
        new_scrolls[c["coord"]] = (head + text[600:]).encode()

    # ---- verify: only header lines changed, bodies untouched ----
    for coord in order:
        old_b, new_b = scrolls[coord], new_scrolls[coord]
        if old_b == new_b:
            continue
        old_lines = old_b.decode(errors="replace").split("\n")
        new_lines = new_b.decode(errors="replace").split("\n")
        assert len(old_lines) == len(new_lines)
        diff = [i for i, (a, b) in enumerate(zip(old_lines, new_lines))
                if a != b]
        assert len(diff) == 1 and HDR.match(old_lines[diff[0]]), \
            f"non-header line changed at {coord_str(coord)}"
    new_blob = assemble(order, new_scrolls)
    assert len(new_blob) == len(blob), "phext byte size changed"
    old_sha = hashlib.sha256(blob).hexdigest()
    new_sha = hashlib.sha256(new_blob).hexdigest()

    # ---- falsifier: full recompute on the rewritten phext ----
    back = gate.explode(new_blob)
    ok_exact = ok_stamp = total = 0
    for coord, rawb in back.items():
        if coord[8] != 1 or coord == HOME or coord[0] > 10 or not rawb:
            continue
        text = rawb.decode(errors="replace")
        mh = HDR.search(text[:600])
        if not mh:
            continue
        body = text.split("\n", 3)[3] if text.count("\n") >= 3 else ""
        total += 1
        ok_exact += gate.H(gate.norm_ws(body))[:16] == mh.group(6)
        ok_stamp += gate.H(gate.norm_stamp(
            gate.strip_noise(body)))[:16] == mh.group(5)
    print(f"AFTER: exact= recomputes {ok_exact}/{total}; "
          f"stamp= recomputes {ok_stamp}/{total}")
    assert total == n and ok_exact == n and ok_stamp == n, \
        "post-rewrite recompute is not total; refusing to write"
    print(f"phext sha256: {old_sha} -> {new_sha} "
          f"({len(blob)} B, size unchanged)")

    if write_prov:
        lines = [
            "# Nova Fox hash re-inscribe — provenance note",
            "",
            "Copyright (c) Phext, Inc.",
            "",
            f"Re-inscribed at EE {ee} by `redesign/reinscribe-hashes.py` "
            f"at exo base `be8c1eace8977639f46e6f8671e7086f9f5ee435`.",
            "",
            "`exact=`/`stamp=` were re-inscribed from the stored bodies; "
            "before that they carried the EE 5569 extraction's "
            "function-span hashes, which is why 1,987 of 3,263 did not "
            "recompute. `off`/`bytes=` remain the v2 extraction's "
            "source-span record. The EE 5569 values remain in git "
            "history at the redesign landing commit `2009ee4`. No body "
            "bytes changed in this pass; the merged monolith changes "
            "only via the header lines the bodies carry.",
            "",
            f"Recompute counts: exact= {exact_before}/{n} -> {n}/{n}; "
            f"stamp= {stamp_before}/{n} -> {n}/{n}.",
            f"Phext SHA-256: {old_sha} -> {new_sha} "
            f"({len(blob)} B, size unchanged).",
            "",
            f"## Span-differing components ({len(span_diff)} of {n})",
            "",
            "These components' stored bodies differ from their recorded "
            "`builds/demo369` span (the span check allows the scroll's "
            "trailing newline). They are flagged, not altered: their "
            "`off`/`bytes=` records are the only span records that do "
            "not match their bodies, and any re-derivation is separate "
            "work. The set: the ten PR #155 buildMonsterMesh split "
            "components (bodies edited by the split, by design), "
            "renderFieldGuide and renderMaterials (bodies not found "
            "verbatim in source, per the EE 5740 hash-fidelity "
            "analysis), and the remaining components listed here.",
            "",
            "| coordinate | name | source | off | bytes |",
            "|---|---|---|---|---|",
        ]
        for c in sorted(span_diff, key=lambda c: c["coord"]):
            lines.append(f"| {coord_str(c['coord'])} | {c['name']} | "
                         f"{c['file']} | {c['off']} | {c['bytes']} |")
        lines.append("")
        (HERE / "REINSCRIBE-PROVENANCE.md").write_text("\n".join(lines))
        print(f"provenance: redesign/REINSCRIBE-PROVENANCE.md "
              f"({len(span_diff)} span-differing components)")

    if dry_run:
        print("DRY RUN: phext not written")
    else:
        PHEXT.write_bytes(new_blob)
        print("phext written")
    return 0


if __name__ == "__main__":
    sys.exit(main())
