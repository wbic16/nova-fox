#!/bin/bash
set +e
cd ~/nf-repo/builds/demo91 || exit 9
grep -n "undercut:" test3.mjs | head -60
echo "---bracehold section start---"; grep -n "THE BRACEHOLD.*test\|bracehold:" test3.mjs | head -5
