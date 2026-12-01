#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/close-ee1811-smallone
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" "hub-verify.sh" "wbic16@100.88.154.1:/tmp/hub-verify-close-ee1811.sh" || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash "/tmp/hub-verify-close-ee1811.sh" > "verify.out" 2>&1; echo "exit=$?"; cat "verify.out"
scp "${SSH_OPTS[@]}" "check-smallone.sh" "wbic16@100.88.154.1:/tmp/check-smallone-ee1811.sh" || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash "/tmp/check-smallone-ee1811.sh" > "smallone-count.out" 2>&1; echo "exit=$?"; cat "smallone-count.out"
