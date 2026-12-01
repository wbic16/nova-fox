#!/bin/bash
set -u
SSH_OPTS2=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new)
ssh "${SSH_OPTS2[@]}" wbic16@100.78.221.38 "ls /sites/web/fox.phext.io/ 2>/dev/null; ls /sites/web/fox.phext.io/assets/ 2>/dev/null; ls ~/fox-phext-launch/site/" 2>&1 | grep -v cargo/env
