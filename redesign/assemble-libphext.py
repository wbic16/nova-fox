#!/usr/bin/env python3
"""Nova Fox F1 step 4 assembler, libphext edition (redesign/assemble-libphext.py, EE 7106).

Identical to redesign/assemble.py except the phext walk: scroll
enumeration and body extraction use libphext through the SQ REST API
instead of a hand-copied delimiter table (finding F6). The original
docstring of assemble.py follows.

---
Nova Fox F1 step 4 assembler (redesign/assemble.py, EE 5788).

The pinned assembly step of the F1 cutover (step 4 of the EE 5739
brief): assembles the phext's component bodies into their host
structure -- the 27 loadable module files of builds/demo369, plus one
whole file (nova-fox-assembled.js, the modules concatenated in
source-band order) that parses whole under node --check. Data scrolls
ride as data inside the component set (F2 __NF_DATA__ form); this
assembler governs the code bodies the merged build cannot parse.

Provenance: assembler v5 of run EE 5783 (= v4 logic, EE 5781), the run
evidence behind PR #159 -- on the post-#159 tree it produced 27/27
module node --check PASS, seam conflicts 0, 25/27 files byte-identical
to builds/demo369 source (game3.js and world.js differ by the
split-group / placement design). v5's ad-hoc CLI is replaced by
repo-relative defaults; the assembly rules are unchanged.

Usage: python3 redesign/assemble.py [repo_root] [outdir]
  repo_root defaults to the parent of this script's directory;
  outdir defaults to <repo_root>/redesign/dist/assembled.
Writes the module files, nova-fox-assembled.js (whole file) and
assemble-report.json into outdir. Exit 1 if any seam conflict occurs.

Assembly rules (v2 + SPLIT-GROUP + world placement), derived from
artifacts (EE 5777-5779 probes, quacked-hill):
- header offset/bytes are CHARACTER counts into builds/demo369/<file>.
- effective body = stored body minus one trailing newline when len==bytes+1.
- RE-ANCHOR: a differing body that occurs verbatim exactly once in the source
  within +/-12000 chars of its recorded offset is a same-body with a misrecorded
  span; its span is corrected to the found position. (Fires for 6.3.43
  monsterMeshHitConsts: body == src[873620:874070], recorded off 873689.)
- SPLIT GROUP: a differing body is a replacement unit, not a source-faithful
  span. Groups are anchored on a HOST span in the source:
  * function anchor: body starts with `function NAME(` -> host = the source
    function of that name, brace-matched. (game3 buildMonsterMesh dispatcher
    6.3.27, recorded off 865851 displaced; content anchor src 874070,
    host [874070, 927474], len 53404.)
  * fragment anchor: body head matches source at its recorded offset and the
    body carries a method signature -> host = [recorded off, brace-matched
    end of that method]. (world tick fragment 5.8.68, host [216648, 250582].)
  Members = the anchor + every differing component whose recorded offset lies
  inside the host span (the split sub-functions). Emission: source glue up to
  host_start, then member bodies concatenated in recorded-offset order, then
  source resumes at host_end. NO source glue / original section code is
  emitted inside the host span; non-member components inside the host are
  consumed by the normal covered/partial-overlap logic.
- All other components follow v2 rules (glue between spans, covered skip,
  partial-overlap tail after prefix verification vs source).
Output: assembled files + JSON report."""
import pathlib, re, sys, collections, json
_here = pathlib.Path(__file__).resolve()
root = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else _here.parent.parent
outdir = pathlib.Path(sys.argv[2]) if len(sys.argv) > 2 else root/"redesign"/"dist"/"assembled"
# --- libphext walk (EE 7106, Workstream D / finding F6) -----------------
# This file is assemble.py with ONLY its phext walk replaced: the old
# hand-copied delimiter table (LEVEL) and hand parser (explode) are gone.
# Scroll enumeration and body extraction go through libphext, via the SQ
# REST API of record: GET /api/v2/toc?p=<phext> enumerates the scrolls,
# GET /api/v2/select?c=<coordinate>&p=<phext> returns each scroll body.
# Coordinates are real phext coordinates: dots and slashes
# (e.g. 1.2.1/8.1.1/1.1.1). The SQ host must be serving the checkout's
# nova-fox.phext; configure with NF_SQ_BASE (default
# http://127.0.0.1:19010) and NF_SQ_PHEXT (default nova-fox).
# Every other rule in this file -- placement by the
# "// source <file>@<offset>" header inside scroll bodies (a Nova Fox
# project convention, not phext machinery), re-anchor, split groups,
# source-shift, emission rules, whole-file order, seam-conflict exit --
# is byte-for-byte the logic of redesign/assemble.py at exo 42ce1680.
import os, urllib.request, urllib.parse
SQ_BASE = os.environ.get("NF_SQ_BASE", "http://127.0.0.1:19010")
SQ_PHEXT = os.environ.get("NF_SQ_PHEXT", "nova-fox")
def _sq_get(path, params):
    url = SQ_BASE + path + "?" + urllib.parse.urlencode(params)
    with urllib.request.urlopen(url) as r:
        return r.read()
