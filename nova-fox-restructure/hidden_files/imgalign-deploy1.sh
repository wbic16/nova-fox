#!/bin/bash
# Runs ON the hub: carry the new book + sync files to awsbox and run the install there.
set -eu
scp -q -o BatchMode=yes /home/wbic16/wiki-new.phext wbic16@100.78.221.38:/home/wbic16/wiki-new.phext
scp -q -o BatchMode=yes /home/wbic16/nf-repo/art/cover.jpg wbic16@100.78.221.38:/home/wbic16/nova-fox-cover.jpg
scp -q -o BatchMode=yes /home/wbic16/wikibox-repo/nova-fox/build-wiki.py wbic16@100.78.221.38:/home/wbic16/build-wiki.py.new
scp -q -o BatchMode=yes /home/wbic16/wikibox-repo/nova-fox/launch/RUNBOOK.md wbic16@100.78.221.38:/home/wbic16/RUNBOOK.md.new
cat > /tmp/imgalign-awsbox.sh <<'EOS'
#!/bin/bash
# Runs ON awsbox: install the new wiki book + synced files into the wiki instance only.
set -eu
D=/home/wbic16/nova-fox-wiki/data
EXPECT_BOOK=022b0937630c2429d6385e8f8ad6121559d3a95cf083daf339895f9aa16b1225
EXPECT_COVER=4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb
GOT=$(sha256sum /home/wbic16/wiki-new.phext | cut -d' ' -f1)
echo "staged book sha256: $GOT"
[ "$GOT" = "$EXPECT_BOOK" ] || { echo "FAIL: book hash mismatch"; exit 1; }
GOTC=$(sha256sum /home/wbic16/nova-fox-cover.jpg | cut -d' ' -f1)
[ "$GOTC" = "$EXPECT_COVER" ] || { echo "FAIL: cover hash mismatch"; exit 1; }
cp -a "$D/wiki.phext" "$D/wiki.phext.bak-ee1243"
echo "backup kept: $D/wiki.phext.bak-ee1243"
install -m 600 /home/wbic16/wiki-new.phext "$D/wiki.phext"
install -m 664 /home/wbic16/nova-fox-cover.jpg /home/wbic16/nova-fox-wiki/src/nova-fox-cover.jpg
install -m 664 /home/wbic16/build-wiki.py.new /home/wbic16/nova-fox-wiki/src/build-wiki.py
install -m 664 /home/wbic16/RUNBOOK.md.new /home/wbic16/nova-fox-wiki-launch/RUNBOOK.md
sha256sum "$D/wiki.phext" /home/wbic16/nova-fox-wiki/src/nova-fox-cover.jpg /home/wbic16/nova-fox-wiki/src/build-wiki.py /home/wbic16/nova-fox-wiki-launch/RUNBOOK.md
sha256sum "$D/feedback.phext"
systemctl --user restart nova-fox-wiki
sleep 2
systemctl --user is-active nova-fox-wiki
ls -la "$D"
EOS
scp -q -o BatchMode=yes /tmp/imgalign-awsbox.sh wbic16@100.78.221.38:/home/wbic16/imgalign-awsbox.sh
ssh -o BatchMode=yes wbic16@100.78.221.38 bash /home/wbic16/imgalign-awsbox.sh
