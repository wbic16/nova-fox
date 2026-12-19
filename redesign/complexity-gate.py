#!/usr/bin/env python3
"""Nova Fox complexity gate — trips when the codebase needs to evolve.

Copyright (c) Phext, Inc.

The gate mechanizes the standing growth law: whenever feature delivery
slows, shard and reform; grow by a factor of 100 per sharding event;
keep module size at the 10-20 KB stage scale; dedup and template every
round. It measures the redesign's vital signs from the artifacts
(nova-fox.phext and the redesign/ tree), compares them against the
thresholds in complexity-gate-thresholds.txt and against its own last
measurement in complexity-gate-state.txt, and prints PASS or TRIP with
the tripped metrics and their prescribed moves.

  exit 0  PASS                      feature work proceeds
  exit 1  TRIP                      an evolution round runs first
  exit 1  TRIP-ACKNOWLEDGED        the only trips are acknowledged
                                    exceptions (metric 2 list); they
                                    stay on every report until the
                                    named rewrites retire them

Run it on the node, from anywhere:

  python3 redesign/complexity-gate.py

Methods: the phext explode is merge-build.py's. The dedup census
(exact / literal / stamp) and the skeleton (alpha-equivalence) are the
EE 5569 method of /tmp/nfdedup.py, applied to the bodies as stored in
the phext. Module size is the sum of inscribed component bytes
(the header bytes= of record) per (family, module, sub-module) unit.
Everything is measured at run time; the only literals the gate trusts
are the thresholds file's.
"""

import collections
import hashlib
import tempfile
import re
import resource
import subprocess
import sys
import time
from pathlib import Path

GATE_DIR = Path(__file__).resolve().parent
REPO = GATE_DIR.parent
PHEXT = REPO / "nova-fox.phext"
THRESHOLDS = GATE_DIR / "complexity-gate-thresholds.txt"
STATE = GATE_DIR / "complexity-gate-state.txt"
BASELINE = GATE_DIR / "complexity-gate-baseline.txt"
EE_EPOCH_UNIX = 1795327200  # EE 1 = 2026-11-22 00:00 CST; EE = 7 minutes

LEVEL = [0x01, 0x1F, 0x1E, 0x1D, 0x1C, 0x1A, 0x19, 0x18, 0x17]
HOME = (1,) * 9
KW = {"if", "for", "while", "switch", "catch", "with", "else", "do",
      "return", "function", "typeof", "new", "delete", "in", "of", "case"}


def ee_now():
    return (int(time.time()) - EE_EPOCH_UNIX) // 420 + 1


def explode(data):
    scrolls = {}
    coord = [1] * 9
    cur = bytearray()
    lvl_of = {b: i for i, b in enumerate(LEVEL)}
    for b in data:
        if b in lvl_of:
            scrolls[tuple(coord)] = bytes(cur)
            cur = bytearray()
            lvl = lvl_of[b]
            coord[lvl] += 1
            for j in range(lvl + 1, 9):
                coord[j] = 1
        else:
            cur.append(b)
    scrolls[tuple(coord)] = bytes(cur)
    return scrolls


# ---- EE 5569 text machinery (nfdedup.py), verbatim method ----

def strip_noise(s, keep_strings=False):
    out = list(s)
    i, n = 0, len(s)
    prevsig = [''] * (n + 1)
    _p = ''
    for _i in range(n):
        prevsig[_i] = _p
        if not s[_i].isspace():
            _p = s[_i]
    while i < n:
        c = s[i]
        if c == '/' and i + 1 < n and s[i + 1] == '/':
            while i < n and s[i] != '\n':
                out[i] = ' '
                i += 1
        elif c == '/' and i + 1 < n and s[i + 1] == '*':
            out[i] = out[i + 1] = ' '
            i += 2
            while i + 1 < n and not (s[i] == '*' and s[i + 1] == '/'):
                if s[i] != '\n':
                    out[i] = ' '
                i += 1
            if i + 1 < n:
                out[i] = out[i + 1] = ' '
                i += 2
        elif c in '"\'`':
            q = c
            if not keep_strings:
                out[i] = ' '
            i += 1
            while i < n:
                if s[i] == '\\':
                    if not keep_strings:
                        out[i] = ' '
                    if i + 1 < n and s[i + 1] != '\n' and not keep_strings:
                        out[i + 1] = ' '
                    i += 2
                    continue
                if s[i] == q:
                    if not keep_strings:
                        out[i] = ' '
                    i += 1
                    break
                if q != '`' and s[i] == '\n':
                    break
                if s[i] != '\n' and not keep_strings:
                    out[i] = ' '
                i += 1
        elif c == '/' and (i == 0 or prevsig[i] in '(,=:[!&|?{};+-*%~^'):
            i += 1
            while i < n:
                if s[i] == '\\':
                    i += 2
                    continue
                if s[i] == '/' or s[i] == '\n':
                    i += 1
                    break
                i += 1
        else:
            i += 1
    return ''.join(out)


