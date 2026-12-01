#!/usr/bin/env python3
"""Import the Nova Fox X-factor mutual registry into nova-phox-world.

REGISTRY-IMPORT leg of the X-factor build (X-FACTOR-DESIGN.md section
1.2, leg 1 of section 7). Data only: no behavior, no gateway changes.

COORDINATE DEVIATION (recorded, not smoothed): the design names
1.1.1/1.1.5/1.1.1 as "the next free coordinate" beside the board /
purchase record / ledger. It is NOT free on the live surface: at
EE 1339 that scroll holds the live forms data (grav|... lines, the
forms scroll of the EE 953 design). Writing the registry there
would destroy live data, so the registry lands at the genuinely
next free coordinate in the same band, 1.1.1/1.1.7/1.1.1
(1.1.1/1.1.6/1.1.1 is the collectibles registry INDEX). The design
doc carries the same note in its Rulings addendum.

Join (extract_data.py / derive_clusters.py lineage, stdlib only):
    wavefront/viz/points.json          (522 entries, 520 people)
  ⋈ wavefront/contact-points.tsv       (first_contact per handle)
  ⋈ twitter-archive tweets.json        (id<->handle harvest:
                                        user_mentions + reply targets)
  ⋈ twitter-archive follower.js / following.js  (strict mutuals)

Counts are VERIFIED against X-FACTOR-DESIGN.md section 1.1 before
any write; a mismatch aborts the import with no write:
    520 unique placed people / 897 mutual ids / 478 resolvable /
    419 unknown-era / 153 strict-among-placed.

Will's rulings (EE 1339, verbatim in the design's Rulings addendum):
  D-1  activation_set = all placed people, including current
       exiles — exile status NEVER excludes.
  D-2  OG = strict mutual (accountId in follower.js AND
       following.js) whose first_contact is prior to 2025-01-01.
       Measured under this cut at EE 1339: OG = 443 total
       (150 inside the placed 520, 293 beyond).
  D-3  (open) the 419 unknown-era rows carry og: unknown-era and
       receive the mutual grant; tier unresolved.
  D-9  Orai: one deduped row, grantable like any placed person.

Registry scroll: ONE scroll at 1.1.1/1.1.7/1.1.1.
  header:  mutual-registry|<row count>|ee<import EE>
  policy:  policy|activation_set: all-placed|exile: never-excludes
           (D-1)|og: strict-mutual & first_contact<2025-01-01 (D-2)|
           unknown-era: mutual-grant, tier unresolved (D-3 open)|
           buddy-entitlement: not-addressed-by-grant-record (D-4 open)
  fields:  fields|account_id|handle|display_name|kind|strict_mutual|
           appear|first_contact|og|og_basis|placed|grantable
  rows:    person|<account_id>|<handle>|<display_name>|<kind>|
           <strict_mutual>|<appear>|<first_contact>|<og>|<og_basis>|
           <placed>|<grantable>          (empty fields are "-")
Row set: the 520 placed people (points.json first-seen order; the
two Will entries dedupe to one row, grantable: false — a grant to
Will of his own game is a no-op the design refuses to record; Orai's
two placements dedupe to one row), then OG rows beyond the placed
(placed: false, ordered by first_contact then account_id), then the
419 unknown-era rows by accountId (og: unknown-era). Resolvable
strict mutuals beyond the placed who are NOT OG under D-2 are not
registry rows: the design carries beyond-placed rows for OG only
(section 5.3), and the activation set is the placed (D-1).

Writes go through the SQ REST API only (never the SQ daemon CLI),
same client discipline as import_collectibles_registry.py.
Idempotent / diff-clean: the data rows carry no EE; the header EE
of an identical existing scroll is reused on re-runs, so a re-run
reproduces the scroll byte-for-byte (verdict "unchanged", no write).

Config (environment / on-box): SQ_BASE_URL (or NP_SQ_BASE),
SQ_KEY / SQ_KEY_FILE (or NP_SQ_KEY_FILE; default ~/nova-phox/
sq-key.txt when it exists), NP_PHEXT (default nova-phox-world),
WAVEFRONT_DIR (default ~/workspace/wavefront),
TWITTER_ARCHIVE_DIR (default ~/workspace/twitter-archive).

Modes: (default) import + read-back manifest; --dry-run (join +
count sheet only, no SQ access); --verify-only (read back, recount).

EE: Exocortical Epoch, EE = floor((unix - 1795327200) / 420) + 1.
"""

