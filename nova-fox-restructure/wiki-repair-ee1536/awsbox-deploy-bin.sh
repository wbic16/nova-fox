#!/bin/bash
# Runs ON awsbox: swap ONLY the phext-edit binary (EE 1539 fragment router). Books untouched.
set -eu
cd ~/nova-fox-wiki
[ "$(sha256sum bin/phext-edit.new-ee1539 | cut -d' ' -f1)" = "183d55164c001926a3db97b408a35c2bd7ef1789a7e2f1bc86666ba1a84a6339" ] || { echo "BIN HASH DRIFT"; exit 1; }
echo "before: $(sha256sum bin/phext-edit)"
systemctl --user stop nova-fox-wiki.service
cp -a bin/phext-edit bin/phext-edit.bak-ee1539
mv bin/phext-edit.new-ee1539 bin/phext-edit
chmod 755 bin/phext-edit
systemctl --user start nova-fox-wiki.service
sleep 2
systemctl --user is-active nova-fox-wiki.service
echo "after: $(sha256sum bin/phext-edit)"
sha256sum data/wiki.phext data/feedback.phext
