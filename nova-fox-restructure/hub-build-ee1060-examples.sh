#!/bin/bash
set -u
cd /home/wbic16/nf-repo/builds/demo37 || exit 99
grep -n 'FORM_EXAMPLES\|FORM_EXAMPLE_MIXED' forms.js | head
sed -n '600,760p' forms.js
echo "=== count form checks in test3 ==="
grep -c 'check("form' test3.mjs; grep -c 'check(`form' test3.mjs
grep -n 'builtHtml\|_built_module\|index.html' test3.mjs | head -20
echo "=== how index built module embedded: markers ==="
grep -n 'player forms: the phext' index.html _built_module3.mjs | head
grep -n 'NARRATION_AUDIO\|__INTRO_VIDEO' index.html | head -5
# find spans for narration/intro in index vs module
python3 - <<'PY'
import re
idx=open('index.html',encoding='utf-8').read()
print('index len chars',len(idx))
print('NF count',idx.count('NF_SHIP_EE:974'))
# locate forms section start/end in index
s=idx.find('// ===== player forms:')
e=idx.find('// ===== player ideas:',s)
print('forms span',s,e, e-s)
print(idx[s:s+200])
PY
