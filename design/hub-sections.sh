#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
grep -n '^  // ----\|^  // ---\|^  console.log("\\n==\|console.log("\\n==' cdp_test3.mjs | head -40
grep -n 'portal regression' cdp_test3.mjs | head -2
wc -l cdp_test3.mjs
