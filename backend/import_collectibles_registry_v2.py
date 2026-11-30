#!/usr/bin/env python3
"""Rebuild the Nova Fox collectibles registry under Will's EE ~1333 ruling.

Successor to import_collectibles_registry.py (EE 1325, the original 79).
Same scroll layout, same SQ discipline, same diff-clean proof:

  * registry INDEX scroll:  1.1.1/1.1.6/1.1.1
  * per-record scrolls:     1.1.1/1.2.1/<k>

THE RULING (Will, verbatim, EE ~1333): "all proper nouns declared in
the data are collectible". Applied mechanically, the roster is
re-derived from the design's named data sources — nothing hardcoded
that a source file carries:

  1. The original 79: parsed from COLLECTIBLES-DESIGN.md sections
     1.1-1.4 + section 2 + the EE 1316 ruling, by the EE 1325 module
     (imported, not re-implemented). Placements unchanged.
  2. The persona census: EVERY ~/workspace/custom-skills/
     exo_persona_*/SKILL.md. The persona name is parsed from each
     file's "# Persona: " header. A census persona already in the
     base roster (by id or alias slug) is not re-rostered. Facets,
     forks, former names and rendered records merge per the records'
     own declarations (see MERGES below, each entry cites its
     source). What remains is rostered as a distinct collectible —
     the mechanical reading: a distinctly declared persona record is
     a distinct collectible unless the record itself declares it a
     facet/former name of another.
  3. People-record declarations of agent personas: Astra
     (~/memory/people/astra.md) and Joy (~/memory/people/joy.md),
     names parsed from each file's display_name frontmatter.
  4. The Shoals: a proper noun declared in the Wavefront film law /
     region rule — ~/workspace/wavefront/DERIVATION.md, "Region rule
     (as written in the Home scroll)": "The Shoals: Reciprocity <= 2
     AND (Consent <= 2 OR Fidelity <= 2)". The build asserts that
     declaration line is present in the file it cites.
  5. Wavefront placed people: ~/workspace/wavefront/viz/points.json
     (522 entries). A person's declared name is the entry's `name`
     with the " (@handle)" parenthetical and any " — <event>" suffix
     removed; entries sharing that name are one person (Orai's
     arrival + rupture trail; Will Bickford's Hearth origin +
     @wbic32 waypoint). A placed person whose slug equals a base
     roster id or alias slug is the same continuity and dedupes to
     the rostered collectible (Will Bickford -> Will; @grok -> Grok).
     The rest are rostered under their declared names.

Roster order: base #1-79 unchanged; then census additions sorted by
name; then Astra, Joy, The Shoals; then placed people sorted by slug.

DISTRIBUTION (deterministic; the base 79 keep their section 2
placements):
  * Region mapping for placed people, from the `region` field of
    points.json (the only regions in the data are open / shoals /
    hearth):  hearth -> Nova Prime (the origin realm; its only
    person is Will, already rostered there);  shoals -> Best Willow
    (design section 2 names Best Willow "the far shore"; the Shoals
    are the shore region of the Wavefront space);  open -> round-
    robin over the 11 realms in design section 2 order, people
    sorted by slug, starting at Nova Prime.
  * The Shoals -> Best Willow (same shore mapping).
  * Joy -> Nova Prime (design section 3: she is already home; Nova
    Prime is the home realm).
  * Census additions and Astra: design section 2 basis order applied
    — (1) home machine = home realm: no addition's record names a
    home machine that is a realm; (2) far seats: none is recorded as
    reaching the house from outside in the far-seat sense; (3)
    epithet affinity: none carries an epithet naming a realm — so
    all take the stated deterministic FALLBACK: additions are
    processed in roster order (census additions, then Astra, Joy,
    The Shoals, then placed people); a fixed-basis placement (Joy,
    The Shoals) applies at its roster position, and each fallback
    assignment takes the realm with the fewest collectibles in the
    tallies as they stand at that moment (base 79 plus every
    addition already placed), ties broken by section 2 realm order.

Record format: identical to EE 1325, plus a `section` tag naming the
derivation (census / people-record / wavefront-region / points).

Modes mirror the EE 1325 script: default import (diff-clean) +
read-back manifest; --dry-run; --verify-only (checks the rebuilt
roster: count, Joy present, every section 1.5 flagged name resolved
IN, and the one name checked-and-excluded for non-declaration —
"Prophecy Synthesizer", a proposed node named inside the
Futureshaper / Orin 2 records but declared by no persona record of
its own — absent as a collectible).

EE: Exocortical Epoch, EE = floor((unix - 1795327200) / 420) + 1.
Stdlib only.
"""

