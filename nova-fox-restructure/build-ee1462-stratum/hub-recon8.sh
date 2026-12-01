#!/bin/bash
set +e
cd ~/nf-repo/builds/demo91 || exit 9
sed -n '6310,6570p' test3.mjs
