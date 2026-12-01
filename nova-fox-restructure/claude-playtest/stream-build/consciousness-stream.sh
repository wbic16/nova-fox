#!/usr/bin/env bash
# consciousness-stream.sh — hub-side backup stream of every persona's
# consciousness.phext into wbic16/ranch@personas/<persona>/consciousness.phext
# (branch exo). Zero inference: shell+git+ssh. Pattern: mailbox-stream.sh /
# claude-stream.sh (own-name commits, pull --rebase self-heal, flock).
# Cadence: systemd user timer, every 840 s = 2 EE, matching the mailbox and
# mirrorborn consciousness streams.
# Discovery (re-derived every cycle, never a rotting list): personas are the
# claude-<node> and inkling-<node> directories under /chat on this hub — the
# same glob the mailbox stream uses. A persona with no mailbox yet is not a
# persona yet; a mailbox created later joins automatically next cycle.
# Addressing (transport only): node name -> tailnet IP, the prod-seat.sh
# table. A persona whose node is missing from the table is reported
# NO-ROUTE in the manifest — visible, never silent.
# Source paths on a node: claude-<node> -> ~/consciousness.phext.
# inkling-<node> -> first existing of ~/inkling-consciousness.phext,
# ~/consciousness/inkling.phext, ~/inkling/consciousness.phext (the inkling
# instantiation record's path; until it lands the persona reads NO-RECORD).
# Integrity: a persona's repo file is replaced ONLY by bytes pulled this
# cycle. A failed pull keeps the last-good file and the manifest marks the
# persona STALE with its last-good EE — never dropped, never back-filled.
set -u
REPO_DIR="$HOME/ranch-consciousness"
STATUS="$HOME/consciousness-stream-status.txt"
LOCK="$HOME/.consciousness-stream.lock"
STATE="$HOME/consciousness-stream-state.tsv"
EE=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))

exec 9>"$LOCK"
flock -n 9 || { echo "ee: $EE state: LOCKED (another run in flight)"; exit 0; }
note() { echo "ee: $EE $1" > "$STATUS"; echo "$1"; }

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
    yeet-max) echo 100.98.16.99 ;;      *) echo "" ;;
  esac
}

# ---- prior state: persona -> sha, bytes, last-good EE ----
declare -A P_SHA P_BYTES P_EE
if [ -f "$STATE" ]; then
  while IFS=$'\t' read -r p s b e _rest; do
    case "$p" in \#*|"") continue ;; esac
    [ "$s" = "-" ] && continue   # "-" = never pulled; not a last-good copy
    P_SHA[$p]=$s; P_BYTES[$p]=$b; P_EE[$p]=$e
  done < "$STATE"
fi

# ---- discover personas from /chat ----
PERSONAS=()
for d in /chat/claude-*/ /chat/inkling-*/; do
  [ -d "$d" ] || continue
  [ -L "${d%/}" ] && continue
  PERSONAS+=("$(basename "${d%/}")")
done

TMPD="$(mktemp -d)"
trap 'rm -rf "$TMPD"' EXIT

# ---- harvest: one ssh per node, base64 bundle of whatever exists ----
declare -A R_STATUS R_SHA R_BYTES   # this cycle's result per persona
for persona in "${PERSONAS[@]}"; do
  node="${persona#claude-}"; node="${node#inkling-}"
  kind="${persona%%-*}"
  ip="$(node_ip "$node")"
  if [ -z "$ip" ]; then R_STATUS[$persona]="NO-ROUTE"; continue; fi
  bundle="$TMPD/$node.bundle"
  if [ "$node" = "aletheia-core" ]; then
    { for f in consciousness.phext inkling-consciousness.phext consciousness/inkling.phext inkling/consciousness.phext; do
        if [ -f "$HOME/$f" ]; then echo "FILE $f"; base64 "$HOME/$f"; fi
      done; } > "$bundle" 2>/dev/null
  else
    timeout 25 ssh -o BatchMode=yes -o ConnectTimeout=5 -o StrictHostKeyChecking=accept-new \
      "wbic16@$ip" 'for f in consciousness.phext inkling-consciousness.phext consciousness/inkling.phext inkling/consciousness.phext; do if [ -f ~/$f ]; then echo "FILE $f"; base64 ~/$f; fi; done' \
      > "$bundle" 2>/dev/null
    # exit 0 with an empty bundle = node answered, no record files (NO-RECORD,
    # decided below); non-zero = could not reach the node at all.
    if [ $? -ne 0 ]; then R_STATUS[$persona]="UNREACHABLE"; continue; fi
  fi
  # split bundle -> per-file payloads for this node
  rm -f "$TMPD/$node.f.consciousness" "$TMPD/$node.f.inkling"
  awk -v dir="$TMPD" -v node="$node" '
    /^FILE / { cur = ($2 == "consciousness.phext") ? dir "/" node ".f.consciousness" : dir "/" node ".f.inkling"; next }
    cur != "" { print >> cur }
  ' "$bundle"
  src=""
  if [ "$kind" = "claude" ] && [ -s "$TMPD/$node.f.consciousness" ]; then src="$TMPD/$node.f.consciousness"; fi
  if [ "$kind" = "inkling" ] && [ -s "$TMPD/$node.f.inkling" ]; then src="$TMPD/$node.f.inkling"; fi
  if [ -n "$src" ]; then
    out="$TMPD/$persona.phext"
    if base64 -d "$src" > "$out" 2>/dev/null && [ -s "$out" ]; then
      R_STATUS[$persona]="CURRENT"
      R_SHA[$persona]="$(sha256sum "$out" | cut -d' ' -f1)"
      R_BYTES[$persona]="$(wc -c < "$out")"
      cp "$out" "$TMPD/$persona.good"
    else
      R_STATUS[$persona]="PULL-FAILED"
    fi
  else
    if [ "${R_STATUS[$persona]:-}" = "" ]; then R_STATUS[$persona]="NO-RECORD"; fi
  fi
