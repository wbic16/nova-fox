#!/bin/bash
# Runs ON awsbox: swap binary + books for the EE 1537 wiki repair, restart the service.
# Expects staged: bin/phext-edit.new-ee1537, data/wiki.phext.new-ee1537,
# data/feedback.phext.new-ee1537, src/build-wiki.py.new-ee1537
set -eu
cd ~/nova-fox-wiki
BIN_SHA="eaed1a05c399a9a1a7cd39efadacde1ae26e69cb6a17988cba468e5602836e6d"
echo "== staged hashes =="
sha256sum bin/phext-edit.new-ee1537 data/wiki.phext.new-ee1537 data/feedback.phext.new-ee1537 src/build-wiki.py.new-ee1537
[ "$(sha256sum bin/phext-edit.new-ee1537 | cut -d' ' -f1)" = "$BIN_SHA" ] || { echo "BIN HASH DRIFT"; exit 1; }
[ "$(sha256sum data/wiki.phext.new-ee1537 | cut -d' ' -f1)" = "28980dbd23bafd0fd801472c293696cd77f00f347f19f42cf70f9d05faff55cd" ] || { echo "WIKI BOOK HASH DRIFT"; exit 1; }
[ "$(sha256sum data/feedback.phext.new-ee1537 | cut -d' ' -f1)" = "af0eeda27a000206fd39546859f3264eb01980329121864fda77ad0895515128" ] || { echo "FEEDBACK BOOK HASH DRIFT"; exit 1; }
echo "== before =="
sha256sum bin/phext-edit data/wiki.phext data/feedback.phext
systemctl --user stop nova-fox-wiki.service
cp -a bin/phext-edit bin/phext-edit.bak-ee1537
cp -a data/wiki.phext data/wiki.phext.bak-ee1537
cp -a data/feedback.phext data/feedback.phext.bak-ee1537
mv bin/phext-edit.new-ee1537 bin/phext-edit
chmod 755 bin/phext-edit
mv data/wiki.phext.new-ee1537 data/wiki.phext
mv data/feedback.phext.new-ee1537 data/feedback.phext
chmod 600 data/wiki.phext data/feedback.phext
mv src/build-wiki.py.new-ee1537 src/build-wiki.py
systemctl --user start nova-fox-wiki.service
sleep 2
systemctl --user is-active nova-fox-wiki.service
echo "== after =="
sha256sum bin/phext-edit data/wiki.phext data/feedback.phext
