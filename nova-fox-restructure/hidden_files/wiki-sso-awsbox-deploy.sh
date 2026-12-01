#!/bin/bash
# Runs ON awsbox: install the new phext-edit into the wiki instance only.
set -eu
BIN=/home/wbic16/nova-fox-wiki/bin/phext-edit
NEW=/home/wbic16/phext-edit.sso-signin
EXPECT=1cbed930cd9a7fbfc7a46d4dda22a55cab19ea4ad8a87fcb6cdb1b15f95c0cd7
GOT=$(sha256sum "$NEW" | cut -d' ' -f1)
echo "staged binary sha256: $GOT"
[ "$GOT" = "$EXPECT" ] || { echo "FAIL: hash mismatch, not installing"; exit 1; }
cp -a "$BIN" "$BIN.bak-pre-sso-signin"
echo "rollback kept: $BIN.bak-pre-sso-signin"
install -m 775 "$NEW" "$BIN"
systemctl --user restart nova-fox-wiki
sleep 2
systemctl --user is-active nova-fox-wiki
sha256sum "$BIN"
ls -la /home/wbic16/nova-fox-wiki/bin/
