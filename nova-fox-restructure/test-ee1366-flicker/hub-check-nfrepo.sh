#!/bin/bash
set +e
echo "nf-repo head=$(cd ~/nf-repo && git rev-parse HEAD)"
ls ~/nf-repo/builds/ | tail -20
ls -d ~/nf-repo/builds/demo74 2>&1; echo "demo74_in_nfrepo_exit=$?"
ls -d ~/nf-flicker/builds/demo74 2>&1
cat /var/lib/jenkins/nova-fox-e2e-runner.sh 2>/dev/null | head -40 || sudo cat /var/lib/jenkins/nova-fox-e2e-runner.sh 2>/dev/null | head -40