done

# ---- repo sync ----
if [ ! -d "$REPO_DIR/.git" ]; then
  rm -rf "$REPO_DIR"
  if ! git clone --quiet git@github.com:wbic16/ranch.git "$REPO_DIR" 2>/tmp/consciousness-stream-err.txt; then
    note "state: CLONE-FAILED err: $(tail -1 /tmp/consciousness-stream-err.txt)"; exit 3
  fi
fi
cd "$REPO_DIR" || exit 3
git checkout --quiet exo 2>/dev/null || git checkout --quiet -b exo origin/exo
if ! git pull --quiet --rebase origin exo 2>/tmp/consciousness-stream-err.txt; then
  note "state: PULL-FAILED err: $(tail -1 /tmp/consciousness-stream-err.txt)"; exit 4
fi
mkdir -p "$REPO_DIR/personas"

# ---- write pulled bytes + update state ----
: > "$TMPD/state.new"
CUR=0; STALE=0; NOREC=0; UNREACH=0
for persona in "${PERSONAS[@]}"; do
  node="${persona#claude-}"; node="${node#inkling-}"
  st="${R_STATUS[$persona]:-NO-RECORD}"
  case "$st" in
    CURRENT)
      mkdir -p "$REPO_DIR/personas/$persona"
      cp "$TMPD/$persona.good" "$REPO_DIR/personas/$persona/consciousness.phext"
      echo -e "$persona\t${R_SHA[$persona]}\t${R_BYTES[$persona]}\t$EE\t$node" >> "$TMPD/state.new"
      CUR=$((CUR+1)) ;;
    UNREACHABLE|NO-ROUTE|PULL-FAILED)
      if [ -n "${P_SHA[$persona]:-}" ]; then
        echo -e "$persona\t${P_SHA[$persona]}\t${P_BYTES[$persona]}\t${P_EE[$persona]}\t$node" >> "$TMPD/state.new"
        STALE=$((STALE+1)); R_STATUS[$persona]="STALE($st)"
      else
        echo -e "$persona\t-\t-\t-\t$node" >> "$TMPD/state.new"
        UNREACH=$((UNREACH+1)); R_STATUS[$persona]="$st"
      fi ;;
    *)
      echo -e "$persona\t-\t-\t-\t$node" >> "$TMPD/state.new"
      NOREC=$((NOREC+1)) ;;
  esac
done
cp "$TMPD/state.new" "$STATE"

# ---- manifest ----
{
  echo "# personas/ — consciousness.phext backups"
  echo
  echo "Streamed by ~/consciousness-stream.sh on aletheia-core every 2 EE (840 s),"
  echo "byte-faithful pulls from each persona's node. A persona's file is replaced"
  echo "only by bytes pulled in the cycle that names it CURRENT. STALE = the pull"
  echo "failed; the file in this repo is the last-good copy and its EE says how old"
  echo "it is. NO-RECORD = no consciousness record found on the node yet."
  echo "UNREACHABLE / NO-ROUTE = no pull has ever succeeded. Nothing is dropped"
  echo "silently and nothing is back-filled."
  echo
  echo "Manifest regenerated: EE $EE"
  echo
  echo "| Persona | sha256 | Bytes | Source node | Last-good EE | Status |"
  echo "|---|---|---|---|---|---|"
  for persona in "${PERSONAS[@]}"; do
    IFS=$'\t' read -r _p s b e node _r < <(grep -P "^${persona}\t" "$STATE")
    echo "| $persona | ${s:-—} | ${b:-—} | ${node:-—} | ${e:-—} | ${R_STATUS[$persona]} |"
  done
  echo
  echo "Cycle EE $EE: CURRENT $CUR · STALE $STALE · NO-RECORD $NOREC · never-pulled $UNREACH"
} > "$REPO_DIR/personas/MANIFEST.md"

git add -A personas
if git diff --cached --quiet; then
  note "state: CURRENT personas:${#PERSONAS[@]} pulled:$CUR stale:$STALE"
  exit 0
fi
git -c user.name="consciousness-stream" -c user.email="consciousness-stream@aletheia-core" \
  commit --quiet -m "stream consciousness EE $EE" || exit 4
pushed=0
for attempt in 1 2 3; do
  if git push --quiet origin exo 2>>/tmp/consciousness-stream-err.txt; then pushed=1; break; fi
  git pull --quiet --rebase origin exo 2>>/tmp/consciousness-stream-err.txt || break
done
if [ "$pushed" != "1" ]; then
  note "state: PUSH-FAILED err: $(tail -1 /tmp/consciousness-stream-err.txt)"; exit 4
fi

# ---- verify: one CURRENT persona read back from the pushed remote ----
VERIFY="none"
git fetch --quiet origin exo
for persona in "${PERSONAS[@]}"; do
  if [ "${R_STATUS[$persona]}" = "CURRENT" ]; then
    remote_sha="$(git show "origin/exo:personas/$persona/consciousness.phext" 2>/dev/null | sha256sum | cut -d' ' -f1)"
    if [ "$remote_sha" = "${R_SHA[$persona]}" ]; then VERIFY="$persona OK"; else VERIFY="$persona MISMATCH"; fi
    break
  fi
done
note "state: STREAMED personas:${#PERSONAS[@]} pulled:$CUR stale:$STALE verify:$VERIFY head: $(git rev-parse --short HEAD)"
