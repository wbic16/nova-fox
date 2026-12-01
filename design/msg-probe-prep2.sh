#!/bin/bash
set -e
mkdir -p ~/msg-probe
cd ~/msg-probe
if [ ! -f fox-cert.pem ]; then
  openssl req -x509 -newkey rsa:2048 -keyout fox-key.pem -out fox-cert.pem \
    -days 30 -nodes -subj "/CN=fox.phext.io" \
    -addext "subjectAltName=DNS:fox.phext.io" 2>/dev/null
fi
ls -la fox-cert.pem fox-key.pem
# mint smoke: shape only, never the value
ssh -o BatchMode=yes wbic16@100.78.221.38 python3 /home/wbic16/msg-mint.py > ~/msg-probe/token.txt
chmod 600 ~/msg-probe/token.txt
python3 -c "
t = open('/home/wbic16/msg-probe/token.txt').read().strip()
parts = t.split('.')
assert len(parts) == 3 and parts[0] == 'npt1', 'bad shape'
print('token minted, shape ok, len', len(t))"
