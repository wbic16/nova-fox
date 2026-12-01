#!/bin/bash
set -u
echo "== hub exo + demo68 =="
cd ~/nf-repo || exit 1
git fetch origin exo 2>&1 | tail -2
echo "ORIGIN_EXO=$(git rev-parse origin/exo)"
echo "== awsbox staged + webroot (via hub ssh) =="
SSH_OPTS2=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new)
ssh "${SSH_OPTS2[@]}" wbic16@100.78.221.38 'echo STAGED; cd ~/fox-phext-launch/site && sha256sum index.html nova-fox-full.html; stat -c "%s %n" index.html nova-fox-full.html; echo TOKENS_LOADER; grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c; echo TOKENS_FULL; grep -o "NF_SHIP_EE:[0-9]*" nova-fox-full.html | sort | uniq -c; ls assets/; echo WEBROOT; sha256sum /sites/web/fox.phext.io/index.html; grep -o "NF_SHIP_EE:[0-9]*" /sites/web/fox.phext.io/index.html | sort | uniq -c' 2>&1 | grep -v cargo/env
echo "awsbox_ssh_exit=${PIPESTATUS[0]}"
echo "EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
echo "== DONE =="
