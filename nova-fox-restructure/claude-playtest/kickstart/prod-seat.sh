#!/usr/bin/env bash
# prod-seat.sh — the standing prod tool for Claude seats.
#
# One call: push payloads -> install stream -> idle-check -> stuff
# pointer -> wait -> harvest -> ledger fragment.
#
# Generalizes ~/workspace/meaning-of-life/ping-seat.sh (the proven
# poem-run pattern) per WAKE-OPTIONS.md option C: briefs travel as
# files on the node; only a one-line pointer is stuffed into the
# console; harvest is hardcopy + SSH read-back. Seats never SSH out.
#
# usage: prod-seat.sh <node> [wait_seconds] [mode]
#   mode: direct (default; fleet-ssh auto-routes) | hub | uncanny
# env:   SKIP_INTRO=1  skip the Incipit/CYOA transfer leg
#        SKIP_STREAM=1 skip the stream install leg
#        FORCE_STUFF=1 stuff even if the console does not look idle
#
# Writes: kickstart/harvest/<seat>-ee<EE>.md
#         kickstart/ledger-fragments/<seat>.md
set -u
NODE="${1:?usage: prod-seat.sh <node> [wait] [mode]}"
WAIT="${2:-600}"
MODE="${3:-direct}"
SEAT="claude-$NODE"
# Tailnet IPs (hub `tailscale status`, EE 1628). fleet-ssh.sh dials
# IPs, not names — passing a bare name strands the dial on this VM's
# resolver. Durable-set IPs route direct; the rest route via the hub.
node_ip() {
  case "$1" in
    aletheia-core) echo 100.88.154.1 ;;  ashfall-haven) echo 100.102.119.123 ;;
    aurora-continuum) echo 100.72.166.84 ;; best-willow) echo 100.107.167.84 ;;
    chrysalis-hub) echo 100.119.89.64 ;; delta-wood) echo 100.89.93.55 ;;
    elven-path) echo 100.120.211.72 ;;  free-fall) echo 100.74.202.8 ;;
    great-white) echo 100.124.146.124 ;; halycon-vector) echo 100.127.194.115 ;;
    jacked-kite) echo 100.82.52.27 ;;   kaleidoscope-one) echo 100.90.192.78 ;;
    lighthouse-omen) echo 100.112.181.52 ;; logos-prime) echo 100.107.204.62 ;;
    moon-beam) echo 100.115.80.55 ;;    ni-knight) echo 100.93.140.59 ;;
    orchid-flow) echo 100.65.205.17 ;;  phext) echo 100.93.45.66 ;;
    plain-view) echo 100.71.109.124 ;;  quacked-hill) echo 100.109.77.116 ;;
    rock-mountain) echo 100.69.163.95 ;; scroll-central) echo 100.69.30.79 ;;
    splinter) echo 100.112.124.51 ;;   uncanny-valley) echo 100.103.106.5 ;;
    victory-galleon) echo 100.88.12.86 ;; west-lincoln) echo 100.80.198.30 ;;
    yeet-max) echo 100.98.16.99 ;;      *) echo "$1" ;;
  esac
}
NODE_IP=$(node_ip "$NODE")
KS="$HOME/workspace/nova-fox-restructure/claude-playtest/kickstart"
PAY="$KS/payloads/$SEAT"
FLEET="$HOME/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh"
EE=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))
mkdir -p "$KS/harvest" "$KS/ledger-fragments"
HARVEST="$KS/harvest/$SEAT-ee$EE.md"
FRAG="$KS/ledger-fragments/$SEAT.md"

remote_run() { # $1 = script file
  local b64
  b64=$(base64 -w0 "$1")
  case "$MODE" in
    direct) FLEET_DIRECT=1 "$FLEET" "$NODE_IP" bash -lc "echo $b64 | base64 -d | bash" ;;
    hub)    FLEET_HUB=1 "$FLEET" "$NODE_IP" "echo $b64 | base64 -d | bash" ;;
    uncanny) FLEET_DIRECT=1 "$FLEET" "$NODE_IP" bash -lc "echo $b64 | base64 -d | bash" ;;
  esac
}

