#!/bin/bash
set -u
D=~/nf-build-ee1736/builds/demo169
cd "$D"
echo "=== buildMonsterMesh head 5091-5316 ==="; sed -n '5091,5316p' game3.js
