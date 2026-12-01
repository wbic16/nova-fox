#!/bin/bash
set -u
cd ~/nf-audio-wt/builds/demo146 || exit 10
grep -n 'PART_NAMES' build3.py | head
sed -n "$(grep -n 'PART_NAMES =' build3.py | head -1 | cut -d: -f1),+30p" build3.py
sed -n '455,495p' build3.py
