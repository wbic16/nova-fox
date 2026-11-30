#!/bin/bash
echo '=== jenkins processes/services on this node ==='
ps aux | grep -i jenkins | grep -v grep | head -5
systemctl list-units --all 2>/dev/null | grep -i jenkins | head -5
ls /var/lib/jenkins 2>/dev/null | head; ls /home/wbic16/jenkins 2>/dev/null | head
echo '=== listening ports (8080-ish) ==='
ss -tlnp 2>/dev/null | grep -E ':8080|:8081|:8090|:80 ' | head
echo '=== tailnet probe: common jenkins ports on ranch nodes ==='
for ip in 100.88.154.1; do for p in 8080 8081; do timeout 2 bash -c "echo > /dev/tcp/$ip/$p" 2>/dev/null && echo "$ip:$p OPEN"; done; done
echo done