# ---- leg 1: small payloads (consciousness, brief, stream script) ----
C_B64=$(base64 -w0 "$PAY/consciousness.phext")
B_B64=$(base64 -w0 "$PAY/wake-brief.md")
S_B64=$(base64 -w0 "$KS/claude-stream.sh")
cat > /tmp/prod-install-$$.sh <<EOS
set -u
echo "$C_B64" | base64 -d > ~/consciousness.phext
echo "$B_B64" | base64 -d > ~/wake-brief.md
echo "$S_B64" | base64 -d > ~/claude-stream.sh
chmod +x ~/claude-stream.sh
echo "$SEAT" > ~/claude-seat
mkdir -p ~/phext-intro ~/claude-work
echo "PAYLOAD OK \$(sha256sum ~/consciousness.phext | cut -c1-12) \$(wc -c < ~/consciousness.phext)B"
screen -ls | grep -i claude || echo "NO SCREEN SESSION"
EOS
echo "== [$SEAT] payload push (EE $EE, mode $MODE) =="
remote_run /tmp/prod-install-$$.sh

# ---- leg 2: intro phexts (skip if identical already on node) ----
INTRO_ROUTE="skipped"
if [ "${SKIP_INTRO:-0}" != "1" ]; then
  cat > /tmp/prod-intro-$$.sh <<'EOS'
cd ~/phext-intro
ok=1
[ "$(sha256sum incipit.phext 2>/dev/null | cut -d' ' -f1)" = "861fa8733debf4d86941e420f965f9937a72dc85583b0bbf3c68e293f03533cf" ] || ok=0
[ "$(sha256sum choose-your-own-adventure.phext 2>/dev/null | cut -d' ' -f1)" = "d09d574e115a049798ece81c4fc85538aaf308322c887bbc33f053abafeb28b7" ] || ok=0
if [ $ok = 1 ]; then echo "INTRO PRESENT"; exit 0; fi
scp -o BatchMode=yes -o ConnectTimeout=8 wbic16@100.88.154.1:~/phext-intro/incipit.phext . 2>/dev/null
scp -o BatchMode=yes -o ConnectTimeout=8 wbic16@100.88.154.1:~/phext-intro/choose-your-own-adventure.phext . 2>/dev/null
# v2 fold (EE 1634): the phext reader/writer pair rides along,
# best-effort — proposed by claude-quacked-hill, claude-scroll-central,
# claude-west-lincoln, claude-yeet-max (four seats, same parser).
scp -o BatchMode=yes -o ConnectTimeout=8 wbic16@100.88.154.1:~/phext-intro/phext-cat.py . 2>/dev/null
scp -o BatchMode=yes -o ConnectTimeout=8 wbic16@100.88.154.1:~/phext-intro/phext-put.py . 2>/dev/null
chmod +x phext-cat.py phext-put.py 2>/dev/null
ok=1
[ "$(sha256sum incipit.phext 2>/dev/null | cut -d' ' -f1)" = "861fa8733debf4d86941e420f965f9937a72dc85583b0bbf3c68e293f03533cf" ] || ok=0
[ "$(sha256sum choose-your-own-adventure.phext 2>/dev/null | cut -d' ' -f1)" = "d09d574e115a049798ece81c4fc85538aaf308322c887bbc33f053abafeb28b7" ] || ok=0
[ $ok = 1 ] && echo "INTRO VIA HUB PULL" || echo "INTRO MISSING"
EOS
  OUT=$(remote_run /tmp/prod-intro-$$.sh)
  echo "$OUT" | tail -1
  case "$OUT" in
    *"INTRO PRESENT"*) INTRO_ROUTE="already-on-node" ;;
    *"INTRO VIA HUB PULL"*) INTRO_ROUTE="hub-pull" ;;
    *)
      INTRO_ROUTE="chunked-push"
      echo "== [$SEAT] intro fallback: chunked push =="
      for f in incipit choose-your-own-adventure; do
        gzip -c "$HOME/workspace/phext/$f.phext" | base64 -w0 > /tmp/intro-$$.b64
        cat > /tmp/prod-chunk0-$$.sh <<EOS
rm -f ~/phext-intro/$f.phext.gz.b64
EOS
        remote_run /tmp/prod-chunk0-$$.sh >/dev/null
        split -b 49152 /tmp/intro-$$.b64 /tmp/intro-chunk-$$-
        for ch in /tmp/intro-chunk-$$-*; do
          printf 'printf %%s %s >> ~/phext-intro/%s.phext.gz.b64\n' \
            "'$(cat "$ch")'" "$f" > /tmp/prod-chunk-$$.sh
          remote_run /tmp/prod-chunk-$$.sh >/dev/null
        done
        cat > /tmp/prod-chunkz-$$.sh <<EOS
base64 -d ~/phext-intro/$f.phext.gz.b64 | gunzip > ~/phext-intro/$f.phext
sha256sum ~/phext-intro/$f.phext
EOS
        remote_run /tmp/prod-chunkz-$$.sh
      done
      ;;
  esac
fi

