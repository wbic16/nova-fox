#!/bin/bash
cd ~/nf-env/areas/demo43/builds/demo43 || exit 1
echo "== world.js gravity fns =="
sed -n '1448,1492p' world.js
echo "== Subspace ctor =="
sed -n '597,640p' world.js
echo "== genChunk layers =="
sed -n '2040,2090p' world.js
