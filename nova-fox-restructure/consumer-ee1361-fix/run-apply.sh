#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/consumer-ee1361-fix
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" install.sh.new wbic16@100.88.154.1:/tmp/install.sh.new || exit 1
scp "${SSH_OPTS[@]}" aws-apply.sh wbic16@100.88.154.1:/tmp/aws-apply.sh || exit 1
scp "${SSH_OPTS[@]}" hub-apply.sh wbic16@100.88.154.1:/tmp/hub-apply.sh || exit 1
ssh "${SSH_OPTS[@]}" wbic16@100.88.154.1 "bash /tmp/hub-apply.sh" > apply.out 2>&1; echo "exit=$?"; cat apply.out
