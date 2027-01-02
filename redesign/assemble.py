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
                it["trimmed_initial"]=True
                midtoken_trims.append({"coord":str(it["coord"]),"off":it["off"],"byt":it["byt"],"eff_len":len(it["body"])})
    for it in lst:
        it["differing"] = it["body"] != src[it["off"]:it["off"]+it["byt"]]
    notes={"reanchored":[],"groups":[],"singles":[],"midtoken_trims":midtoken_trims,"demoted":[]}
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
            it["pre_byt"]=it["byt"]; it["plain_reanchored"]=True
            it["off"]=hits[0]; it["byt"]=len(it["body"]); it["differing"]=False
    # --- EE 8191: RE-ANCHOR DEMOTION pass (Row 99 assembler fix) ---
    # The plain re-anchor above trusts a UNIQUE hit inside a fixed
    # +/-12000 window around the RECORDED offset. When the source has
    # shifted (the EE 6166 regime: a long run of components re-anchor
    # at one nonzero delta), that trust breaks:
    # (A) a short, generic differing body (8-24 chars, many occurrences
    #     file-wide) can be left with exactly one in-window hit at a
    #     DUPLICATE position, as the shift drifts duplicates into and
    #     out of the fixed window (EE 8186/8191 evidence: 3.1.3 found
    #     at +11713, 5.1.3 at -9455, 7.1.13 at +9726, 4.1.86 at -9869,
    #     against fields of +6241/+8261). The promotion is false: the
    #     component's replacement is lost, and the bogus anchor poisons
    #     the EE 6166 field for its window (7.3.2 was shift-moved by
    #     3.1.3's +11713). A re-anchor flanked on BOTH sides (recorded
    #     order) by anchors agreeing on one NONZERO delta, while its
    #     own delta disagrees, is exactly this case. (In the unshifted
    #     regime the flanks agree on 0 and the rule cannot fire, so
    #     the known stale-record singletons -- 1.7.23, 8.4.18, 9.1.19,
    #     4.1.119 at pristine heads -- are untouched.)
    # Demotion restores the recorded span and differing status; the
    # EE 6166 shift pass then positions the component by the field,
    # which is the mechanism designed for bodies that cannot
    # self-locate. (A length-mismatch condition -- recorded byt !=
    # len(body) -- was considered and REJECTED as a second rule:
    # most legitimate shift re-anchors carry a small byt/len
    # discrepancy from the trailing-newline convention, so it does
    # not identify the false class; the one component it was aimed
    # at, 3.3.4, is genuinely verbatim at its field span in the
    # shifted source and its re-anchor stands.)
    _anch=sorted((it for it in lst if not it["differing"]), key=lambda x:x["rec_off"])
    for _i,_it in enumerate(_anch):
        if not _it.get("plain_reanchored"): continue
        _own=_it["off"]-_it["rec_off"]; _why=None
        if 0<_i<len(_anch)-1:
            _pd=_anch[_i-1]["off"]-_anch[_i-1]["rec_off"]
            _nd=_anch[_i+1]["off"]-_anch[_i+1]["rec_off"]
            if _pd==_nd!=0 and _own!=_pd:
                _why="delta disagrees with the agreeing nonzero field on both sides (EE 8191 rule A)"
        if _why:
            notes["demoted"].append({"coord":str(_it["coord"]),"recorded_off":_it["rec_off"],
                "found_off":_it["off"],"why":_why})
            notes["reanchored"]=[r for r in notes["reanchored"] if r["coord"]!=str(_it["coord"])]
            _it["off"]=_it["rec_off"]; _it["byt"]=_it["pre_byt"]; _it["differing"]=True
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
    _placed_spans=sorted((it["off"], it["off"]+it["byt"]) for it in lst if not it["differing"])
    def _shift_at(o):
        sh=0
        for ro,sv in _anchors:
            if ro<=o: sh=sv
            else: break
        return sh
    shift_moved=[]
    for it in sorted((x for x in lst if x["differing"]), key=lambda x:x["rec_off"]):
        want=_shift_at(it["rec_off"])
        # EE 8413 UNIQUE-OCCURRENCE RECOVERY: the shift field is built
        # from anchors in RECORDED order, but a tree can mix frames --
        # EE 8406's recorded-offset corrections left most components
        # verbatim at corrected (new-frame) offsets with delta 0, while
        # uncorrected components still carry pristine-frame offsets.
        # A corrected delta-0 anchor recorded just before a stale
        # component resets its field to 0 (or to an earlier step), so
        # the field at the stale component is not its true delta and
        # every field-equality pick fails; the plain re-anchor also
        # fails when the true delta exceeds the +/-12000 window
        # (EE 8413 evidence: 4.1.70/8.1.3/1.1.1 -- recorded 1445659,
        # neighbours 4.1.69/4.1.71 corrected to delta 0, field at its
        # recorded offset 0, true occurrence at +13247, past the
        # window edge; emitted as a differing single at its recorded
        # span it spliced the following glue mid-token:
        # '/* the gap will open */uide");'). A long body that occurs
        # EXACTLY ONCE in the whole source locates itself without the
        # field: that is the plain re-anchor's uniqueness discipline
        # without its window, restricted to bodies of >=120 chars so
        # the EE 8191 M1 generic-fragment class (8-24 chars, many
        # occurrences) can never qualify -- such a body by construction
        # occurs many times or zero times, never exactly once at a
        # duplicate position. The stripped variant is tried when the
        # as-is body occurs nowhere (the EE 8191 trim class). A hit at
        # the recorded offset itself is left to the existing machinery.
        _ub=it["body"]; _uhit=-1
        if len(_ub)>=120 and src.count(_ub)==1:
            _uhit=src.find(_ub)
        elif len(_ub)>=121 and _ub.endswith("\n") and src.count(_ub)==0 and src.count(_ub[:-1])==1:
            _ub=_ub[:-1]; _uhit=src.find(_ub)
        if _uhit>=0 and _uhit!=it["rec_off"]:
            notes["reanchored"].append({"coord":str(it["coord"]),"recorded_off":it["rec_off"],
                "found_off":_uhit,"body_len":len(_ub),"via":"shift-field unique-occurrence (EE 8413)"})
            it["body"]=_ub; it["off"]=_uhit; it["byt"]=len(_ub); it["differing"]=False
            _anchors.append((it["rec_off"], _uhit-it["rec_off"])); _anchors.sort()
            continue
        if want==0 and it["off"]==it["rec_off"]:
            continue
        # EE 8191 TRIM RESTORE: the initial mid-token trim above reads
        # the source character at the RECORDED span end; under a
        # source shift that is a different character, so a body whose
        # trailing newline survives at the pristine head can be
        # trimmed here (EE 8191 evidence: 1.2.8's "state\n.vel.x"
        # split and the 3.5.30 storyNoteMelt insertion both lost
        # their newline this way and rendered joined). The trim's
        # premise is evaluated where it belongs -- at the CORRECTED
        # span end: if the source does not continue mid-token there,
        # the stripped newline is restored before any search/move.
        # (The converse case -- trim did not fire here but the body
        # only occurs stripped -- is the trim-variant pick below.)
        if it.get("trimmed_initial"):
            _cend=it["rec_off"]+want+it["byt"]
            _ce=src[_cend] if _cend<len(src) else ""
            if not (_ce.isalnum() or _ce in "_$"):
                it["body"]=it["body"]+"\n"; it["trimmed_initial"]=False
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
        # EE 8191 TRIM-VARIANT PICK: the EE 6050/6071 mid-token trim is
        # itself shift-sensitive -- it reads the source character at
        # the RECORDED span end, which under a source shift is a
        # different character, so a body whose trailing newline was
        # trimmed at the pristine head reaches this pass untrimmed
        # (3.1.151: len 6665 vs 6664; 5.8.10: 3480 vs 3479) and occurs
        # nowhere in the file. When the as-is body occurs nowhere in
        # the whole source, the stripped variant is searched at the
        # field position instead: a hit is accepted only at exactly
        # rec_off+want, with its START inside the usual window (its
        # end may pass the window edge -- the EE 8191 window-end
        # cutoff: a long body starting inside the window but ending
        # past rec+12000 was invisible to the plain search, e.g.
        # 3.1.151's 6664-char body ending 906 chars past the edge).
        if it["body"].endswith("\n") and src.count(it["body"])==0:
            _vb=it["body"][:-1]
            _vpick=[]; _vstart=lo
            while True:
                _j=src.find(_vb,_vstart,hi+len(_vb))
                if _j<0: break
                if _j<=hi and _j-it["rec_off"]==want: _vpick.append(_j)
                _vstart=_j+1
            if len(_vpick)==1:
                notes["reanchored"].append({"coord":str(it["coord"]),"recorded_off":it["rec_off"],
                    "found_off":_vpick[0],"body_len":len(_vb),"via":"shift-field trim-variant (EE 8191)"})
                it["body"]=_vb; it["off"]=_vpick[0]; it["byt"]=len(_vb); it["differing"]=False
                _anchors.append((it["rec_off"], want)); _anchors.sort()
                continue
        # EE 8413 TRIMMED-BODY FIELD PICK: the converse of the EE 8191
        # trim-variant. The initial mid-token trim is shift-sensitive in
        # BOTH directions (EE 8191 M3): in a shifted tree it can fire on
        # a body whose pristine form reaches this pass untrimmed, because
        # the source character at the RECORDED span end is shifted text
        # (EE 8413 evidence: 3.1.151/8.1.8/1.1.1 -- pristine span-end char
        # is a space, so no trim; in the Row 117 tree the recorded span
        # end lands on 'G' of shifted text, the trim fires, and the body
        # arrives here already stripped, 6664 chars ending in ')').
        # The EE 8191 trim-restore cannot undo it: it re-evaluates the
        # trim premise at rec+want+byt, but byt (6497) != len(body)
        # (6664), so that index falls INSIDE the body's true occurrence
        # (on 'r' of "struck out"), reads as mid-token, and the restore
        # does not fire. The body then fails every existing pick: the
        # standard pick's window search cannot see its true occurrence
        # because the 6664-char body starting at rec+want ends 5790
        # chars past the window edge (the EE 8191 M2 window-end cutoff,
        # for an as-is body this time), and the trim-variant pick
        # requires a trailing newline the already-trimmed body no
        # longer has. It fell to a differing single emitted at the
        # field position with its recorded byt, splicing the following
        # glue mid-token ('dirtyChunks.add(chunkKey(cx, cz))ruck out').
        # Recovery, same discipline as the trim-variant: when the
        # initial trim fired on this body and the standard pick found
        # nothing, search the body AS-IS with the window-end bypass
        # (start inside the usual window, end may pass its edge) and
        # accept only a hit at exactly rec_off+want. In the unshifted
        # regime this pass is never reached with want != 0 for a
        # trimmed body whose field position is not its true position,
        # and the exact-field acceptance admits no nearest-hit guessing.
        if it.get("trimmed_initial") and not pick:
            _tpick=[]; _tstart=lo
            while True:
                _j=src.find(it["body"],_tstart,hi+len(it["body"]))
                if _j<0: break
                if _j<=hi and _j-it["rec_off"]==want: _tpick.append(_j)
                _tstart=_j+1
            if len(_tpick)==1:
                notes["reanchored"].append({"coord":str(it["coord"]),"recorded_off":it["rec_off"],
                    "found_off":_tpick[0],"body_len":len(it["body"]),"via":"shift-field trimmed-body (EE 8413)"})
                it["off"]=_tpick[0]; it["byt"]=len(it["body"]); it["differing"]=False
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
                    # EE 8191 FIELD-CONSISTENCY CHECK: a genuine
                    # in-span source insertion shifts EVERY later
                    # component, so the field carried by the first
                    # anchor at/after the recorded span end must
                    # exceed the field at the span start by exactly
                    # the recovered growth. When the flanking field
                    # is flat, the tail match is the body's own
                    # edited tail coinciding with source text past
                    # its span, and extending the span would swallow
                    # the following glue (EE 8191 evidence: 9.6.29 --
                    # recovered growth 125 against a flat 6241 field
                    # on both sides; the extension deleted the
                    # media-lists comment lines after its span).
                    _orig_byt=it["byt"]-growth
                    _after=[sv for ro,sv in _anchors if ro>=it["rec_off"]+_orig_byt]
                    if not _after or _after[0]-want==_newbyt-_orig_byt:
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
        if end<=cur:
            stats["covered_skip"]+=1
            # EE 7148: a zero-length (insertion) component whose point
            # is already covered would be DROPPED by this skip --
            # silently. The four game3.js insertions (storyNext,
            # storyNoteMeltCall, arrivalWork, realmsRelease) were lost
            # exactly this way when the EE 6680-7104 re-port re-based
            # the covering spans over their recorded points: the gate
            # stayed green while the assembled consumer stopped
            # booting (storyState never defined). Fail closed: a
            # covered insertion is a seam conflict, named with its
            # coordinate, and the assembly exits 1 until the
            # insertion is re-anchored to a live position.
            if byt==0:
                stats["seam_conflicts"].append((off,byt,cur-off,str(it["coord"])))
            continue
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
