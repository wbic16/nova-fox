#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
grep -n 'btn-start\|btn-begin\|splash.*click\|startGame\|begin.*click' cdp_test3.mjs | head -6
grep -n 'id="btn-' page3.html | head -20
grep -n 'guideCurrent\|lastGuideBeat' cdp_test3.mjs | head -6
