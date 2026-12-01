#!/bin/bash
sleep 50
cat ~/nf-mobile-diag/touch2.log 2>/dev/null
for f in ~/nf-mobile-diag/shots/touchprobe-*.json; do echo "--- $f"; cat "$f" 2>/dev/null; done
