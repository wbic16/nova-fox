#!/bin/bash
# s2b-poll.sh — poll a Jenkins build until it finishes.
# usage: s2b-poll.sh <job> <num> <max-seconds>
set -u
JOB="${1:?}"; NUM="${2:?}"; MAX="${3:-1500}"
t0=$(date +%s)
while :; do
  st=$(bash ~/s2b-jenkins.sh status "$JOB" "$NUM" 2>/dev/null || echo "unknown")
  echo "[$(date +%T)] $JOB #$NUM: $st"
  case "$st" in
    building|unknown) ;;
    *) echo "FINAL: $st"; exit 0 ;;
  esac
  now=$(date +%s)
  [ $((now - t0)) -gt "$MAX" ] && { echo "POLL TIMEOUT"; exit 3; }
  sleep 30
done
