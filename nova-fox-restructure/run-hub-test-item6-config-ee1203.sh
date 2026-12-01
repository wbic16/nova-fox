#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-test-item6-config-ee1203.sh wbic16@100.88.154.1:/tmp/hub-test-item6-config-ee1203.sh || { echo SCP_FAIL; exit 1; }
ssh "${SSH_OPTS[@]}" wbic16@100.88.154.1 "bash /tmp/hub-test-item6-config-ee1203.sh" > hub-test-item6-config-ee1203.out 2>&1
echo "exit=$? bytes=$(stat -c %s hub-test-item6-config-ee1203.out)"
cat hub-test-item6-config-ee1203.out
