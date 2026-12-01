#!/bin/bash
cd ~/nf-repo/builds/demo126 || exit 9
sed -n '8330,8620p' test3.mjs
