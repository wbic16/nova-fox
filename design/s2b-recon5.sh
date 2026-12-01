#!/bin/bash
# s2b-recon5.sh — Jenkins job configs + hub helpers (read-only).
set -u
echo "== home helpers =="
ls ~ | grep -i 'japi\|jenkins\|serve\|hub-' || true
ls ~/s2-probe/ 2>/dev/null || true
echo "== jenkins jobs =="
ls /var/lib/jenkins/jobs/ 2>/dev/null | grep 's2\|template' || sudo -n ls /var/lib/jenkins/jobs/ 2>/dev/null | grep 's2\|template' || echo "cannot list jobs dir"
echo "== s2money probe2 config =="
cat /var/lib/jenkins/jobs/nova-fox-e2e-s2money-probe2/config.xml 2>/dev/null || echo "cannot read probe2 config"
