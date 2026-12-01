#!/bin/bash
set +e
cd ~/workspace/nova-fox-restructure/close-ee1505-withe || exit 1
scp -i ~/.ssh/id_ed25519 -o IdentitiesOnly=yes -o BatchMode=yes -o ConnectTimeout=20 -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p" hub-verify.sh wbic16@100.88.154.1:/tmp/hub-verify-close-ee1505.sh 2>&1
echo "scp_exit=$?"
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-verify-close-ee1505.sh 2>&1 | tee verify.out
