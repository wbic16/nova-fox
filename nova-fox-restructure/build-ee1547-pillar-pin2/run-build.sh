#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/build-ee1547-pillar-pin2
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-build.sh wbic16@100.88.154.1:/tmp/hub-build1547.sh || exit 1
scp "${SSH_OPTS[@]}" edit-harness.py wbic16@100.88.154.1:/tmp/edit-harness-1547.py || exit 1
ssh "${SSH_OPTS[@]}" wbic16@100.88.154.1 "bash /tmp/hub-build1547.sh" > build.out 2>&1; echo "exit=$?"; cat build.out
