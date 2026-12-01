#!/bin/bash
# usage: hub-ssh.sh 'remote command'   (file delivery: hub-ssh.sh 'cat > /tmp/x' < localfile)
exec ssh -i /home/hatch/.ssh/id_ed25519 -o IdentitiesOnly=yes -o BatchMode=yes \
  -o ConnectTimeout=20 -o StrictHostKeyChecking=accept-new \
  -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p" \
  wbic16@100.88.154.1 "$@"
