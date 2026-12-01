#!/bin/bash
SRC=~/nf-repo/builds/demo34/lite.html
echo "== source =="
sha256sum "$SRC"
echo "== awsbox staging BEFORE =="
ssh -o BatchMode=yes wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html'
scp -q "$SRC" wbic16@100.78.221.38:fox-phext-launch/site/index.html && echo COPIED
echo "== awsbox staging AFTER =="
ssh -o BatchMode=yes wbic16@100.78.221.38 'sha256sum ~/fox-phext-launch/site/index.html; ls ~/fox-phext-launch/site/ ~/fox-phext-launch/site/assets/'
