#!/bin/bash
# Runs ON awsbox: sync the wiki's PHEXT_SSO_SECRET from the provider's live
# process env. The value is never printed; only digests are shown.
set -eu
WIKI_ENV=/home/wbic16/nova-fox-wiki/oauth.env
PROVPID=$(systemctl show -p MainPID --value phext-edit.service)
SECRET=$(tr '\0' '\n' < /proc/$PROVPID/environ | sed -n 's/^PHEXT_SSO_SECRET=//p' | head -1)
[ -n "$SECRET" ] || { echo "FAIL: provider secret not found"; exit 1; }
echo "provider secret len=${#SECRET}"
cp -a "$WIKI_ENV" "$WIKI_ENV.bak-pre-sso-sync"
echo "backup: $WIKI_ENV.bak-pre-sso-sync"
# Replace only the PHEXT_SSO_SECRET line; every other line byte-identical.
python3 - "$WIKI_ENV" "$SECRET" <<'PYEOF'
import sys
path, secret = sys.argv[1], sys.argv[2]
lines = open(path).read().splitlines(keepends=True)
out, hit = [], False
for ln in lines:
    if ln.startswith("PHEXT_SSO_SECRET="):
        out.append("PHEXT_SSO_SECRET=" + secret + "\n"); hit = True
    else:
        out.append(ln)
if not hit:
    out.append("PHEXT_SSO_SECRET=" + secret + "\n")
open(path, "w").write("".join(out))
print("oauth.env updated, PHEXT_SSO_SECRET line replaced:", hit)
PYEOF
chmod 600 "$WIKI_ENV"
unset SECRET
echo "== digests after edit (file) =="
V=$(sed -n 's/^PHEXT_SSO_SECRET=//p' "$WIKI_ENV" | head -1)
echo "wiki file secret len=${#V}"
printf '%s' "$V" | sha256sum | cut -c1-16 | sed 's/^/wiki file sha256[:16]=/'
tr '\0' '\n' < /proc/$PROVPID/environ | sed -n 's/^PHEXT_SSO_SECRET=//p' | head -1 | tr -d '\n' | sha256sum | cut -c1-16 | sed 's/^/provider sha256[:16]=/'
echo "== other wiki env lines untouched =="
grep -c "^" "$WIKI_ENV"
grep "^PHEXT_" "$WIKI_ENV" | cut -d= -f1 | sort
echo "== restart wiki service =="
systemctl --user restart nova-fox-wiki
sleep 2
systemctl --user is-active nova-fox-wiki
NPID=$(systemctl --user show -p MainPID --value nova-fox-wiki)
tr '\0' '\n' < /proc/$NPID/environ | sed -n 's/^PHEXT_SSO_SECRET=//p' | head -1 | tr -d '\n' | sha256sum | cut -c1-16 | sed 's/^/wiki live-process sha256[:16]=/'
