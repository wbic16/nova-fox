#!/bin/bash
export PATH=$HOME/.cargo/bin:$PATH
cd ~/mp1-gw/world
pkill -f "sq host 18961" 2>/dev/null; sleep 1
nohup sq host 18961 > ~/mp1-gw/sq.log 2>&1 &
sleep 3
curl -s -m 5 http://127.0.0.1:18961/api/v2/version; echo
cd ~/mp1-gw
pkill -f "mp1-gw/gateway.py" 2>/dev/null; sleep 1
NP_PORT=18962 NP_SQ_BASE=http://127.0.0.1:18961 NP_SQ_KEY_FILE=$HOME/mp1-gw/sq-key.txt NP_SECRET_FILE=$HOME/mp1-gw/token-secret.txt nohup python3 gateway.py > gateway.log 2>&1 &
sleep 2
curl -s -m 5 http://127.0.0.1:18962/api/v2/health; echo
tail -2 gateway.log
# mint two TEST tokens with this instance's own secret
NP_SQ_KEY_FILE=$HOME/mp1-gw/sq-key.txt NP_SECRET_FILE=$HOME/mp1-gw/token-secret.txt python3 - <<'PY'
import gateway, json
toks = {
  "a": gateway.mint_token("test-fox-a-mp1", "TESTFOX-A-MP1"),
  "b": gateway.mint_token("test-fox-b-mp1", "TESTFOX-B-MP1"),
}
open("/home/wbic16/mp1-gw/test-tokens.json", "w").write(json.dumps(toks))
print("tokens minted:", {k: v[:17] + "..." for k, v in toks.items()})
PY
