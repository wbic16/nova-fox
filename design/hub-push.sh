#!/bin/bash
cd /home/wbic16/nf-repo || exit 1
git fetch origin 2>&1 | tail -2
echo "local HEAD: $(git rev-parse --short HEAD)  origin/exo: $(git rev-parse --short origin/exo)"
git rebase origin/exo 2>&1 | tail -2
git push origin HEAD:exo 2>&1 | tail -3
echo "ls-remote: $(git ls-remote origin refs/heads/exo)"
echo "HEAD:      $(git rev-parse HEAD)"
