#!/bin/bash
set -u
W=/tmp/nf176
show(){ echo "===== $1 lines $2-$3 ====="; sed -n "$2,$3p" $W/$1; }
show world.js 440 620
show world.js 690 880
