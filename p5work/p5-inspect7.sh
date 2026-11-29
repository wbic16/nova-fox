#!/bin/bash
ls -t ~/*.sh | head -12
echo ---RECENT-JENKINS-SCRIPT---
for f in $(ls -t ~/*.sh | head -12); do grep -l "8080" "$f" >/dev/null 2>&1 && { echo "== $f"; cat "$f"; break; }; done
