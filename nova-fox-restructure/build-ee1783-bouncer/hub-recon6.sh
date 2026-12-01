#!/bin/bash
set -u
cd /tmp/nf176w || exit 1
sec(){ echo; echo "##### $1 #####"; }
sec "prince+mesa test block 8890,9080"; sed -n '8890,9080p' test3.mjs
