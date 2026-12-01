#!/bin/bash
echo "=== jenkins-verify.result ==="; cat /home/wbic16/nf-env/registry/jenkins-verify.result 2>&1; ls -lt --time-style=full-iso /home/wbic16/nf-env/registry/ | head -20
echo "=== nf-repo status/log ==="; cd /home/wbic16/nf-repo; git status --porcelain=v1 -b | head; git log --oneline -3
echo "=== consumer42 status/log ==="; cd /home/wbic16/nf-consumer42; git status --porcelain=v1 -b | head -20; git log --oneline -6
echo "=== mp1 commit show stat ==="; cd /home/wbic16/nf-repo; git show --stat --oneline 818c204 | head -40
