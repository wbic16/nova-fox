#!/bin/bash
set -u
cd ~/workspace/nova-fox-restructure/consumer-regate-ee1596
SSH_OPTS=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p")
scp "${SSH_OPTS[@]}" hub-shipcommit.sh wbic16@100.88.154.1:/tmp/hub-shipcommit-ee1596.sh || exit 1
~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh aletheia-core bash /tmp/hub-shipcommit-ee1596.sh > shipcommit.out 2>&1; echo "exit=$?"; grep -E "SHIP_EE|head_before|staged_|stamp_commit|origin_exo_before|push_exit|lsremote_after|ff_exit|nf_repo_head|ship_wt_status|DONE" shipcommit.out
