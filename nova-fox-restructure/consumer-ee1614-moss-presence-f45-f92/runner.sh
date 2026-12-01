#!/bin/bash
# usage: runner.sh <name>  -> scp hub-<name>.sh to hub, run via fleet-ssh, tee to <name>.out
set -u
NAME="$1"
cd ~/workspace/nova-fox-restructure/consumer-ee1614-moss-presence-f45-f92
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" "hub-$NAME.sh" "wbic16@100.88.154.1:/tmp/hub-$NAME-ee1614.sh" || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash "/tmp/hub-$NAME-ee1614.sh" > "$NAME.out" 2>&1; echo "exit=$?"; cat "$NAME.out"
