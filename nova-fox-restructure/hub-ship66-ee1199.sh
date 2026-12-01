#!/bin/bash
set -u
echo "=== TIME ==="; date -Is; echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "=== LS-REMOTE ==="
cd /home/wbic16/nf-repo || exit 0
git ls-remote origin exo
echo "=== REFS CONTAINING 2c7f826 ==="
git branch -a --contains 2c7f826 2>/dev/null
git log --oneline -3 2c7f826
git show --stat --oneline 2c7f826 | head -30
echo "=== NF-SHIP66 ==="
ls -la /home/wbic16/nf-ship66/ 2>/dev/null | head -30
find /home/wbic16/nf-ship66 -maxdepth 3 -name 'index.html' -o -maxdepth 3 -name 'lite.html' 2>/dev/null | head
for f in $(find /home/wbic16/nf-ship66 -maxdepth 4 -name 'index.html' 2>/dev/null | head -3); do echo "--- $f"; sha256sum "$f"; stat -c '%s' "$f"; grep -o 'NF_SHIP_EE:[0-9]*' "$f" | sort | uniq -c; done
echo "=== AWSBOX STAGING NOW ==="
SSH_OPTS2=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new)
ssh "${SSH_OPTS2[@]}" wbic16@100.78.221.38 "ls -la ~/fox-phext-launch/site/ | head; sha256sum ~/fox-phext-launch/site/index.html; stat -c '%s' ~/fox-phext-launch/site/index.html; grep -o 'NF_SHIP_EE:[0-9]*' ~/fox-phext-launch/site/index.html | sort | uniq -c" 2>&1 | head -20
echo "awsbox_exit=$?"
