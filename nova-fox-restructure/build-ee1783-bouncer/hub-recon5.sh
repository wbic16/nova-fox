#!/bin/bash
set -u
cd ~/nf-repo || exit 1
sec(){ echo; echo "##### $1 #####"; }
sec "build3.py demo176"; git show 4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c:builds/demo176/build3.py | head -80
cd /tmp/nf176w
sec "test3 head imports + check def"; sed -n '1,80p' test3.mjs
sec "test grep mesa block start"; grep -n "mesa:" test3.mjs | head -8
sec "test grep prince block start/end"; grep -n "prince:" test3.mjs | head -4; grep -n "prince:" test3.mjs | tail -4
sec "test file end"; tail -30 test3.mjs
sec "test how world source read"; grep -n "readFileSync\|worldSrc\|gameSrc" test3.mjs | head -15
