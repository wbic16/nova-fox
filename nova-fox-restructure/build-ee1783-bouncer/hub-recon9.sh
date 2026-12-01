#!/bin/bash
set -u
cd /tmp/nf176w || exit 1
sec(){ echo; echo "##### $1 #####"; }
sec "check def"; grep -n "function check" test3.mjs; sed -n '195,222p' test3.mjs
sec "section after MOSS block"; awk 'NR>9470 && /^\/\/ --- /{print NR": "$0; c++} c==3{exit}' test3.mjs
sec "moss block end region"; grep -n "THE MOSS" test3.mjs | head
sec "TorusGeometry usage in game3"; grep -c "TorusGeometry" game3.js || true
sec "grep WORLD\. usage in test"; grep -c "WORLD\." test3.mjs || true
