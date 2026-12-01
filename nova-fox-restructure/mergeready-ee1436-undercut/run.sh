#!/bin/bash
set -u
D=~/workspace/nova-fox-restructure/mergeready-ee1436-undercut
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" "$D/$1" wbic16@100.88.154.1:/tmp/nf-mergeready1436-$1 || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/nf-mergeready1436-$1 > "$D/$2" 2>&1; echo "exit=$? bytes=$(wc -c < "$D/$2")"
