#!/bin/bash
TOKEN=$(cat ~/msg-probe/token.txt)
echo "== empty insert with the probe token (want 200, scroll unchanged) =="
curl -s -o /dev/null -w 'insert: %{http_code}\n' --max-time 15 -X POST \
  -H "Authorization: Bearer $TOKEN" -H "Origin: https://fox.phext.io" \
  --data-binary '' 'https://phext.tech/api/v2/insert?p=nova-phox-world&c=1.1.1/1.1.9/1.1.1'
curl -s --max-time 15 'https://phext.tech/api/v2/select?p=nova-phox-world&c=1.1.1/1.1.9/1.1.1' | wc -c
echo "== which secret file does the live gateway read? =="
ssh -o BatchMode=yes wbic16@100.78.221.38 'grep -h "NP_SECRET_FILE\|NP_GAME_ORIGIN" /home/wbic16/nova-phox/gateway.env /home/wbic16/nova-phox/*.service 2>/dev/null; ls /home/wbic16/nova-phox/*.env; systemctl cat nova-phox-gateway 2>/dev/null | head -20; pgrep -af gateway.py | head -2'
