#!/bin/bash
grep -E '^FAIL|Error|error' /tmp/unit146.log | head -10
grep -B2 -A8 'landings sequence' /tmp/unit146.log | head -20
tail -15 /tmp/unit146.log
grep -n 'inDance' ~/nf-audio-wt/builds/demo146/game3.js | head -3
grep -n 'afxLandSeq' ~/nf-audio-wt/builds/demo146/game3.js | head -3