def _parse_coord(s):
    parts = []
    for group in s.strip().split("/"):
        parts.extend(int(x) for x in group.split("."))
    if len(parts) != 9:
        raise ValueError("not a 9D phext coordinate: %r" % s)
    return tuple(parts)
def _coord_str(c):
    return "%d.%d.%d/%d.%d.%d/%d.%d.%d" % tuple(c)
def fetch_scrolls():
    toc = _sq_get("/api/v2/toc", {"p": SQ_PHEXT}).decode("utf-8", errors="replace")
    coords = []
    for line in toc.splitlines():
        m = re.match(r"\*\s+(\d+\.\d+\.\d+/\d+\.\d+\.\d+/\d+\.\d+\.\d+):", line)
        if m:
            coords.append(_parse_coord(m.group(1)))
    scrolls = {}
    for c in sorted(coords):
        if c[8] != 1 or c == (1,)*9:
            continue
        scrolls[c] = _sq_get("/api/v2/select", {"c": _coord_str(c), "p": SQ_PHEXT})
    return scrolls

def brace_end(src, open_idx):
    """Index just past the } matching src[open_idx]=='{' (naive count;
    verified for both hosts against independent evidence this run)."""
    depth=0; k=open_idx
    while k < len(src):
        ch=src[k]
        if ch=="{": depth+=1
        elif ch=="}":
            depth-=1
            if depth==0: return k+1
        k+=1
    return None

scrolls=fetch_scrolls()
comps=collections.defaultdict(list)
for c,v in sorted(scrolls.items()):
    if not v or c[8]!=1 or c==(1,)*9: continue
    txt=v.decode("utf-8",errors="replace")
    m=re.search(r'// source (\S+)@(\d+) kind=\S+ bytes=(\d+)', txt[:600])
    if not m: continue
    body=txt.split("\n",3)[3] if txt.count("\n")>=3 else ""
    off, byt = int(m.group(2)), int(m.group(3))
    if len(body)==byt+1 and body.endswith("\n"): body=body[:-1]
    comps[m.group(1)].append({"off":off,"byt":byt,"body":body,"coord":c})

