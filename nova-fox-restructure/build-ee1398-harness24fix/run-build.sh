#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/build-ee1398-harness24fix
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-build.sh wbic16@100.88.154.1:/tmp/hub-build1398.sh || exit 1
scp "${SSH_OPTS[@]}" hub-edit1398.py wbic16@100.88.154.1:/tmp/hub-edit1398.py || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-build1398.sh > build.out 2>&1; echo "exit=$?"
cat build.out
