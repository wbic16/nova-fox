#!/bin/bash
ssh -i ~/.ssh/id_ed25519 -o IdentitiesOnly=yes -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p" wbic16@100.88.154.1 'bash -s' <<'REMOTE_EOF'
python3 ~/qexo-dispatch/qexo-dispatch.py submit --title "nf-env C: isolated area verify1 + unit suite" --by emise-qexo-env --task 27.7.6/9.8.9/7.8.13 --ram-gb 4 --bin-gb 32 --stage 'c1-area::$HOME/nf-env/bin/nf-area.sh create verify1' --stage 'c2-unit::$HOME/nf-env/bin/nf-unit.sh verify1'
REMOTE_EOF
