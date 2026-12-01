#!/bin/bash
echo "== gateway.env full (values; file holds no passwords by design check) =="
cat ~/nova-phox/gateway.env
echo "== git identity on box =="
git config --global user.email 2>/dev/null; git config --global user.name 2>/dev/null
echo "== any owner/admin email in nova-phox or wiki configs =="
grep -rhoE "[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}" ~/nova-phox/gateway.env ~/nova-phox/*.py 2>/dev/null | sort -u | head
echo "== outbound tcp 587/465 reachability (connect only) =="
python3 - <<'PY'
import socket
for host, port in (("smtp.gmail.com", 587), ("smtp.gmail.com", 465), ("email-smtp.us-west-2.amazonaws.com", 587)):
    try:
        s = socket.create_connection((host, port), timeout=5)
        print(host, port, "REACHABLE", s.recv(80)[:40])
        s.close()
    except Exception as e:
        print(host, port, "FAIL", repr(e)[:80])
PY
echo "== python version =="; python3 --version
