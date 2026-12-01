#!/bin/bash
echo "== port 25 to gmail MX =="
python3 - <<'PY'
import socket
for host, port in (("gmail-smtp-in.l.google.com", 25), ("alt1.gmail-smtp-in.l.google.com", 25)):
    try:
        s = socket.create_connection((host, port), timeout=6)
        print(host, port, "REACHABLE", s.recv(80)[:50]); s.close()
    except Exception as e:
        print(host, port, "FAIL", repr(e)[:80])
PY
echo "== phext.tech DNS from the box =="
getent hosts phext.tech; python3 -c "
import subprocess
for t in ('TXT','MX'):
    r = subprocess.run(['dig','+short',t,'phext.tech'],capture_output=True,text=True)
    print(t, r.stdout.strip()[:300] or '(none/err)', r.stderr.strip()[:80])
" 2>&1 | head
