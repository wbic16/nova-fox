#!/bin/bash
set -u
cd ~/nf-build-ee1797/builds/demo179 || exit 1
echo "##### GAME: bouncer sites"
grep -n "bouncer\|Bouncer" game3.js | head -60
echo "##### GAME: showSwing / tryStrike / applyStrikeHit"
grep -n "showSwing\|function tryStrike\|applyStrikeHit\|strikeTarget" game3.js | head -20
echo "##### GAME: cuteMotion"
grep -n "cuteMotion" game3.js | head
