#!/bin/bash
# Runs ON awsbox: swap ONLY the phext-edit binary (EE 1543 router fix). Books untouched.
set -eu
cd ~/nova-fox-wiki
[ "$(sha256sum bin/phext-edit.new-ee1543b | cut -d' ' -f1)" = "86b98d29a53447603caee1c2d5481eb77500aaf3b96ed7d8834bac5dcd4904d1" ] || { echo "BIN HASH DRIFT"; exit 1; }
echo "before: $(sha256sum bin/phext-edit)"
systemctl --user stop nova-fox-wiki.service
cp -a bin/phext-edit bin/phext-edit.bak-ee1543b
mv bin/phext-edit.new-ee1543b bin/phext-edit
chmod 755 bin/phext-edit
systemctl --user start nova-fox-wiki.service
sleep 2
systemctl --user is-active nova-fox-wiki.service
echo "after: $(sha256sum bin/phext-edit)"
sha256sum data/wiki.phext data/feedback.phext
