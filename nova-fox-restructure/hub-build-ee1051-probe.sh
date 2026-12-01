#!/bin/bash
set -u
cd /home/wbic16/nf-repo/builds/demo35 || exit 99
echo "=== game3.js 2300-2350 leash context ==="; sed -n '2300,2350p' game3.js
echo "=== game3.js 2650,2720 rift range ==="; sed -n '2650,2720p' game3.js
echo "=== game3.js 2980,3100 leash fold ==="; sed -n '2980,3100p' game3.js
echo "=== game3.js 5375,5750 console probes ==="; sed -n '5375,5750p' game3.js
