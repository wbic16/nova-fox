#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/build-ee1547-pillar-pin2
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-inspect.sh wbic16@100.88.154.1:/tmp/hub-build1547-inspect.sh || exit 1
ssh "${SSH_OPTS[@]}" wbic16@100.88.154.1 "bash /tmp/hub-build1547-inspect.sh" > inspect.out 2>&1; echo "exit=$?"; cat inspect.out
