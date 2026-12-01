#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/build-ee1517-reach
name=$1; out=$2
scp -i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p" hub-$name.sh wbic16@100.88.154.1:/tmp/hub-$name-ee1517.sh || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-$name-ee1517.sh > $out 2>&1; echo "$name exit=$?"
