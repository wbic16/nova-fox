#!/bin/bash
set -u
F=~/wiki-repair-app/src/bin/phext_edit.rs
echo "== ReaderView literals =="
grep -n "ReaderView {" $F
echo "== old-copy assertions elsewhere =="
grep -n "sign in to leave feedback\|a note is never written\|sign in</a> first\|submissions_need_sign_in\|needs a fox name" $F | head
echo "== call site 2 context (2985,3000) =="
sed -n '2985,3000p' $F
echo "== EE usage in build-wiki.py =="
grep -n "EE\b" ~/wikibox-repo/nova-fox/build-wiki.py | head
echo "== git state of both repos =="
cd ~/wiki-repair-app && git status --porcelain | head -3; git log --oneline -2
cd ~/wikibox-repo && git status --porcelain | head -3; git log --oneline -2
