#!/bin/bash
set -u
D=~/workspace/nova-fox-restructure/test-pillar-demo103-ee1552
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" "$D/$1" wbic16@100.88.154.1:/tmp/nf-pillar103-$1 || exit 1
ssh "${SSH_OPTS[@]}" wbic16@100.88.154.1 "bash /tmp/nf-pillar103-$1" > "$D/$2" 2>&1; echo "exit=$?"; cat "$D/$2"