outdir.mkdir(parents=True, exist_ok=True)
report={}
for fname, lst in sorted(comps.items()):
    srcp=root/"builds/demo369"/fname
    if not srcp.exists(): report[fname]={"error":"no source"}; continue
    src=srcp.read_text(encoding="utf-8")
    # EE 6050 MID-TOKEN TRIM (F1 step 6 fix item 1, Jenkins build #61):
    # a differing body that GREW past its recorded span (len > byt+1)
    # keeps the scroll's trailing newline, which the len==byt+1 trim
    # above misses; when the source continues mid-token at off+byt
    # (identifier char), that newline is emitted inside the identifier
    # and splits it (renderMorseGu\nide(); -> ReferenceError, build
    # #61). Strip exactly that one trailing newline, only in that case.
    for it in lst: it["rec_off"]=it["off"]
    midtoken_trims=[]
    for it in lst:
        # EE 6071 (PR #17 rewrite fix, approach 2): the mid-token trim also
        # fires for a DIFFERING body of any length: an edited body keeps the
        # phext scroll's raw trailing newline that the len==byt+1 trim
        # handles for unedited bodies, and when the source continues
        # mid-token at off+byt that newline splits the token in the
        # assembled output (9.1.95 tail 'i\n' + 'f (!vm)' -> SyntaxError).
        if (len(it["body"])>it["byt"]+1 or it["body"] != src[it["off"]:it["off"]+it["byt"]]) and it["body"].endswith("\n"):
            _nxt = src[it["off"]+it["byt"]] if it["off"]+it["byt"]<len(src) else ""
            if _nxt and (_nxt.isalnum() or _nxt in "_$"):
                it["body"]=it["body"][:-1]
                midtoken_trims.append({"coord":str(it["coord"]),"off":it["off"],"byt":it["byt"],"eff_len":len(it["body"])})
    for it in lst:
        it["differing"] = it["body"] != src[it["off"]:it["off"]+it["byt"]]
    notes={"reanchored":[],"groups":[],"singles":[],"midtoken_trims":midtoken_trims}
    # --- re-anchor pass ---
    for it in lst:
        if not it["differing"]: continue
        lo=max(0,it["off"]-12000); hi=min(len(src),it["off"]+12000)
        hits=[]; start=lo
        while True:
            j=src.find(it["body"],start,hi)
            if j<0: break
            hits.append(j); start=j+1
        if len(hits)==1:
            notes["reanchored"].append({"coord":str(it["coord"]),"recorded_off":it["off"],
                "found_off":hits[0],"body_len":len(it["body"])})
            it["off"]=hits[0]; it["byt"]=len(it["body"]); it["differing"]=False
    # --- EE 6166: SOURCE-SHIFT pass (Row 31 witness run; F1 step-6
    # precedent class: an emission rule for a named assembly gap) ---
    # PR #112 (exo 1c3738f) edited builds/demo369/game3.js DIRECTLY --
    # ten typeof-guarded signalFoxSense insertions plus a panelControls
    # entry -- without a phext port, so every recorded span after an
    # insertion point sits stale by the cumulative insertion size
    # (+784 chars at EOF). At that head the assembler reported 15 seam
    # conflicts in game3.js and the whole file failed node --check
    # (a component emitted mid-token: 'const REG' + 'EEE 5330)...').
    # Two failure shapes, one cause:
    # (a) a body that still occurs verbatim at its shifted position but
    #     also elsewhere in the +/-12000 window fails the unique-hit
    #     re-anchor above (multi-hit) and is emitted at its stale span;
    # (b) a true phext edit (no verbatim occurrence anywhere) keeps its
    #     stale span and corrupts the seam against shifted source.
    # The pass builds the SHIFT FIELD from the components already
    # placed (verbatim at recorded offset => shift 0; uniquely
    # re-anchored => shift = found - recorded): shift is a step
    # function of recorded offset, constant between insertion points.
    # A multi-hit body re-anchors to the hit whose shift equals the
    # field at its recorded offset (exact match only; no nearest-hit
    # guessing). A still-differing body moves to its field position,
    # its span grown by any insertion inside the span (field at span
    # end minus field at span start), and the mid-token trim is
    # re-checked at the corrected span end. Where the field is 0
    # everywhere (every head before PR #112) the pass is a no-op.
    _anchors=sorted((it["rec_off"], it["off"]-it["rec_off"]) for it in lst if not it["differing"])
    def _shift_at(o):
        sh=0
        for ro,sv in _anchors:
            if ro<=o: sh=sv
            else: break
        return sh
    shift_moved=[]
    for it in sorted((x for x in lst if x["differing"]), key=lambda x:x["rec_off"]):
        want=_shift_at(it["rec_off"])
        if want==0 and it["off"]==it["rec_off"]:
            continue
        lo=max(0,it["rec_off"]-12000); hi=min(len(src),it["rec_off"]+12000)
        hits=[]; start=lo
        while True:
            j=src.find(it["body"],start,hi)
            if j<0: break
            hits.append(j); start=j+1
        pick=[h for h in hits if h-it["rec_off"]==want]
        if len(pick)==1:
            notes["reanchored"].append({"coord":str(it["coord"]),"recorded_off":it["rec_off"],
                "found_off":pick[0],"body_len":len(it["body"]),"via":"shift-field (EE 6166)"})
            it["off"]=pick[0]; it["byt"]=len(it["body"]); it["differing"]=False
            _anchors.append((it["rec_off"], want)); _anchors.sort()
            continue
        growth=_shift_at(it["rec_off"]+it["byt"])-want
        it["off"]=it["rec_off"]+want; it["byt"]=it["byt"]+growth
        shift_moved.append({"coord":str(it["coord"]),"rec_off":it["rec_off"],
            "new_off":it["off"],"growth":growth})
        # EE 6166 TAIL RECOVERY: the field cannot see an insertion that
        # lands INSIDE a long span with no anchor component between the
        # insertion point and the span end (component 1.2.8: the row-88
        # signalFoxSense line lands inside its 14,049-char span; field
        # growth read 0, true growth 71, and the seam resumed 71 chars
        # early inside a comment). When the body's head aligns exactly
        # at the field position and its last 120 chars occur exactly
        # once within +/-4000 of the expected span end, the span end is
        # the tail's end -- the divergence, phext edit or source
        # insertion, is in the middle by construction. No unique tail,
        # no head alignment, or a byt=0 insertion: field span stands.
        if it["byt"]>0 and len(it["body"])>=120 and src[it["off"]:it["off"]+80]==it["body"][:80]:
            _tail=it["body"][-120:]
            _exp=it["off"]+it["byt"]-len(_tail)
            _lo=max(0,_exp-4000); _hi=min(len(src),_exp+4000)
            _hits=[]; _st=_lo
            while True:
                _j=src.find(_tail,_st,_hi)
                if _j<0: break
                _hits.append(_j); _st=_j+1
            if len(_hits)==1:
                _newbyt=_hits[0]+len(_tail)-it["off"]
                if _newbyt>0 and _newbyt!=it["byt"]:
                    shift_moved[-1]["tail_recovered_byt"]=_newbyt
                    it["byt"]=_newbyt
        # mid-token trim re-check at the corrected span end (EE 6050/6071 rule)
        if it["body"].endswith("\n"):
            _nxt = src[it["off"]+it["byt"]] if it["off"]+it["byt"]<len(src) else ""
            if _nxt and (_nxt.isalnum() or _nxt in "_$"):
                it["body"]=it["body"][:-1]
                midtoken_trims.append({"coord":str(it["coord"]),"off":it["off"],"byt":it["byt"],"eff_len":len(it["body"]),"via":"shift-field (EE 6166)"})
        it["differing"] = it["body"] != src[it["off"]:it["off"]+it["byt"]]
    notes["shift_moved"]=shift_moved
    # --- split-group formation ---
    differing=[it for it in lst if it["differing"]]
    groups=[]; grouped=set()
    for it in differing:
        if id(it) in grouped: continue
        body=it["body"]; host=None; kind=None
        fm=re.match(r'\s*function\s+([A-Za-z_$][\w$]*)\s*\(', body)
        if fm:
            hs=src.find("function "+fm.group(1)+"(")
            if hs>=0:
                be=brace_end(src, src.find("{",hs))
                if be: host=(hs,be); kind="function-anchor"
        elif body[:30]==src[it["off"]:it["off"]+30]:
            sm=re.search(r'\n  [A-Za-z_$][\w$]*\([^)]*\) \{', src[it["off"]:it["off"]+3000])
            if sm:
                be=brace_end(src, it["off"]+sm.end()-1)
                if be: host=(it["off"],be); kind="fragment-anchor"
        if host:
            members=[it]+[o for o in differing if o is not it and host[0]<=o["off"]<=host[1]]
            members.sort(key=lambda x:x["off"])
            for o in members: grouped.add(id(o))
            groups.append({"host_start":host[0],"host_end":host[1],"kind":kind,
                           "members":members})
            notes["groups"].append({"kind":kind,"host":[host[0],host[1]],
                "host_len":host[1]-host[0],
                "members":[{"coord":str(o["coord"]),"off":o["off"],"byt":o["byt"],
                            "eff_len":len(o["body"])} for o in members]})
    for it in differing:
        if id(it) not in grouped:
            notes["singles"].append({"coord":str(it["coord"]),"off":it["off"],"byt":it["byt"]})
    # --- assembly: virtual group components + v2 logic for the rest ---
    member_ids={id(o) for g in groups for o in g["members"]}
    work=[it for it in lst if id(it) not in member_ids]
    for g in groups:
        joined="".join(o["body"] if o["body"].endswith("\n") else o["body"]+"\n"
                       for o in g["members"])
        work.append({"off":g["host_start"],"byt":g["host_end"]-g["host_start"],
                     "body":joined,"coord":("GROUP",g["kind"])})
    work.sort(key=lambda x:(x["off"], -x["byt"]))
    parts=[]; cur=0
    stats={"components":len(lst),"emitted":0,"covered_skip":0,"overlap_tail":0,
           "seam_conflicts":[],"differing":len(differing)}
    for it in work:
        off,byt,body=it["off"],it["byt"],it["body"]; end=off+byt
        if end<=cur: stats["covered_skip"]+=1; continue
        if off>=cur:
            parts.append(src[cur:off]); parts.append(body); cur=end; stats["emitted"]+=1
        else:
            ov=cur-off
            if body[:ov]==src[off:cur]:
                parts.append(body[ov:]); cur=end; stats["overlap_tail"]+=1
            else:
                stats["seam_conflicts"].append((off,byt,ov,str(it["coord"])))
                parts.append(src[cur:end]); cur=end
    parts.append(src[cur:])
    out="".join(parts)
    (outdir/fname).write_text(out, encoding="utf-8")
    stats["src_chars"]=len(src); stats["out_chars"]=len(out)
    stats["identical_to_source"]=(out==src)
    stats.update(notes)
    report[fname]=stats
