#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
echo '=== call site 3866 context ==='
sed -n '3855,3870p' game3.js
echo '=== call site 5804 context ==='
sed -n '5794,5810p' game3.js
