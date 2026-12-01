#!/bin/bash
cd ~/nf-ship-ee1654/builds/demo153 || exit 1
echo "=== game3.js touch block 12480-12600 (title tap / scheme) ==="
sed -n '12480,12530p' game3.js
echo "=== game3.js 12680-12920 touch UI core ==="
sed -n '12680,12920p' game3.js
