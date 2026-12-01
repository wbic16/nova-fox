#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/harvest-ee1606
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-verify.sh wbic16@100.88.154.1:/tmp/hub-harvest-ee1606.sh || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-harvest-ee1606.sh > hub-check.txt 2>&1; echo "hub_exit=$?"
# retrieve console copy
scp "${SSH_OPTS[@]}" wbic16@100.88.154.1:~/nf-jenkins-console-ee1606.txt ./jenkins-lastsuccess-console.txt 2>/dev/null; echo "console_scp_exit=$?"
wc -c hub-check.txt jenkins-lastsuccess-console.txt 2>/dev/null; cat hub-check.txt