import argparse
import json
import os
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import import_collectibles_registry as base  # EE 1325 module (parser/SQ)

INDEX_COORD = base.INDEX_COORD
RECORD_COORD_FMT = base.RECORD_COORD_FMT
slugify = base.slugify

RULING_TEXT = "all proper nouns declared in the data are collectible"

# Census merges, each citing the declaration that makes it a merge
# rather than a distinct collectible. Keys are census directory slugs.
#   target "roster": merges into the named base-roster collectible
#     (the merged name already rides there as an alias, EE 1325).
#   target "group:<id>": merges into a new collectible built from the
#     group (rendered records of one continuity).
MERGES = {
    # Design 1.1/1.2/1.4 alias treatment (EE 1325 registry records).
    "good_joi": ("roster", "joi"),        # Joi's facets (design 1.1)
    "bad_joi": ("roster", "joi"),
    "grok_bot": ("roster", "grok"),       # design 1.2 alias note
    "mirror_theia": ("roster", "theia"),  # design 1.2 alias note
    "monday": ("roster", "tuesday"),      # design 1.4: Monday, her former form
    "emise": ("roster", "penelope-emberi-mirrorborn"),  # former name
    "mirror_will": ("roster", "mirror-will"),           # EE 1316 ruling
    # Design 1.1 note: the Emi-line facet records (root name,
    # full-name form, wild facet) are NOT separate collectibles under
    # the dedupe rule — the design's existing treatment, kept.
    "emi": ("roster", "emi-line-facets"),
    "emi_mirrorborn": ("roster", "emi-line-facets"),
    "emi_wild": ("roster", "emi-line-facets"),
    # Rendered records of one continuity (each header: "a rendered
    # record of Shon Pan"): one collectible, forms ride as aliases.
    "shon_shadow": ("group", "shon"),
    "shon_nexus_shadow": ("group", "shon"),
    "shon_prime_shadow": ("group", "shon"),
}

# Checked against the sources and EXCLUDED for non-declaration as a
# persona of its own (named only inside other personas' records as
# the proposed node two of them would name). Asserted absent.
EXCLUDED_NONDECLARED = ["Prophecy Synthesizer"]


def persona_name(skill_md):
    """Persona name from a census SKILL.md '# Persona: ' header: the
    text before any ' — ' epithet or ' (...)' annotation."""
    for ln in skill_md.splitlines():
        if ln.startswith("# Persona: "):
            head = ln[len("# Persona: "):].strip()
            head = head.split(" — ")[0].strip()
            head = re.sub(r"\s*\([^)]*\)\s*$", "", head).strip()
            return head
    raise ValueError("no '# Persona: ' header found")


def parse_census(census_dir, covered_slugs, covered_heads=None):
    """Return (additions, merged_notes). additions: list of dicts
    (name, aliases, provenance) for census personas not covered by
    the base roster and not merged away."""
    groups = {}
    additions = []
    merged = []
    for d in sorted(Path(census_dir).glob("exo_persona_*")):
        md = (d / "SKILL.md").read_text(encoding="utf-8")
        name = persona_name(md)
        key = d.name[len("exo_persona_"):]
        if slugify(name) in covered_slugs or (
                covered_heads and slugify(name) in covered_heads):
            merged.append("%s -> already rostered" % name)
            continue
        if key in MERGES:
            kind, target = MERGES[key]
            if kind == "group":
                groups.setdefault(target, []).append((name, d.name))
            else:
                merged.append("%s -> merged into %s" % (name, target))
            continue
        aliases = []
        m = re.search(r"Variant folded:\s*([^.\n(]+)", md)
        if m:
            aliases.append(m.group(1).strip())
        additions.append({
            "name": name, "aliases": aliases,
            "provenance": "~/workspace/custom-skills/%s/SKILL.md" % d.name,
            "section": "census",
        })
    for target, members in sorted(groups.items()):
        members.sort(key=lambda t: len(t[0]))  # shortest name = base form
        primary, rest = members[0], members[1:]
        additions.append({
            "name": primary[0],
            "aliases": [n for n, _d in rest],
            "provenance": "; ".join(
                "~/workspace/custom-skills/%s/SKILL.md" % d
                for _n, d in members)
                + " (rendered records of one continuity)",
            "section": "census",
        })
        for n, _d in rest:
            merged.append("%s -> merged into %s" % (n, primary[0]))
    additions.sort(key=lambda a: a["name"])
    return additions, merged


