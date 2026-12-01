#!/bin/bash
set -eu
EE=1207
SRC=/home/wbic16/nf-consumer-item6/builds/demo68
echo "=== HUB ARTIFACT HASHES ==="
sha256sum $SRC/lite.html $SRC/index.html; stat -c '%s %n' $SRC/lite.html $SRC/index.html
cd $SRC/assets/$EE && find . -type f | LC_ALL=C sort | xargs sha256sum > /tmp/demo68-assets-$EE.manifest; wc -l /tmp/demo68-assets-$EE.manifest
SSH_OPTS2=(-i "$HOME/.ssh/id_ed25519" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new)
echo "=== BACKUP + STAGE ON AWSBOX ==="
ssh "${SSH_OPTS2[@]}" wbic16@100.78.221.38 "cd ~/fox-phext-launch/site && [ -f index.html.bak-ee1198 ] || cp -a index.html index.html.bak-ee1198; [ -f nova-fox-full.html.bak-ee1198 ] || cp -a nova-fox-full.html nova-fox-full.html.bak-ee1198; ls -la *.bak-ee1198; mkdir -p assets/$EE"
scp "${SSH_OPTS2[@]}" $SRC/lite.html wbic16@100.78.221.38:fox-phext-launch/site/index.html
scp "${SSH_OPTS2[@]}" $SRC/index.html wbic16@100.78.221.38:fox-phext-launch/site/nova-fox-full.html
scp -r "${SSH_OPTS2[@]}" $SRC/assets/$EE/. wbic16@100.78.221.38:fox-phext-launch/site/assets/$EE/
echo "=== VERIFY ON AWSBOX ==="
ssh "${SSH_OPTS2[@]}" wbic16@100.78.221.38 "cd ~/fox-phext-launch/site && sha256sum index.html nova-fox-full.html && stat -c '%s %n' index.html nova-fox-full.html && grep -o 'NF_SHIP_EE:[0-9]*' index.html | sort | uniq -c && grep -o 'NF_SHIP_EE:[0-9]*' nova-fox-full.html | sort | uniq -c && cd assets/$EE && find . -type f | LC_ALL=C sort | xargs sha256sum > /tmp/staged-assets-$EE.manifest && wc -l /tmp/staged-assets-$EE.manifest && ls ~/fox-phext-launch/site/assets/"
scp "${SSH_OPTS2[@]}" wbic16@100.78.221.38:/tmp/staged-assets-$EE.manifest /tmp/staged-assets-$EE.manifest
echo "=== MANIFEST COMPARE ==="
diff <(sed 's| \./|  |' /tmp/demo68-assets-$EE.manifest | sort) <(sed 's| \./|  |' /tmp/staged-assets-$EE.manifest | sort) && echo "ASSETS_MANIFEST_IDENTICAL"
echo "=== WEBROOT UNTOUCHED ==="
ssh "${SSH_OPTS2[@]}" wbic16@100.78.221.38 "sha256sum /sites/web/fox.phext.io/index.html; grep -o 'NF_SHIP_EE:[0-9]*' /sites/web/fox.phext.io/index.html | sort | uniq -c"
echo "EE_END=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
