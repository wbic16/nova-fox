#!/bin/bash
# s2b-probe-run.sh — create (if needed) + trigger the S-2b probe job.
set -u
bash ~/s2b-jenkins.sh create nova-fox-e2e-s2bgate-probe ~/job-s2bgate-probe.xml
bash ~/s2b-jenkins.sh trigger nova-fox-e2e-s2bgate-probe
sleep 5
echo "nextnum: $(bash ~/s2b-jenkins.sh nextnum nova-fox-e2e-s2bgate-probe)"
