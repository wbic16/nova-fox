# Fix — Nova Fox EE 1361 live loading failure (EE 1363)

Fix leg, acting on DIAGNOSIS.md's verdict: the only defective layer
was install.sh on awsbox (~/fox-phext-launch/install.sh). Evidence:
recon.out, apply.out in this directory; install.sh.orig /
install.sh.new / install.sh.diff alongside.
**install.sh was NOT run. The webroot was NOT written to** (read-only
stat/sha256 evidence before and after, §4).

## 1. install.sh fixed in place (awsbox)

- Backup: ~/fox-phext-launch/install.sh.bak-ee1363, sha256
  38235f8277b69b58f9e9a4cde8fcb6a7e96d705d96f77f7cd2930cab823b36c6
  (= the pre-fix install.sh, 4,454 B).
- New install.sh: sha256
  **7879bce760763dda9ba423a56d9f2efc08e64f52ce339217948d4205d012b742**,
  6,756 B, wbic16:wbic16 775 (same owner/perms as before), `bash -n`
  clean. Structure, variables (SITE/WEBROOT/PUBIP/LAUNCH/PHEXT_VHOST),
  sudo discipline, DNS/nginx/certbot/phext.tech sections, and the
  existing smoke checks are unchanged.

### Changes (diff summary vs the backup; full diff in install.sh.diff)

- Header comment for step 1 updated: it now installs the complete
  staged build, not index.html alone.
- §1 (Webroot + game) extended:
  - Precondition checks added: `site/nova-fox-full.html` exists and
    `site/assets/` is a directory (die otherwise), alongside the
    existing index.html check.
  - `sudo cp "$LAUNCH/site/nova-fox-full.html" "$WEBROOT/nova-fox-full.html"`
  - `sudo mkdir -p "$WEBROOT/assets"` +
    `sudo cp -a "$LAUNCH/site/assets/." "$WEBROOT/assets/"` — the
    whole assets/ tree (assets/<EE>/ for every staged EE and
    assets/cover.jpg).
  - Ownership/permissions mirror the live webroot discipline,
    confirmed from the live files this tick (not assumed): webroot
    files www-data:www-data; top-level HTML 644 (index.html and
    nova-fox-full.html); the existing assets/1333/ tree sits at
    www-data:www-data with dirs 775 and files 664 — so the script
    now runs `find "$WEBROOT/assets" -type d -exec chmod 775` and
    `-type f -exec chmod 664` after the existing `chown -R
    www-data:www-data "$WEBROOT"`.
  - Install `say` lines now also report the full version's size and
    the installed assets file count.
- §4 (Smoke checks) extended — the existing /, version, board,
  insert, and game-login checks are kept verbatim, and the final
  PASS condition now also requires the two new checks:
  - PKG is parsed at runtime from the installed
    `$WEBROOT/index.html` (`"packageUrl": "..."` via sed) and COVER
    from the cover img tag (`<img id="nf-cover-poster" src="...">`).
    No EE is hardcoded; the checks track future builds. Empty parse
    = die with a clear message.
  - `curl https://$SITE/$PKG` must return HTTP 200, else
    `die "smoke: package fetch failed — … returned HTTP <code> (the
    Lite loader cannot load without it)"` (non-zero exit).
  - `curl https://$SITE/$COVER` must return HTTP 200, else die
    likewise.
  - Parsers exercised against the patched slot index.html this
    tick: PKG=`assets/1361/nova-fox.phext.gz`,
    COVER=`assets/cover.jpg` — correct.

### Full new install.sh content

(Verbatim copy kept at install.sh.new in this directory, sha256
7879bce760763dda9ba423a56d9f2efc08e64f52ce339217948d4205d012b742 —
identical to the file now installed on awsbox, verified by sha256
at upload and after install.)

