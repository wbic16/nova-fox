#!/bin/bash
set -u
cd /tmp/nf176w || exit 1
sec(){ echo; echo "##### $1 #####"; }
sec "test block boundaries"; grep -n "^// --- \|^// ---" test3.mjs | head -40
sec "mesa carry+scar pins 9200,9290"; sed -n '9200,9290p' test3.mjs
sec "flicker scar pin 6200,6245"; sed -n '6200,6245p' test3.mjs
