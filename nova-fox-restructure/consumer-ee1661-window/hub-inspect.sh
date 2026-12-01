#!/bin/bash
set +e
cd ~/nf-repo || exit 1
git fetch origin 2>&1 | tail -1
echo "--- telemetry commits ---"
git log --oneline 50a198764a5ce7dd7d912435d7532966b8c742ec..origin/ee1652-telemetry | head -10
echo "telemetry first-parent-base: $(git rev-parse origin/ee1652-telemetry~3 2>/dev/null)"
echo "--- files differing: demo153@23ff4ba (EE1654 ship) vs demo153@telemetry tip ---"
git diff --name-status 23ff4babad9d328b436ce1285331a20bd5a185da origin/ee1652-telemetry -- builds/demo153 | head -40
echo "--- files differing: demo153@50a1987 vs telemetry tip (name only) ---"
git diff --name-only 50a198764a5ce7dd7d912435d7532966b8c742ec origin/ee1652-telemetry -- builds/demo153 | head -40
echo "--- what is at 50a1987 builds ---"; git ls-tree --name-only 50a1987 builds/ | tail -5
echo "--- telemetry branch root parent chain ---"
git log --format='%h %p %s' origin/ee1652-telemetry | head -6
echo "--- diff stat telemetry tip vs its oldest commit parent ---"
BASE=$(git rev-list --max-parents=0 origin/ee1652-telemetry 2>/dev/null | head -1); echo "root=$BASE"
git log --format='%h %s' origin/ee1652-telemetry | tail -3
echo "--- per-file diff: demo154@2bbf88d page3/test3 vs demo155@199063f ---"
git diff --stat 2bbf88d1423f593cc36a27bcb2af17cf9e0e43e2:builds/demo154/page3.html origin/ee1656-mobile-presentation:builds/demo155/page3.html
git diff --stat 2bbf88d1423f593cc36a27bcb2af17cf9e0e43e2:builds/demo154/test3.mjs origin/ee1656-mobile-presentation:builds/demo155/test3.mjs
git diff --stat 2bbf88d1423f593cc36a27bcb2af17cf9e0e43e2:builds/demo154/game3.js origin/ee1656-mobile-presentation:builds/demo155/game3.js; echo "game3 diff lines above (expect 0)"
echo "--- copy-tree.sh location ---"; find ~/nf-repo/builds/demo154 -maxdepth 1 -name 'copy-tree*' 2>/dev/null; ls ~/nf-consumer-ee1657/builds/demo154/copy-tree.sh 2>/dev/null; find ~ -maxdepth 3 -name 'copy-tree.sh' 2>/dev/null | head -3
grep -rn "copy-tree" ~/nf-consumer-ee1657/builds/demo154/build3.py 2>/dev/null | head -2; ls ~/nf-repo/*.sh 2>/dev/null | head
echo "=== INSPECT DONE ==="
