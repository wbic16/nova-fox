#!/bin/bash
set -u
cd /home/wbic16/nf-repo/builds/demo35 || exit 99
echo "=== heightAt in world.js ==="; grep -n 'heightAt\|function height' world.js game3.js | head -20
awk '/function heightAt/,/^}/' world.js | head -60
echo "=== terrain gen / seed ==="; grep -n 'seed\|Seed\|random\|height' world.js | head -60
