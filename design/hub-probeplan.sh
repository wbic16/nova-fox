#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
echo '=== how sections drive: exposures used ==='
grep -o 'NOVA_FOX3\.[a-zA-Z.]*' cdp_test3.mjs | sort | uniq -c | sort -rn | head -25
echo '=== banter section: first driving lines ==='
grep -n 'banter' cdp_test3.mjs | head -12
echo '=== speedrun section ==='
grep -n 'speedrun\|runtimer' cdp_test3.mjs | head -10
echo '=== idea section ==='
grep -n 'idea' cdp_test3.mjs | grep -iv 'ideal' | head -14
