#!/bin/bash
cd ~/nf-ee1522/builds/demo101 || exit 1
grep -n "guardianStrikeDamage" world.js game3.js | head
sed -n '/guardianStrikeDamage/,/^  }/p' world.js | head -80
echo "=== breakthrough 6700-6780 ==="; sed -n '6700,6780p' game3.js
echo "=== chisel diff 6420-6460 ==="; sed -n '6420,6460p' game3.js
echo "=== galaxy ==="; grep -n "SKY_GALAXIES\|galaxyView" world.js game3.js | head -40
sed -n '4780,4867p' world.js
echo "=== game galaxy render 3960-4130 ==="; sed -n '3960,4130p' game3.js
