#!/bin/sh
set -u
cd "$HOME/nf-repo" || exit 1
echo "TOPLEVEL_MD:"; ls -1 ./*.md 2>/dev/null
echo "MR_ENTRY_PRESENT:"; if [ -f MR-ENTRY.md ]; then echo yes; wc -c MR-ENTRY.md; head -n 5 MR-ENTRY.md; else echo no; fi
echo "AUDIT_PRESENT_NFREPO:"; if [ -f AUDIT.md ]; then echo yes; wc -c AUDIT.md; else echo no; fi
echo "AUDIT_ANYWHERE_TOP:"; ls -1 AUDIT* 2>/dev/null || echo none
echo "DEMO98_PRESENT:"; ls -d builds/demo98 2>/dev/null || echo absent
echo "DEMO99_PRESENT:"; ls -d builds/demo99 2>/dev/null || echo absent
echo "DEMO100_PRESENT:"; ls -d builds/demo100 2>/dev/null || echo absent
echo "DEMO99_INDEX:"
if [ -f builds/demo99/index.html ]; then
  echo "sha256=$(sha256sum builds/demo99/index.html | cut -d' ' -f1)"
  echo "bytes=$(wc -c < builds/demo99/index.html)"
  echo "NF_SHIP_EE_all_count=$(grep -o 'NF_SHIP_EE' builds/demo99/index.html | wc -l)"
  echo "NF_SHIP_EE_valued_count=$(grep -o 'NF_SHIP_EE:[0-9]*' builds/demo99/index.html | wc -l)"
  echo "NF_SHIP_EE_valued_values:"; grep -o 'NF_SHIP_EE:[0-9]*' builds/demo99/index.html || true
  echo "NF_SHIP_EE_1532_count=$(grep -o 'NF_SHIP_EE:1532' builds/demo99/index.html | wc -l)"
else echo absent; fi
echo "DEMO99_AUDIT_REGROUND:"
grep -l "AUDIT" builds/demo99/*.html builds/demo99/*.js builds/demo99/*.md 2>/dev/null || echo "no AUDIT mention in demo99 top files"
ls builds/demo99/ 2>/dev/null | head -50
