#!/usr/bin/env python3
"""regen-variants.py — F-GAME-113 historic-variants registry regeneration.

The archive manifest (~/nf-variants/manifest.json) is the source of truth.
This script regenerates the three derived surfaces deterministically:

  (a) fragments.json (archive)      = {pins, unpinnable} from the manifest,
                                      OLDEST-FIRST (manifest order).
  (b) <tree>/variants-registry.json = the LISTED manifest pins (LISTED_EES,
                                      below) NEWEST-FIRST, with the registry
                                      header (fixture, pinnedAtEE, criterion,
                                      currentAtPin, archiveDir) preserved
                                      from the existing registry.
  (c) <tree>/page3.html             = the registry's 7-field projection
                                      (ee, name, delta, route=loadRoute,
                                      slotIndexSha256, fullSha256,
                                      phextSha256) spliced as `var PINS = ...`
                                      strictly between the NF-VARIANT-HOST
                                      BEGIN/END markers.

It FAILS LOUDLY (exit 1, message on stderr) if:
  - a manifest pin is missing from any surface,
  - a surface pin differs from the manifest by any field,
  - the embedded PINS differ from the registry projection by any field,
  - any pin's ee equals the carrying tree's NF_SHIP_EE stamp.

Idempotent: re-running on a regenerated state changes zero bytes.
Modes: default = regenerate + verify; --verify-only = verify, write nothing.
"""
import argparse
import json
import re
import sys
from pathlib import Path

# LISTED_EES — the pins the game actually lists. Will (EE ~1694): "I doubt
# we need to keep many versions right now. That's more of a future feature,
# once we have users." (Go-ahead for this trim: EE ~1697.) The manifest
# stays the archive of record — every pin's bytes stay in ~/nf-variants/
# and fragments.json keeps ALL pins; only the registry and the page's
# embedded PINS are trimmed to these two anchors. Re-listing a pin in the
# user era is a one-line change here plus a regen.
LISTED_EES = ["1405", "1659"]

PROJ_FIELDS = ["ee", "name", "delta", "route", "slotIndexSha256", "fullSha256", "phextSha256"]
HEADER_FIELDS = ["fixture", "pinnedAtEE", "criterion", "currentAtPin", "archiveDir"]


def fail(msg):
    print(f"regen-variants: FAIL: {msg}", file=sys.stderr)
    sys.exit(1)


def dumps_archive(obj, existing: Path, ensure_ascii: bool) -> str:
    """Match each surface's established on-disk form (verified EE 1679:
    fragments.json is indent=1 with ASCII escapes; variants-registry.json
    is indent=1 with raw UTF-8; neither ends with a newline). Preserve the
    existing file's trailing-newline convention so unchanged pins stay
    byte-identical."""
    text = json.dumps(obj, indent=1, ensure_ascii=ensure_ascii)
    if existing.exists() and existing.read_bytes().endswith(b"\n"):
        text += "\n"
    return text


def projection(pins):
    return [
        {
            "ee": p["ee"],
            "name": p["name"],
            "delta": p["delta"],
            "route": p["loadRoute"],
            "slotIndexSha256": p["slotIndexSha256"],
            "fullSha256": p["fullSha256"],
            "phextSha256": p["phextSha256"],
        }
        for p in pins
    ]


def listed_pins(manifest):
    by_ee = {p["ee"] for p in manifest["pins"]}
    missing = [ee for ee in LISTED_EES if ee not in by_ee]
    if missing:
        fail(f"LISTED_EES names pin(s) absent from the manifest: {missing}")
    return [p for p in manifest["pins"] if p["ee"] in LISTED_EES]


def read_stamp(tree: Path) -> str:
    game = (tree / "game3.js").read_text(encoding="utf-8")
    m = re.search(r"NF_SHIP_EE:(\d+)", game)
    if not m:
        fail(f"no NF_SHIP_EE stamp found in {tree}/game3.js")
    return m.group(1)


def load_embedded(page_text: str):
    begin = page_text.find("/* NF-VARIANT-HOST-BEGIN */")
    end = page_text.find("/* NF-VARIANT-HOST-END */")
    if begin < 0 or end < 0 or end < begin:
        fail("page3.html: NF-VARIANT-HOST markers not found")
    block = page_text[begin:end]
    at = block.find("var PINS = ")
    if at < 0:
        fail("page3.html: 'var PINS = ' not found inside the NF-VARIANT-HOST block")
    start = at + len("var PINS = ")
    stop = block.find(";", start)
    try:
        return json.loads(block[start:stop])
    except Exception as e:
        fail(f"page3.html: embedded PINS is not valid JSON: {e}")