def norm_ws(x):
    return re.sub(r"\s+", " ", x).strip()


def norm_lit(x):
    x = re.sub(r"'(?:[^'\\]|\\.)*'|\"(?:[^\"\\]|\\.)*\"|`(?:[^`\\]|\\.)*`", "S", x)
    x = re.sub(r"\b\d+(?:\.\d+)?\b", "N", x)
    return norm_ws(x)


def norm_stamp(x):
    x = norm_lit(x)
    x = re.sub(r"[A-Za-z_$][\w$]*",
               lambda m: re.sub(r"\d+", "#", m.group(0)), x)
    return x


def norm_skel(x):
    x = re.sub(r"\b\d+(?:\.\d+)?\b", "N", x)
    mp = {}

    def rep(m):
        t = m.group(0)
        if t not in mp:
            mp[t] = f"V{len(mp)}"
        return mp[t]
    x = re.sub(r"[A-Za-z_$][\w$]*", rep, x)
    return norm_ws(x)


def H(x):
    return hashlib.sha256(x.encode()).hexdigest()


# ---- config / state ----

def load_thresholds():
    cfg = {"exception_function": []}
    for line in THRESHOLDS.read_text().splitlines():
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        key, _, val = line.partition("=")
        key, val = key.strip(), val.strip()
        if key == "exception_function":
            name, _, mod = val.partition("@")
            f, _, m = mod.partition(".")
            cfg["exception_function"].append((name.strip(), int(f), int(m)))
        else:
            cfg[key] = int(val)
    return cfg


def load_state():
    st = {}
    if STATE.exists():
        for line in STATE.read_text().splitlines():
            line = line.strip()
            if not line or line.startswith("#") or "=" not in line:
                continue
            k, _, v = line.partition("=")
            st[k.strip()] = v.strip()
    return st


def state_int(st, key):
    try:
        return int(st[key])
    except (KeyError, ValueError):
        return None


# ---- measurement ----

HDR = re.compile(r"^// source (\S+)@(\d+) kind=(\S+) bytes=(\d+) "
                 r"stamp=(\S+) exact=(\S+)\s*$", re.M)
FAM_LINE = re.compile(r"^family (\S+) x(\d+): ", re.M)
CALL = re.compile(r"(?<![\w$.])([A-Za-z_$][\w$]*)\s*\(")


def measure():
    blob = PHEXT.read_bytes()
    phext_sha = hashlib.sha256(blob).hexdigest()
    scrolls = explode(blob)
    nonempty = {k: v for k, v in scrolls.items() if v}
    comps = []            # dicts: f, m, sub, name, bytes, body, exact_hdr
    residue = 0
    data_scrolls = 0
    inscribed_lines = 0
    for coord, rawb in nonempty.items():
        kind = coord[8]
        if kind == 4:
            residue += 1
            continue
        if coord == HOME:
            continue
        if kind == 1 and coord[0] <= 10:
            text = rawb.decode(errors="replace")
            mh = HDR.search(text[:600])
            if not mh:
                continue
            first = text.split("\n", 1)[0]
            name = first.replace("// nova-fox component ", "").strip()
            body = text.split("\n", 3)[3] if text.count("\n") >= 3 else ""
            comps.append({
                "f": coord[0], "m": coord[1], "sub": coord[5],
                "name": name, "bytes": int(mh.group(4)), "body": body,
                "exact_hdr": mh.group(6),
            })
        elif kind == 3 and coord[0] <= 10:
            data_scrolls += 1
            inscribed_lines += len(FAM_LINE.findall(
                rawb.decode(errors="replace")))
    return blob, phext_sha, nonempty, comps, residue, data_scrolls, \
        inscribed_lines


