#!/bin/bash
set -u
F=~/wiki-repair-app/src/bin/phext_edit.rs
echo "########## FEEDBACK_PAGE exact (110,128) ##########"
sed -n '110,128p' ~/wikibox-repo/nova-fox/build-wiki.py
echo "########## FRONT exact (63,96) ##########"
sed -n '63,96p' ~/wikibox-repo/nova-fox/build-wiki.py
echo "########## header key normalization ##########"
grep -n "to_lowercase\|to_ascii_lowercase" $F | head -8
echo "########## send_redirect ##########"
grep -n "fn send_redirect" $F
sed -n "$(grep -n 'fn send_redirect' $F | head -1 | cut -d: -f1),+12p" $F
