#!/bin/bash
# s2b-full-run.sh — create (if needed) + trigger the full suite job.
set -u
bash ~/s2b-jenkins.sh create nova-fox-e2e-s2bgate ~/job-s2bgate-full.xml
bash ~/s2b-jenkins.sh trigger nova-fox-e2e-s2bgate
sleep 5
echo "nextnum: $(bash ~/s2b-jenkins.sh nextnum nova-fox-e2e-s2bgate)"
