#!/bin/bash
# runs ON awsbox: scratch instance + exercise + teardown
set -a; . ~/nova-phox/gateway.env; set +a
mkdir -p /tmp/gw-test/mail
export NP_PORT=18943 NP_GIVEAWAY_FILE=/tmp/gw-test/claims.json \
  NP_GIVEAWAY_MAIL_MODE=file NP_GIVEAWAY_MAIL_DIR=/tmp/gw-test/mail \
  NP_GIVEAWAY_APPROVAL_EMAIL=approver@gwtest.invalid NP_GIVEAWAY_CAP=2 \
  NP_PUBLIC_BASE=http://127.0.0.1:18943
nohup python3 ~/nova-phox/gateway.py > /tmp/gw-test/gateway.log 2>&1 &
echo $! > /tmp/gw-test/pid
sleep 2
curl -s http://127.0.0.1:18943/api/v2/health; echo
python3 /tmp/gw-exercise.py
RC=$?
kill $(cat /tmp/gw-test/pid) 2>/dev/null
echo "exercise exit: $RC"
echo "== live service untouched =="
curl -s http://127.0.0.1:18942/api/v2/giveaway/state; echo
ls ~/nova-phox/giveaway-claims.json 2>/dev/null || echo "live claims file: absent (no live claims — correct)"
rm -rf /tmp/gw-test
exit $RC