print(json.dumps(report, indent=1))
print("files identical to source:", sum(1 for v in report.values() if v.get("identical_to_source")), "/", len(report))
print("total seam conflicts:", sum(len(v.get("seam_conflicts",[])) for v in report.values()))

# --- v4 addition (EE 5781): WORLD PLACEMENT RULE ---
# Diagnostic B (EE 5779) proved: world tick sub-functions emitted inside
# class Subspace fail parse; the same bodies moved to just after the
# class's closing brace PASS node --check. v4 implements that placement
# as a post-pass on the assembled world.js: brace-match each
# `function tickWorld*` declaration in the emitted output, cut the
# contiguous sub-function block, and re-insert it immediately after the
# closing brace of `class Subspace`. game3.js is untouched by this rule.
import pathlib as _pl
_w = outdir/"world.js"
if _w.exists():
    t = _w.read_text(encoding="utf-8")
    def _brace_end(s, open_idx):
        depth=0; k=open_idx
        while k < len(s):
            if s[k]=="{": depth+=1
            elif s[k]=="}":
                depth-=1
                if depth==0: return k+1
            k+=1
        return None
    subs=[]
    start=t.find("function tickWorldActiveScrolls(")
    if start>=0:
        pos=start
        while True:
            m=re.match(r"function (tickWorld\w+)\(", t[pos:])
            if not m: break
            be=_brace_end(t, t.find("{", pos))
            if be is None: break
            subs.append(t[pos:be]); pos=be
            while pos < len(t) and t[pos] in "\n": pos+=1
        if subs:
            block="".join(s if s.endswith("\n") else s+"\n" for s in subs)
            t2=t[:start]+t[pos:]
            ci=t2.find("class Subspace")
            ce=_brace_end(t2, t2.find("{", ci)) if ci>=0 else None
            if ce is not None:
                t2=t2[:ce]+"\n"+block+t2[ce:]
                _w.write_text(t2, encoding="utf-8")
                print("v4 world placement: moved", len(subs), "tickWorld subs after class Subspace close")
            else:
                print("v4 world placement: class Subspace close not found; world left as v3")
        else:
            print("v4 world placement: no subs parsed")
    else:
        print("v4 world placement: tickWorldActiveScrolls not found")

