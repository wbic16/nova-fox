#!/bin/bash
# Runs ON the hub: apply forum patches, build, run the suite. EE 1616.
set -eu
cd ~/wiki-repair-app
echo "== app repo state =="
git status --porcelain
git rev-parse --abbrev-ref HEAD
git rev-parse HEAD
cd ~/wikibox-repo
echo "== wikibox state =="
git status --porcelain
git rev-parse --abbrev-ref HEAD
git rev-parse HEAD
cd ~
# Guard: app source must be exactly the recon state before patching.
if ! cmp -s ~/phext_edit_orig.rs ~/wiki-repair-app/src/bin/phext_edit.rs; then
  echo "APP SOURCE DRIFT vs scratch copy — STOP"; exit 1
fi
cp ~/wiki-repair-app/src/bin/phext_edit.rs ~/phext_edit_pre_forum.rs
python3 ~/patch-app-forum.py ~/wiki-repair-app/src/bin/phext_edit.rs
python3 ~/patch-tests-forum.py ~/wiki-repair-app/src/bin/phext_edit.rs
cp ~/wikibox-repo/nova-fox/build-wiki.py ~/build-wiki_pre_forum.py
python3 ~/patch-content-forum.py ~/wikibox-repo/nova-fox/build-wiki.py
echo "== cargo test =="
cd ~/wiki-repair-app
cargo test --bin phext-edit 2>&1 | tail -25
echo "== release build =="
cargo build --release --bin phext-edit 2>&1 | tail -3
sha256sum target/release/phext-edit
echo "HUB BUILD+TEST DONE"
