#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/consumer-regate-ee1596
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-poll.sh wbic16@100.88.154.1:/tmp/hub-poll-ee1596.sh || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-poll-ee1596.sh > poll.out 2>&1; echo "exit=$?"; cat poll.out
BN=$(grep -oP 'BN=\K[0-9]+' poll.out | head -1)
if [ -n "$BN" ]; then
  scp "${SSH_OPTS[@]}" wbic16@100.88.154.1:/tmp/e2e${BN}-console.txt ./console${BN}.out 2>/dev/null || true
  cp ./console${BN}.out ./console.out 2>/dev/null || true
fi
