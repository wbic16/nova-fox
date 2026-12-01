#!/bin/bash
set -u
cd ~/nf-wg8/builds/demo72 || exit 1
echo "=== head/imports ==="; sed -n '1,80p' test3.mjs
echo "=== heightAt mentions ==="; grep -n "heightAt" test3.mjs | head -80
echo "=== check fn idiom ==="; grep -n "function check\|passed++\|failed++\|console.log.*passed" test3.mjs | head -20
echo "=== tail ==="; tail -40 test3.mjs
echo "=== tunnel floorY evidence in world.js ==="; grep -n "floorY" world.js | head -30
grep -n "heightAt" world.js | head -40
