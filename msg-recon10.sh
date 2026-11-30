#!/bin/bash
cd ~/nf-env/areas/demo43/builds/demo43 || exit 1
echo "== game3 imports from world.js =="
grep -n "from \"./world.js\"" game3.js
sed -n '/^import {/,/from ".\/world.js"/p' game3.js | head -30
echo "== heightAt =="
sed -n '547,580p' world.js
echo "== build3 header =="
sed -n '1,50p' build3.py
echo "== jenkins jobs =="
ls /var/lib/jenkins/jobs/ 2>/dev/null | grep -i "demo4\|demo35" | head
echo "== probe-1034 head =="
sed -n '1,60p' probe-1034.mjs
