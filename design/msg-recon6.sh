#!/bin/bash
cd ~/nf-repo/builds/demo42 || exit 1
echo "== ARRIVAL / DUNGEON / inTheHall =="
sed -n '142,150p;260,340p' world.js
echo "== Subspace overrides + chisel methods =="
sed -n '1320,1445p' world.js
