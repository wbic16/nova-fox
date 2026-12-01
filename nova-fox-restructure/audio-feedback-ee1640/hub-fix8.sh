#!/bin/bash
set -u
cd ~/nf-audio-wt/builds/demo146 || exit 10
sed -n '13880,13895p' test3.mjs
