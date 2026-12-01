#!/bin/bash
set -u
B=/var/lib/jenkins/jobs/nova-fox-e2e-demo27/builds/5
date '+hub time: %F %T %Z'
echo "=== build5 dir ==="; sudo ls -la "$B" || echo "no build5 dir"
echo "=== build5 log head ==="; sudo head -n 8 "$B/log"
echo "=== build5 ok/fail counts ==="; echo "ok: $(sudo grep -c '^  ok' "$B/log")  FAIL: $(sudo grep -c '^FAIL' "$B/log")"
echo "=== build5 last ok ==="; sudo grep '^  ok' "$B/log" | tail -n 3
echo "=== jenkins service now ==="; systemctl show jenkins -p SubState -p ActiveState -p ActiveEnterTimestamp -p ExecMainStartTimestamp || true
echo "=== jenkins journal stops/starts 22:20-22:40 ==="; sudo journalctl -u jenkins --since '2026-11-26 22:20:00' --until '2026-11-26 22:40:00' --no-pager 2>/dev/null | grep -E 'Stopped|Starting|Started|Stopping' || echo "none found"
echo "=== jenkins journal stops/starts all evening ==="; sudo journalctl -u jenkins --since '2026-11-26 19:00:00' --no-pager 2>/dev/null | grep -E 'systemd\[1\]: (Stopped|Started) jenkins' || echo "none found"
echo "=== running cdp_test3? ==="; pgrep -af 'cdp_test3' || echo "no cdp_test3 running"
echo "=== DONE ==="
