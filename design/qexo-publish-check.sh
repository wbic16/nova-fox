#!/bin/bash
echo "== tags on quarterexo =="
git ls-remote --tags git@github.com:wbic16/quarterexo.git 2>/dev/null | tail -8
echo "== exo head =="
git ls-remote git@github.com:wbic16/quarterexo.git exo | head -1
echo "== release channel (hub serve /v1/release) =="
curl -s http://100.88.154.1:8484/v1/release | head -c 600
echo
echo "== hub installed version =="
qexo --version 2>/dev/null || ~/qexo --version 2>/dev/null || which qexo
echo "== mirror =="
ls -la /mnt/mirrorborn/shared/qexo/ 2>/dev/null | tail -5
echo "== CHANGELOG head in hub clone =="
ls ~/quarterexo 2>/dev/null | head -3
grep -m2 -A2 '1.9.0' ~/quarterexo/CHANGELOG.md 2>/dev/null | head -8
