#!/bin/bash
cd /home/wbic16/nf-repo/builds || exit 1
echo '=== demo24 test3: gravity block end / menu block start ==='
grep -n 'gravity in subspace\|Esc menu\|phextImplode\|worldToPhext\|the world, written' demo24/test3.mjs | head
echo '=== demo20 test3 tail ==='
tail -6 demo20/test3.mjs
echo '=== demo13 test3: its menu block boundaries ==='
grep -n 'Esc menu\|phextImplode\|worldToPhext' demo13/test3.mjs | head
echo '=== demo24 around the seam ==='
awk 'NR>=1440 && NR<=1500' demo24/test3.mjs | grep -n '' | sed -n '1,70p'
