#!/bin/bash
set -u
echo "== copy-tree.sh =="; cat ~/nf-ship-ee1665/copy-tree.sh
echo "== build3 EE derivation =="; grep -n 'NF_SHIP_EE\|^EE\|EE =' ~/nf-ship-ee1665/builds/demo156/build3.py | head -20
echo "== build3 outputs =="; grep -n 'write_text\|index.html' ~/nf-ship-ee1665/builds/demo156/build3.py | head -20
echo "== test pin context =="; sed -n '14190,14240p' ~/nf-ship-ee1665/builds/demo156/test3.mjs
echo "== narration audio dir =="; ls ~/nf-ship-ee1665/audio/narration-audio-joy/ 2>/dev/null | head; ls ~/nf-ship-ee1665/audio/ 2>/dev/null | head
echo "== git ls-files demo156 assets =="; git -C ~/nf-ship-ee1665 ls-files builds/demo156/assets | head -20
echo "== demo156 tracked? =="; git -C ~/nf-ship-ee1665 ls-files builds/demo156 | wc -l; git -C ~/nf-ship-ee1665 check-ignore builds/demo156/assets/1665 2>/dev/null || echo "not ignored"
echo "== fragments formatting =="; head -c 600 ~/nf-variants/fragments.json; echo; python3 -c "
import json
raw=open('/home/wbic16/nf-variants/fragments.json').read()
print('ends newline:', raw.endswith(chr(10)))
d=json.loads(raw)
print('indent check first pin raw == dumps?', raw[:200])
"
echo "== registry formatting =="; head -c 600 ~/nf-ship-ee1665/builds/demo156/variants-registry.json; echo
echo "== page3 PINS literal formatting =="; python3 - <<'PY'
s=open('/home/wbic16/nf-ship-ee1665/builds/demo156/page3.html').read()
i=s.index('var PINS = '); print(repr(s[i:i+500]))
PY
