#!/bin/sh
set -u
cd "$HOME/nf-repo" || exit 1
echo "TOPLEVEL_MD:"; ls -1 ./*.md 2>/dev/null
echo "MR_ENTRY_PRESENT:"; if [ -f MR-ENTRY.md ]; then echo yes; wc -c MR-ENTRY.md; head -n 40 MR-ENTRY.md; else echo no; fi
echo "AUDIT_PRESENT_NFREPO:"; if [ -f AUDIT.md ]; then echo yes; else echo no; fi
echo "CONSOLES_TMP:"; ls -l /tmp/e2e*-console.txt 2>/dev/null || echo none
for n in 101 102; do f=/tmp/e2e${n}-console.txt; if [ -f "$f" ]; then echo "console$n lines=$(wc -l < $f) md5=$(md5sum $f | cut -d' ' -f1)"; echo "console$n crossed_false=$(grep -c 'crossed=false' $f || true)"; echo "console$n foxvision=$(grep -ci 'fox vision' $f || true)"; echo "console$n riftslope=$(grep -ci 'rift-slope' $f || true)"; grep -i "FAIL" "$f" | head -10; fi; done
echo "DEMO97_PRESENT:"; ls -d builds/demo97 2>/dev/null || echo absent
echo "DEMO98_PRESENT:"; ls -d builds/demo98 2>/dev/null || echo absent
echo "DEMO99_PRESENT:"; ls -d builds/demo99 2>/dev/null || echo absent
