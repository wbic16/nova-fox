#!/bin/bash
cd /home/wbic16/nf-repo || exit 1
cat docs/FEATURE-STATUS.md
echo '=== recent log ==='
git log --oneline -6
echo '=== engine dir ==='
ls engine/
git log --oneline -3 -- engine/integration | head -3
