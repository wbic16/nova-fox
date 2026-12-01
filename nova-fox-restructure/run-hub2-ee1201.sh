#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-design2-ee1201.sh wbic16@100.88.154.1:/tmp/hub-design2-ee1201.sh || exit 1
ssh "${SSH_OPTS[@]}" wbic16@100.88.154.1 "bash /tmp/hub-design2-ee1201.sh" > hub-design2-ee1201.out 2>&1
echo "exit=$? bytes=$(stat -c %s hub-design2-ee1201.out)"
