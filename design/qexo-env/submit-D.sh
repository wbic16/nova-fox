#!/bin/bash
ssh -i ~/.ssh/id_ed25519 -o IdentitiesOnly=yes -o "ProxyCommand=nc -X connect -x hatch-egress-proxy:3130 %h %p" wbic16@100.88.154.1 'bash -s' <<'REMOTE_EOF'
python3 ~/qexo-dispatch/qexo-dispatch.py submit --title "nf-env D: jenkins template install + one-shot verify run (demo26 smoke)" --by emise-qexo-env --task 27.7.6/9.8.9/7.8.13 --ram-gb 2 --bin-gb 32 --stage 'd1-install-template::sudo mkdir -p /var/lib/jenkins/jobs/nova-fox-e2e-template && sudo cp $HOME/nf-env/jenkins/nova-fox-e2e-template.config.xml /var/lib/jenkins/jobs/nova-fox-e2e-template/config.xml && sudo chown -R jenkins:jenkins /var/lib/jenkins/jobs/nova-fox-e2e-template && ls -la /var/lib/jenkins/jobs/nova-fox-e2e-template/' --stage 'd2-oneshot-run::$HOME/nf-env/bin/nf-jenkins.sh run demo26 smoke any'
REMOTE_EOF
