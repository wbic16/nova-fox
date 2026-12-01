#!/bin/bash
set +e
cd ~/nf-repo/builds/demo91 || exit 9
grep -n "bracehold:" test3.mjs | grep -i "pack\|memory\|solitary\|noteSeen\|shared"
sed -n '6180,6260p' test3.mjs
