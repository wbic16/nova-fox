#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
grep -n 'PORT\|URL\|CHROME\|chrome\|executablePath\|9335\|file://' menu_e2e.mjs | head -12
grep -n 'PORT\|URL\|9335\|file://' probe-menu.mjs | head -6
