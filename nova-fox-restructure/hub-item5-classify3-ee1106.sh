#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo43 || exit 99
for r in "795,860" "1000,1080" "1420,1585"; do echo "===== LINES $r ====="; sed -n "${r}p" cdp_test3.mjs; done
