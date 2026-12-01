#!/bin/bash
# Runs ON the hub: commit + push both repos for the EE 1543 feedback fix.
set -eu
echo "===== wikibox (content) ====="
cd ~/wikibox-repo
git add nova-fox/build-wiki.py
git commit -m "Wiki feedback without sign-in (EE 1543): Feedback page, front page, and feedback book home no longer send players to sign in; unsigned notes arrive in the book marked PENDING"
git push origin exo 2>&1 | tail -2
git ls-remote origin exo
echo "===== phext-lattice app (branch emise/wiki-repair-ee1537) ====="
cd ~/wiki-repair-app
git add src/bin/phext_edit.rs
git commit -m "Wiki feedback pending lane (EE 1543): a signed-out submission lands as a PENDING note in the private feedback book (trap field + per-sender rate limit), every form outcome lands back on the Feedback page (thank-you / friendly notice), signed-in lane unchanged (session + CSRF)"
git push origin emise/wiki-repair-ee1537 2>&1 | tail -2
git ls-remote origin emise/wiki-repair-ee1537
