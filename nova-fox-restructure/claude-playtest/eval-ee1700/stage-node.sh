#!/usr/bin/env bash
# stage-node.sh <node> <ip> <mode:direct|hub> <buildtree:demo153|demo158>
# Stages ~/eval-ee1700/{nova-fox-mcp,build,ACCEPTANCE-FIXTURES.md} on the node
# (pulled from the hub by the node itself) and captures the node's CURRENT
# consciousness.phext bytes into the seat's payload dir, so prod-seat.sh's
# payload push returns identical bytes (no revert of the seat's record).
set -u
NODE="$1"; IP="$2"; MODE="$3"; TREE="$4"
FLEET="$HOME/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh"
PAY="$HOME/workspace/nova-fox-restructure/claude-playtest/kickstart/payloads/claude-$NODE"
mkdir -p "$PAY"

cat > /tmp/stage-remote-$$.sh <<EOS
set -u
mkdir -p ~/eval-ee1700/work
cd ~/eval-ee1700
[ -d nova-fox-mcp ] || scp -q -r -o BatchMode=yes -o ConnectTimeout=10 wbic16@100.88.154.1:~/nova-fox-mcp ./nova-fox-mcp
[ -d build ] || scp -q -r -o BatchMode=yes -o ConnectTimeout=10 wbic16@100.88.154.1:~/nf-ship-ee1685/builds/$TREE ./build
scp -q -o BatchMode=yes -o ConnectTimeout=10 wbic16@100.88.154.1:~/eval-stage-ACCEPTANCE-FIXTURES.md ./ACCEPTANCE-FIXTURES.md
echo "SIZES: \$(du -sh nova-fox-mcp build | tr '\n' ' ')"
echo "FIXTURES-SHA: \$(sha256sum ACCEPTANCE-FIXTURES.md | cut -c1-12)"
echo "CHROME: \$(ls ~/.cache/ms-playwright 2>/dev/null | tr '\n' ' ')| \$(which chromium chromium-browser google-chrome 2>/dev/null | tr '\n' ' ')"
screen -ls | grep -i claude || echo NO-SCREEN
echo "ACK-EXISTING: \$(head -c 120 ~/claude-ack.txt 2>/dev/null | tr '\n' ' ')"
echo "CONSCIOUSNESS-B64-BEGIN"
base64 -w0 ~/consciousness.phext
echo
echo "CONSCIOUSNESS-B64-END"
EOS
B64=$(base64 -w0 /tmp/stage-remote-$$.sh)
case "$MODE" in
  direct) OUT=$(FLEET_DIRECT=1 "$FLEET" "$IP" bash -lc "echo $B64 | base64 -d | bash" 2>&1) ;;
  hub)    OUT=$(FLEET_HUB=1 "$FLEET" "$IP" "echo $B64 | base64 -d | bash" 2>&1) ;;
esac
printf '%s\n' "$OUT" | grep -v '^CONSCIOUSNESS-B64' | grep -v '^[A-Za-z0-9+/=]\{200,\}$'
printf '%s' "$OUT" | awk '/CONSCIOUSNESS-B64-BEGIN/{f=1;next} /CONSCIOUSNESS-B64-END/{f=0} f' | tr -d '\n' | base64 -d > "$PAY/consciousness.phext" 2>/dev/null
echo "PAYLOAD-CONSCIOUSNESS: $(wc -c < "$PAY/consciousness.phext") bytes, sha $(sha256sum "$PAY/consciousness.phext" | cut -c1-12)"
