#!/bin/bash
# Runs ON awsbox: hunt the provider instance (system units, containers, launch dirs).
set -u
echo "== system services mentioning phext/edit =="
systemctl list-units --type=service --all 2>/dev/null | grep -i "phext\|edit" | head
echo "== podman containers =="
podman ps --format "{{.Names}} {{.Image}} {{.Ports}}" 2>/dev/null | head
echo "== grep NOVAFOXWIKI in likely dirs (file names only) =="
for d in ~/phext-dot-io-v2 ~/phext-tech-launch ~/phext-edit-publish ~/phext-lanes ~/phext-edit-preview ~/phext.io-stage; do
  [ -d "$d" ] && grep -rl "NOVAFOXWIKI" "$d" 2>/dev/null | head -3
done
echo "== any *.env under home depth 4 with SSO lines (names only) =="
find /home/wbic16 -maxdepth 4 -name "*.env" 2>/dev/null | while read -r f; do
  grep -lq "PHEXT_SSO" "$f" 2>/dev/null && echo "$f"
done | head
