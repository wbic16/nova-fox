#!/bin/bash
# Runs ON the hub: fetch build-wiki.py + RUNBOOK from awsbox instance src; print both.
set -u
scp -q -o BatchMode=yes wbic16@100.78.221.38:/home/wbic16/nova-fox-wiki/src/build-wiki.py /home/wbic16/imgalign-build-wiki.py
scp -q -o BatchMode=yes wbic16@100.78.221.38:/home/wbic16/nova-fox-wiki/src/RUNBOOK.md /home/wbic16/imgalign-RUNBOOK.md
wc -l /home/wbic16/imgalign-build-wiki.py /home/wbic16/imgalign-RUNBOOK.md
echo "================ RUNBOOK ================"
cat /home/wbic16/imgalign-RUNBOOK.md
