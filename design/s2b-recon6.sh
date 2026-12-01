#!/bin/bash
# s2b-recon6.sh — japi helper + full-suite job config + serve script.
set -u
echo "== hub-japi.sh =="
cat ~/hub-japi.sh
echo "== s2money full job config =="
cat /var/lib/jenkins/jobs/nova-fox-e2e-s2money/config.xml
echo "== s2-serve-start.sh =="
cat ~/s2-serve-start.sh
echo "== s2-serve.py (head) =="
sed -n '1,50p' ~/s2-serve.py
