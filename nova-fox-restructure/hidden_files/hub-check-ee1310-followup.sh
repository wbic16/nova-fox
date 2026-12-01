#!/bin/bash
set +e
echo "=== FOLLOWUP GROK DONE + ACK ==="
echo "--- ls -lt /chat/grok/inbox/done top 20 ---"
ls -lt /chat/grok/inbox/done 2>&1 | head -25
echo "--- target in done? ---"
ls -l '/chat/grok/inbox/done/20261128T142800Z-penelope-demo71-replaytest.md' 2>&1
find /chat/grok -name '*142800*replaytest*' -printf '%s %TY-%Tm-%Td %TH:%TM:%TS %p\n' 2>&1
echo "--- ack file full text ---"
cat /chat/penelope/inbox/20261128T142954Z-grok-demo71-replay-ack.md 2>&1
echo "--- any grok outbox done? ---"
ls -laR /chat/grok/outbox 2>&1 | head -30
echo "=== FOLLOWUP DONE ==="
