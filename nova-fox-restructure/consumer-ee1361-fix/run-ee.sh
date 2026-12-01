#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/consumer-ee1361-fix
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" aws-ee.sh wbic16@100.88.154.1:/tmp/aws-ee.sh || exit 1
scp "${SSH_OPTS[@]}" hub-ee.sh wbic16@100.88.154.1:/tmp/hub-ee.sh || exit 1
ssh "${SSH_OPTS[@]}" wbic16@100.88.154.1 "bash /tmp/hub-ee.sh" > ee.out 2>&1; echo "exit=$?"; cat ee.out
