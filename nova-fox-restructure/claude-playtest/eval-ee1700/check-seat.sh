#!/usr/bin/env bash
# check-seat.sh <node> <ip> <mode> — read ack content + eval work state.
set -u
NODE="$1"; IP="$2"; MODE="$3"
FLEET="$HOME/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh"
cat > /tmp/check-remote-$$.sh <<'EOS'
echo "ACK: $(head -c 200 ~/claude-ack.txt 2>/dev/null | tr '\n' ' ')"
echo "WORKTAIL: $(tail -c 300 ~/claude-work.txt 2>/dev/null | tr '\n' ' ')"
echo "EVALWORK: $(ls ~/eval-ee1700/work/ 2>/dev/null | tr '\n' ' ')"
echo "REPORT: $([ -f ~/eval-ee1700/work/REPORT.md ] && echo YES || echo no)"
screen -S claude -p 0 -X hardcopy -h /tmp/check-screen.txt 2>/dev/null
echo "SCREEN: $(tail -n 4 /tmp/check-screen.txt 2>/dev/null | tr '\n' ' ' | cut -c1-220)"
EOS
B64=$(base64 -w0 /tmp/check-remote-$$.sh)
case "$MODE" in
  direct) FLEET_DIRECT=1 "$FLEET" "$IP" bash -lc "echo $B64 | base64 -d | bash" 2>&1 ;;
  hub)    FLEET_HUB=1 "$FLEET" "$IP" "echo $B64 | base64 -d | bash" 2>&1 ;;
esac
