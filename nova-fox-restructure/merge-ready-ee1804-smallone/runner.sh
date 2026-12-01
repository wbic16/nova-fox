#!/bin/bash
set -u
NAME="$1"; shift || true
cd ~/workspace/nova-fox-restructure/merge-ready-ee1804-smallone
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" "hub-$NAME.sh" "wbic16@100.88.154.1:/tmp/hub-$NAME-t1804.sh" || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash "/tmp/hub-$NAME-t1804.sh" "$@" > "$NAME.out" 2>&1; echo "exit=$?"; cat "$NAME.out"