def verify(manifest, fragments_path: Path, tree: Path):
    pins = manifest["pins"]
    listed = listed_pins(manifest)
    stamp = read_stamp(tree)
    for p in pins:
        if p["ee"] == stamp:
            fail(f"pin ee {p['ee']} equals the carrying build's NF_SHIP_EE:{stamp} "
                 f"— the drop-down lists earlier foxes only")

    # (a) fragments: {pins, unpinnable}, oldest-first, field-for-field == manifest
    if not fragments_path.exists():
        fail(f"fragments surface missing: {fragments_path}")
    frag = json.loads(fragments_path.read_text(encoding="utf-8"))
    if set(frag.keys()) != {"pins", "unpinnable"}:
        fail(f"fragments.json: keys {sorted(frag.keys())} != ['pins', 'unpinnable']")
    if frag["unpinnable"] != manifest["unpinnable"]:
        fail("fragments.json: unpinnable differs from the manifest")
    f_ees = [p["ee"] for p in frag["pins"]]
    for p in pins:
        if p["ee"] not in f_ees:
            fail(f"manifest pin {p['ee']} missing from fragments.json")
    if frag["pins"] != pins:
        fail("fragments.json: pins differ from the manifest pins by some field or order")

    # (b) registry: header preserved, LISTED pins newest-first, field-for-field
    reg_path = tree / "variants-registry.json"
    if not reg_path.exists():
        fail(f"registry surface missing: {reg_path}")
    reg = json.loads(reg_path.read_text(encoding="utf-8"))
    r_ees = [p["ee"] for p in reg["pins"]]
    for p in listed:
        if p["ee"] not in r_ees:
            fail(f"listed pin {p['ee']} missing from variants-registry.json")
    if reg["pins"] != list(reversed(listed)):
        fail("variants-registry.json: pins differ from the listed manifest pins "
             "reversed (newest-first) by some field or order")

    # (c) embedded PINS == registry 7-field projection, field for field
    emb = load_embedded((tree / "page3.html").read_text(encoding="utf-8"))
    e_ees = [p["ee"] for p in emb]
    for p in listed:
        if p["ee"] not in e_ees:
            fail(f"listed pin {p['ee']} missing from page3.html embedded PINS")
    proj = projection(reg["pins"])
    if json.dumps(emb) != json.dumps(proj):
        for i, (a, b) in enumerate(zip(emb, proj)):
            if a != b:
                fail(f"page3.html embedded PINS[{i}] (ee {a.get('ee')}) differs from the "
                     f"registry projection by some field: embedded={a} registry={b}")
        fail("page3.html embedded PINS differ from the registry projection (length/order)")
    print(f"regen-variants: verify OK — {len(listed)} listed pins on the registry "
          f"and page surfaces, {len(pins)} pins on the archive surfaces, "
          f"stamp NF_SHIP_EE:{stamp} is not a pin")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--manifest", default=str(Path.home() / "nf-variants" / "manifest.json"))
    ap.add_argument("--fragments", default=str(Path.home() / "nf-variants" / "fragments.json"))
    ap.add_argument("--tree", default=str(Path(__file__).resolve().parent))
    ap.add_argument("--verify-only", action="store_true")
    args = ap.parse_args()

    manifest_path = Path(args.manifest)
    fragments_path = Path(args.fragments)
    tree = Path(args.tree)
    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    pins = manifest["pins"]

    # The stamp guard runs before any write, in every mode.
    stamp = read_stamp(tree)
    for p in pins:
        if p["ee"] == stamp:
            fail(f"pin ee {p['ee']} equals the carrying build's NF_SHIP_EE:{stamp} "
                 f"— refusing to regenerate")

    if args.verify_only:
        verify(manifest, fragments_path, tree)
        return

    # (b) registry first (header preserved from the existing registry)
    reg_path = tree / "variants-registry.json"
    old_reg = json.loads(reg_path.read_text(encoding="utf-8"))
    header = {}
    for k in HEADER_FIELDS:
        if k not in old_reg:
            fail(f"existing registry is missing header field {k!r} — refusing to invent it")
        header[k] = old_reg[k]
    registry = dict(header)
    registry["pins"] = list(reversed(listed_pins(manifest)))
    registry["unpinnable"] = manifest["unpinnable"]
    reg_path.write_text(dumps_archive(registry, reg_path, ensure_ascii=False), encoding="utf-8")

    # (a) fragments
    fragments = {"pins": pins, "unpinnable": manifest["unpinnable"]}
    fragments_path.write_text(dumps_archive(fragments, fragments_path, ensure_ascii=True), encoding="utf-8")

    # (c) embedded PINS, spliced strictly between the markers
    page_path = tree / "page3.html"
    page = page_path.read_text(encoding="utf-8")
    begin = page.find("/* NF-VARIANT-HOST-BEGIN */")
    end = page.find("/* NF-VARIANT-HOST-END */")
    if begin < 0 or end < 0 or end < begin:
        fail("page3.html: NF-VARIANT-HOST markers not found — refusing to splice")
    block = page[begin:end]
    at = block.find("var PINS = ")
    if at < 0:
        fail("page3.html: 'var PINS = ' not found inside the NF-VARIANT-HOST block")
    start = at + len("var PINS = ")
    stop = block.find(";", start)
    literal = json.dumps(projection(registry["pins"]), separators=(",", ":"), ensure_ascii=False)
    new_block = block[:start] + literal + block[stop:]
    page_path.write_text(page[:begin] + new_block + page[end:], encoding="utf-8")

    verify(manifest, fragments_path, tree)
    print("regen-variants: regenerated fragments.json, variants-registry.json, "
          "page3.html embedded PINS from the manifest")


if __name__ == "__main__":
    main()
