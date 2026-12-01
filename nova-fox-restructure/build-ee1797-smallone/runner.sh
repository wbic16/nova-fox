#!/bin/bash
# runner.sh <script-basename> <out-file> — scp a hub-*.sh/.py/.js to hub /tmp, run .sh via fleet-ssh
set -u
cd ~/workspace/nova-fox-restructure/build-ee1797-smallone
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp_file() { scp "${SSH_OPTS[@]}" "$1" "wbic16@100.88.154.1:/tmp/$1" || exit 1; }
run_sh() { ~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash "/tmp/$1" > "$2" 2>&1; echo "$1 exit=$?"; }