# --- EE 5899: WASM CORE EMBED EMISSION RULE ---
# The played check of the F1 step-5 consumer (EE 5898) found a fourth
# assembly gap the consumer report had not named: game3.js reads the
# const NOVA_CORE_WASM_B64 at top level (its boot awaits
# kernels.init(wasmBytes) built from it), and the monolith builder
# (build3.py) supplies that const by embedding
# builds/demo369/nova_core_b64.js ahead of the game module. The phext
# carries no component for that generated embed, so the assembler
# emits it as a rule: the source file rides verbatim as its own module
# file, and the whole-file step below places it immediately before
# game3.js, so the definition precedes its first use in load order.
# A missing embed source fails the assembly, never a silent skip.
_b64p = root/"builds/demo369"/"nova_core_b64.js"
if not _b64p.exists():
    print("FAIL wasm core embed: builds/demo369/nova_core_b64.js missing")
    sys.exit(1)
_b64 = _b64p.read_text(encoding="utf-8")
(outdir/"nova_core_b64.js").write_text(_b64, encoding="utf-8")
report["nova_core_b64.js"] = {"src_chars": len(_b64), "out_chars": len(_b64),
    "identical_to_source": True,
    "emission_rule": "wasm-core-embed (EE 5899): source embed emitted verbatim; whole-file load-order rule places it (and world.js) immediately before game3.js"}
print("wasm core embed: nova_core_b64.js emitted,", len(_b64), "chars")

# --- EE 5899: THREE NAMESPACE EMISSION RULE ---
# Named assembly gap 1 (consumer report, EE 5889) closes the same
# way: the monolith builder (build3.py) supplies THREE by reading
# builds/demo369/assets/three.module.js (vendored three.js r160) and
# rewriting its trailing export block into a const THREE = {...}
# namespace object. The assembler emits that exact transform as the
# module three-namespace.js, and the whole-file step places it first
# (build3.py's part order), before every consumer of THREE. The
# transform is build3.py's, verbatim in effect: split the export list
# on commas, map "X as Y" to "Y: X", keep plain names as-is. A missing
# asset or export block fails the assembly, never a silent skip.
_threep = root/"builds/demo369"/"assets"/"three.module.js"
if not _threep.exists():
    print("FAIL three namespace: builds/demo369/assets/three.module.js missing")
    sys.exit(1)
