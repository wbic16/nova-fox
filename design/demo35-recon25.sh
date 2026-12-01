#!/bin/bash
A=/home/wbic16/nf-env/areas/demo35/engine/integration
echo "===== purse css + div ====="
grep -n '#purse' $A/page3.html
sed -n '676,682p' $A/page3.html
echo "===== introcard css ====="
sed -n '276,300p' $A/page3.html
echo "===== powerup css ====="
sed -n '326,345p' $A/page3.html
