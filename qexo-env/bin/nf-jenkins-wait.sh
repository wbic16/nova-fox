#!/bin/bash
# nf-jenkins-wait — wait for the newest nova-fox-e2e-run-<TREE>-* one-shot build to
# finish and record its result to ~/nf-env/registry/jenkins-verify.result.
# Usage: nf-jenkins-wait.sh [TREE]   (default demo26)
# Exit 0 iff the build result is SUCCESS. Polls up to ~9 minutes.
set -u
TREE="${1:-demo26}"
RES="$HOME/nf-env/registry/jenkins-verify.result"
mkdir -p "$HOME/nf-env/registry"
job=$(ls -td /var/lib/jenkins/jobs/nova-fox-e2e-run-${TREE}-* 2>/dev/null | head -1)
if [ -z "$job" ]; then
  echo "no one-shot job found for TREE=$TREE" | tee "$RES"
  exit 3
fi
name=$(basename "$job")
for i in $(seq 1 54); do
  bx="$job/builds/1/build.xml"
  if [ -f "$bx" ]; then
    result=$(grep -o '<result>[^<]*</result>' "$bx" | head -1 | sed 's/<[^>]*>//g')
    if [ -n "$result" ]; then
      { echo "job: $name"; echo "build: 1"; echo "result: $result"; } | tee "$RES"
      [ "$result" = "SUCCESS" ] && exit 0 || exit 7
    fi
  fi
  sleep 10
done
echo "job: $name — no finished build within ~9 min" | tee "$RES"
exit 8