_three = _threep.read_text(encoding="utf-8")
_tm = re.search(r"export\s*\{(.*)\};\s*$", _three, re.S)
if not _tm:
    print("FAIL three namespace: export block not found in three.module.js")
    sys.exit(1)
_entries = []
for _item in _tm.group(1).split(","):
    _item = _item.strip()
    if not _item:
        continue
    if " as " in _item:
        _local, _alias = [s.strip() for s in _item.split(" as ")]
        _entries.append(f"{_alias}: {_local}")
    else:
        _entries.append(_item)
_three_out = _three[:_tm.start()] + "const THREE = {\n" + ",\n".join(_entries) + "\n};\n"
(outdir/"three-namespace.js").write_text(_three_out, encoding="utf-8")
report["three-namespace.js"] = {"src_chars": len(_three), "out_chars": len(_three_out),
    "identical_to_source": False,
    "emission_rule": "three-namespace (EE 5899): build3.py export-block transform of assets/three.module.js; whole file places it first"}
print("three namespace: three-namespace.js emitted,", len(_three_out), "chars")

# --- EE 5899: SHIP LOG DATA EMISSION RULE ---
# build3.py bakes the SHIP_LOG const from builds/demo369/SHIPLOG.md
# (the source of record for the start screen's Recent builds panel)
# and prepends it to shiplog.js; game3.js iterates SHIP_LOG
# unguarded, so its absence is a ReferenceError in the medium
# (played check EE 5899). The assembler emits that bake as the
# module shiplog-data.js, placed immediately before shiplog.js in
# the whole file. The parse is build3.py's, fail-closed like his:
# rows are "| ee | name | note |" with ee "this" baking as 0, the
# first row must be the build being made, and rows after the first
# must descend strictly by EE. Any violation fails the assembly.
_shipp = root/"builds/demo369"/"SHIPLOG.md"
if not _shipp.exists():
    print("FAIL ship log data: builds/demo369/SHIPLOG.md missing")
    sys.exit(1)
_ship_rows = []
for _row in re.finditer(r"\| (this|\d+) \| ([^|]+?) \| ([^|]+?) \|",
                        _shipp.read_text(encoding="utf-8")):
    _ship_rows.append({"ee": 0 if _row.group(1) == "this" else int(_row.group(1)),
        "name": _row.group(2).strip(), "note": _row.group(3).strip()})
if not _ship_rows or _ship_rows[0]["ee"] != 0:
    print("FAIL ship log data: SHIPLOG.md first row must be the build being made (EE 'this')")
    sys.exit(1)
if not all(a["ee"] > b["ee"] for a, b in zip(_ship_rows[1:], _ship_rows[2:])):
    print("FAIL ship log data: SHIPLOG.md ship epochs must descend, newest first")
    sys.exit(1)
_ship_out = "const SHIP_LOG = " + json.dumps(_ship_rows) + ";\n"
(outdir/"shiplog-data.js").write_text(_ship_out, encoding="utf-8")
report["shiplog-data.js"] = {"src_chars": len(_shipp.read_text(encoding="utf-8")), "out_chars": len(_ship_out),
    "identical_to_source": False,
    "emission_rule": "ship-log-data (EE 5899): build3.py SHIPLOG.md bake, fail-closed; whole file places it immediately before shiplog.js"}
print("ship log data: shiplog-data.js emitted,", len(_ship_rows), "rows")

# --- EE 6056: NARRATION AUDIO EMBED EMISSION RULE ---
# F1 step 6 fix item 2 (Jenkins build #63, quacked-hill: 323/8/6 --
# all 8 fails the narration cluster). build3.py embeds Joy's recorded
# voice as NARRATION_AUDIO (beat ID -> data URI) + NARRATION_MANIFEST
# parsed from audio/narration-audio-joy/MANIFEST.md; the phext carries
# no component for that generated embed, so the assembled consumer
# carried only game3.js's guarded references and every beat read
# not-ready. The assembler emits build3.py's bake as the module
# narration-data.js, placed by the whole-file order immediately after
# the WASM embed (build3.py's part order: three, wasm-core,
# narration, ...), so both consts precede game3.js. The bake is
# build3.py's, fail-closed like his: a missing set or manifest, a
# manifest beat without an audio file, or an embedded set differing
# from EXPECTED_BEATS fails the assembly, never a silent skip.
import base64 as _b64
def _beat_id_for(_stem):
    if _stem.startswith("n-"):
        return "N-" + _stem[2:].upper()
    if _stem.startswith("beat-"):
        return "BEAT-" + _stem[5:]
    if _stem.startswith("banter-"):
        return "JOY-" + _stem[7:].zfill(3)
    return None
