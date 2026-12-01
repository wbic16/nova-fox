#!/bin/bash
set +e
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -1
SNAP=9ed5ac1dd174f4d5f501b7ad034d4cff5f30f968
echo "=== .gitignore (snap) ==="
git show $SNAP:.gitignore
echo "=== copy-tree.sh (snap) ==="
git show $SNAP:copy-tree.sh
echo "=== GATE-RULES diff head..snap ==="
git diff origin/exo $SNAP -- cadence/GATE-RULES.md | head -80
echo "=== build3.py diff demo141@exo vs demo142@snap (stat + guard region) ==="
git show origin/exo:builds/demo141/build3.py > /tmp/b141.py
git show $SNAP:builds/demo142/build3.py > /tmp/b142snap.py
diff /tmp/b141.py /tmp/b142snap.py | head -80
echo "diff_lines=$(diff /tmp/b141.py /tmp/b142snap.py | wc -l)"
echo "=== F52 delta stat demo141->demo142 (non-assets) ==="
git diff --stat a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4 origin/ee1632-fgame52-rebase -- builds/demo142/world.js builds/demo142/game3.js builds/demo142/test3.mjs builds/demo141/world.js builds/demo141/game3.js builds/demo141/test3.mjs 2>&1 | head
diff <(git show a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4:builds/demo141/world.js) <(git show origin/ee1632-fgame52-rebase:builds/demo142/world.js) | wc -l
diff <(git show a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4:builds/demo141/game3.js) <(git show origin/ee1632-fgame52-rebase:builds/demo142/game3.js) | wc -l
diff <(git show a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4:builds/demo141/test3.mjs) <(git show origin/ee1632-fgame52-rebase:builds/demo142/test3.mjs) | wc -l
echo "=== F98 delta sizes demo135->demo140 ==="
diff <(git show 4cb8b3ac5e66f7aa4844de0b4702bde4b171ed91:builds/demo135/game3.js) <(git show origin/ee1626-fgame98-key-dialog:builds/demo140/game3.js) | wc -l
diff <(git show 4cb8b3ac5e66f7aa4844de0b4702bde4b171ed91:builds/demo135/test3.mjs) <(git show origin/ee1626-fgame98-key-dialog:builds/demo140/test3.mjs) | wc -l
echo "=== demo141 tree file count + assets dirs ==="
git ls-tree -r --name-only origin/exo builds/demo141 | wc -l
git ls-tree --name-only origin/exo builds/demo141/assets/ | head -40
echo "=== INSPECT0 DONE ==="
