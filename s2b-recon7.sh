#!/bin/bash
# s2b-recon7.sh — recent producers' Jenkins idiom (structure only).
set -u
echo "== p2fix-jenkins.sh =="
cat ~/p2fix-jenkins.sh
echo "== p5-jenkins-create.py (head 60) =="
sed -n '1,60p' ~/p5-jenkins-create.py 2>/dev/null || true
