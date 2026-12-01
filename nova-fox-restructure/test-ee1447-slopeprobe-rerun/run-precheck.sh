#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/test-ee1447-slopeprobe-rerun
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-precheck.sh wbic16@100.88.154.1:/tmp/hub-precheck1447.sh || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-precheck1447.sh > precheck.out 2>&1; echo "exit=$?"; cat precheck.out
