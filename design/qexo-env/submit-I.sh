#!/bin/bash
ssh -i ~/.ssh/id_ed25519 -o IdentitiesOnly=yes -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p" wbic16@100.88.154.1 'bash -s' <<'REMOTE_EOF'
python3 ~/qexo-dispatch/qexo-dispatch.py submit --title "nf-env I: jenkins-user git safe.directory for clone of record" --by emise-qexo-env --task 27.7.6/9.8.9/7.8.13 --ram-gb 1 --bin-gb 32 --stage 'i1-safe-directory::sudo -u jenkins git config --global --add safe.directory /home/wbic16/nf-repo && sudo -u jenkins git -C /home/wbic16/nf-repo rev-parse HEAD'
REMOTE_EOF
