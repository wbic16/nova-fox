#!/bin/sh
set -u
cd "$HOME/nf-repo" || exit 1
echo "TOPLEVEL_MD:"; ls -1 ./*.md 2>/dev/null
echo "MR_ENTRY_PRESENT:"; if [ -f MR-ENTRY.md ]; then echo yes; wc -c MR-ENTRY.md; head -n 40 MR-ENTRY.md; else echo no; fi
echo "AUDIT_PRESENT_NFREPO:"; if [ -f AUDIT.md ]; then echo yes; else echo no; fi
echo "DEMO97_PRESENT:"; ls -d builds/demo97 2>/dev/null || echo absent
echo "DEMO98_PRESENT:"; ls -d builds/demo98 2>/dev/null || echo absent
echo "DEMO99_PRESENT:"; ls -d builds/demo99 2>/dev/null || echo absent
echo "DEMO100_PRESENT:"; ls -d builds/demo100 2>/dev/null || echo absent
