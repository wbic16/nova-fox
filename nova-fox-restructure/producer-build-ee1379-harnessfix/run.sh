#!/bin/bash
# usage: run.sh <local-script> <remote-name> <out>
set -u
D=~/workspace/nova-fox-restructure/producer-build-ee1379-harnessfix
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" "$D/$1" wbic16@100.88.154.1:/tmp/$2 || exit 1
ssh "${SSH_OPTS[@]}" wbic16@100.88.154.1 "bash /tmp/$2" > "$D/$3" 2>&1; echo "exit=$?"; cat "$D/$3"
