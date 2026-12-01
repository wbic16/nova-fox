#!/bin/bash
cat ~/nf-mobile-diag/touch2.log 2>/dev/null
ls ~/nf-mobile-diag/shots/ | grep touchprobe
for f in ~/nf-mobile-diag/shots/touchprobe-*.json; do echo "--- $f"; cat "$f"; done 2>/dev/null
