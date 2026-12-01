#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/build-ee1710-honeybear
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
for n in 3 4 5 6; do scp "${SSH_OPTS[@]}" "hub-inspect$n.sh" "wbic16@100.88.154.1:/tmp/hub-inspect$n.sh" || exit 1; ~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash "/tmp/hub-inspect$n.sh" > "inspect$n.out" 2>&1; echo "i$n exit=$? lines=$(wc -l < inspect$n.out)"; done
