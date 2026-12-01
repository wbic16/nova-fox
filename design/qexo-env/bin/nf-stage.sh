#!/bin/bash
# nf-stage — the one staging route for Nova Fox: hub -> awsbox staging.
# awsbox refuses the hatch VM's key directly; from the hub (aletheia-core),
# wbic16's key works. Target: /home/wbic16/fox-phext-launch/site/ on awsbox.
# Usage:
#   nf-stage.sh ship <local-index.html>  copy to awsbox staging as index.html,
#                                        sha256 verified at both ends
#   nf-stage.sh --check                  dry check: probe file round-trip with
#                                        hash compare, then probe removed.
#                                        Ships nothing.
set -eu
AWS="wbic16@100.78.221.38"
SITE="/home/wbic16/fox-phext-launch/site"
ee() { echo $(( ( $(date +%s) - 1795327200 ) / 420 + 1 )); }
if [ "${1:-}" = "--check" ]; then
  probe="nf-stage-probe-$(date +%s).txt"
  local_tmp="/tmp/$probe"
  printf 'nf-stage dry check EE %s at %s\n' "$(ee)" "$(date -Is)" > "$local_tmp"
  h1=$(sha256sum "$local_tmp" | awk '{print $1}')
  scp -q "$local_tmp" "$AWS:$SITE/$probe"
  h2=$(ssh -o BatchMode=yes "$AWS" "sha256sum $SITE/$probe" | awk '{print $1}')
  ssh -o BatchMode=yes "$AWS" "rm -f $SITE/$probe"
  rm -f "$local_tmp"
  echo "probe: $probe (removed from awsbox after compare)"
  echo "hub sha256:    $h1"
  echo "awsbox sha256: $h2"
  if [ "$h1" = "$h2" ]; then echo "verdict: STAGE-ROUTE-OK"; else echo "verdict: HASH-MISMATCH"; exit 5; fi
  exit 0
fi
src="${1:?usage: nf-stage.sh ship <file> | --check}"
[ -f "$src" ] || { echo "no such file: $src" >&2; exit 2; }
h1=$(sha256sum "$src" | awk '{print $1}')
scp -q "$src" "$AWS:$SITE/index.html"
h2=$(ssh -o BatchMode=yes "$AWS" "sha256sum $SITE/index.html" | awk '{print $1}')
echo "shipped: $src -> awsbox:$SITE/index.html"
echo "hub sha256:    $h1"
echo "awsbox sha256: $h2"
if [ "$h1" = "$h2" ]; then echo "verdict: STAGED-VERIFIED"; else echo "verdict: HASH-MISMATCH"; exit 5; fi
