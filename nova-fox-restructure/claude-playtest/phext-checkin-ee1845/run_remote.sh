#!/usr/bin/env bash
# run_remote.sh <node-name-or-ip> <script-file> — prod-seat.sh remote_run pattern:
# base64 the script, run it on the node via fleet-ssh (words, not a shell string).
set -u
NODE="${1:?node}"; SCRIPT="${2:?script}"
FLEET="$HOME/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh"
B64=$(base64 -w0 "$SCRIPT")
"$FLEET" "$NODE" bash -lc "echo $B64 | base64 -d | bash"
