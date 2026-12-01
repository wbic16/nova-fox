#!/bin/bash
cd /home/wbic16/nf-whistler-ee1589/builds/demo119
node test3.mjs 2>&1 | grep -B2 -A6 "FAIL\|✗\|not ok" | head -60