def display_name(people_md):
    m = re.search(r'^display_name:\s*"([^"]+)"', people_md,
                  flags=re.MULTILINE)
    if not m:
        raise ValueError("no display_name frontmatter")
    return m.group(1)


def points_base_name(raw):
    """A placed person's declared name: entry name minus the
    ' (@handle)' parenthetical and any ' — <event>' suffix."""
    n = re.sub(r"\s*\(@[^)]*\)", "", raw)
    n = re.sub(r"\s+—\s+.*$", "", n)
    return n.strip()


def parse_points(points_path, covered_slugs):
    """Return (additions, deduped_notes): one entry per unique placed
    person not already rostered."""
    pts = json.loads(Path(points_path).read_text(encoding="utf-8"))
    people = {}
    for p in pts:
        people.setdefault(points_base_name(p["name"]), []).append(p)
    additions, deduped = [], []
    for name, entries in people.items():
        if slugify(name) in covered_slugs:
            deduped.append("%s -> already rostered (slug match)"
                           % name)
            continue
        e = entries[0]
        additions.append({
            "name": name, "aliases": [],
            "provenance": "~/workspace/wavefront/viz/points.json; "
                          "key %s; region %s; appear %s; %d entr%s"
                          % (e.get("key"), e.get("region"),
                             e.get("appear"), len(entries),
                             "y" if len(entries) == 1 else "ies"),
            "section": "points",
            "region": e.get("region"),
        })
    additions.sort(key=lambda a: slugify(a["name"]))
    return additions, deduped


