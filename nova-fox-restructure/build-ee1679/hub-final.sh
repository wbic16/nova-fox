#!/bin/bash
set -u
cd ~/nf-build-ee1679
echo "== tracked-file diff demo157 vs demo156 (names only) =="
for f in $(git ls-files builds/demo156 | sed 's|builds/demo156/||'); do
  if [ -f "builds/demo157/$f" ]; then
    cmp -s "builds/demo156/$f" "builds/demo157/$f" || echo "DIFFERS: $f"
  else echo "MISSING in demo157: $f"; fi
done
echo "== files in demo157 not in demo156 tracked set =="
for f in $(cd builds/demo157 && find . -type f | sed 's|^\./||'); do
  git ls-files builds/demo156 | grep -qx "builds/demo156/$f" || echo "NEW: $f"
done | grep -v '^NEW: assets/1665/' | head -20
echo "(assets/1665/* snapshot files excluded above — git-ignored build output)"
echo "== test3.mjs diff (expect only the one pin) =="
diff builds/demo156/test3.mjs builds/demo157/test3.mjs || true
echo "== page3.html diff summary =="
diff builds/demo156/page3.html builds/demo157/page3.html | head -6 | cut -c1-220 || true
echo "== drop-down check on built page =="
python3 - <<'PY'
s=open('builds/demo157/index.html',encoding='utf-8').read()
print("has select id=variant-pick:", 'id="variant-pick"' in s, "| delta line id:", 'id="variant-delta"' in s, "| 'Earlier Nova Foxes':", 'Earlier Nova Foxes' in s)
print("offers name:", 'Every Realm Its Sun' in s, "| delta verbatim:", "Every realm gets its own sun and light, Delta Wood's river runs with water, the winds shift, the sand shows its grains" in s, "| route:", 'variants/1659/index.html' in s)
import os
print("archive route target exists:", os.path.exists('/home/wbic16/nf-variants/1659/index.html'))
PY
echo "== final hashes =="
sha256sum ~/nf-variants/manifest.json ~/nf-variants/fragments.json builds/demo157/{variants-registry.json,page3.html,test3.mjs,index.html,lite.html,regen-variants.py}
echo "== worktree state =="
git rev-parse HEAD; git branch --show-current; git status --porcelain | head -5
echo "== exo unmoved =="; git -C ~/nf-repo ls-remote origin exo
