#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/close-ee1479-crosshome
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-verify.sh wbic16@100.88.154.1:/tmp/hub-close-ee1479-verify.sh || exit 1
ssh "${SSH_OPTS[@]}" wbic16@100.88.154.1 "bash /tmp/hub-close-ee1479-verify.sh" > recon.out 2>&1; echo "exit=$?"; cat recon.out
