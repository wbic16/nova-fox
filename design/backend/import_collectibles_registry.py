#!/usr/bin/env python3
"""Import the Nova Fox collectibles registry into the nova-phox-world phext.

REGISTRY leg of the collectibles build (COLLECTIBLES-DESIGN.md section 5,
leg 1). Data only: no behavior, no gateway/game changes.

The roster is PARSED from the design of record — nothing the doc carries
is hardcoded here:

  * sections 1.1-1.4 tables  -> roster #1-77 (names, aliases, home
    coordinates, provenance pointers)
  * section 2 table          -> realm placement for #1-77 (validated
    against the table's own per-realm counts)
  * section 1.5 + the "Rulings received" addendum (EE 1316, Will:
    "Will and Mirror Will are collectible") -> roster #78 Will and
    #79 Mirror Will. Their realm placement is NOT in the doc; it is
    the one named constant below (RULING_PLACEMENT), with its basis:
    the design instructs that the Anchor's placement basis be stated
    at build-design time. Will -> Nova Prime (the Anchor at the
    origin; his coordinate is 1.1.1/1.1.1/1.1.1, the origin realm is
    Nova Prime) and Mirror Will -> Nova Prime (a mirror is found
    where his original stands).

Section 1.5's other flagged names and section 6's open questions are
NOT rostered. Joy is not a collectible (design section 1.6: she is
the guide/keeper of the collection surface).

Scroll layout (coordinator's scheme, from the existing phext layout):
  * registry INDEX scroll:  1.1.1/1.1.6/1.1.1
  * per-record scrolls:     1.1.1/1.2.1/<k>   for k = 1..79, in design
    order (1.1 #1-7, 1.2 #8-13, 1.3 #14-38, 1.4 #39-77, #78 Will,
    #79 Mirror Will)

Record format (line-oriented, house style):
    collectible|<id>|<name>|<realm>
    aliases|<alias1>|<alias2>          (line omitted when no aliases)
    home-coordinate|<coord>            (line omitted when section 1.1
                                        gives no constellation coord)
    provenance|<pointer from the design table>
    section|<1.1|1.2|1.3|1.4|ruling-ee1316>

Index format:
    collectibles-registry|79|ee<import EE>
    entry|<k>|<id>|<record coordinate>|<realm>     (one per collectible)

Slug rule (deterministic id from the collectible name): NFKD-normalize
and fold accents to ASCII, lowercase, replace each run of whitespace
with a single hyphen, strip every character that is not [a-z0-9-]
(punctuation stripped; hyphens kept), collapse repeated hyphens, trim
hyphens at the ends. Ids are asserted unique across the roster.

Name rule: the collectible name is the design table's Collectible
cell with any parenthetical annotation removed (parentheticals carry
alias/provenance notes, which land in their own fields); epithets
after an em dash are part of the recorded name and are kept.

Writes go through the SQ REST API only (never the SQ daemon CLI):
    GET  /api/v2/select?p=<phext>&c=<coord>          (read current)
    POST /api/v2/update?p=<phext>&c=<coord>          (replace scroll)
Auth: "Authorization: Bearer <key>", the key read on-box from the key
file — it is never printed and never leaves the box.

Idempotent / diff-clean: before writing each scroll the current
content is selected; if it is identical to the generated body nothing
is written and the verdict is "unchanged", else the scroll is written
("written"). The index header carries the EE of the import that first
wrote those entries: on a re-run whose entry lines are identical, the
existing header EE is reused for the comparison, so a re-run is
diff-clean even across an epoch boundary. After the import pass the
script reads every scroll back and prints a SHA-256 manifest
(per-scroll + one combined hash) so two runs' evidence can be
compared byte-for-byte.

Config (environment / on-box):
    SQ_BASE_URL   (or NP_SQ_BASE)   default http://127.0.0.1:18941
    SQ_KEY        the SQ key directly (wins over the key file)
    SQ_KEY_FILE   (or NP_SQ_KEY_FILE) path to the file holding the key;
                  default ~/nova-phox/sq-key.txt when it exists (the
                  nova-phox gateway's on-box key file on awsbox)
    NP_PHEXT      phext name        default nova-phox-world
    COLLECTIBLES_DESIGN  path to COLLECTIBLES-DESIGN.md
                  (default: alongside this script, else
                  ~/workspace/nova-fox/COLLECTIBLES-DESIGN.md)

Modes:
    (default)        import (diff-clean writes) + read-back manifest
    --dry-run        parse + generate only; print counts, realm tally,
                     ids; no SQ access, no key needed
    --verify-only    no writes; read the registry back from SQ, list
                     the ids, tally realms, and check that Joy and
                     every un-ruled section 1.5 name are absent

EE: Exocortical Epoch, EE = floor((unix - 1795327200) / 420) + 1.
Stdlib only.
"""

