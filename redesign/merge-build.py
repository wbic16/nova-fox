import hashlib, os, pathlib
repo="/home/wbic16/nf-repo"
LEVEL=[0x01,0x1F,0x1E,0x1D,0x1C,0x1A,0x19,0x18,0x17]
def explode(data):
    scrolls={}; coord=[1]*9; cur=bytearray(); lvl_of={b:i for i,b in enumerate(LEVEL)}
    for b in data:
        if b in lvl_of:
            scrolls[tuple(coord)]=bytes(cur); cur=bytearray(); lvl=lvl_of[b]; coord[lvl]+=1
            for j in range(lvl+1,9): coord[j]=1
        else: cur.append(b)
    scrolls[tuple(coord)]=bytes(cur); return scrolls
blob=open(f"{repo}/nova-fox.phext","rb").read()
sha=hashlib.sha256(blob).hexdigest()
assert sha=="bfbb8f4ea9d8e5704d9639e705e9a7c376b78d6a3ab6d1d81ea4a04d67587155", sha
back=explode(blob); nonempty={k:v for k,v in back.items() if v}
assert len(nonempty)==3575, len(nonempty)
queues=open(f"{repo}/redesign/kernel-1.8-queues.mjs").read()
# strip export keywords for monolith inclusion
qmod="\n".join(l[7:] if l.startswith("export ") else l for l in queues.splitlines())
parts=[f"// Nova Fox — merged redesign monolith (stage 6 merge-for-shipment)\n// Copyright (c) Phext, Inc.\n// Source phext SHA-256: {sha}\n// Scrolls: {len(nonempty)} in 9D coordinate order\n// === Kernel 1.8 Queues (four-lane routing, stage 4) ===\n", qmod, "\n// === Components (nova-fox.phext, coordinate order) ===\n"]
body_bytes=0
for coord in sorted(nonempty):
    txt=nonempty[coord].decode()
    body_bytes+=len(nonempty[coord])
    cstr=".".join(str(x) for x in coord[:3])+"/"+".".join(str(x) for x in coord[3:6])+"/"+".".join(str(x) for x in coord[6:])
    parts.append(f"\n// --- {cstr} ---\n"+txt)
mono="".join(parts)
outdir=pathlib.Path(f"{repo}/redesign/dist"); outdir.mkdir(exist_ok=True)
(outdir/"nova-fox-merged.js").write_text(mono)
manifest=f"phext_sha256={sha}\nphext_bytes={len(blob)}\nscrolls_nonempty={len(nonempty)}\nbody_bytes={body_bytes}\nqueues_sha256={hashlib.sha256(queues.encode()).hexdigest()}\nmerged_bytes={len(mono.encode())}\nmerged_sha256={hashlib.sha256(mono.encode()).hexdigest()}\n"
(outdir/"merged-manifest.txt").write_text(manifest)
print(manifest)
