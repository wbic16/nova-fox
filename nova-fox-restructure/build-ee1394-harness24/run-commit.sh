#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/build-ee1394-harness24
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-commit.sh wbic16@100.88.154.1:/tmp/hub-commit1394.sh || { echo SCP_FAIL; exit 1; }
ssh "${SSH_OPTS[@]}" wbic16@100.88.154.1 "bash /tmp/hub-commit1394.sh" > commit.out 2>&1
echo "exit=$? bytes=$(stat -c %s commit.out)"; cat commit.out
