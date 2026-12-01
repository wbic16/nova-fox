#!/bin/bash
set -u
echo "=== HUB demo66 (nf-ship66 worktree) ==="
cd /home/wbic16/nf-ship66/builds/demo66 || exit 0
ls -la index.html lite.html nova-fox-full.html *.gz 2>/dev/null
for f in index.html lite.html nova-fox-full.html nova-fox.phext.gz; do if [ -f "$f" ]; then sha256sum "$f"; stat -c '%s %n' "$f"; grep -o 'NF_SHIP_EE:[0-9]*' "$f" 2>/dev/null | sort | uniq -c; fi; done
echo "=== SHIPLOG ==="
cat SHIPLOG.md 2>/dev/null | head -40
echo "=== AWSBOX FULL + GZ ==="
SSH_OPTS2=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new)
ssh "${SSH_OPTS2[@]}" wbic16@100.78.221.38 "cd ~/fox-phext-launch/site && ls -la && sha256sum nova-fox-full.html index.html *.gz 2>/dev/null; grep -o 'NF_SHIP_EE:[0-9]*' nova-fox-full.html | sort | uniq -c" 2>&1 | grep -v cargo/env
