#!/bin/bash
set -eu
export PATH=$HOME/.cargo/bin:$PATH
mkdir -p ~/mp1-gw/world
cp ~/w3-gw/gateway.py ~/mp1-gw/gateway.py
cp ~/mp1-files/mp_relay.py ~/mp1-gw/mp_relay.py
cp ~/mp1-files/test_mp_relay.py ~/mp1-gw/test_mp_relay.py
cp ~/mp1-files/patch_gateway.py ~/mp1-gw/patch_gateway.py
# my own secrets (never W-3's): token HMAC secret + SQ key file
[ -f ~/mp1-gw/token-secret.txt ] || { head -c 32 /dev/urandom | base64 | tr -d '\n' > ~/mp1-gw/token-secret.txt; chmod 600 ~/mp1-gw/token-secret.txt; }
[ -f ~/mp1-gw/sq-key.txt ] || { head -c 32 /dev/urandom | base64 | tr -d '\n' > ~/mp1-gw/sq-key.txt; chmod 600 ~/mp1-gw/sq-key.txt; }
# my own world phext (same minimal shape as W-3's 59-byte seed)
[ -f ~/mp1-gw/world/nova-phox-world.phext ] || cp ~/w3-gw/world/nova-phox-world.phext ~/mp1-gw/world/nova-phox-world.phext
cd ~/mp1-gw
python3 patch_gateway.py
python3 -c "import gateway; print('gateway imports ok')"
echo "=== relay unit test ==="
python3 test_mp_relay.py
