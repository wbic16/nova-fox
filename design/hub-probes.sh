#!/bin/bash
cd /home/wbic16/nf-repo/builds || exit 1
for d in demo13 demo16 demo17 demo19 demo22 demo23; do echo "== $d =="; ls $d | grep -i 'probe\|e2e\|_test' | head -6; done
echo '=== nf-everything ==='
ls /home/wbic16/nf-everything/
