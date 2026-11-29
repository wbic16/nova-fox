#!/bin/bash
set -u
/home/wbic16/nf-env/bin/nf-area.sh create mp1
echo "=== area tree ==="; ls /home/wbic16/nf-env/areas/mp1/builds/demo58/ | head -60
echo "=== build3 parts ==="; grep -n "parts\|PART_NAMES" /home/wbic16/nf-env/areas/mp1/builds/demo58/build3.py | head -30
