#!/usr/bin/env python3
"""Nova Fox telemetry rollup (EE 1655) — the zero-inference watcher.

Reads nova-phox-telemetry.phext (fetched from awsbox via the hub),
groups event lines by build EE, runs the five detectors of
TELEMETRY-DESIGN §3, and writes telemetry-digest.md beside this
script. The digest is a VIEW: the phext is the record of truth, and
every flag here is a CANDIDATE — never a finding — until a
non-producer replay-verifies it in the medium (the standing rule
for machine-reported defects).

Usage: telemetry_rollup.py [--file PATH] [--ee EE]
  --file  parse this phext file instead of fetching from awsbox
  --ee    stamp the digest with this EE (default: computed clock)
"""
import math
import os
import statistics
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
DIGEST = os.path.join(HERE, "telemetry-digest.md")
CACHE = os.path.join(HERE, "telemetry-cache", "nova-phox-telemetry.phext")
sys.path.insert(0, os.path.expanduser("~/workspace/phext"))
from parse_phext import parse  # estate dead-reckoning parser

SSH = ["ssh", "-i", os.path.expanduser("~/.ssh/id_ed25519"),
       "-o", "IdentitiesOnly=yes",
       "-o", "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p",
       "wbic16@100.88.154.1"]
SCP = ["scp", "-q", "-i", os.path.expanduser("~/.ssh/id_ed25519"),
       "-o", "IdentitiesOnly=yes",
       "-o", "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p"]


def current_ee():
    return math.floor((time.time() - 1795327200) / 420) + 1


def fetch():
    os.makedirs(os.path.dirname(CACHE), exist_ok=True)
    subprocess.run(SSH + ["scp -q -o BatchMode=yes "
                          "wbic16@100.78.221.38:~/nova-phox/data/nova-phox-telemetry.phext "
                          "/tmp/nova-phox-telemetry.phext"], check=True)
    subprocess.run(SCP + ["wbic16@100.88.154.1:/tmp/nova-phox-telemetry.phext", CACHE],
                   check=True)
    return CACHE


def parse_event(line):
    ev = {}
    for tok in line.split(" "):
        k, _, v = tok.partition("=")
        ev[k] = v
    return ev


def fnum(ev, key, default=0.0):
    try:
        return float(ev.get(key, default))
    except ValueError:
        return default


def load_builds(path):
    """{build_ee: {"scrolls": n, "events": [ev...], "sessions": {sid: [ev...]}}}"""
    builds = {}
    for _coord, text in parse(path):
        lines = [ln for ln in text.splitlines() if ln.strip()]
        if not lines or not lines[0].startswith("batch ee="):
            continue
        hdr = parse_event(lines[0])
        try:
            ee = int(hdr.get("ee", "0"))
        except ValueError:
            continue
        b = builds.setdefault(ee, {"scrolls": 0, "events": [], "sessions": {}})
        b["scrolls"] += 1
        for ln in lines[1:]:
            if not ln.startswith("v=1 "):
                continue
            ev = parse_event(ln)
            b["events"].append(ev)
            b["sessions"].setdefault(ev.get("sid", "?"), []).append(ev)
    return builds