```bash
#!/bin/bash
# Nova Phox launch for fox.phext.io + the phext.tech API locations.
#
# Run on awsbox as wbic16; the script sudo's the root steps (Will's
# password is asked once or twice). Follows the docs.phext.io
# launch pattern (~/docs-phext-launch/deploy.sh):
#
#   1. webroot /sites/web/fox.phext.io + the complete staged build
#      ($LAUNCH/site/: index.html, nova-fox-full.html, assets/ tree —
#      EE 1363 fix: the Lite loader fetches assets/<EE>/ and
#      assets/cover.jpg, so installing index.html alone 404s them)
#   2. HTTP bootstrap vhost -> certbot webroot -> HTTPS site vhost
#   3. phext.tech vhost patch: /api/v2/ and /api/game-login proxy
#      to the nova-phox gateway (127.0.0.1:18942, a user service
#      that is already running — see ~/nova-phox/)
#   4. nginx -t gates every reload; the patch rolls back on failure
#   5. smoke checks at the end
#
# Exit: 0 ok · 3 fox.phext.io DNS does not resolve to this box ·
#       1 other failure
set -u

SITE=fox.phext.io
WEBROOT=/sites/web/fox.phext.io
PUBIP=44.248.235.76
LAUNCH="$HOME/fox-phext-launch"
PHEXT_VHOST=/etc/nginx/sites-available/phext.tech

say() { echo "[fox] $*"; }
die() { echo "[fox] FATAL: $*" >&2; exit 1; }

# --- 0. DNS sanity: never ask certbot for a name that isn't us.
RESOLVED=$(getent hosts "$SITE" | awk '{print $1}' | head -1)
say "DNS: $SITE -> ${RESOLVED:-<none>} (this box: $PUBIP)"
if [ "$RESOLVED" != "$PUBIP" ]; then
  echo "[fox] FATAL: $SITE does not resolve to this box yet." >&2
  exit 3
fi

# --- 1. Webroot + game (complete staged build: loader, full version,
#         and the whole assets/ tree the loader fetches at startup).
sudo mkdir -p "$WEBROOT/.well-known/acme-challenge"
[ -f "$LAUNCH/site/index.html" ] || die "missing $LAUNCH/site/index.html"
[ -f "$LAUNCH/site/nova-fox-full.html" ] || die "missing $LAUNCH/site/nova-fox-full.html"
[ -d "$LAUNCH/site/assets" ] || die "missing $LAUNCH/site/assets/"
sudo cp "$LAUNCH/site/index.html" "$WEBROOT/index.html"
sudo cp "$LAUNCH/site/nova-fox-full.html" "$WEBROOT/nova-fox-full.html"
sudo mkdir -p "$WEBROOT/assets"
sudo cp -a "$LAUNCH/site/assets/." "$WEBROOT/assets/"
sudo chown -R www-data:www-data "$WEBROOT"
sudo chmod 755 "$WEBROOT" "$WEBROOT/.well-known" "$WEBROOT/.well-known/acme-challenge"
sudo chmod 644 "$WEBROOT/index.html" "$WEBROOT/nova-fox-full.html"
# Mirror the established webroot assets discipline (www-data, dirs
# 775, files 664 — as the manually installed assets/1333/ tree sits).
sudo find "$WEBROOT/assets" -type d -exec chmod 775 {} +
sudo find "$WEBROOT/assets" -type f -exec chmod 664 {} +
say "game installed at $WEBROOT/index.html ($(stat -c%s "$WEBROOT/index.html") bytes)"
say "full version installed at $WEBROOT/nova-fox-full.html ($(stat -c%s "$WEBROOT/nova-fox-full.html") bytes)"
say "assets installed under $WEBROOT/assets/ ($(sudo find "$WEBROOT/assets" -type f | wc -l) files)"

# --- 2. Bootstrap vhost, then the certificate, then the real site.
sudo cp "$LAUNCH/nginx/fox.phext.io.bootstrap" /etc/nginx/sites-available/fox.phext.io
sudo ln -sf /etc/nginx/sites-available/fox.phext.io /etc/nginx/sites-enabled/fox.phext.io
sudo nginx -t || die "nginx -t failed on the bootstrap vhost"
sudo systemctl reload nginx
say "bootstrap vhost live; requesting certificate"
sudo certbot certonly --webroot -w "$WEBROOT" -d "$SITE" \
  --non-interactive --agree-tos --register-unsafely-without-email \
  || die "certbot failed for $SITE"
sudo cp "$LAUNCH/nginx/fox.phext.io.site" /etc/nginx/sites-available/fox.phext.io
sudo nginx -t || die "nginx -t failed on the HTTPS vhost"
sudo systemctl reload nginx
say "HTTPS vhost live for $SITE"

# --- 3. phext.tech: the Nova Phox API locations.
BACKUPS=$(ls "$PHEXT_VHOST".bak-nova-phox-* 2>/dev/null | wc -l)
sudo python3 "$LAUNCH/patch-phext-tech.py" || die "phext.tech patch failed"
if ! sudo nginx -t; then
  NEWEST=$(ls -t "$PHEXT_VHOST".bak-nova-phox-* 2>/dev/null | head -1)
  COUNT=$(ls "$PHEXT_VHOST".bak-nova-phox-* 2>/dev/null | wc -l)
  if [ -n "$NEWEST" ] && [ "$COUNT" -gt "$BACKUPS" ]; then
    sudo cp "$NEWEST" "$PHEXT_VHOST"
    sudo nginx -t && say "phext.tech rolled back to $NEWEST"
  fi
  die "nginx -t failed after the phext.tech patch — rolled back"
fi
sudo systemctl reload nginx
say "phext.tech now proxies /api/v2/ and /api/game-login to the nova-phox gateway"

# --- 4. Smoke checks.
say "smoke checks:"
code=$(curl -s -o /tmp/fox-smoke.html -w '%{http_code}' --max-time 10 "https://$SITE/")
grep -qi "Nova" /tmp/fox-smoke.html && TITLE=ok || TITLE=MISSING
echo "  https://$SITE/            -> $code (title: $TITLE)"
ver=$(curl -s --max-time 10 https://phext.tech/api/v2/version)
echo "  https://phext.tech/api/v2/version -> $ver"
board=$(curl -s -o /dev/null -w '%{http_code}' --max-time 10 "https://phext.tech/api/v2/select?p=nova-phox-world&c=1.1.1/1.1.2/1.1.1")
echo "  board select             -> $board (want 200)"
ins=$(curl -s -o /dev/null -w '%{http_code}' --max-time 10 -X POST --data-binary 'smoke' "https://phext.tech/api/v2/insert?p=nova-phox-world&c=1.1.1/1.1.1/1.1.1")
echo "  insert without a token   -> $ins (want 401)"
login=$(curl -s -o /dev/null -w '%{http_code}' --max-time 10 "https://phext.tech/api/game-login?back=https://fox.phext.io/")
echo "  game-login (signed out)  -> $login (want 302 to phext.tech sign-in)"
# EE 1363 fix: the loader's startup fetches must also be live. Derive
# the package and cover paths from the installed index.html (its
# packageUrl value and cover img src) so these checks track future
# builds instead of hardcoding an EE.
PKG=$(sed -n 's/.*"packageUrl": "\([^"]*\)".*/\1/p' "$WEBROOT/index.html" | head -1)
COVER=$(sed -n 's/.*<img id="nf-cover-poster" src="\([^"]*\)".*/\1/p' "$WEBROOT/index.html" | head -1)
[ -n "$PKG" ] || die "smoke: could not parse packageUrl from $WEBROOT/index.html"
[ -n "$COVER" ] || die "smoke: could not parse cover img src from $WEBROOT/index.html"
pkgcode=$(curl -s -o /dev/null -w '%{http_code}' --max-time 30 "https://$SITE/$PKG")
echo "  https://$SITE/$PKG -> $pkgcode (want 200)"
[ "$pkgcode" = 200 ] || die "smoke: package fetch failed — https://$SITE/$PKG returned HTTP $pkgcode (the Lite loader cannot load without it)"
covercode=$(curl -s -o /dev/null -w '%{http_code}' --max-time 10 "https://$SITE/$COVER")
echo "  https://$SITE/$COVER -> $covercode (want 200)"
[ "$covercode" = 200 ] || die "smoke: cover fetch failed — https://$SITE/$COVER returned HTTP $covercode"
[ "$code" = 200 ] && [ "$ver" = "0.6.0" ] && [ "$board" = 200 ] && [ "$ins" = 401 ] && [ "$login" = 302 ] && [ "$pkgcode" = 200 ] && [ "$covercode" = 200 ] \
  && say "SMOKE PASS — Nova Phox is live at https://$SITE/" \
  || say "SMOKE: something above is off — read the lines before believing this"
```


