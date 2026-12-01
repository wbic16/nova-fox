#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
echo '=== game3 615-640: what wakes banter ==='
sed -n '615,640p' game3.js
echo '=== who calls it ==='
grep -n 'banterWake\|wakeBanter' game3.js | head -6
echo '=== banter.js pocket case ==='
sed -n '320,345p' banter.js
