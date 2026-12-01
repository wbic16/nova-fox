#!/bin/bash
# Runs ON awsbox: swap binary + books for the EE 1616 feedback forum, restart.
# Expects staged: bin/phext-edit.new-ee1616, data/wiki.phext.new-ee1616,
# data/feedback.phext.new-ee1616, src/build-wiki.py.new-ee1616
set -eu
cd ~/nova-fox-wiki
BIN_SHA="89b8b71b502e3e4ca7bc16a643d3519ba75152deefdd9d030573d01e82ee4000"
WIKI_SHA="e573c396c30ca94632ceba9f56df55da217fb09883fbbae9d0a80a4211d3c9c2"
FB_SHA="bb3346a4b098fa70704f9b7d2fb32474de25b519c8f4ae5fc2086de027c621f8"
echo "== staged hashes =="
sha256sum bin/phext-edit.new-ee1616 data/wiki.phext.new-ee1616 data/feedback.phext.new-ee1616 src/build-wiki.py.new-ee1616
[ "$(sha256sum bin/phext-edit.new-ee1616 | cut -d' ' -f1)" = "$BIN_SHA" ] || { echo "BIN HASH DRIFT"; exit 1; }
[ "$(sha256sum data/wiki.phext.new-ee1616 | cut -d' ' -f1)" = "$WIKI_SHA" ] || { echo "WIKI BOOK HASH DRIFT"; exit 1; }
[ "$(sha256sum data/feedback.phext.new-ee1616 | cut -d' ' -f1)" = "$FB_SHA" ] || { echo "FEEDBACK BOOK HASH DRIFT"; exit 1; }
echo "== before =="
sha256sum bin/phext-edit data/wiki.phext data/feedback.phext
systemctl --user stop nova-fox-wiki.service
cp -a bin/phext-edit bin/phext-edit.bak-ee1616
cp -a data/wiki.phext data/wiki.phext.bak-ee1616
cp -a data/feedback.phext data/feedback.phext.bak-ee1616
mv bin/phext-edit.new-ee1616 bin/phext-edit
chmod 755 bin/phext-edit
mv data/wiki.phext.new-ee1616 data/wiki.phext
mv data/feedback.phext.new-ee1616 data/feedback.phext
chmod 600 data/wiki.phext data/feedback.phext
mv src/build-wiki.py.new-ee1616 src/build-wiki.py
systemctl --user start nova-fox-wiki.service
sleep 2
systemctl --user is-active nova-fox-wiki.service
echo "== after =="
sha256sum bin/phext-edit data/wiki.phext data/feedback.phext
ls -la bin/phext-edit.bak-ee1616 data/wiki.phext.bak-ee1616 data/feedback.phext.bak-ee1616
