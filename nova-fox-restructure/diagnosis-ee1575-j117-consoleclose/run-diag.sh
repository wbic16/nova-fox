#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/diagnosis-ee1575-j117-consoleclose
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
for n in 1 2 3 4 5; do
  scp "${SSH_OPTS[@]}" hub-diag${n}.sh wbic16@100.88.154.1:/tmp/hub-diag${n}-ee1575.sh || exit 1
  ~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-diag${n}-ee1575.sh > diag${n}.out 2>&1; echo "diag${n} exit=$?"
done
wc -l diag*.out
