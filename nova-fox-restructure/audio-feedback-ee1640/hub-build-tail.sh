#!/bin/bash
set -u
cd ~/nf-cadence-wt/builds/demo142 || exit 10
sed -n '460,620p' build3.py
printf '\n--- music.js ---\n'; cat music.js
printf '\n--- NOVA_FOX3 exports audio refs ---\n'; grep -n 'sfx\|audioState\|characterAudio\|musicState' game3.js | tail -120