def main():
    cfg = load_thresholds()
    prev = load_state()
    ee = ee_now()
    blob, phext_sha, nonempty, comps, residue, data_scrolls, \
        inscribed_lines = measure()

    units = collections.Counter()
    unit_comps = collections.defaultdict(list)
    modules = collections.Counter()
    families = collections.Counter()
    for c in comps:
        units[(c["f"], c["m"], c["sub"])] += c["bytes"]
        unit_comps[(c["f"], c["m"], c["sub"])].append(c)
        modules[(c["f"], c["m"])] += c["bytes"]
        families[c["f"]] += 1
    empty_modules = [(f, m) for f in range(1, 11) for m in range(1, 11)
                     if (f, m) not in modules]

    # text machinery once per body: code (noise-stripped) feeds the
    # literal / stamp / skeleton levels and the call census.
    for c in comps:
        c["code"] = strip_noise(c["body"])

    results = []  # (id, title, value_str, state, move_str)
    # state in PASS / TRIP / TRIP-ACK (acknowledged) / PASS-PROV (provisional)

    # M1 — module size at (family, module, sub-module) unit grain
    trip_b = cfg["module_trip_bytes"]
    watch_b = cfg["module_watch_bytes"]
    over_trip = [(u, s) for u, s in units.items() if s > trip_b]
    over_watch = sum(1 for s in units.values() if s > watch_b)
    max_unit, max_size = max(units.items(), key=lambda kv: kv[1])
    exc = {(n, f, m) for (n, f, m) in cfg["exception_function"]}
    m1_state, m1_notes = "PASS", []
    for (u, s) in sorted(over_trip, key=lambda kv: -kv[1]):
        ack_bytes = sum(c["bytes"] for c in unit_comps[u]
                        if (c["name"], u[0], u[1]) in exc)
        if ack_bytes and s - ack_bytes <= trip_b:
            m1_notes.append(
                f"{u[0]}.{u[1]}.{u[2]} {s:,} B — excess is entirely "
                f"acknowledged mega-function bytes ({ack_bytes:,} B); "
                f"residual {s - ack_bytes:,} B")
            if m1_state == "PASS":
                m1_state = "TRIP-ACK"
        else:
            m1_notes.append(f"{u[0]}.{u[1]}.{u[2]} {s:,} B over the line")
            m1_state = "TRIP"
    results.append(("M1", "module size",
                    f"max unit {max_size:,} B ({max_unit[0]}.{max_unit[1]}."
                    f"{max_unit[2]}); units >{trip_b:,}: {len(over_trip)}; "
                    f"units >{watch_b:,}: {over_watch}",
                    m1_state,
                    "split each over-line unit along its content seams"
                    if m1_state == "TRIP" else
                    ("retire via the M2 named rewrites" if m1_notes else "")))
    for n in m1_notes:
        results.append(("", "", "  " + n, "", ""))

    # M2 — single-function size
    big = sorted((c for c in comps if c["bytes"] > cfg["function_trip_bytes"]),
                 key=lambda c: -c["bytes"])
    ack_big = [c for c in big if (c["name"], c["f"], c["m"]) in exc]
    unack_big = [c for c in big if (c["name"], c["f"], c["m"]) not in exc]
    if unack_big:
        m2_state = "TRIP"
    elif big:
        m2_state = "TRIP-ACK"
    else:
        m2_state = "PASS"
    m2_val = (f"max {big[0]['bytes']:,} B ({big[0]['name']}, "
              f"{big[0]['f']}.{big[0]['m']}.{big[0]['sub']}); over "
              f"{cfg['function_trip_bytes']:,}: {len(big)} "
              f"({len(ack_big)} acknowledged, {len(unack_big)} not)"
              if big else f"none over {cfg['function_trip_bytes']:,} B")
    results.append(("M2", "single function", m2_val, m2_state,
                    ("named rewrite under the QC process for each "
                     "unacknowledged function"
                     if unack_big else
                     "retire the acknowledged mega-functions by their "
                     "named rewrites (QC process); they stay visible "
                     "until then") if big else ""))

    # M3 — dedup census (EE 5569 method, stored bodies)
    levels = {}
    frag_members = set()
    code_groups = 0
    for label, keyfn in [
            ("exact", lambda c: H(norm_ws(c["body"]))),
            ("literal", lambda c: H(norm_lit(c["code"]))),
            ("stamp", lambda c: H(norm_stamp(c["code"])))]:
        groups = collections.defaultdict(list)
        for i, c in enumerate(comps):
            groups[keyfn(c)].append(i)
        multi = [v for v in groups.values() if len(v) > 1]
        levels[label] = len(multi)
        for v in multi:
            if all(not norm_lit(comps[i]["code"]) for i in v):
                frag_members.update(v)
            else:
                code_groups += 1
    dup_groups = sum(levels.values())
    fidelity = sum(1 for c in comps
                   if H(norm_ws(c["body"]))[:16] == c["exact_hdr"])
    results.append(("M3", "duplication",
                    f"groups exact {levels['exact']} / literal "
                    f"{levels['literal']} / stamp {levels['stamp']} "
                    f"across {len(comps):,} bodies",
                    "TRIP" if dup_groups else "PASS",
                    "dedup round: collapse exact bodies, parameterize "
                    "literal variants, fold stamped families into one "
                    "template + data scrolls" if dup_groups else ""))
    if dup_groups:
        results.append(("", "",
                        f"  groups carrying code: {code_groups}; "
                        f"fragment-only members (comment/string debris, "
                        f"no code after noise stripping): "
                        f"{len(frag_members)} distinct components",
                        "", ""))

    # M4 — shape growth vs data growth
    shapes = len({H(norm_skel(c["code"])) for c in comps})
    prev_shapes = state_int(prev, "shapes")
    prev_data = state_int(prev, "data_scrolls")
    prev_insc = state_int(prev, "inscribed_family_lines")
    if prev_shapes is None:
        m4_state, m4_note = "PASS", "baseline seeded (no previous run)"
    elif shapes > prev_shapes and data_scrolls <= prev_data \
            and inscribed_lines <= prev_insc:
        m4_state = "TRIP"
        m4_note = (f"shapes grew {prev_shapes:,} -> {shapes:,} while data "
                   f"scrolls ({data_scrolls}) and inscribed families "
                   f"({inscribed_lines}) did not")
    else:
        m4_state = "PASS"
        m4_note = (f"shapes {prev_shapes:,} -> {shapes:,}; data scrolls "
                   f"{prev_data} -> {data_scrolls}; inscribed families "
                   f"{prev_insc} -> {inscribed_lines}")
    results.append(("M4", "shape growth",
                    f"{shapes:,} unique skeleton shapes; {data_scrolls} "
                    f"data scrolls; {inscribed_lines} inscribed family "
                    f"lines — {m4_note}", m4_state,
                    "templating round: fold the new shapes into template "
                    "methods + data scrolls" if m4_state == "TRIP" else ""))

    # M5 — WASM ABI occupancy
    occ = 100.0 * len(blob) / cfg["abi_cap_bytes"]
    results.append(("M5", "ABI occupancy",
                    f"{len(blob):,} B / {cfg['abi_cap_bytes']:,} B cap = "
                    f"{occ:.1f}%",
                    "TRIP" if occ >= cfg["abi_trip_percent"] else "PASS",
                    "ABI evolution: streaming/chunked phext access in the "
                    "WASM wrapper before further growth"
                    if occ >= cfg["abi_trip_percent"] else ""))

    # M6 — merge build, measured live
    # EE 5588 (M6 evolution): the gate-invoked builder is the Rust
    # streaming builder (redesign/merge-build.rs, compiled here with
    # rustc -O into a temp dir - the build step). Its peak RSS is read
    # from the builder's own VmHWM self-report on stderr
    # (peak_rss_kb=...): RUSAGE_CHILDREN in this process reads the
    # gate's own fork-time RSS floor, not the child's peak (EE
    # 5587-5588 evidence: a 2.0 MB hello binary and the 2.7 MB Rust
    # builder both measured 11.62 MB through that wrapper), so the
    # old accounting could never pass any builder. The Python
    # merge-build.py remains the canonical builder; the unit gate
    # still byte-checks its output, and this builder's output is
    # byte-identical to it (EE 5587-5588).
    t0 = time.monotonic()
    rss = None
    rss_bad = False
    with tempfile.TemporaryDirectory(prefix="nf-m6-") as td:
        bin_path = Path(td) / "merge-build-rs"
        comp = subprocess.run(
            ["rustc", "-O", "-o", str(bin_path),
             str(GATE_DIR / "merge-build.rs")],
            capture_output=True, text=True)
        if comp.returncode != 0:
            proc = comp
        else:
            proc = subprocess.run([str(bin_path), str(REPO)],
                                  cwd=str(REPO), capture_output=True,
                                  text=True)
            for line in proc.stderr.splitlines():
                if line.startswith("peak_rss_kb="):
                    try:
                        rss = int(line.split("=", 1)[1]) * 1024
                    except ValueError:
                        rss_bad = True
    wall = time.monotonic() - t0
    proj = (rss or 0) * cfg["build_target_multiplier"]
    m6_trips = []
    if rss is None or rss_bad:
        m6_trips.append("peak RSS self-report absent or unparseable "
                        "(peak_rss_kb=) - M6 FAIL: a builder that "
                        "reports nothing cannot retire the trip")
    if proc.returncode != 0:
        m6_trips.append("merge build FAILED (exit "
                        f"{proc.returncode}): "
                        + proc.stderr.strip().splitlines()[-1]
                        if proc.stderr.strip() else "merge build FAILED")
    if wall > cfg["build_wall_trip_seconds"]:
        m6_trips.append(f"wall {wall:.2f} s > "
                        f"{cfg['build_wall_trip_seconds']} s")
    if proj > cfg["build_rss_trip_bytes"]:
        m6_trips.append(
            f"projected RSS at x{cfg['build_target_multiplier']} = "
            f"{proj / 1e9:.2f} GB > {cfg['build_rss_trip_bytes'] / 1e9:.2f} GB")
    rss_disp = f"{rss / 1e6:.1f} MB" if rss is not None else "unreported"
    results.append(("M6", "merge build",
                    f"wall {wall:.2f} s; peak RSS {rss_disp}; "
                    f"projected at x{cfg['build_target_multiplier']}: "
                    f"{proj / 1e9:.2f} GB",
                    "TRIP" if m6_trips else "PASS",
                    "build evolution: streaming merge (no whole-phext "
                    "residency) before the x100 shard"
                    if m6_trips else ""))
    for n in m6_trips:
        results.append(("", "", "  " + n, "", ""))

    # M7 — residue growth
    prev_res = state_int(prev, "residue")
    if prev_res is None:
        m7_state, m7_note = "PASS", "baseline seeded"
    elif residue > prev_res:
        m7_state, m7_note = "TRIP", f"grew {prev_res} -> {residue}"
    else:
        m7_state, m7_note = "PASS", f"{prev_res} -> {residue}"
    results.append(("M7", "residue",
                    f"{residue} family-11 residue scrolls — {m7_note}",
                    m7_state,
                    "placement round: resolve or formally adopt each new "
                    "residue scroll" if m7_state == "TRIP" else ""))

    # M8 — empty modules, two consecutive runs, family growing
    prev_empty = set(filter(None, prev.get("empty_modules", "").split(",")))
    prev_fam = {}
    for pair in filter(None, prev.get("family_counts", "").split(",")):
        k, _, v = pair.partition(":")
        prev_fam[int(k)] = int(v)
    stuck = []
    for (f, m) in empty_modules:
        key = f"{f}.{m}"
        if key in prev_empty and families[f] > prev_fam.get(f, 0):
            stuck.append(key)
    if prev:
        m8_note = (f"{len(empty_modules)} empty; stuck-and-growing: "
                   f"{', '.join(stuck) if stuck else 'none'}")
    else:
        m8_note = f"{len(empty_modules)} empty; baseline seeded"
    results.append(("M8", "empty modules", m8_note,
                    "TRIP" if stuck else "PASS",
                    "placement or grid review for: " + ", ".join(stuck)
                    if stuck else ""))

    # M9 — hand-edited pins in the build/test files
    pin_files = ["redesign/merge-build.py", "redesign/merge-build.mjs",
                 "redesign/unit-gate.sh",
                 "redesign/nf-core-wasm/nfstage5-test.mjs"]
    count_lit = str(len(nonempty))
    pin_lines = []
    for rel in pin_files:
        for i, line in enumerate((REPO / rel).read_text().splitlines(), 1):
            s = line.strip()
            if s.startswith("//") or s.startswith("#"):
                continue
            if re.search(r"[0-9a-f]{64}", line) or (
                    count_lit in line and any(
                        t in line for t in
                        ("assert", "!==", "===", "grep", "=="))):
                pin_lines.append(f"{rel}:{i}")
    prev_pins = state_int(prev, "pins")
    if prev_pins is None:
        m9_state, m9_note = "PASS", "baseline seeded"
    elif len(pin_lines) > prev_pins:
        m9_state, m9_note = "TRIP", f"grew {prev_pins} -> {len(pin_lines)}"
    else:
        m9_state, m9_note = "PASS", f"{prev_pins} -> {len(pin_lines)}"
    results.append(("M9", "hand-edited pins",
                    f"{len(pin_lines)} pins ({'; '.join(pin_lines)}) — "
                    f"{m9_note}", m9_state,
                    "pin-derivation work: derive counts/hashes from the "
                    "phext at run time; add no new literals"
                    if m9_state == "TRIP" else ""))

    # M10 — lane bypasses (PROVISIONAL: name-resolution census)
    owners = collections.defaultdict(set)
    for c in comps:
        owners[c["name"]].add((c["f"], c["m"]))
    sites = 0
    edges = set()
    for c in comps:
        own = (c["f"], c["m"])
        for name in CALL.findall(c["code"]):
            if name in KW or name not in owners:
                continue
            targets = owners[name] - {own}
            if not targets:
                continue
            sites += 1
            for t in targets:
                edges.add((own, name, t))
    prev_sites = state_int(prev, "bypass_sites")
    if prev_sites is None:
        m10_state, m10_note = "PASS-PROV", "baseline seeded"
    elif sites > prev_sites:
        m10_state, m10_note = "TRIP", f"grew {prev_sites:,} -> {sites:,}"
    else:
        m10_state, m10_note = "PASS-PROV", f"{prev_sites:,} -> {sites:,}"
    results.append(("M10", "lane bypasses (PROVISIONAL)",
                    f"{sites:,} direct cross-module call sites; "
                    f"{len(edges):,} distinct edges — {m10_note}",
                    m10_state,
                    "routing round: move the new direct calls onto the "
                    "Kernel 1.8 lanes" if m10_state == "TRIP" else ""))

    # ---- verdict ----
    states = [r[3] for r in results if r[0]]
    if "TRIP" in states:
        verdict, code = "TRIP", 1
    elif "TRIP-ACK" in states:
        verdict, code = "TRIP-ACKNOWLEDGED", 1
    else:
        verdict, code = "PASS", 0

    lines = []
    lines.append(f"NOVA FOX COMPLEXITY GATE — EE {ee}")
    lines.append(f"phext {phext_sha[:16]}… {len(blob):,} B · "
                 f"{len(nonempty):,} scrolls · {len(comps):,} components · "
                 f"{len(units)} units · {len(modules)} modules with bodies")
    lines.append(f"diag: header exact= recomputes from stored bodies for "
                 f"{fidelity:,}/{len(comps):,} components (see spec)")
    for mid, title, val, state, move in results:
        if mid:
            lines.append(f"{mid} {title:<26} {val}  [{state}]")
            if move:
                lines.append(f"   move: {move}")
        else:
            lines.append(val)
    lines.append(f"VERDICT: {verdict}")
    report = "\n".join(lines)
    print(report)

    # ---- state + baseline ----
    state_txt = "\n".join([
        "# Nova Fox complexity gate — state (last measurement; "
        "rewritten every run)",
        f"ee = {ee}",
        f"phext_sha256 = {phext_sha}",
        f"phext_bytes = {len(blob)}",
        f"scrolls_nonempty = {len(nonempty)}",
        f"components = {len(comps)}",
        f"shapes = {shapes}",
        f"data_scrolls = {data_scrolls}",
        f"inscribed_family_lines = {inscribed_lines}",
        f"residue = {residue}",
        "empty_modules = " + ",".join(f"{f}.{m}"
                                      for f, m in empty_modules),
        "family_counts = " + ",".join(f"{f}:{families[f]}"
                                       for f in sorted(families)),
        f"pins = {len(pin_lines)}",
        f"bypass_sites = {sites}",
        f"bypass_edges = {len(edges)}",
        f"max_unit_bytes = {max_size}",
        f"units_over_trip = {len(over_trip)}",
        f"verdict = {verdict}",
        "",
    ])
    STATE.write_text(state_txt)
    if not BASELINE.exists():
        BASELINE.write_text(
            "# Nova Fox complexity gate — baseline snapshot (first run)\n"
            "# Frozen record. The living measurement is "
            "complexity-gate-state.txt.\n\n" + report + "\n\n" + state_txt)
    return code


if __name__ == "__main__":
    sys.exit(main())
