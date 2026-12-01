#!/bin/bash
# Probe hub state for wiki SSO work: worktrees, branches, SSO mentions in engine source.
set -u
echo "== home worktrees =="
ls -d ~/phext-lattice* 2>/dev/null
echo "== git worktrees in reader tree =="
cd ~/phext-lattice-reader 2>/dev/null && git worktree list && git log --oneline -3 && git status --short | head -5
echo "== source files =="
ls ~/phext-lattice-reader/src/bin/ 2>/dev/null
echo "== sso mentions in phext_edit.rs (count) =="
grep -c -i "sso" ~/phext-lattice-reader/src/bin/phext_edit.rs 2>/dev/null
echo "== auth route mentions =="
grep -n "api/auth" ~/phext-lattice-reader/src/bin/phext_edit.rs 2>/dev/null | head -40
