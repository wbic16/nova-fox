#!/bin/bash
set -e
AWS="wbic16@100.78.221.38"
SITE="/home/wbic16/fox-phext-launch/site"
B=~/nf-repo/builds/demo34
ship1() { # src destname
  local h1 h2
  h1=$(sha256sum "$1" | awk '{print $1}')
  scp -q "$1" "$AWS:$SITE/$2"
  h2=$(ssh -o BatchMode=yes "$AWS" "sha256sum $SITE/$2" | awk '{print $1}')
  echo "$2: hub $h1"
  echo "$2: aws $h2"
  [ "$h1" = "$h2" ] && echo "$2: STAGED-VERIFIED" || { echo "$2: HASH-MISMATCH"; exit 5; }
}
ship1 $B/lite.html index.html
ship1 $B/index.html nova-fox-full.html
# assets/<EE>/: hash listing across, then verify on the far side
cd $B/assets/1046
sha256sum * > /tmp/assets-1046.sha256
ssh -o BatchMode=yes "$AWS" "mkdir -p $SITE/assets/1046"
scp -q -r $B/assets/1046/. "$AWS:$SITE/assets/1046/"
scp -q /tmp/assets-1046.sha256 "$AWS:/tmp/assets-1046.sha256"
ssh -o BatchMode=yes "$AWS" "cd $SITE/assets/1046 && sha256sum -c /tmp/assets-1046.sha256 2>/dev/null | grep -c ': OK' && ls $SITE/assets/1046 | wc -l && ls -la $SITE/index.html $SITE/nova-fox-full.html | awk '{print \$5, \$9}'"
