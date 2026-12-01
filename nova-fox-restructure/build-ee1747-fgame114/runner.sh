#!/bin/bash
# usage: runner.sh <script-basename> <outname>
set -u
cd ~/workspace/nova-fox-restructure/build-ee1747-fgame114
S="$1"; O="$2"
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" "$S" "wbic16@100.88.154.1:/tmp/$S" || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash "/tmp/$S" > "$O" 2>&1; echo "exit=$?"; cat "$O"
