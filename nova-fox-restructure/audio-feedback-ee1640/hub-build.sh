#!/bin/bash
set -u
cd ~/nf-audio-wt || exit 10
echo '--- copy character set into repo ---'
mkdir -p audio/character
cp ~/nova-fox-character-audio/*.ogg audio/character/
cp ~/nova-fox-character-audio/MANIFEST.md audio/character/
ls audio/character | wc -l
python3 - << 'PYEOF'
import hashlib, pathlib
man = pathlib.Path("audio/character/MANIFEST.md").read_text()
ok = 0
for line in man.splitlines():
    cells = [c.strip() for c in line.strip().strip("|").split("|")]
    if len(cells) >= 11 and cells[0].endswith(("-motif","-hurt","-step","-call","-idle")):
        data = pathlib.Path("audio/character", cells[0] + ".ogg").read_bytes()
        assert hashlib.sha256(data).hexdigest() == cells[10].lower(), cells[0]
        ok += 1
print("manifest ogg sha256 verified:", ok)
PYEOF
cp /tmp/audiofx.js builds/demo146/audiofx.js
cd builds/demo146 || exit 11
echo '--- pre-check: pins that might assert old audio behaviour ---'
grep -n 'sfx\.land\|prevVy\|sfx\.jump()\|sfx\.step()' test3.mjs | head -20
echo '--- patch game3 ---'
python3 /tmp/patch_game3.py
echo '--- patch build3 ---'
python3 /tmp/patch_build3.py
echo '--- patch test3 ---'
python3 /tmp/patch_test3.py
echo '--- syntax check ---'
node --check game3.js && echo 'game3 syntax OK'
node --check audiofx.js && echo 'audiofx syntax OK'
python3 -c "import ast; ast.parse(open('build3.py').read()); print('build3 syntax OK')"
