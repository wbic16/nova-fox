#!/bin/bash
set -u
echo "== worktree =="
cd ~/nf-build-ee1679 || exit 1
echo "branch: $(git rev-parse --abbrev-ref HEAD)"
echo "HEAD: $(git rev-parse HEAD)"
echo "expected HEAD: e28448347aebe8a37f5e6b790ada04bc7ffe8dc4"
echo "--- git status --porcelain ---"
git status --porcelain
echo "--- end status ---"
echo "== demo157 index =="
sha256sum builds/demo157/index.html
echo "expected: a95ff942a9cfa9aa66127e15247d5ea4c38a3741c5aa1c91ceab12623d6a4de5"
echo "NF_SHIP_EE:1665 count in index.html: $(grep -o 'NF_SHIP_EE:1665' builds/demo157/index.html | wc -l)"
echo "NF_SHIP_EE tokens in index.html:"
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo157/index.html | sort | uniq -c || true
echo "== variants archive =="
sha256sum ~/nf-variants/manifest.json ~/nf-variants/fragments.json
echo "expected manifest: 751918157675731b5c2654d5f4ea340b784f3fe263829f6733f7219058fc9648"
echo "expected fragments(post-regen): d725407a73ef6d20fc39191629c3b7f8586bd17c127fff5831200afa06b01660"
python3 - <<'PY'
import json
m=json.load(open('/home/wbic16/nf-variants/manifest.json'))
f=json.load(open('/home/wbic16/nf-variants/fragments.json'))
print("manifest pins:", len(m.get('pins',[])), "last:", m['pins'][-1].get('ee') if m.get('pins') else None, m['pins'][-1].get('name') if m.get('pins') else None)
print("fragments pins:", len(f.get('pins',[])), "last:", f['pins'][-1].get('ee') if f.get('pins') else None, f['pins'][-1].get('name') if f.get('pins') else None)
print("fragments keys:", list(f.keys()))
print("manifest==fragments pins:", m.get('pins')==f.get('pins'))
PY
echo "== registry in tree =="
sha256sum builds/demo157/variants-registry.json builds/demo157/page3.html builds/demo157/regen-variants.py
python3 - <<'PY'
import json
r=json.load(open('builds/demo157/variants-registry.json'))
print("registry pins:", len(r.get('pins',[])), "first:", r['pins'][0].get('ee'), "last:", r['pins'][-1].get('ee'))
PY
echo "== regen verify-only =="
python3 builds/demo157/regen-variants.py --verify-only; echo "verify_only_exit=$?"
echo "== nf-repo state =="
cd ~/nf-repo && echo "nf-repo HEAD: $(git rev-parse HEAD)" && git status --porcelain | head -20; echo "nf-repo status lines: $(git status --porcelain | wc -l)"
ls -d ~/nf-repo/builds/demo157 2>/dev/null && echo "DEMO157_EXISTS_IN_NF_REPO" || echo "demo157 absent in nf-repo (expected pre-materialize)"