## 2. fullUrl rename mismatch fixed at the staging layer (slot only)

Slot copy: ~/fox-phext-launch/site/index.html on awsbox. The hub
stamp tree and the repo were NOT touched.

- Byte shape confirmed before editing: the LOADER line (line 81)
  contains `"fullUrl": "index.html"` — occurrence count of the exact
  string `"fullUrl": "index.html"` = **1** (grep -c, EE 1363 recon).
  Proceeded per brief (exactly-once condition met).
- Change: that one value replaced —
  `"fullUrl": "index.html"` → `"fullUrl": "nova-fox-full.html"` —
  via a single targeted sed on the slot copy.
- After: `"fullUrl": "nova-fox-full.html"` count = 1,
  `"fullUrl": "index.html"` count = 0.
- sha256 before: 25f67c11701ea9d4a96aceaea64d16b1ccf03ef7169fd14be58d10257a3b5c76
- sha256 after:  **a5a884ee7776b65cf632af4b5a99d5515c7c3cbeaa78ceee181c4f48f1cf4150**
- Proof nothing else changed: diff of the patched slot copy against
  the hub stamp tree's lite.html (~/nf-ship-ee1360/builds/demo73)
  is exactly one line — line 81, the LOADER line, differing only in
  the fullUrl value (full diff in apply.out).

