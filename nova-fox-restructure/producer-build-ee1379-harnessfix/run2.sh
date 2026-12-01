#!/bin/bash
set -u
D=~/workspace/nova-fox-restructure/producer-build-ee1379-harnessfix
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" "$D/hub-fix.py" wbic16@100.88.154.1:/tmp/nf1379-fix.py || exit 1
scp "${SSH_OPTS[@]}" "$D/hub-apply.sh" wbic16@100.88.154.1:/tmp/nf1379-apply.sh || exit 1
ssh "${SSH_OPTS[@]}" wbic16@100.88.154.1 "bash /tmp/nf1379-apply.sh" > "$D/apply.out" 2>&1; echo "exit=$?"; cat "$D/apply.out"