_EXPECTED_BEATS = [
    "N-01", "N-02", "N-03-WASD", "N-03-AWEF", "N-04", "N-05", "N-06",
    "N-07", "N-08", "N-09",
    "BEAT-arrival", "BEAT-cross-ashfall", "BEAT-cross-nova",
    "BEAT-pocket", "BEAT-stay", "BEAT-flip-up", "BEAT-flip-down",
    "BEAT-border-up", "BEAT-barrow", "BEAT-quest",
    "BEAT-guardian-contact", "BEAT-strike-kill", "BEAT-guardian-kill",
    "BEAT-death", "BEAT-fall", "BEAT-wash", "BEAT-sandmelt", "BEAT-dance",
]
_audiod = root/"audio"/"narration-audio-joy"
if not _audiod.is_dir():
    print("FAIL narration audio: audio/narration-audio-joy missing")
    sys.exit(1)
_manp = _audiod/"MANIFEST.md"
if not _manp.exists():
    print("FAIL narration audio: audio/narration-audio-joy/MANIFEST.md missing")
    sys.exit(1)
_narr_manifest = {}
for _row in re.finditer(r"\| (BEAT-[\w-]+|N-\d+(?:-WASD|-AWEF)?) \| ([\w.-]+\.mp3) \| ([\d.]+) s \|",
                        _manp.read_text(encoding="utf-8")):
    _narr_manifest[_row.group(1)] = {"file": _row.group(2), "seconds": float(_row.group(3))}
_narr_audio = {}
_narr_carried = []
for _mp3 in sorted(_audiod.glob("*.mp3")):
    _beat = _beat_id_for(_mp3.stem)
    if _beat is None:
        _narr_carried.append(_mp3.name)
        continue
    _narr_audio[_beat] = "data:audio/mpeg;base64," + _b64.b64encode(_mp3.read_bytes()).decode()
_missing = [b for b in _narr_manifest if b not in _narr_audio]
if _missing:
    print("FAIL narration audio: manifest beats without audio files:", _missing)
    sys.exit(1)
if sorted(k for k in _narr_audio if not k.startswith("JOY-")) != sorted(_EXPECTED_BEATS):
    print("FAIL narration audio: embedded beats differ from EXPECTED_BEATS")
    sys.exit(1)
_narr_out = ("const NARRATION_AUDIO = " + json.dumps(_narr_audio) + ";\n"
    "const NARRATION_MANIFEST = " + json.dumps(_narr_manifest) + ";\n")
(outdir/"narration-data.js").write_text(_narr_out, encoding="utf-8")
report["narration-data.js"] = {"src_chars": sum(f.stat().st_size for f in _audiod.glob("*.mp3")),
    "out_chars": len(_narr_out), "identical_to_source": False,
    "beats_embedded": len(_narr_audio), "manifest_rows": len(_narr_manifest),
    "carried_unhooked": _narr_carried,
    "emission_rule": "narration-audio-embed (EE 6056): build3.py narration bake of audio/narration-audio-joy, fail-closed; whole file places it immediately after nova_core_b64.js (build3.py part order)"}
print("narration audio: narration-data.js emitted,", len(_narr_audio), "beats,", len(_narr_manifest), "manifest rows")

# --- EE 6296: NF PART TABLE EMISSION RULE (Row 14) ---
# build3.py's NF-PART-TABLE-WRITE (EE 4061) fills game3.js's
# /*__NF_PART_TABLE__*/null mark with json.dumps(PART_NAMES) -- the ONE
# list (build3.py's NF-PART-TABLE block) the Lite package map and
# manifest.json's moduleNames are also named from. The phext assembler
# never ran that write, so the assembled consumer carried the mark
# literally: live ba2PartsFacts returned parts:null and the "What the
# world is made of" surface rendered its honest-empty line (Row 14
# mutant class M14-C, realized EE 6295). The assembler now performs
# the same write as a post-pass on the assembled game3.js, in the
# world-placement post-pass form: PART_NAMES is parsed fail-closed
# from build3.py's NF-PART-TABLE-BEGIN/END block (never a second
# literal here), the mark must occur exactly once in the assembled
# game3.js, and any violation fails the assembly, never a silent skip.
import ast as _ast
_b3p = root/"builds/demo369"/"build3.py"
if not _b3p.exists():
    print("FAIL part table: builds/demo369/build3.py missing")
    sys.exit(1)
