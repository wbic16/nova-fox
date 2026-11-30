#!/bin/bash
# s2b-probe-rerun.sh — recreate the probe job with the updated
# config (config POST 500s on this Jenkins; delete+create works),
# trigger it, and report the build number.
set -u
bash ~/s2b-jenkins.sh delete nova-fox-e2e-s2bgate-probe || true
sleep 2
bash ~/s2b-jenkins.sh create nova-fox-e2e-s2bgate-probe ~/job-s2bgate-probe.xml
bash ~/s2b-jenkins.sh trigger nova-fox-e2e-s2bgate-probe
sleep 5
echo "nextnum: $(bash ~/s2b-jenkins.sh nextnum nova-fox-e2e-s2bgate-probe)"
