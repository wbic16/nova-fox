#!/bin/bash
set -u
D=~/workspace/nova-fox-restructure/merge-ready-ee1693-captain
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" "$D/hub-verify.sh" wbic16@100.88.154.1:/tmp/nf-ee1693-hub-verify.sh || exit 1
ssh "${SSH_OPTS[@]}" wbic16@100.88.154.1 "bash /tmp/nf-ee1693-hub-verify.sh" > "$D/verify.out" 2>&1; echo "exit=$?"
cat "$D/verify.out"
