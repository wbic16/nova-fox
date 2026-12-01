#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-a2skysso-delta.sh wbic16@100.88.154.1:/tmp/hub-a2skysso-delta.sh || { echo SCP_FAIL; exit 1; }
ssh "${SSH_OPTS[@]}" wbic16@100.88.154.1 "bash /tmp/hub-a2skysso-delta.sh" > hub-a2skysso-delta.out 2>&1
echo "exit=$? bytes=$(stat -c %s hub-a2skysso-delta.out)"
cat hub-a2skysso-delta.out
