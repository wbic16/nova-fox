#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/diag-ee1397-harness24
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-diag3.sh wbic16@100.88.154.1:/tmp/hub-diag1397-3.sh || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-diag1397-3.sh > diag3.out 2>&1; echo "exit=$?"; wc -l diag3.out; cat diag3.out