_b3 = _b3p.read_text(encoding="utf-8")
_b3m = re.search(r"# NF-PART-TABLE-BEGIN.*?PART_NAMES\s*=\s*(\[.*?\])\s*\n# NF-PART-TABLE-END", _b3, re.S)
if not _b3m:
    print("FAIL part table: NF-PART-TABLE block not found in build3.py")
    sys.exit(1)
try:
    _part_names = _ast.literal_eval(_b3m.group(1))
except Exception:
    print("FAIL part table: PART_NAMES in build3.py is not a literal list")
    sys.exit(1)
if not (isinstance(_part_names, list) and _part_names and all(isinstance(x, str) for x in _part_names)):
    print("FAIL part table: PART_NAMES is not a non-empty list of names")
    sys.exit(1)
_g3p = outdir/"game3.js"
if not _g3p.exists():
    print("FAIL part table: assembled game3.js missing")
    sys.exit(1)
_g3 = _g3p.read_text(encoding="utf-8")
_PT_MARK = "/*__NF_PART_TABLE__*/null"
if _g3.count(_PT_MARK) != 1:
    print("FAIL part table: assembled game3.js carries", _g3.count(_PT_MARK), "part-table marks, expected exactly 1")
    sys.exit(1)
_g3 = _g3.replace(_PT_MARK, json.dumps(_part_names))
_g3p.write_text(_g3, encoding="utf-8")
if isinstance(report.get("game3.js"), dict):
    report["game3.js"]["part_table_emission"] = (
        "nf-part-table (EE 6296): build3.py NF-PART-TABLE-WRITE performed on the assembled game3.js; "
        "PART_NAMES parsed from build3.py's NF-PART-TABLE block, mark filled exactly once, "
        f"{len(_part_names)} parts")
print("part table: game3.js mark filled,", len(_part_names), "parts")

# --- EE 5788: whole file + report file + seam-conflict exit ---
# The whole file is the assembled modules concatenated in filename
# (source-band) order, each under a banner comment: the single file a
# consumer receives and node --check parses whole (F1 step 4).
_mods = sorted(p for p in outdir.glob("*.js") if p.name != "nova-fox-assembled.js")
# EE 5899: WHOLE-FILE LOAD ORDER = build3.py's part order. The
# alphabetical order the whole file carried through step 4 is a
# parse order, not a load order: the played checks (EE 5898-5899)
# hit, in sequence, NOVA_CORE_WASM_B64 not defined, a kernels TDZ,
# THREE not defined, and a DIAL_LS_KEY TDZ -- each a definition the
# monolith builder's part order places before game3.js. The rule:
# modules ride in the order below (build3.py's parts list, with the
# assembler-only modules at the positions build3.py gives their
# content: three-namespace first, the WASM embed second, visualbar
# with the ship log, boardfold/menufold/keyframes inside the
# textscale part); any module not named here rides after, in
# alphabetical order, so a new module is visible, never silent.
_WHOLE_ORDER = ["three-namespace.js", "nova_core_b64.js", "narration-data.js", "world.js",
    "economy.js", "identity.js", "persistence.js", "solver.js",
    "forms.js", "speedrun.js", "banter.js", "scheme.js", "glass.js",
    "ideas.js", "collectibles.js", "questgivers.js", "xfactor.js",
    "gdial.js", "feedback.js", "shiplog-data.js", "shiplog.js", "visualbar.js", "mp.js",
    "fkeys.js", "textscale.js", "boardfold.js", "menufold.js",
    "keyframes.js", "music.js", "game3.js", "telemetry.js"]
_by_name = {p.name: p for p in _mods}
_ordered = [_by_name[n] for n in _WHOLE_ORDER if n in _by_name]
_ordered += [p for p in _mods if p.name not in _WHOLE_ORDER]
_mods = _ordered
_whole = "".join("// ===== %s =====\n%s" % (p.name, p.read_text(encoding="utf-8"))
                 for p in _mods)
(outdir/"nova-fox-assembled.js").write_text(_whole, encoding="utf-8")
print("whole file: nova-fox-assembled.js from", len(_mods), "modules,", len(_whole), "chars")
(outdir/"assemble-report.json").write_text(json.dumps(report, indent=1), encoding="utf-8")
_conflicts = sum(len(v.get("seam_conflicts", [])) for v in report.values())
if _conflicts:
    print("FAIL seam conflicts:", _conflicts)
    sys.exit(1)