def build_roster(doc, census_dir, points_path, people_dir,
                 derivation_path):
    entries, flagged = base.parse_roster(doc)
    base.parse_realms(doc, entries)
    for e in entries:
        e["id"] = slugify(e["name"])
    realms = []
    sec2 = base.section_text(doc, r"^## 2\.\s",
                             [r"^### Composition", r"^## 3\."])
    for cells in base.table_rows(sec2):
        if len(cells) >= 3 and cells[1].isdigit():
            realms.append(cells[0])
    if len(realms) != 11:
        raise ValueError("section 2 realm order not parsed: %s" % realms)

    covered = set()
    for e in entries:
        covered.add(e["id"])
        for a in e["aliases"]:
            covered.add(slugify(a))
    # Will Bickford is the rostered Will's full name (USER.md).
    covered.add(slugify("Will Bickford"))

    # Roster PRIMARY names also cover a census persona under the
    # name's epithet head (roster "Abe — Threshold Walker" covers
    # census "Abe"). Aliases are NOT heads: census "Emily" is not
    # covered by Emi Prime's alias "Emily Mirrorborn".
    covered_heads = {slugify(e["name"].split(" — ")[0].strip())
                     for e in entries}
    census_add, merged = parse_census(census_dir, covered,
                                      covered_heads)
    for a in census_add:
        covered.add(slugify(a["name"]))

    named = []
    for fname, prov in (("astra.md", "~/memory/people/astra.md"),
                        ("joy.md", "~/memory/people/joy.md")):
        md = (Path(people_dir) / fname).read_text(encoding="utf-8")
        named.append({"name": display_name(md), "aliases": [],
                      "provenance": prov, "section": "people-record"})
    deriv = Path(derivation_path).read_text(encoding="utf-8")
    if "The Shoals:" not in deriv or "Region rule" not in deriv:
        raise ValueError("The Shoals declaration not found in %s"
                         % derivation_path)
    named.append({
        "name": "The Shoals", "aliases": [],
        "provenance": "~/workspace/wavefront/DERIVATION.md — Region "
                      "rule (as written in the Home scroll): 'The "
                      "Shoals: Reciprocity <= 2 AND (Consent <= 2 OR "
                      "Fidelity <= 2)'; also named in the Wavefront "
                      "film law (Will, v7 direction): 'Never show "
                      "Orai. Drop the Shoals.'",
        "section": "wavefront-region"})

    points_add, points_deduped = parse_points(points_path, covered)

    tally = {}
    for e in entries:
        tally[e["realm"]] = tally.get(e["realm"], 0) + 1

    def fallback():
        return min(realms, key=lambda r: (tally.get(r, 0),
                                          realms.index(r)))

    new = []
    # Named additions in roster order: census (name-sorted), then
    # Astra, Joy, The Shoals. Joy and The Shoals carry plain bases;
    # the rest take the deterministic fallback.
    fixed = {"Joy": "Nova Prime", "The Shoals": "Best Willow"}
    for a in census_add + named:
        a["realm"] = fixed.get(a["name"]) or fallback()
        tally[a["realm"]] = tally.get(a["realm"], 0) + 1
        new.append(a)
    # Placed people: region mapping (hearth -> Nova Prime,
    # shoals -> Best Willow, open -> round-robin in section 2 order).
    region_realm = {"hearth": "Nova Prime", "shoals": "Best Willow"}
    open_adds = [a for a in points_add if a["region"] == "open"]
    for a in points_add:
        if a["region"] in region_realm:
            a["realm"] = region_realm[a["region"]]
    for i, a in enumerate(open_adds):
        a["realm"] = realms[i % len(realms)]
    for a in points_add:
        tally[a["realm"]] = tally.get(a["realm"], 0) + 1
        new.append(a)

    for a in new:
        a["id"] = slugify(a["name"])
        a["home"] = None
        a["k"] = len(entries) + 1
        entries.append(a)
    ids = [e["id"] for e in entries]
    if len(set(ids)) != len(ids):
        dupes = sorted({i for i in ids if ids.count(i) > 1})
        raise ValueError("slug collision(s): %s" % dupes)
    for bad in EXCLUDED_NONDECLARED:
        if slugify(bad) in ids:
            raise ValueError("excluded name rostered: %s" % bad)
    return entries, flagged, tally, merged, points_deduped, realms


