#!/bin/bash
# Runs ON the hub: commit + push both repos for the EE 1616 forum build.
set -eu
echo "===== wikibox (content) ====="
cd ~/wikibox-repo
git add nova-fox/build-wiki.py
git commit -m "Wiki feedback forum (EE 1616): Feedback page says notes are posted under the form for everyone to see and players can vote for the notes they like best; feedback book home explains the PUBLIC/PULLED flag for the operator"
git push origin exo 2>&1 | tail -2
git ls-remote origin exo
echo "===== phext-lattice app (branch emise/wiki-repair-ee1537) ====="
cd ~/wiki-repair-app
git add src/bin/phext_edit.rs
git commit -m "Wiki feedback forum (EE 1616): both submit lanes write PUBLIC posts (votes: 0); the Feedback page projects only first-line-PUBLIC scrolls, newest first, with counts and an Upvote button; POST /wiki/feedback/upvote counts one vote per visitor per post via the nf_votes cookie; PULLED hides a post without deleting it"
git push origin emise/wiki-repair-ee1537 2>&1 | tail -2
git ls-remote origin emise/wiki-repair-ee1537
echo "COMMITS DONE"
git -C ~/wikibox-repo rev-parse HEAD
git -C ~/wiki-repair-app rev-parse HEAD
