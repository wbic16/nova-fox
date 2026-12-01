#!/bin/bash
cd ~/nf-repo/builds/demo73 || exit 1
echo "=== world 300-330 ==="; sed -n '300,330p' world.js
echo "=== world 1370,1500 ==="; sed -n '1370,1500p' world.js
echo "=== world 1556,1730 ==="; sed -n '1556,1730p' world.js
echo "=== world 1862,2010 ==="; sed -n '1862,2010p' world.js
