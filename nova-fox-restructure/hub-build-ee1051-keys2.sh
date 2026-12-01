#!/bin/bash
set -u
cd /home/wbic16/nf-repo/builds/demo35 || exit 99
grep -n 'async function keyDown\|async function keyUp\|async function key\|function keyDown\|dispatchKeyEvent' cdp_test3.mjs | head
sed -n '60,140p' cdp_test3.mjs
