#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/build-ee1398-harness24fix
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-verify.sh wbic16@100.88.154.1:/tmp/hub-verify1398.sh || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-verify1398.sh > verify.out 2>&1; echo "exit=$?"
cat verify.out
echo "=== partial commit.out from interrupted run ==="
cat commit.out 2>/dev/null || echo "(no commit.out)"
