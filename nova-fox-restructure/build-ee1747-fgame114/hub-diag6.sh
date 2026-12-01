#!/bin/bash
set -u
grep -n "LITE\|argv" ~/nf-build-ee1747/builds/demo171/build3.py | head -15
grep -rn "build3.py" ~/workspace/nova-fox-restructure/build-ee1736-longears/hub-build.sh 2>/dev/null; grep -rn "build3" /home/wbic16/nf-build-ee1736/builds/demo169/*.md 2>/dev/null | head -3
