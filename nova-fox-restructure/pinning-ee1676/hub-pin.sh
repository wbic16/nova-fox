#!/bin/bash
set +e
echo "=== PIN EE1659 EXTRACT+VERIFY+INSTALL START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
STAMP=2bbf88d1423f593cc36a27bcb2af17cf9e0e43e2
SCRATCH=/tmp/pin1659-extract
rm -rf "$SCRATCH"; mkdir -p "$SCRATCH/assets"
cd ~/nf-repo || exit 1
echo "stamp_subject=$(git log -1 --format=%s $STAMP)"
echo "stamp_parent=$(git rev-parse $STAMP^)"
# Extract loaders from the stamp commit object store (never a checkout)
git show $STAMP:builds/demo154/index.html > "$SCRATCH/full.html"; echo "gitshow_full_exit=$?"
git show $STAMP:builds/demo154/lite.html > "$SCRATCH/lite.html"; echo "gitshow_lite_exit=$?"
git show $STAMP:builds/demo154/assets/cover.jpg > "$SCRATCH/assets/cover.jpg"; echo "gitshow_cover_exit=$?"
# Packaged assets/1659 are snapshot-discipline files (never committed): source = ship worktree disk at the stamp commit, hash-verified below against the ship record
echo "ship_wt_head=$(git -C ~/nf-ship-ee1659 rev-parse HEAD)"
echo "ship_wt_dirty=$(git -C ~/nf-ship-ee1659 status --porcelain | grep -v '^??' | wc -l)"
cp -a ~/nf-ship-ee1659/builds/demo154/assets/1659 "$SCRATCH/assets/1659"; echo "cp_assets_exit=$?"
echo "shipwt_full_sha=$(sha256sum ~/nf-ship-ee1659/builds/demo154/index.html | cut -d' ' -f1)"
echo "shipwt_lite_sha=$(sha256sum ~/nf-ship-ee1659/builds/demo154/lite.html | cut -d' ' -f1)"
echo "shipwt_cover_sha=$(sha256sum ~/nf-ship-ee1659/builds/demo154/assets/cover.jpg | cut -d' ' -f1)"
python3 - "$SCRATCH" <<'PY'
import hashlib, json, os, re, sys
S = sys.argv[1]
def sha(p):
    h = hashlib.sha256()
    with open(p,'rb') as f:
        for c in iter(lambda: f.read(1<<20), b''): h.update(c)
    return h.hexdigest()
full = os.path.join(S,'full.html'); lite = os.path.join(S,'lite.html')
res = {}
res['fullSha256'] = sha(full); res['fullBytes'] = os.path.getsize(full)
res['liteSha256'] = sha(lite); res['liteBytes'] = os.path.getsize(lite)
for label, p in (('full',full),('lite',lite)):
    t = open(p, encoding='utf-8', errors='replace').read()
    res[label+'_token_count'] = t.count('NF_SHIP_EE:1659')
    m = re.search(r'LOADER = (\{[^}]*\})', t)
    res[label+'_loader_found'] = bool(m)
    if m:
        L = json.loads(m.group(1))
        res[label+'_loader'] = L
phext = os.path.join(S,'assets','1659','nova-fox.phext')
gz = os.path.join(S,'assets','1659','nova-fox.phext.gz')
man = os.path.join(S,'assets','1659','manifest.json')
cov = os.path.join(S,'assets','cover.jpg')
res['phextSha256'] = sha(phext); res['phextBytes'] = os.path.getsize(phext)
res['phextGzSha256'] = sha(gz); res['phextGzBytes'] = os.path.getsize(gz)
res['assetsManifestSha256'] = sha(man)
res['coverSha256'] = sha(cov)
res['assetsFileCount'] = sum(len(f) for _,_,f in os.walk(os.path.join(S,'assets','1659')))
print(json.dumps(res, indent=1))
checks = []
def chk(name, ok): checks.append((name, bool(ok))); print(f"CHECK {name}: {'PASS' if ok else 'FAIL'}")
chk('full_sha_eq_ship_record_060ae645', res['fullSha256']=='060ae6457a9946373716922d67fc4a188ca0c9918d9db20a0ca86c57bda2f1d1')
chk('lite_sha_eq_ship_record_34e95763', res['liteSha256']=='34e9576361fd14ffef026bde2640f8a0a37ce3416ad9a0007b0acd58f840c765')
chk('full_token_exactly_1', res['full_token_count']==1)
chk('lite_token_exactly_1', res['lite_token_count']==1)
for label in ('full','lite'):
    L = res.get(label+'_loader') or {}
    chk(label+'_loader_ee_1659', L.get('ee')=='1659')
    chk(label+'_loader_phextSha_eq_actual', L.get('phextSha256')==res['phextSha256'])
    chk(label+'_loader_phextBytes_eq_actual', L.get('phextBytes')==res['phextBytes'])
    chk(label+'_loader_packageBytes_eq_gz', L.get('packageBytes')==res['phextGzBytes'])
    chk(label+'_loader_packageUrl', L.get('packageUrl')=='assets/1659/nova-fox.phext.gz')
