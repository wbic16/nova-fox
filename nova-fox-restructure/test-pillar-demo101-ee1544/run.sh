#!/bin/bash
set -u
D=~/workspace/nova-fox-restructure/test-pillar-demo101-ee1544
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
# $1 = hub script basename e.g. hub-verify.sh ; $2 = output file e.g. verify.out
# hub file will be /tmp/nf-pillar101-<basename without .sh? keep full> - prior pattern used /tmp/nf-pillar2-$1 ; here use /tmp/nf-pillar101-$1
scp "${SSH_OPTS[@]}" "$D/$1" wbic16@100.88.154.1:/tmp/nf-pillar101-$1 || exit 1
ssh "${SSH_OPTS[@]}" wbic16@100.88.154.1 "bash /tmp/nf-pillar101-$1" > "$D/$2" 2>&1; echo "exit=$?"; cat "$D/$2"
