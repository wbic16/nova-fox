#!/bin/bash
set +e
cd ~/nf-repo/builds/demo91 || exit 9
sed -n '6260,6285p' test3.mjs
