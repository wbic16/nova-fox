#!/bin/bash
python3 - <<'PY'
s=open('/home/wbic16/nf-ship-ee1665/builds/demo156/page3.html','rb').read()
print("raw em-dash bytes count:", s.count('—'.encode('utf-8')))
print("escaped \\u2014 count:", s.count(b'\\u2014'))
r=open('/home/wbic16/nf-ship-ee1665/builds/demo156/variants-registry.json','rb').read()
print("registry ends newline:", r.endswith(b'\n'), "raw emdash:", r.count('—'.encode('utf-8')), "escaped:", r.count(b'\\u2014'))
m=open('/home/wbic16/nf-variants/manifest.json','rb').read()
print("manifest ends newline:", m.endswith(b'\n'))
import json
# does dumps(indent=1) reproduce fragments byte-for-byte from its own parsed form?
f=open('/home/wbic16/nf-variants/fragments.json').read()
print("fragments == dumps(indent=1) of itself:", json.dumps(json.loads(f), indent=1) == f)
reg=json.loads(r)
print("registry == dumps(indent=1) of itself:", json.dumps(reg, indent=1) == r.decode())
man=json.loads(m)
print("manifest pins == fragments pins:", man['pins'] == json.loads(f)['pins'])
print("registry pins == reversed manifest pins[:10]:", reg['pins'] == list(reversed(man['pins'][:10])))
PY
