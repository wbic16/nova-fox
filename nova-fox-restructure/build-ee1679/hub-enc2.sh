#!/bin/bash
python3 - <<'PY'
import json
r=open('/home/wbic16/nf-ship-ee1665/builds/demo156/variants-registry.json').read()
reg=json.loads(r)
print("registry == dumps(indent=1, ensure_ascii=False):", json.dumps(reg, indent=1, ensure_ascii=False) == r)
print("registry == dumps(indent=1, ensure_ascii=False)+nl:", json.dumps(reg, indent=1, ensure_ascii=False)+"\n" == r)
m=json.load(open('/home/wbic16/nf-variants/manifest.json'))
f=json.load(open('/home/wbic16/nf-variants/fragments.json'))
for a,b in zip(m['pins'], f['pins']):
    if a!=b:
        for k in a:
            if a.get(k)!=b.get(k): print("pin",a['ee'],"field",k,"manifest=",repr(a.get(k)),"fragments=",repr(b.get(k)))
        for k in b:
            if k not in a: print("pin",a['ee'],"extra fragments field",k)
print("unpinnable manifest", m['unpinnable'], "fragments", f['unpinnable'])
# registry criterion vs manifest criterion differ by design (header) — pins only compared above
# check registry pin field order vs manifest pin field order
print("manifest pin keys", list(m['pins'][0].keys()))
print("registry pin keys", list(reg['pins'][0].keys()))
print("fragments pin keys", list(f['pins'][0].keys()))
PY
