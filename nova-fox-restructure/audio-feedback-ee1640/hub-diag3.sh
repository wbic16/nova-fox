#!/bin/bash
set -u
cp ~/nf-cadence-wt/builds/demo142/game3.js /tmp/g142.mjs
cp ~/nf-audio-wt/builds/demo146/game3.js /tmp/g146.mjs
node --check /tmp/g142.mjs && echo 'demo142 game3 parses'
node --check /tmp/g146.mjs && echo 'demo146 game3 parses'
python3 - << 'PYEOF'
a = open('/tmp/g142.mjs', encoding='utf-8').read()
b = open('/tmp/g146.mjs', encoding='utf-8').read()
for ch in '{}()[]':
    print(ch, 'demo142', a.count(ch), 'demo146', b.count(ch), 'delta', b.count(ch) - a.count(ch))
PYEOF
