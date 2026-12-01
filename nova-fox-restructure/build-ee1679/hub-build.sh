#!/bin/bash
set -eu
EXO=e28448347aebe8a37f5e6b790ada04bc7ffe8dc4
WT=~/nf-build-ee1679
echo "== pre: manifest/fragments hashes =="
mkdir -p /tmp/b1679-backup
cp ~/nf-variants/manifest.json /tmp/b1679-backup/manifest.json
cp ~/nf-variants/fragments.json /tmp/b1679-backup/fragments.json
sha256sum ~/nf-variants/manifest.json ~/nf-variants/fragments.json
echo "== worktree =="
if [ -e "$WT" ]; then echo "WORKTREE EXISTS — ABORT"; exit 1; fi
git -C ~/nf-repo worktree add "$WT" -b ee1679-variants-regen "$EXO"
git -C "$WT" rev-parse HEAD
echo "== copy tree demo156 -> demo157 (copy-tree.sh, snapshot dirs excluded) =="
cd "$WT"
bash ~/nf-ship-ee1665/copy-tree.sh builds/demo156 builds/demo157
ls builds/demo157/assets/
echo "== place regeneration script =="
cp /tmp/regen-variants-b1679.py builds/demo157/regen-variants.py
chmod +x builds/demo157/regen-variants.py
ls -l builds/demo157/regen-variants.py
echo "== update exactly one test pin =="
python3 - <<'PY'
from pathlib import Path
p = Path("builds/demo157/test3.mjs")
s = p.read_text(encoding="utf-8")
old_name = "the registry pins the key-delta ships — ten, EE 1405..1630, newest first"
new_name = "the registry pins the key-delta ships — eleven, EE 1405..1659, newest first"
old_body = 'pins113.length === 10 && pins113[0].ee === "1630" && pins113[9].ee === "1405"'
new_body = 'pins113.length === 11 && pins113[0].ee === "1659" && pins113[10].ee === "1405"'
assert s.count(old_name) == 1, f"name count {s.count(old_name)}"
assert s.count(old_body) == 1, f"body count {s.count(old_body)}"
s = s.replace(old_name, new_name).replace(old_body, new_body)
p.write_text(s, encoding="utf-8")
print("test pin updated: name + its count/range assertion, one pin only")
PY
grep -n 'the registry pins the key-delta ships' builds/demo157/test3.mjs
echo "== hashes before regen =="
sha256sum ~/nf-variants/fragments.json builds/demo157/variants-registry.json builds/demo157/page3.html | tee /tmp/b1679-hashes-before.txt
echo "== run regeneration script (run 1) =="
python3 builds/demo157/regen-variants.py --tree builds/demo157
echo "== hashes after run 1 =="
sha256sum ~/nf-variants/fragments.json builds/demo157/variants-registry.json builds/demo157/page3.html | tee /tmp/b1679-hashes-run1.txt
echo "== run 2 (idempotency) =="
python3 builds/demo157/regen-variants.py --tree builds/demo157
sha256sum ~/nf-variants/fragments.json builds/demo157/variants-registry.json builds/demo157/page3.html | tee /tmp/b1679-hashes-run2.txt
diff /tmp/b1679-hashes-run1.txt /tmp/b1679-hashes-run2.txt && echo "IDEMPOTENT: run2 changed zero bytes"
echo "== fragments diff vs backup (expect only the appended 1659 pin) =="
diff /tmp/b1679-backup/fragments.json ~/nf-variants/fragments.json | head -30 || true
echo "== manifest untouched? =="
sha256sum ~/nf-variants/manifest.json; cmp ~/nf-variants/manifest.json /tmp/b1679-backup/manifest.json && echo "manifest byte-identical"
echo "== registry summary =="
python3 - <<'PY'
import json
r=json.load(open('builds/demo157/variants-registry.json'))
print("registry pins", len(r['pins']), [p['ee'] for p in r['pins']])
print("header currentAtPin", r['currentAtPin'], "pinnedAtEE", r['pinnedAtEE'])
print("1659 first:", r['pins'][0]['name'], "|", r['pins'][0]['loadRoute'], "|", r['pins'][0]['fullSha256'])
f=json.load(open('/home/wbic16/nf-variants/fragments.json'))
print("fragments pins", len(f['pins']), [p['ee'] for p in f['pins']])
PY
echo "== git status (worktree) =="
git -C "$WT" status --porcelain | head -30
git -C "$WT" diff --stat -- builds/demo157 2>/dev/null | tail -5 || true
