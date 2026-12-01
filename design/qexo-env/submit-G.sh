#!/bin/bash
ssh -i ~/.ssh/id_ed25519 -o IdentitiesOnly=yes -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p" wbic16@100.88.154.1 'bash -s' <<'REMOTE_EOF'
python3 ~/qexo-dispatch/qexo-dispatch.py submit --title "nf-env G: assemble manifest + environment status" --by emise-qexo-env --task 27.7.6/9.8.9/7.8.13 --ram-gb 1 --bin-gb 32 --stage 'g1-manifest::$HOME/nf-env/bin/assemble-manifest.sh' --stage 'g2-show::head -8 $HOME/nf-env/ENVIRONMENT.md'
REMOTE_EOF
