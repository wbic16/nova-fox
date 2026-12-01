#!/bin/bash
set -u
echo "=== HOST ==="; hostname; date -u
echo "=== console file ==="; ls -l /tmp/nf1352-54-console.txt 2>&1; wc -l /tmp/nf1352-54-console.txt 2>&1
echo "=== jenkins locations ==="; ls -d ~/jenkins* /var/lib/jenkins/jobs/nova-fox-e2e/builds/54 2>&1 | head -20; find / -maxdepth 6 -path "*nova-fox-e2e/builds/54*" -name "log" 2>/dev/null | head
echo "=== repos ==="; ls -d ~/nf-repo ~/nf-consumer-ee1352 2>&1; git -C ~/nf-repo log --oneline -15 2>&1 | head -20; git -C ~/nf-repo status 2>&1 | head
echo "=== worktrees ==="; git -C ~/nf-repo worktree list 2>&1
echo "=== demo73 ==="; ls ~/nf-repo/builds/demo73 2>&1 | head -40
