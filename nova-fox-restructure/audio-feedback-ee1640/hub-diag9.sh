#!/bin/bash
set -u
cd ~/nf-audio-wt/builds/demo146 || exit 10
sed -n '10860,10900p' test3.mjs
