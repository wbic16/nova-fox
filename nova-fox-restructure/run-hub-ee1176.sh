#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
for k in check jenkins detail extra; do
  scp "${SSH_OPTS[@]}" hub-$k-ee1176.sh wbic16@100.88.154.1:/tmp/hub-$k-ee1176.sh || { echo "SCP_FAIL $k"; exit 1; }
  echo "copied $k"
done
for k in check jenkins detail extra; do
  ssh "${SSH_OPTS[@]}" wbic16@100.88.154.1 "bash /tmp/hub-$k-ee1176.sh" > hub-$k-ee1176.out 2>&1
  echo "$k exit=$? bytes=$(stat -c %s hub-$k-ee1176.out)"
done
