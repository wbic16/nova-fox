#!/bin/bash
cd /home/wbic16/nf-repo || exit 1
echo "demo20 tracked pycache: $(git ls-files builds/demo20 | grep -c pycache)"
echo "demo24 committed files: $(git ls-files builds/demo24 | wc -l)"
git ls-files builds/demo24 | grep -v '\.js\|\.html\|\.py\|\.md\|\.mjs' | head -8
ls reports/ | head -5