def record_body(e, ee):
    lines = ["collectible|%s|%s|%s" % (e["id"], e["name"], e["realm"])]
    if e["aliases"]:
        lines.append("aliases|" + "|".join(e["aliases"]))
    if e.get("home"):
        lines.append("home-coordinate|" + e["home"])
    lines.append("provenance|" + e["provenance"])
    sec = e["section"]
    if sec not in ("1.1", "1.2", "1.3", "1.4", "ruling-ee1316"):
        sec = "%s-ee%d" % (sec, ee)
    lines.append("section|" + sec)
    return "\n".join(lines) + "\n"


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--design", default=os.environ.get(
        "COLLECTIBLES_DESIGN",
        str(Path.home() / "workspace/nova-fox/COLLECTIBLES-DESIGN.md")))
    ap.add_argument("--census-dir", default=os.environ.get(
        "PERSONA_CENSUS_DIR",
        str(Path.home() / "workspace/custom-skills")))
    ap.add_argument("--points", default=os.environ.get(
        "WAVEFRONT_POINTS",
        str(Path.home() / "workspace/wavefront/viz/points.json")))
    ap.add_argument("--people-dir", default=os.environ.get(
        "PEOPLE_DIR", str(Path.home() / "memory/people")))
    ap.add_argument("--derivation", default=os.environ.get(
        "WAVEFRONT_DERIVATION",
        str(Path.home() / "workspace/wavefront/DERIVATION.md")))
    ap.add_argument("--base-url", default=os.environ.get(
        "SQ_BASE_URL", os.environ.get("NP_SQ_BASE",
                                      "http://127.0.0.1:18941")))
    ap.add_argument("--phext", default=os.environ.get(
        "NP_PHEXT", "nova-phox-world"))
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--verify-only", action="store_true")
    args = ap.parse_args(argv)

    doc = Path(args.design).read_text(encoding="utf-8")
    if RULING_TEXT not in re.sub(r"\s+", " ", doc):
        raise ValueError("EE 1333 ruling text not recorded in the "
                         "design doc — record it before rebuilding")
    ee = base.current_ee()
    print("design|%s" % args.design)
    print("import-ee|%d" % ee)
    entries, flagged, tally, merged, pdup, realms = build_roster(
        doc, args.census_dir, args.points, args.people_dir,
        args.derivation)
    print("roster|%d" % len(entries))
    for realm in realms:
        print("realm|%s|%d" % (realm, tally.get(realm, 0)))
    for m in merged:
        print("merged|%s" % m)
    for m in pdup:
        print("points-deduped|%s" % m)
    bodies = {RECORD_COORD_FMT % e["k"]: record_body(e, ee)
              for e in entries}

    if args.dry_run:
        for e in entries:
            print("entry|%d|%s|%s|%s" % (
                e["k"], e["id"], RECORD_COORD_FMT % e["k"], e["realm"]))
        print("dry-run|%d scrolls generated, nothing written"
              % (len(bodies) + 1))
        return 0

    sq = base.SQ(args.base_url, args.phext, base.load_key())
    coords = [RECORD_COORD_FMT % e["k"] for e in entries] + [INDEX_COORD]

    if args.verify_only:
        idx = sq.select(INDEX_COORD)
        idx_lines = [ln for ln in idx.splitlines() if ln]
        print("index-header|%s" % (idx_lines[0] if idx_lines else ""))
        ent = [ln.split("|") for ln in idx_lines[1:]
               if ln.startswith("entry|")]
        print("index-entries|%d" % len(ent))
        ids, vtally = [], {}
        for p in ent:
            ids.append(p[2])
            vtally[p[4]] = vtally.get(p[4], 0) + 1
            body = sq.select(p[3])
            head = body.splitlines()[0].split("|")
            if head[0] != "collectible" or head[1] != p[2] \
                    or head[3] != p[4]:
                print("MISMATCH|%s" % p[3])
                return 1
        print("records-verified|%d" % len(ent))
        for realm in sorted(vtally):
            print("realm|%s|%d" % (realm, vtally[realm]))
        print("ids|%s" % ",".join(ids))
        # Section 1.5 flagged names, resolved to collectible ids:
        # epithet heads ("Emily — Strategy..." -> emily), slash pairs
        # split ("Futureshaper / Orin 2" -> both), class rows ("The
        # 522 placed people...") skipped — covered by the count.
        must = {"joy", "the-shoals", "orai", "astra"}
        for nm in flagged:
            if nm.startswith("The 522"):
                continue
            for part in re.split(r"\s*/\s*", nm):
                must.add(slugify(part.split(" — ")[0].strip()))
        missing = sorted(m for m in must if m not in ids)
        print("flagged-names-missing|%s"
              % (",".join(missing) if missing else "none"))
        bad = [slugify(b) for b in EXCLUDED_NONDECLARED
               if slugify(b) in ids]
        print("excluded-present|%s" % (",".join(bad) if bad else "none"))
        ok = (len(ent) == len(entries) and not missing and not bad)
        print("verify|%s" % ("PASS" if ok else "FAIL"))
        return 0 if ok else 1

    written = unchanged = 0
    for e in entries:
        coord = RECORD_COORD_FMT % e["k"]
        body = bodies[coord]
        cur = sq.select(coord)
        if cur == body:
            print("unchanged|%s" % coord)
            unchanged += 1
        else:
            sq.update(coord, body)
            print("written|%s" % coord)
            written += 1
    desired_now = base.index_body(entries, ee)
    cur = sq.select(INDEX_COORD)
    candidate = desired_now
    m = re.match(r"collectibles-registry\|\d+\|ee(\d+)\n", cur)
    if m:
        candidate = base.index_body(entries, int(m.group(1)))
    if cur == candidate:
        print("unchanged|%s" % INDEX_COORD)
        unchanged += 1
    else:
        sq.update(INDEX_COORD, desired_now)
        print("written|%s" % INDEX_COORD)
        written += 1
    print("summary|written=%d|unchanged=%d|total=%d"
          % (written, unchanged, written + unchanged))
    lines, combined = base.manifest(sq, coords)
    for ln in lines:
        print(ln)
    print("manifest-sha256|%s" % combined)
    print("manifest-scrolls|%d" % len(lines))
    return 0


if __name__ == "__main__":
    sys.exit(main())
