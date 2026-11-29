#!/bin/bash
# nova-fox-e2e-mp1 — the MP-1 gate, for the record. v4.
# Lessons baked in: the job's OS user (jenkins) has NO sudo on
# the hub and cannot read the mode-600 token secret, so v1-v3's
# in-job gateway/mint/stand-in stages could never work. v4: the
# gateway, SQ and the TLS stand-ins run as persistent wbic16
# services (started by the producer); the job verifies them live
# (health + ws-smoke against the world-readable TEST token file)
# and runs the gates against them. No sudo anywhere.
set -u
# HOME must be writable by the job user (Chrome's crashpad dies
# against a read-only HOME); nf-unit resolves ~/nf-env from HOME,
# so its call is prefixed back to the producer's home.
export HOME=${WORKSPACE:-/var/lib/jenkins/workspace/nova-fox-e2e-mp1}/.mp1-home
mkdir -p $HOME
AREA=/home/wbic16/nf-env/areas/mp1/builds/demo58
GW=/home/wbic16/mp1-gw
CHROME_BIN=$(find /home/wbic16/.cache/ms-playwright -maxdepth 4 -name chrome -type f 2>/dev/null | sort | tail -n 1)
echo "CHROME_BIN=$CHROME_BIN"
cd $AREA || exit 1

# --- the producer's verification services must be live ---
curl -s http://127.0.0.1:18962/api/v2/health | grep -q '"ok": true' || { echo "GATEWAY DOWN (producer service)"; exit 1; }
curl -s http://127.0.0.1:18962/api/v2/health
echo
curl -sk -m 5 https://127.0.0.21/ -o /dev/null || { echo "STAND-INS DOWN (producer service)"; exit 1; }
echo "stand-ins answering on 127.0.0.21:443"
# --- live smoke: stored TEST tokens vs the live gateway ---
(cd $GW && timeout 120 node ws-smoke.mjs 2>&1 | tail -1)

# --- the relay's own unit pins ---
(cd $GW && python3 test_mp_relay.py 2>&1 | tail -1)

# --- the game unit suite ---
HOME=/home/wbic16 /home/wbic16/nf-env/bin/nf-unit.sh mp1 builds/demo58 2>&1 | tail -2

# --- THE GATE: two-client probe against the producer services ---
BASE_PORT=$((9600 + ((${BUILD_NUMBER:-1} % 40) * 3)))
NF_CHROME="$CHROME_BIN" NF_PORT=$BASE_PORT NF_STANDIN_EXTERNAL=1 \
  timeout 1500 node probe-mp.mjs 2>&1 | tee /tmp/mp1-probe.log
PROBE_RC=${PIPESTATUS[0]}
echo "probe exit: $PROBE_RC"

# --- the full e2e suite: named set against the baseline ---
NF_CHROME="$CHROME_BIN" NF_PORT=$((BASE_PORT + 3)) NF_HTTP_PORT=$((8600 + ((${BUILD_NUMBER:-1} % 40)))) \
  timeout 1500 node cdp_test3.mjs > /tmp/mp1-full.log 2>&1
tail -2 /tmp/mp1-full.log
echo "--- FAIL lines (full suite) ---"
grep "^FAIL" /tmp/mp1-full.log || echo "(none)"

[ "$PROBE_RC" = "0" ] || { echo "MP-1 GATE: PROBE FAILED"; exit 1; }
echo "MP-1 GATE: probe green"