## 3. Slot re-verification (EE 1363, after the patch)

### 3a. Every relative URL the staged index.html references

Enumerated from the patched slot index.html (markup src/href plus
the LOADER config values it fetches/assigns at startup):

| Reference | Source in index.html | Slot path | Status |
|---|---|---|---|
| `assets/cover.jpg` | `<img id="nf-cover-poster" src="assets/cover.jpg">` | site/assets/cover.jpg | PRESENT |
| `assets/1361/nova-fox.phext.gz` | LOADER `"packageUrl"` (fetched at startup) | site/assets/1361/nova-fox.phext.gz | PRESENT |
| `nova-fox-full.html` | LOADER `"fullUrl"` (assigned to the full-version link at startup, post-patch) | site/nova-fox-full.html | PRESENT |
| `index.html` | static `href="index.html"` (the full-version link's initial href, overwritten at runtime by fullUrl) | site/index.html (the loader itself) | PRESENT |
| `${blobUrl}` | two dynamic `src="${blobUrl}"` (runtime object URL for the decompressed package) | not a file path | N/A — runtime URL, no slot file expected |

No MISSING entries. Downstream of the package load, the game
fetches narration/music under assets/1361/ — the slot carries the
complete tree (53 files under assets/1361/, 428 files in the slot
total), and the fixed install.sh copies the whole assets/ tree.

### 3b. Per-file EE check — the slot is uniformly EE 1361

(Added per the parent's EE ~1364 evidence: the webroot's
nova-fox-full.html serves "Nova Fox (EE1333)" — sha256 19a75939…,
NF_SHIP_EE:1333 ×1, re-verified read-only this tick — while the
webroot's index.html is EE 1361. The live site is therefore MIXED
EE today, solely because install.sh never copied the full file;
the same defective layer (c) as the Lite package 404. The slot,
by contrast, is uniform:)

| Slot file | sha256 | EE evidence | EE |
|---|---|---|---|
| site/index.html | a5a884ee7776b65cf632af4b5a99d5515c7c3cbeaa78ceee181c4f48f1cf4150 (after the §2 patch; 25f67c11… before) | NF_SHIP_EE:1361 ×1; LOADER `"ee": "1361"` | 1361 |
| site/nova-fox-full.html | 1bafbd8b2fba09dfbd88d196980bfb33426e571895e94702384eea92d56b276a | NF_SHIP_EE:1361 ×1; title "Nova Fox (EE1361)" | 1361 |
| site/assets/1361/nova-fox.phext.gz | b983fa44c2514b27640f5e499587ab33e38a97344f3f7fb355d297855a351686 | under assets/1361/; LOADER packageBytes 450072 matches | 1361 |
| site/assets/1361/manifest.json | a559263c3db2778060c9a7a189e91b3f55cfd0ce79a53ff865916fc68674f12a | under assets/1361/ | 1361 |
| site/assets/cover.jpg | 4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb | EE-independent tracked repo file, carried by staging | — (no EE) |

### 3c. Hash comparison vs the hub stamp tree (EE 1360 record)

| File | Slot | Hub stamp tree (EE 1360) | Match |
|---|---|---|---|
| index.html / lite.html | a5a884ee… (patched) | 25f67c11… | DIFFERS — by exactly the §2 fullUrl string, proven by the single-line diff |
| nova-fox-full.html | 1bafbd8b… | 1bafbd8b… | MATCH |
| assets/1361/nova-fox.phext.gz | b983fa44… | b983fa44… | MATCH |
| assets/1361/manifest.json | a559263c… | a559263c… | MATCH |
| assets/cover.jpg | 4509036b… | 4509036b… | MATCH |

## 4. Webroot untouched; install.sh not run

Read-only evidence captured immediately before and after the fix
(apply.out): webroot index.html sha256 25f67c11… in both readings;
webroot assets/ still lists only 1037, 1198, 1207, 1319, 1333 (no
1361, no cover.jpg); webroot nova-fox-full.html still the EE 1333
file (19a75939…). Nothing was copied into /sites/web/fox.phext.io/
and install.sh was never executed — running it is Will's step.
Once Will runs the fixed install.sh, the whole slot lands at one
EE (1361) and its smoke checks will fail loudly unless the package
and cover URLs return HTTP 200 live.

Evidence files in this directory: recon.out, apply.out, ee.out,
install.sh.orig, install.sh.new, install.sh.diff, aws-*/hub-*/run-*
scripts.
