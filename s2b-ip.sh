#!/bin/bash
# s2b-ip.sh — which loopback 443s are taken, and by what.
set -u
for ip in 127.0.0.3 127.0.0.4 127.0.0.6 127.0.0.8 127.0.0.9 127.0.0.10 127.0.0.11; do
  if ss -tln 2>/dev/null | grep -q "$ip:443"; then echo "$ip TAKEN"; else echo "$ip free"; fi
done
echo "== who serves 443 on loopbacks =="
pgrep -af 'serve.py' | head -12