def detect(ee, b, prev):
    """The five detectors. Returns candidate dicts in stable order."""
    out = []
    events = b["events"]
    # 1. ENTITY-ANOMALY — any anomaly event at all.
    anomalies = [e for e in events if e.get("k") == "anomaly"]
    if anomalies:
        a = anomalies[0]
        out.append({
            "kind": "ENTITY-ANOMALY",
            "evidence": "%d anomaly event(s); first: etype=%s kind=%s id=%s realm=%s at (%s, %s, %s), path=%s"
                        % (len(anomalies), a.get("etype"), a.get("kind"), a.get("id"),
                           a.get("realm"), a.get("x"), a.get("y"), a.get("z"), a.get("path")),
        })
    # 2. DEATH-CLUSTER — >=3 deaths in one 12-cell grid cell, >=2 sessions
    # (D-TEL-3 as corrected at EE 1657: the Beat 1 lethal ground is a
    # line at z=23.7 spanning x 38-49; 6 cells split one hazard in two).
    cells = {}
    for e in events:
        if e.get("k") != "death":
            continue
        cell = (e.get("realm"), math.floor(fnum(e, "x") / 12),
                math.floor(fnum(e, "z") / 12))
        cells.setdefault(cell, []).append(e)
    for cell in sorted(cells, key=lambda c: -len(cells[c])):
        ds = cells[cell]
        sids = {e.get("sid") for e in ds}
        if len(ds) >= 3 and len(sids) >= 2:
            spots = sorted({(e.get("x"), e.get("y"), e.get("z")) for e in ds})
            causes = sorted({e.get("cause") for e in ds})
            out.append({
                "kind": "DEATH-CLUSTER",
                "evidence": "%d deaths in realm=%s grid cell (%d, %d) across %d sessions; spots %s; causes %s"
                            % (len(ds), cell[0], cell[1], cell[2], len(sids),
                               ", ".join("(%s, %s, %s)" % s for s in spots[:4]),
                               ", ".join(str(c) for c in causes)),
            })
            break
    # 3. ERROR-SPIKE — errors/session > 2x previous build's AND >= 5 errors.
    errs = sum(1 for e in events if e.get("k") == "error")
    nsess = max(1, len(b["sessions"]))
    if prev is not None:
        perrs = sum(1 for e in prev["events"] if e.get("k") == "error")
        pnsess = max(1, len(prev["sessions"]))
        if errs >= 5 and (errs / nsess) > 2 * (perrs / pnsess):
            out.append({
                "kind": "ERROR-SPIKE",
                "evidence": "%d errors across %d sessions (%.2f/session) vs previous build's %d across %d (%.2f/session)"
                            % (errs, nsess, errs / nsess, perrs, pnsess, perrs / pnsess),
            })
    # 4. PORTAL-NO-ARRIVE — >=3 tunes in a session with no cross within 120 s.
    stuck = 0
    for sid, evs in b["sessions"].items():
        tunes = [e for e in evs if e.get("k") == "tune"]
        crosses = [fnum(e, "t") for e in evs if e.get("k") == "cross"]
        for tn in tunes:
            t = fnum(tn, "t")
            if not any(0 <= c - t <= 120000 for c in crosses):
                stuck += 1
    if stuck >= 3:
        out.append({
            "kind": "PORTAL-NO-ARRIVE",
            "evidence": "%d tune event(s) with no crossing from the same session within 120 s" % stuck,
        })
    # 5. FPS-COLLAPSE — realm with >=3 perf windows and median p50 < 30.
    per_realm = {}
    for e in events:
        if e.get("k") == "perf":
            per_realm.setdefault(e.get("realm"), []).append(fnum(e, "p50"))
    for realm in sorted(per_realm):
        p50s = per_realm[realm]
        if len(p50s) >= 3 and statistics.median(p50s) < 30:
            out.append({
                "kind": "FPS-COLLAPSE",
                "evidence": "realm=%s: %d perf windows, median p50 fps %.1f (< 30)"
                            % (realm, len(p50s), statistics.median(p50s)),
            })
    return out


def main():
    args = sys.argv[1:]
    path = CACHE
    ee_stamp = current_ee()
    if "--file" in args:
        path = args[args.index("--file") + 1]
    else:
        path = fetch()
    if "--ee" in args:
        ee_stamp = int(args[args.index("--ee") + 1])
    builds = load_builds(path)
    lines = []
    lines.append("# Telemetry digest — CANDIDATE flags only")
    lines.append("")
    lines.append("Rollup run at EE %d (computed clock) over nova-phox-telemetry.phext: "
                 "%d build(s), %d batch scroll(s). A flag here is a CANDIDATE, never a "
                 "finding, until replay-verified by a non-producer in the medium."
                 % (ee_stamp, len(builds), sum(b["scrolls"] for b in builds.values())))
    lines.append("")
    prev = None
    for ee in sorted(builds):
        b = builds[ee]
        kinds = {}
        for e in b["events"]:
            kinds[e.get("k", "?")] = kinds.get(e.get("k", "?"), 0) + 1
        lines.append("## Build EE %d — %d scroll(s), %d session(s), %d event(s)"
                     % (ee, b["scrolls"], len(b["sessions"]), len(b["events"])))
        lines.append("Kinds: " + ", ".join("%s=%d" % (k, kinds[k]) for k in sorted(kinds)))
        lines.append("")
        cands = detect(ee, b, prev)
        if not cands:
            lines.append("No candidates.")
            lines.append("")
        for i, c in enumerate(cands, 1):
            lines.append("### CAND-TEL-%d-%d — %s" % (ee, i, c["kind"]))
            lines.append("Evidence: " + c["evidence"])
            lines.append("Status: CANDIDATE — not a finding until replay-verified "
                         "by a non-producer.")
            lines.append("")
        prev = b
    with open(DIGEST, "w", encoding="utf-8") as f:
        f.write("\n".join(lines))
    print("digest written: %s (%d builds)" % (DIGEST, len(builds)))
    for ln in lines:
        if ln.startswith("### "):
            print("  " + ln)


if __name__ == "__main__":
    main()