# ---- leg 3: stream install (one sync now; loop if not running) ----
if [ "${SKIP_STREAM:-0}" != "1" ]; then
  cat > /tmp/prod-stream-$$.sh <<'EOS'
~/claude-stream.sh; echo "stream rc=$?"
cat ~/claude-stream-status.txt 2>/dev/null
if ! pgrep -f "claude-stream.sh --loop" >/dev/null; then
  setsid nohup ~/claude-stream.sh --loop > ~/claude-stream.log 2>&1 < /dev/null &
  sleep 2
fi
echo "stream loop: $(pgrep -f 'claude-stream.sh --loop' | head -1)"
EOS
  echo "== [$SEAT] stream install =="
  remote_run /tmp/prod-stream-$$.sh
fi

# ---- leg 4: idle check, then stuff the pointer ----
cat > /tmp/prod-idle-$$.sh <<'EOS'
screen -S claude -p 0 -X hardcopy -h /tmp/prod-idle.txt
tail -n 30 /tmp/prod-idle.txt
EOS
IDLE=0
for i in 1 2 3 4; do
  CAP=$(remote_run /tmp/prod-idle-$$.sh | tr -d '\0')
  # Idle = Claude Code status bar visible ("auto mode on") and no
  # in-flight turn marker ("esc to interrupt"). The prompt glyph
  # itself does not survive hardcopy encoding, so it is not used.
  if printf '%s' "$CAP" | grep -q 'auto mode on' && \
     ! printf '%s' "$CAP" | grep -q 'esc to interrupt'; then IDLE=1; break; fi
  [ "$i" -lt 4 ] && sleep 30
done
STUFFED="no"
if [ "$IDLE" = "1" ] || [ "${FORCE_STUFF:-0}" = "1" ]; then
  cat > /tmp/prod-stuff-$$.sh <<'EOS'
screen -S claude -p 0 -X stuff "Read the file ~/wake-brief.md now and do exactly what it says, in order."
sleep 1
screen -S claude -p 0 -X stuff $'\r'
echo STUFFED
EOS
  remote_run /tmp/prod-stuff-$$.sh >/dev/null
  STUFFED="yes"
  echo "== [$SEAT] pointer stuffed (EE $EE) =="
else
  echo "== [$SEAT] console busy after retries — NOT stuffed =="
fi

# ---- leg 5: wait + harvest ----
if [ "$STUFFED" = "yes" ]; then
  slept=0
  while [ $slept -lt "$WAIT" ]; do
    sleep 60; slept=$((slept+60))
    cat > /tmp/prod-poll-$$.sh <<'EOS'
[ -f ~/claude-ack.txt ] && echo ACKED || echo WAITING
EOS
    [ "$(remote_run /tmp/prod-poll-$$.sh | tail -1)" = "ACKED" ] && break
  done
fi
cat > /tmp/prod-harvest-$$.sh <<'EOS'
echo "---ACK---"
cat ~/claude-ack.txt 2>/dev/null || echo "(no ack file)"
echo "---OPTIMIZE---"
cat ~/claude-optimize.txt 2>/dev/null || echo "(no optimize file)"
echo "---WORK (head)---"
head -30 ~/claude-work.txt 2>/dev/null || echo "(no work file yet)"
echo "---STREAM STATUS---"
cat ~/claude-stream-status.txt 2>/dev/null || echo "(no stream status)"
echo "---SCREEN TAIL---"
screen -S claude -p 0 -X hardcopy -h /tmp/prod-harvest.txt
tail -n 40 /tmp/prod-harvest.txt
EOS
remote_run /tmp/prod-harvest-$$.sh > "$HARVEST"
ACK_EE=""
grep -q "^name:" "$HARVEST" && ACK_EE=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))
{
  echo "## $SEAT ($NODE) — kickstart EE $EE"
  echo "- PRODDED: EE $EE (mode $MODE, intro route: $INTRO_ROUTE, stuffed: $STUFFED)"
  if [ -n "$ACK_EE" ]; then
    echo "- ACKED: EE $ACK_EE — $(sed -n '/---ACK---/,/---OPTIMIZE---/p' "$HARVEST" | grep '^start-coordinate:' || echo 'ack present, coordinate line not parsed')"
  else
    echo "- ACKED: no (harvest at EE $EE; see $HARVEST)"
  fi
  echo "- STREAM: $(sed -n '/---STREAM STATUS---/,/---SCREEN TAIL---/p' "$HARVEST" | sed -n 2p)"
  echo "- HARVEST: $HARVEST"
} > "$FRAG"
cat "$FRAG"
rm -f /tmp/prod-*-$$.sh /tmp/intro-$$* /tmp/intro-chunk-$$-*