chk('phext_sha_eq_ship_record_8f090e12', res['phextSha256']=='8f090e1255c6c27494f3260075f9a15772e1d2a250c6af822d9a81db3c6cdb11')
chk('gz_sha_eq_ship_record_18991010', res['phextGzSha256']=='18991010f59c5b62dad46f4e49a53ca9f14bb1820aaf06fd8d14872ad799a022')
chk('manifest_sha_eq_ship_record_51301f2f', res['assetsManifestSha256']=='51301f2f8756b8d290009b168241f59b99a4272f4b2a23f23b224d596dd70eba')
chk('cover_sha_eq_ship_record_4509036b', res['coverSha256']=='4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb')
chk('assets_file_count_56', res['assetsFileCount']==56)
bad = [n for n,ok in checks if not ok]
print('VERIFY_VERDICT: ' + ('ALL_PASS' if not bad else 'FAIL:'+','.join(bad)))
with open('/tmp/pin1659-verify.json','w') as f: json.dump(res,f)
sys.exit(0 if not bad else 3)
PY
VEXIT=$?
echo "verify_exit=$VEXIT"
if [ "$VEXIT" != "0" ]; then echo "ABORT: verification failed, NOT installing"; echo "=== PIN ABORTED ==="; exit 3; fi
# Build slot form: index = lite + fullUrl slot patch (exactly the staged-slot patch)
python3 - "$SCRATCH" <<'PY'
import sys
S = sys.argv[1]
t = open(S+'/lite.html', encoding='utf-8').read()
old = '"fullUrl": "index.html"'
print('fullUrl_index_occurrences_before:', t.count(old))
assert t.count(old) == 1
t2 = t.replace(old, '"fullUrl": "nova-fox-full.html"')
assert t2.count('"fullUrl": "nova-fox-full.html"') == 1
assert t2.count('NF_SHIP_EE:1659') == 1
open(S+'/slot-index.html','w', encoding='utf-8').write(t2)
import hashlib
print('slotIndexSha256:', hashlib.sha256(t2.encode()).hexdigest())
PY
PEXIT=$?
echo "patch_exit=$PEXIT"
if [ "$PEXIT" != "0" ]; then echo "ABORT: slot patch failed"; exit 4; fi
SLOT_SHA=$(python3 -c "import hashlib; print(hashlib.sha256(open('/tmp/pin1659-extract/slot-index.html','rb').read()).hexdigest())")
echo "slot_index_sha=$SLOT_SHA"
# Install
if [ -e ~/nf-variants/1659 ]; then echo "ABORT: ~/nf-variants/1659 already exists"; exit 5; fi
mkdir -p ~/nf-variants/1659/assets
cp "$SCRATCH/slot-index.html" ~/nf-variants/1659/index.html
cp "$SCRATCH/full.html" ~/nf-variants/1659/nova-fox-full.html
cp -a "$SCRATCH/assets/1659" ~/nf-variants/1659/assets/1659
cp "$SCRATCH/assets/cover.jpg" ~/nf-variants/1659/assets/cover.jpg
echo "install_exit=$?"
# Re-verify installed slot
echo "--- installed slot verify ---"
sha256sum ~/nf-variants/1659/index.html ~/nf-variants/1659/nova-fox-full.html ~/nf-variants/1659/assets/1659/nova-fox.phext ~/nf-variants/1659/assets/1659/nova-fox.phext.gz ~/nf-variants/1659/assets/1659/manifest.json ~/nf-variants/1659/assets/cover.jpg
grep -o "NF_SHIP_EE:[0-9]*" ~/nf-variants/1659/index.html ~/nf-variants/1659/nova-fox-full.html | sort | uniq -c
grep -o '"fullUrl": "[^"]*"' ~/nf-variants/1659/index.html | head -1
echo "installed_assets_count=$(find ~/nf-variants/1659/assets/1659 -type f | wc -l)"
echo "SLOT_SHA_FOR_MANIFEST=$SLOT_SHA"
echo "=== PIN INSTALL DONE (manifest next) ==="
