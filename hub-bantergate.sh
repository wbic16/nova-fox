#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
echo '=== banterLive gates ==='
grep -n 'banterLive' game3.js banter.js | head -10
echo '=== pocket trigger in banter.js ==='
grep -n 'pocket' banter.js | head -8
echo '=== arrival trigger ==='
grep -n 'arrival' banter.js | head -8
