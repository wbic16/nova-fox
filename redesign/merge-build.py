# Nova Fox redesign merge-for-shipment build - CANONICAL builder.
# Copyright (c) Phext, Inc.
#
# Merges kernel-1.8-queues.mjs + every non-empty scroll body from
# nova-fox.phext, in 9D coordinate order, into dist/nova-fox-merged.js,
# and writes dist/merged-manifest.txt. The phext is the source of truth;
# the monolith is a build artifact.
#
# Pins and paths (panel fix F7): the repo root is derived from this
# file's location; the phext SHA-256 pin lives in redesign/phext.pin,
# the only pin file, read here and by the gate; the scroll count is
# computed from the phext at run time, never pinned.
import hashlib, pathlib

HERE = pathlib.Path(__file__).resolve().parent
REPO = HERE.parent

def read_pin():
    pin = {}
    for line in (HERE / "phext.pin").read_text().splitlines():
        line = line.strip()
        if line and not line.startswith("#"):
            k, v = line.split("=", 1)
            pin[k.strip()] = v.strip()
    return pin

LEVEL=[0x01,0x1F,0x1E,0x1D,0x1C,0x1A,0x19,0x18,0x17]
def explode(data):
    scrolls={}; coord=[1]*9; cur=bytearray(); lvl_of={b:i for i,b in enumerate(LEVEL)}
    for b in data:
        if b in lvl_of:
            scrolls[tuple(coord)]=bytes(cur); cur=bytearray(); lvl=lvl_of[b]; coord[lvl]+=1
            for j in range(lvl+1,9): coord[j]=1
        else: cur.append(b)
    scrolls[tuple(coord)]=bytes(cur); return scrolls

pin=read_pin()
blob=(REPO/"nova-fox.phext").read_bytes()
sha=hashlib.sha256(blob).hexdigest()
assert sha==pin["sha256"], f"phext sha256 != phext.pin: {sha}"
assert len(blob)==int(pin["bytes"]), f"phext bytes != phext.pin: {len(blob)}"
back=explode(blob); nonempty={k:v for k,v in back.items() if v}
queues=(HERE/"kernel-1.8-queues.mjs").read_text()
# strip export keywords for monolith inclusion
qmod="\n".join(l[7:] if l.startswith("export ") else l for l in queues.splitlines())
parts=[f"// Nova Fox — merged redesign monolith (stage 6 merge-for-shipment)\n// Copyright (c) Phext, Inc.\n// Source phext SHA-256: {sha}\n// Scrolls: {len(nonempty)} in 9D coordinate order\n// === Kernel 1.8 Queues (four-lane routing, stage 4) ===\n", qmod, "\nconst __NF_DATA__ = {};\n", "\n// === Components (nova-fox.phext, coordinate order) ===\n"]
def is_data(coord):
    # F2 kind-aware merge: kind (9th dim) 2 = module-index prose and
    # 3 = data scrolls ship as data; HOME (all-ones) is prose, also data.
    # Kind 1 (except HOME) and kind 4 residue are code, verbatim.
    return coord[8] in (2, 3) or coord == (1,1,1,1,1,1,1,1,1)

def esc(txt):
    # Escaped JS string-literal body (no surrounding quotes). The exact
    # escape set is a format contract replicated in merge-build.mjs and
    # merge-build.rs and decoded by merge-fidelity.py via JSON rules:
    # quote, backslash, LF, CR, TAB, other C0 controls as \u00xx,
    # U+2028/U+2029 as \u2028/\u2029; all else verbatim UTF-8.
    out=[]
    for ch in txt:
        o=ord(ch)
        if ch=='"': out.append('\\"')
        elif ch=='\\': out.append('\\\\')
        elif ch=='\n': out.append('\\n')
        elif ch=='\r': out.append('\\r')
        elif ch=='\t': out.append('\\t')
        elif o<0x20 or o in (0x2028,0x2029): out.append('\\u%04x'%o)
        else: out.append(ch)
    return ''.join(out)

body_bytes=0
for coord in sorted(nonempty):
    txt=nonempty[coord].decode()
    body_bytes+=len(nonempty[coord])
    cstr=".".join(str(x) for x in coord[:3])+"/"+".".join(str(x) for x in coord[3:6])+"/"+".".join(str(x) for x in coord[6:])
    if is_data(coord):
        parts.append(f"\n// --- {cstr} data ---\n"+f'__NF_DATA__["{cstr}"] = "'+esc(txt)+'";')
    else:
        parts.append(f"\n// --- {cstr} ---\n"+txt)
mono="".join(parts)
outdir=HERE/"dist"; outdir.mkdir(exist_ok=True)
(outdir/"nova-fox-merged.js").write_text(mono)
manifest=f"phext_sha256={sha}\nphext_bytes={len(blob)}\nscrolls_nonempty={len(nonempty)}\nbody_bytes={body_bytes}\nqueues_sha256={hashlib.sha256(queues.encode()).hexdigest()}\nmerged_bytes={len(mono.encode())}\nmerged_sha256={hashlib.sha256(mono.encode()).hexdigest()}\n"
(outdir/"merged-manifest.txt").write_text(manifest)
print(manifest)
