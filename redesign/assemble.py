#!/usr/bin/env python3
"""Nova Fox F1 step 4 assembler (redesign/assemble.py, EE 5788).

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
LEVEL=[0x01,0x1F,0x1E,0x1D,0x1C,0x1A,0x19,0x18,0x17]
def explode(data):
    scrolls={}; coord=[1]*9; cur=bytearray(); lvl={b:i for i,b in enumerate(LEVEL)}
    for b in data:
        if b in lvl:
            scrolls[tuple(coord)]=bytes(cur); cur=bytearray(); l=lvl[b]; coord[l]+=1
            for j in range(l+1,9): coord[j]=1
        else: cur.append(b)
    scrolls[tuple(coord)]=bytes(cur); return scrolls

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

scrolls=explode((root/"nova-fox.phext").read_bytes())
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
    for it in lst:
        it["differing"] = it["body"] != src[it["off"]:it["off"]+it["byt"]]
    notes={"reanchored":[],"groups":[],"singles":[]}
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

# --- EE 5788: whole file + report file + seam-conflict exit ---
# The whole file is the assembled modules concatenated in filename
# (source-band) order, each under a banner comment: the single file a
# consumer receives and node --check parses whole (F1 step 4).
_mods = sorted(p for p in outdir.glob("*.js") if p.name != "nova-fox-assembled.js")
_whole = "".join("// ===== %s =====\n%s" % (p.name, p.read_text(encoding="utf-8"))
                 for p in _mods)
(outdir/"nova-fox-assembled.js").write_text(_whole, encoding="utf-8")
print("whole file: nova-fox-assembled.js from", len(_mods), "modules,", len(_whole), "chars")
(outdir/"assemble-report.json").write_text(json.dumps(report, indent=1), encoding="utf-8")
_conflicts = sum(len(v.get("seam_conflicts", [])) for v in report.values())
if _conflicts:
    print("FAIL seam conflicts:", _conflicts)
    sys.exit(1)
