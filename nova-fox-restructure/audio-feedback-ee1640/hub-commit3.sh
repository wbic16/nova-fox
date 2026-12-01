#!/bin/bash
set -u
cp /tmp/MR-ENTRY.md ~/nf-audio-wt/MR-ENTRY.md
cd ~/nf-audio-wt || exit 10
git add MR-ENTRY.md
git commit -m "Audio feedback: MR entry verification wording matches the played record (EE 1642)" 2>&1 | tail -1
git push origin ee1641-audio-feedback 2>&1 | tail -2
git log --oneline -4
# stop the hub-side static server started for this pass
pkill -f 'http.server 18971' 2>/dev/null; echo "server stopped: $?"
