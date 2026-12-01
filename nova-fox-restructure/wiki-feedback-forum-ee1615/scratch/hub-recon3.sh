#!/bin/bash
exec > ~/recon-ee1615-out3.txt 2>&1
cd ~/wiki-repair-app
for r in "780,850" "1330,1380" "1600,1640" "2195,2220"; do echo "===== oauth.rs $r ====="; sed -n "${r}p" src/oauth.rs; done
echo "=== private env in service? grep PHEXT_PRIVATE in wikibox + launch ==="
grep -rn "PRIVATE\|private" ~/wikibox-repo/nova-fox/ | head -n 40
grep -rn "PRIVATE" ~/wikibox-repo/nova-fox/launch/ | head
echo "=== phext_edit handle_request reader dual serve 3090,3175 ==="
sed -n '3090,3175p' src/bin/phext_edit.rs
