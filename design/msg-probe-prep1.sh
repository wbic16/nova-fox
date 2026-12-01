#!/bin/bash
echo "== geometry scroll today =="
curl -s -o /tmp/geo-scroll.txt -w 'select geo: %{http_code} %{size_download} bytes\n' --max-time 15 'https://phext.tech/api/v2/select?p=nova-phox-world&c=1.1.1/1.1.9/1.1.1'
wc -c /tmp/geo-scroll.txt
echo "== sudo =="
sudo -n true 2>&1 && echo "passwordless sudo OK" || echo "sudo needs password"
echo "== port 443 free? =="
ss -tlnp 2>/dev/null | grep -w 443 || echo "443 free"
echo "== chromium =="
find /home/wbic16/.cache/ms-playwright -maxdepth 4 -name chrome -type f 2>/dev/null | sort | tail -1
ls /opt/meta-chromium/chrome 2>/dev/null