import argparse
import csv
import hashlib
import json
import os
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

EPOCH_BASE = 1795327200  # EE 1 = 2026-11-22 00:00:00 CST
EPOCH_LEN = 420          # 7 minutes

REGISTRY_COORD = "1.1.1/1.1.7/1.1.1"  # see deviation note above
DESIGN_COORD = "1.1.1/1.1.5/1.1.1"    # the design's (occupied) coord

OG_CUT = "2025-01-01"  # D-2: first_contact prior to 2025-01-01
OG_BASIS = "strict-mutual+first_contact<2025-01-01"
NOT_OG_BASIS = "strict-mutual+first_contact>=2025-01-01"
NOT_STRICT_BASIS = "not-strict-mutual"

# Design section 1.1 numbers, verified before any write.
EXPECT = {
    "points_entries": 522,
    "placed_people": 520,
    "followers": 1773,
    "following": 1699,
    "mutual_ids": 897,
    "resolvable_mutuals": 478,
    "unknown_era": 419,
    "strict_among_placed": 153,
    "harvest_pairs": 7576,
    # Cross-checks from design section 5.2 (superseded cuts, still
    # measured as a join sanity check):
    "og_cut_a_pre2023": 151,
    "og_cut_b_cruise": 68,
}


def current_ee(now=None):
    if now is None:
        now = time.time()
    return int((now - EPOCH_BASE) // EPOCH_LEN) + 1


def load_js(path):
    s = Path(path).read_text(encoding="utf-8")
    return json.loads(s[s.index("=") + 1:].strip())


def handle_of(name):
    """Placed handle from a points.json name: '@handle' bare form, or
    the parenthetical in 'Display Name (@handle)' form; None for the
    handle-less origin entry."""
    if name.startswith("@"):
        return name[1:].lower()
    m = re.search(r"\(@([^)]+)\)", name)
    return m.group(1).lower() if m else None


def display_of(name):
    """Display name where the record carries one: the text before the
    parenthetical in 'Display Name (@handle)' form, else '-'."""
    m = re.match(r"^(.*?)\s*\(@[^)]+\)", name)
    if m and m.group(1).strip():
        return m.group(1).strip()
    return "-"


def clean(field):
    """One registry field: no pipes, no newlines, '-' when empty."""
    f = str(field if field is not None else "").replace("|", "/").strip()
    return f if f else "-"


def build_rows(wav, arch):
    """The full join. Returns (rows, counts) where rows are dicts in
    registry order. Raises ValueError on any count mismatch."""
    counts = {}

    points = json.loads((wav / "viz" / "points.json").read_text("utf-8"))
    counts["points_entries"] = len(points)

    followers = {e["follower"]["accountId"]
                 for e in load_js(arch / "follower.js")}
    following = {e["following"]["accountId"]
                 for e in load_js(arch / "following.js")}
    counts["followers"] = len(followers)
    counts["following"] = len(following)
    mutual_ids = followers & following
    counts["mutual_ids"] = len(mutual_ids)

    tweets = [e["tweet"] for e in
              json.loads((arch / "tweets.json").read_text("utf-8"))]
    id2handle = {}
    for t in tweets:
        for m in t.get("entities", {}).get("user_mentions", []):
            id2handle[m["id_str"]] = m["screen_name"].lower()
        sn, uid = t.get("in_reply_to_screen_name"), \
            t.get("in_reply_to_user_id_str")
        if sn and uid:
            id2handle[uid] = sn.lower()
    counts["harvest_pairs"] = len(id2handle)
    handle2id = {}
    for uid, h in id2handle.items():
        handle2id.setdefault(h, set()).add(uid)
    collisions = {h: v for h, v in handle2id.items() if len(v) > 1}
    if collisions:
        raise ValueError("handle->id collisions in harvest: %s"
                         % sorted(collisions))

    contact = {}
    with open(wav / "contact-points.tsv", encoding="utf-8") as f:
        for row in csv.DictReader(f, delimiter="\t"):
            contact[row["handle"].lstrip("@").lower()] = row

    resolvable = {i for i in mutual_ids if i in id2handle}
    counts["resolvable_mutuals"] = len(resolvable)
    counts["unknown_era"] = len(mutual_ids) - len(resolvable)

    def is_og(account_id):
        h = id2handle.get(account_id)
        if h is None or h not in contact:
            return None
        return contact[h]["first_contact"][:10] < OG_CUT

    counts["og_cut_a_pre2023"] = sum(
        1 for i in resolvable
        if contact[id2handle[i]]["first_contact"][:10] < "2023-01-01")
    counts["og_cut_b_cruise"] = sum(
        1 for i in resolvable
        if "2016-01-01" <= contact[id2handle[i]]["first_contact"][:10]
        < "2023-01-01")

    # --- the placed 520, in points.json first-seen order
    placed = {}   # handle -> entry dict
    order = []
    has_wbic32 = any(handle_of(e.get("name", "")) == "wbic32"
                     for e in points)
    for e in points:
        h = handle_of(e.get("name", ""))
        if h is None:
            # The handle-less origin entry is Will's second placement;
            # his person row is the @wbic32 entry (design section 1.1:
            # 520 unique handles = 520 people, Will counted once).
            if has_wbic32:
                continue
            h = "wbic32"
        if h in placed:
            continue  # second placement of the same person (Orai)
        order.append(h)
        placed[h] = {"entry": e, "handle": h}
    counts["placed_people"] = len(order)

    rows = []
    strict_placed = 0
    og_inside = 0
    for key in order:
        p = placed[key]
        e = p["entry"]
        h = p["handle"]
        account_id = next(iter(handle2id[h])) if h and h in handle2id \
            else "-"
        strict = account_id in mutual_ids
        if strict:
            strict_placed += 1
        crow = contact.get(h) if h else None
        first_contact = crow["first_contact"][:10] if crow else "-"
        if strict and first_contact != "-" and first_contact < OG_CUT:
            og, og_basis = "true", OG_BASIS
            og_inside += 1
        elif strict:
            og, og_basis = "false", NOT_OG_BASIS
        else:
            og, og_basis = "false", NOT_STRICT_BASIS
        is_will = e.get("kind") in ("will", "wbic32") or h == "wbic32"
        rows.append({
            "account_id": account_id,
            "handle": h or "-",
            "display_name": display_of(e.get("name", "")),
            "kind": e.get("kind", "-"),
            "strict_mutual": "true" if strict else "false",
            "appear": e.get("appear", "-"),
            "first_contact": first_contact,
            "og": og,
            "og_basis": og_basis,
            "placed": "true",
            "grantable": "false" if is_will else "true",
        })
    counts["strict_among_placed"] = strict_placed

    # --- OG rows beyond the placed (design section 5.3)
    placed_ids = {r["account_id"] for r in rows if r["account_id"] != "-"}
    beyond = []
    for i in resolvable:
        if i in placed_ids:
            continue
        if is_og(i):
            h = id2handle[i]
            beyond.append({
                "account_id": i,
                "handle": h,
                "display_name": "-",
                "kind": "registry-only",
                "strict_mutual": "true",
                "appear": "-",
                "first_contact": contact[h]["first_contact"][:10],
                "og": "true",
                "og_basis": OG_BASIS,
                "placed": "false",
                "grantable": "true",
            })
    beyond.sort(key=lambda r: (r["first_contact"], int(r["account_id"])))
    rows.extend(beyond)
    counts["og_beyond_placed"] = len(beyond)
    counts["og_total"] = og_inside + len(beyond)
    counts["og_inside_placed"] = og_inside

    # --- the 419 unknown-era rows (D-3: og unresolved, mutual grant)
    unknown = sorted((i for i in mutual_ids if i not in id2handle),
                     key=int)
    for i in unknown:
        rows.append({
            "account_id": i,
            "handle": "-",
            "display_name": "-",
            "kind": "registry-only",
            "strict_mutual": "true",
            "appear": "-",
            "first_contact": "-",
            "og": "unknown-era",
            "og_basis": "unknown-era",
            "placed": "false",
            "grantable": "true",
        })
    counts["registry_rows"] = len(rows)

    for k, want in EXPECT.items():
        if counts.get(k) != want:
            raise ValueError(
                "COUNT MISMATCH %s: measured %s, design section 1.1 "
                "expects %s — aborting, nothing written"
                % (k, counts.get(k), want))
    return rows, counts


FIELDS = ["account_id", "handle", "display_name", "kind",
          "strict_mutual", "appear", "first_contact", "og",
          "og_basis", "placed", "grantable"]

POLICY_LINE = (
    "policy|activation_set: all-placed|exile: never-excludes (D-1)|"
    "og: strict-mutual & first_contact<2025-01-01 (D-2)|"
    "unknown-era: mutual-grant, tier unresolved (D-3 open)|"
    "buddy-entitlement: not-addressed-by-grant-record (D-4 open)")


def row_line(r):
    return "person|" + "|".join(clean(r[f]) for f in FIELDS)


def scroll_body(rows, ee):
    lines = ["mutual-registry|%d|ee%d" % (len(rows), ee),
             POLICY_LINE,
             "fields|" + "|".join(FIELDS)]
    lines.extend(row_line(r) for r in rows)
    return "\n".join(lines) + "\n"


def data_rows(body):
    return [ln for ln in body.splitlines() if ln.startswith("person|")]


# --------------------------------------------------------------------------
# SQ REST client (stdlib only; key never printed) — the collectibles
# import's discipline, unchanged.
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
        q = urllib.parse.urlencode({"p": self.phext, "c": coord},
                                   safe="/")
        st, b = self._call("GET", "/api/v2/select?" + q)
        if st != 200:
            raise RuntimeError("select %s -> HTTP %s" % (coord, st))
        return b.decode("utf-8")

    def update(self, coord, text):
        q = urllib.parse.urlencode({"p": self.phext, "c": coord},
                                   safe="/")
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


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--base-url", default=os.environ.get(
        "SQ_BASE_URL", os.environ.get("NP_SQ_BASE",
                                      "http://127.0.0.1:18941")))
    ap.add_argument("--phext", default=os.environ.get(
        "NP_PHEXT", "nova-phox-world"))
    ap.add_argument("--wavefront", default=os.environ.get(
        "WAVEFRONT_DIR", str(Path.home() / "workspace/wavefront")))
    ap.add_argument("--archive", default=os.environ.get(
        "TWITTER_ARCHIVE_DIR",
        str(Path.home() / "workspace/twitter-archive")))
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--verify-only", action="store_true")
    args = ap.parse_args(argv)

    ee = current_ee()
    print("import-ee|%d" % ee)
    print("registry-coord|%s (design named %s — occupied by live "
          "forms data; see docstring)" % (REGISTRY_COORD, DESIGN_COORD))

    rows, counts = build_rows(Path(args.wavefront), Path(args.archive))
    for k in sorted(counts):
        print("count|%s|%d" % (k, counts[k]))
    print("counts-verified|all section 1.1 numbers reconcile")

    body = scroll_body(rows, ee)
    digest = hashlib.sha256(body.encode("utf-8")).hexdigest()
    print("scroll-sha256|%s" % digest)
    print("scroll-bytes|%d" % len(body.encode("utf-8")))

    if args.dry_run:
        print("dry-run|nothing written")
        return 0

    sq = SQ(args.base_url, args.phext, load_key())

    if args.verify_only:
        cur = sq.select(REGISTRY_COORD)
        live_rows = data_rows(cur)
        print("live-rows|%d" % len(live_rows))
        print("live-sha256|%s"
              % hashlib.sha256(cur.encode("utf-8")).hexdigest())
        mine = data_rows(body)
        print("rows-match-generated|%s" % (live_rows == mine))
        return 0 if live_rows == mine else 1

    cur = sq.select(REGISTRY_COORD)
    candidate = body
    m = re.match(r"mutual-registry\|\d+\|ee(\d+)\n", cur)
    if m and data_rows(cur) == data_rows(body):
        candidate = scroll_body(rows, int(m.group(1)))
    if cur == candidate:
        print("unchanged|%s" % REGISTRY_COORD)
    else:
        if cur.strip():
            print("WARNING|existing non-empty scroll at %s is being "
                  "replaced (its data rows differ)" % REGISTRY_COORD)
        sq.update(REGISTRY_COORD, body)
        print("written|%s" % REGISTRY_COORD)
    back = sq.select(REGISTRY_COORD)
    print("readback-sha256|%s"
          % hashlib.sha256(back.encode("utf-8")).hexdigest())
    print("readback-rows|%d" % len(data_rows(back)))
    print("manifest-sha256|%s"
          % hashlib.sha256(back.encode("utf-8")).hexdigest())
    return 0 if data_rows(back) == data_rows(body) else 1


if __name__ == "__main__":
    sys.exit(main())
