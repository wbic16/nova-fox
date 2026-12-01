#!/bin/bash
echo "== area demo35 layout =="
ls ~/nf-env/areas/demo35/
ls ~/nf-env/areas/demo35/engine/integration 2>/dev/null | head -8
echo "== demo35 full job command =="
grep -A8 "<command>" /var/lib/jenkins/jobs/nova-fox-e2e-demo35/config.xml | head -12
echo "== demo35 lite job command =="
grep -A8 "<command>" /var/lib/jenkins/jobs/nova-fox-e2e-demo35-lite/config.xml | head -12
echo "== my area layout =="
ls ~/nf-env/areas/demo43/
ls ~/nf-env/areas/demo43/engine 2>/dev/null