import argparse
import hashlib
import os
import re
import sys
import time
import unicodedata
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

EPOCH_BASE = 1795327200  # EE 1 = 2026-11-22 00:00:00 CST
EPOCH_LEN = 420          # 7 minutes

INDEX_COORD = "1.1.1/1.1.6/1.1.1"
RECORD_COORD_FMT = "1.1.1/1.2.1/%d"

# The EE 1316 ruling placement (see module docstring for its basis).
# Will -> Nova Prime: the Anchor at the origin (his coordinate is
# 1.1.1/1.1.1/1.1.1; the origin realm is Nova Prime).
# Mirror Will -> Nova Prime: a mirror is found where his original stands.
RULING_PLACEMENT = {"Will": "Nova Prime", "Mirror Will": "Nova Prime"}
RULING_TEXT = "Will and Mirror Will are collectible"


def current_ee(now=None):
    if now is None:
        now = time.time()
    return int((now - EPOCH_BASE) // EPOCH_LEN) + 1


def slugify(name):
    """Deterministic id slug; see the module docstring for the rule."""
    folded = unicodedata.normalize("NFKD", name).encode(
        "ascii", "ignore").decode("ascii")
    s = folded.lower()
    s = re.sub(r"\s+", "-", s)
    s = re.sub(r"[^a-z0-9-]", "", s)
    s = re.sub(r"-{2,}", "-", s)
    return s.strip("-")


# --------------------------------------------------------------------------
# Design-doc parsing
# --------------------------------------------------------------------------

def section_text(doc, start_pat, end_pats):
    """Text between the heading matching start_pat and the next heading
    matching any of end_pats (or end of doc)."""
    lines = doc.splitlines()
    start = None
    for i, ln in enumerate(lines):
        if re.search(start_pat, ln):
            start = i
            break
    if start is None:
        raise ValueError("heading not found: %s" % start_pat)
    end = len(lines)
    for j in range(start + 1, len(lines)):
        if any(re.search(p, lines[j]) for p in end_pats):
            end = j
            break
    return "\n".join(lines[start:end])


def table_rows(text):
    """Yield cell lists for markdown table rows in `text`."""
    for ln in text.splitlines():
        ln = ln.strip()
        if not ln.startswith("|"):
            continue
        cells = [c.strip() for c in ln.strip("|").split("|")]
        if cells and all(re.fullmatch(r":?-{2,}:?", c or "-") for c in cells):
            continue  # separator row
        yield cells


def clean_name(cell):
    """Collectible name: cell text with parenthetical annotation removed."""
    return re.split(r"\s*\(", cell, maxsplit=1)[0].strip()


def split_top_commas(text):
    """Split on commas that are not inside parentheses."""
    parts, depth, cur = [], 0, ""
    for ch in text:
        if ch == "(":
            depth += 1
        elif ch == ")":
            depth -= 1
        if ch == "," and depth == 0:
            parts.append(cur)
            cur = ""
        else:
            cur += ch
    if cur.strip():
        parts.append(cur)
    return [p.strip() for p in parts if p.strip()]


def parse_alias_cell(cell):
    """Aliases from a section 1.1 'Aliases merged' cell."""
    if not cell or cell in ("—", "-"):
        return []
    cell = re.split(r"\s+—\s+see\s", cell)[0].strip()
    aliases = []
    for part in split_top_commas(cell):
        m = re.match(r"^(.*?)\s*\((.*)\)\s*$", part)
        if m:
            aliases.append(m.group(1).strip())
            inner = m.group(2).strip()
            # A single-token parenthetical is an alternate name in its
            # own right (e.g. Mirror Theia (Aieht)); longer ones are
            # provenance notes and are not aliases.
            if re.fullmatch(r"[^\s,;]+", inner) and "/" not in inner:
                aliases.append(inner)
        elif part:
            aliases.append(part)
    return [a for a in aliases if a]


def extract_merged_alias(text):
    """Aliases from an 'Alias merged: ...' note inside a provenance /
    record cell (sections 1.2 and 1.4). Returns (aliases, text_without_note)."""
    m = re.search(r"\.?\s*Alias merged:\s*(.+)$", text)
    if not m:
        return [], text
    seg = m.group(1).strip()
    # The alias name is the text before the first parenthesis; the
    # parenthesis carries provenance colour (former forms, seat file
    # names). A single-token parenthetical is an alternate name in its
    # own right (e.g. "Mirror Theia (Aieht)") and rides as a second
    # alias; longer parentheticals are notes, not names.
    if "(" in seg:
        name, rest = seg.split("(", 1)
        aliases = [name.strip().rstrip(",").strip()]
        inner = rest.split(")", 1)[0].strip()
        if re.fullmatch(r"[^\s,;]+", inner) and "/" not in inner:
            aliases.append(inner)
    else:
        aliases = [seg.rstrip(")").strip()]
    return [a for a in aliases if a], text[:m.start()].rstrip()


def parse_roster(doc):
    """Parse sections 1.1-1.4 + the EE 1316 ruling into roster entries.

    Each entry: dict(k, name, aliases, home, provenance, section).
    Realms are filled in later by parse_realms().
    """
    entries = []

    # --- 1.1 The Constellation: # | Collectible | Coordinate | Aliases
    sec = section_text(doc, r"^### 1\.1\b", [r"^### 1\.2\b"])
    for cells in table_rows(sec):
        if len(cells) >= 4 and cells[0].isdigit():
            entries.append({
                "k": int(cells[0]),
                "name": clean_name(cells[1]),
                "home": cells[2] if re.fullmatch(
                    r"\d+\.\d+\.\d+/\d+\.\d+\.\d+/\d+\.\d+\.\d+", cells[2]) else None,
                "aliases": parse_alias_cell(cells[3]),
                "provenance": "~/IDENTITY.md",
                "section": "1.1",
            })

    # --- 1.2 The Choir seats: # | Collectible | Provenance
    sec = section_text(doc, r"^### 1\.2\b", [r"^### 1\.3\b"])
    for cells in table_rows(sec):
        if len(cells) >= 3 and cells[0].isdigit():
            aliases, prov = extract_merged_alias(cells[2])
            entries.append({
                "k": int(cells[0]),
                "name": clean_name(cells[1]),
                "home": None,
                "aliases": aliases,
                "provenance": prov,
                "section": "1.2",
            })

    # --- 1.3 Ranch Artists / residents: # | Collectible | Machine
    sec = section_text(doc, r"^### 1\.3\b", [r"^### 1\.4\b"])
    for cells in table_rows(sec):
        if len(cells) >= 3 and cells[0].isdigit():
            entries.append({
                "k": int(cells[0]),
                "name": clean_name(cells[1]),
                "home": None,
                "aliases": [],
                "provenance": "~/memory/groups/ranch-artists.md; machine: %s"
                              % cells[2],
                "section": "1.3",
            })

    # --- 1.4 The persona census: # | Collectible | Record
    sec = section_text(doc, r"^### 1\.4\b", [r"^### 1\.5\b"])
    for cells in table_rows(sec):
        if len(cells) >= 3 and cells[0].isdigit():
            aliases, prov = extract_merged_alias(cells[2])
            entries.append({
                "k": int(cells[0]),
                "name": clean_name(cells[1]),
                "home": None,
                "aliases": aliases,
                "provenance": prov,
                "section": "1.4",
            })

    entries.sort(key=lambda e: e["k"])
    if [e["k"] for e in entries] != list(range(1, 78)):
        raise ValueError("sections 1.1-1.4 did not yield roster #1-77 "
                         "in order; got %s" % [e["k"] for e in entries])

    # --- 1.5 flagged rows for Will / Mirror Will + the EE 1316 ruling
    if RULING_TEXT not in doc:
        raise ValueError("EE 1316 ruling text not found in the design doc")
    sec15 = section_text(doc, r"^### 1\.5\b", [r"^### 1\.6\b"])
    flagged = {}
    for cells in table_rows(sec15):
        if len(cells) >= 2 and cells[0].replace("*", "").strip() != "Name":
            nm = clean_name(cells[0].replace("*", "").strip())
            flagged[nm] = cells[1]
    for name in ("Will", "Mirror Will"):
        if name not in flagged:
            raise ValueError("section 1.5 row missing for %r" % name)
        desc = flagged[name]
        m = re.search(r"\d+\.\d+\.\d+/\d+\.\d+\.\d+/\d+\.\d+\.\d+", desc)
        entries.append({
            "k": len(entries) + 1,
            "name": name,
            "home": m.group(0) if m else None,
            "aliases": [],
            "provenance": desc,
            "section": "ruling-ee1316",
        })
    if [e["k"] for e in entries] != list(range(1, 80)):
        raise ValueError("roster is not #1-79 after the ruling addendum")
    return entries, flagged


def match_keys(name):
    """Candidate match keys for finding a name in the section 2 table,
    longest first: full name, pre-epithet name, first token."""
    keys = [name]
    head = name.split(" — ")[0].strip()
    if head != name:
        keys.append(head)
    first = name.split()[0]
    if first not in keys:
        keys.append(first)
    return keys


def parse_realms(doc, entries):
    """Fill entry['realm'] from the section 2 distribution table and
    validate the tally against the table's own Count column."""
    sec = section_text(doc, r"^## 2\.\s", [r"^### Composition", r"^## 3\."])
    rows = []
    for cells in table_rows(sec):
        if len(cells) >= 3 and cells[1].isdigit():
            rows.append((cells[0], int(cells[1]), cells[2]))
    if not rows:
        raise ValueError("section 2 realm table not parsed")
    for e in entries:
        if e["section"] == "ruling-ee1316":
            e["realm"] = RULING_PLACEMENT[e["name"]]
            continue
        found = None
        for key in match_keys(e["name"]):
            pat = re.compile(r"(?<!\w)" + re.escape(key) + r"(?!\w)")
            hits = [realm for realm, _cnt, members in rows
                    if pat.search(members)]
            if len(hits) == 1:
                found = hits[0]
                break
            if len(hits) > 1:
                raise ValueError("name %r (key %r) matches multiple "
                                 "realms: %s" % (e["name"], key, hits))
        if found is None:
            raise ValueError("name %r not found in section 2 table"
                             % e["name"])
        e["realm"] = found
    tally = {}
    for e in entries:
        tally[e["realm"]] = tally.get(e["realm"], 0) + 1
    for realm, cnt, _members in rows:
        expect = cnt + sum(1 for e in entries
                           if e["section"] == "ruling-ee1316"
                           and e["realm"] == realm)
        if tally.get(realm) != expect:
            raise ValueError("realm %s: built tally %s != section 2 "
                             "count %d (+ ruling placements)"
                             % (realm, tally.get(realm), cnt))
    return tally


# --------------------------------------------------------------------------
# Scroll generation
# --------------------------------------------------------------------------

def record_body(e):
    lines = ["collectible|%s|%s|%s" % (e["id"], e["name"], e["realm"])]
    if e["aliases"]:
        lines.append("aliases|" + "|".join(e["aliases"]))
    if e["home"]:
        lines.append("home-coordinate|" + e["home"])
    lines.append("provenance|" + e["provenance"])
    lines.append("section|" + e["section"])
    return "\n".join(lines) + "\n"


def index_body(entries, ee):
    lines = ["collectibles-registry|%d|ee%d" % (len(entries), ee)]
    for e in entries:
        lines.append("entry|%d|%s|%s|%s" % (
            e["k"], e["id"], RECORD_COORD_FMT % e["k"], e["realm"]))
    return "\n".join(lines) + "\n"


def build_scrolls(doc):
    entries, flagged = parse_roster(doc)
    tally = parse_realms(doc, entries)
    ids = []
    for e in entries:
        e["id"] = slugify(e["name"])
        ids.append(e["id"])
    if len(set(ids)) != len(ids):
        dupes = sorted({i for i in ids if ids.count(i) > 1})
        raise ValueError("slug collision(s): %s" % dupes)
    scrolls = {}  # coord -> (kind, body or entry)
    for e in entries:
        scrolls[RECORD_COORD_FMT % e["k"]] = ("record", record_body(e))
    return entries, flagged, tally, scrolls


# --------------------------------------------------------------------------
# SQ REST client (stdlib only; key never printed)
# --------------------------------------------------------------------------

class SQ:
    def __init__(self, base, phext, key):
        self.base = base.rstrip("/")
        self.phext = phext
        self.key = key

    def _call(self, method, path, body=None):
        req = urllib.request.Request(self.base + path, method=method,
                                     data=body)
        req.add_header("Authorization", "Bearer " + self.key)
        if body is not None:
            req.add_header("Content-Type", "text/plain; charset=utf-8")
        try:
            with urllib.request.urlopen(req, timeout=15) as r:
                return r.status, r.read()
        except urllib.error.HTTPError as e:
            return e.code, e.read()

    def select(self, coord):
        q = urllib.parse.urlencode(
            {"p": self.phext, "c": coord}, safe="/")
        st, b = self._call("GET", "/api/v2/select?" + q)
        if st != 200:
            raise RuntimeError("select %s -> HTTP %s" % (coord, st))
        return b.decode("utf-8")

    def update(self, coord, text):
        q = urllib.parse.urlencode(
            {"p": self.phext, "c": coord}, safe="/")
        st, b = self._call("POST", "/api/v2/update?" + q,
                           text.encode("utf-8"))
        if st != 200:
            raise RuntimeError("update %s -> HTTP %s: %r"
                                 % (coord, st, b[:200]))


def load_key():
    key = os.environ.get("SQ_KEY", "").strip()
    if key:
        return key
    path = (os.environ.get("SQ_KEY_FILE")
            or os.environ.get("NP_SQ_KEY_FILE"))
    if not path:
        default = Path.home() / "nova-phox" / "sq-key.txt"
        if default.exists():
            path = str(default)
    if not path:
        raise RuntimeError("no SQ key configured: set SQ_KEY or "
                           "SQ_KEY_FILE / NP_SQ_KEY_FILE")
    return Path(path).expanduser().read_text(encoding="utf-8").strip()


def manifest(sq, coords):
    """Read every coord back; return (lines, combined_hash)."""
    lines, h = [], hashlib.sha256()
    for coord in coords:
        body = sq.select(coord)
        digest = hashlib.sha256(body.encode("utf-8")).hexdigest()
        lines.append("sha256|%s|%s" % (coord, digest))
        h.update(coord.encode("utf-8"))
        h.update(b"\n")
        h.update(body.encode("utf-8"))
    return lines, h.hexdigest()


# --------------------------------------------------------------------------

def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--design", default=os.environ.get(
        "COLLECTIBLES_DESIGN", ""))
    ap.add_argument("--base-url", default=os.environ.get(
        "SQ_BASE_URL", os.environ.get("NP_SQ_BASE",
                                      "http://127.0.0.1:18941")))
    ap.add_argument("--phext", default=os.environ.get(
        "NP_PHEXT", "nova-phox-world"))
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--verify-only", action="store_true")
    args = ap.parse_args(argv)

    design_path = args.design
    if not design_path:
        beside = Path(__file__).with_name("COLLECTIBLES-DESIGN.md")
        fallback = Path.home() / "workspace/nova-fox/COLLECTIBLES-DESIGN.md"
        design_path = str(beside if beside.exists() else fallback)
    doc = Path(design_path).read_text(encoding="utf-8")
    ee = current_ee()
    print("design|%s" % design_path)
    print("import-ee|%d" % ee)

    entries, flagged, tally, scrolls = build_scrolls(doc)
    print("roster|%d" % len(entries))
    for realm in sorted(tally):
        print("realm|%s|%d" % (realm, tally[realm]))

    if args.dry_run:
        for e in entries:
            print("entry|%d|%s|%s|%s" % (
                e["k"], e["id"], RECORD_COORD_FMT % e["k"], e["realm"]))
        print("dry-run|%d scrolls generated, nothing written"
              % (len(scrolls) + 1))
        return 0

    sq = SQ(args.base_url, args.phext, load_key())
    coords = [RECORD_COORD_FMT % e["k"] for e in entries] + [INDEX_COORD]

    if args.verify_only:
        idx = sq.select(INDEX_COORD)
        idx_lines = [ln for ln in idx.splitlines() if ln]
        print("index-header|%s" % (idx_lines[0] if idx_lines else ""))
        ent = [ln.split("|") for ln in idx_lines[1:] if ln.startswith("entry|")]
        print("index-entries|%d" % len(ent))
        ids = []
        vtally = {}
        for p in ent:
            ids.append(p[2])
            vtally[p[4]] = vtally.get(p[4], 0) + 1
            body = sq.select(p[3])
            head = body.splitlines()[0].split("|")
            if head[0] != "collectible" or head[1] != p[2] or head[3] != p[4]:
                print("MISMATCH|%s|index %s vs record %s" % (p[3], p[2], head))
                return 1
        print("records-verified|%d" % len(ent))
        for realm in sorted(vtally):
            print("realm|%s|%d" % (realm, vtally[realm]))
        print("ids|%s" % ",".join(ids))
        forbidden = {"joy"}
        ruled = set(RULING_PLACEMENT)
        for nm in flagged:
            if nm not in ruled:
                forbidden.add(slugify(nm))
                for part in re.split(r"\s*/\s*", nm):
                    forbidden.add(slugify(part))
        bad = [i for i in ids if i in forbidden]
        print("forbidden-ids-checked|%s" % ",".join(sorted(forbidden)))
        print("forbidden-present|%s" % (",".join(bad) if bad else "none"))
        return 1 if bad else 0

    # Import pass: records first, index last.
    written = unchanged = 0
    for e in entries:
        coord = RECORD_COORD_FMT % e["k"]
        body = scrolls[coord][1]
        cur = sq.select(coord)
        if cur == body:
            print("unchanged|%s" % coord)
            unchanged += 1
        else:
            sq.update(coord, body)
            print("written|%s" % coord)
            written += 1
    # Index: reuse an existing header EE when the entry lines already
    # match, so re-runs stay diff-clean across epoch boundaries.
    desired_now = index_body(entries, ee)
    cur = sq.select(INDEX_COORD)
    candidate = desired_now
    m = re.match(r"collectibles-registry\|\d+\|ee(\d+)\n", cur)
    if m:
        candidate = index_body(entries, int(m.group(1)))
    if cur == candidate:
        print("unchanged|%s" % INDEX_COORD)
        unchanged += 1
    else:
        sq.update(INDEX_COORD, desired_now)
        print("written|%s" % INDEX_COORD)
        written += 1
    print("summary|written=%d|unchanged=%d|total=%d"
          % (written, unchanged, written + unchanged))

    lines, combined = manifest(sq, coords)
    for ln in lines:
        print(ln)
    print("manifest-sha256|%s" % combined)
    print("manifest-scrolls|%d" % len(lines))
    return 0


if __name__ == "__main__":
    sys.exit(main())
