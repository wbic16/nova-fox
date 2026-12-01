#!/bin/bash
# Diagnostic recon only: locate console, harness, trees. Read-only.
set +e
echo "=== host ==="; hostname; date -Is
echo "=== console file ==="
ls -la /tmp/e2e-ee1693-console.txt 2>&1
echo "=== worktrees ==="
ls -d ~/nf-build-ee1690/builds/demo159 ~/nf-consumer-ee1693/builds/demo160 ~/nf-repo 2>&1
echo "=== harness files in demo159 ==="
ls ~/nf-build-ee1690/builds/demo159/ 2>&1 | head -40
echo "=== grep harness for the failing strings ==="
grep -rn "guardian encounter again" ~/nf-build-ee1690/builds/demo159/ 2>/dev/null | head -20
grep -rn "re-entering the encounter raises the cap" ~/nf-build-ee1690/builds/demo159/ 2>/dev/null | head -20
echo "=== jenkins build dirs ==="
ls -d /var/lib/jenkins/jobs/nova-fox-e2e/builds/138 /var/lib/jenkins/jobs/nova-fox-e2e/builds/137 2>&1
ls ~/.jenkins/jobs/nova-fox-e2e/builds 2>&1 | tail -5
echo "=== DIAG1 DONE ==="
