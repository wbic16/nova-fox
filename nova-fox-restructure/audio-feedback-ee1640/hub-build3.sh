#!/bin/bash
set -u
cd ~/nf-audio-wt/builds/demo146 || exit 10
python3 build3.py > /tmp/build146.log 2>&1
echo "build exit: $?"
tail -30 /tmp/build146.log
ls assets/1630/ 2>/dev/null
