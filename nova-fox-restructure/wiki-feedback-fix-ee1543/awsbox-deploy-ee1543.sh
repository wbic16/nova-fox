#!/bin/bash
# Runs ON awsbox: swap binary + books for the EE 1543 feedback fix, restart.
# Expects staged: bin/phext-edit.new-ee1543, data/wiki.phext.new-ee1543,
# data/feedback.phext.new-ee1543, src/build-wiki.py.new-ee1543
set -eu
cd ~/nova-fox-wiki
BIN_SHA="610b04522325759c36bd766185bfc00f0ab1c837714de7eb2fb1d532f33510c7"
WIKI_SHA="8bbd01230ea1172acc1db9e485fd2153db891b3d827829c0fe523e07e1dc9c7d"
FB_SHA="a69e35c0daccc4017266bb261859541f054aaefdb00e49debb9c47a2f0d34fe4"
echo "== staged hashes =="
sha256sum bin/phext-edit.new-ee1543 data/wiki.phext.new-ee1543 data/feedback.phext.new-ee1543 src/build-wiki.py.new-ee1543
[ "$(sha256sum bin/phext-edit.new-ee1543 | cut -d' ' -f1)" = "$BIN_SHA" ] || { echo "BIN HASH DRIFT"; exit 1; }
[ "$(sha256sum data/wiki.phext.new-ee1543 | cut -d' ' -f1)" = "$WIKI_SHA" ] || { echo "WIKI BOOK HASH DRIFT"; exit 1; }
[ "$(sha256sum data/feedback.phext.new-ee1543 | cut -d' ' -f1)" = "$FB_SHA" ] || { echo "FEEDBACK BOOK HASH DRIFT"; exit 1; }
echo "== before =="
sha256sum bin/phext-edit data/wiki.phext data/feedback.phext
systemctl --user stop nova-fox-wiki.service
cp -a bin/phext-edit bin/phext-edit.bak-ee1543
cp -a data/wiki.phext data/wiki.phext.bak-ee1543
cp -a data/feedback.phext data/feedback.phext.bak-ee1543
mv bin/phext-edit.new-ee1543 bin/phext-edit
chmod 755 bin/phext-edit
mv data/wiki.phext.new-ee1543 data/wiki.phext
mv data/feedback.phext.new-ee1543 data/feedback.phext
chmod 600 data/wiki.phext data/feedback.phext
mv src/build-wiki.py.new-ee1543 src/build-wiki.py
systemctl --user start nova-fox-wiki.service
sleep 2
systemctl --user is-active nova-fox-wiki.service
echo "== after =="
sha256sum bin/phext-edit data/wiki.phext data/feedback.phext
