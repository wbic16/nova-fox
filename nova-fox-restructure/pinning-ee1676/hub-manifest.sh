#!/bin/bash
set +e
echo "=== MANIFEST UPDATE EE1659 ==="
cp ~/nf-variants/manifest.json /tmp/nf-variants-manifest-before-1659.json; echo "backup_exit=$?"
python3 - <<'PY'
import json
p = '/home/wbic16/nf-variants/manifest.json'
m = json.load(open(p))
print('pins_before:', len(m['pins']), 'ees:', [x['ee'] for x in m['pins']])
assert not any(x['ee']=='1659' for x in m['pins'])
entry = {
  "ee": "1659",
  "name": "Every Realm Its Sun",
  "nameKind": "label",
  "delta": "Every realm gets its own sun and light, Delta Wood's river runs with water, the winds shift, the sand shows its grains \u2014 and earlier foxes wait in a drop-down.",
  "shipCommit": "2bbf88d",
  "tree": "demo154",
  "liteSha256": "34e9576361fd14ffef026bde2640f8a0a37ce3416ad9a0007b0acd58f840c765",
  "slotIndexSha256": "a4ff2a8cff01077c2c2d4028042226488d0e03b605059c69b8a19e0c14e51196",
  "fullSha256": "060ae6457a9946373716922d67fc4a188ca0c9918d9db20a0ca86c57bda2f1d1",
  "fullBytes": 6558643,
  "phextSha256": "8f090e1255c6c27494f3260075f9a15772e1d2a250c6af822d9a81db3c6cdb11",
  "phextGzSha256": "18991010f59c5b62dad46f4e49a53ca9f14bb1820aaf06fd8d14872ad799a022",
  "assetsManifestSha256": "51301f2f8756b8d290009b168241f59b99a4272f4b2a23f23b224d596dd70eba",
  "coverSha256": "4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb",
  "assetsFileCount": 56,
  "loadRoute": "variants/1659/index.html"
}
m['pins'].append(entry)
with open(p,'w') as f: json.dump(m, f, indent=1)
print('pins_after:', len(m['pins']))
print(json.dumps(entry, indent=1))
PY
echo "update_exit=$?"
python3 -c "import json; m=json.load(open('/home/wbic16/nf-variants/manifest.json')); print('parse_ok pins:', len(m['pins'])); print('last:', m['pins'][-1]['ee'], m['pins'][-1]['name'])"
echo "--- diff before/after (summary) ---"
diff /tmp/nf-variants-manifest-before-1659.json ~/nf-variants/manifest.json | head -40
echo "--- final listing ---"
ls -la ~/nf-variants/
du -sh ~/nf-variants/
find ~/nf-variants/1659 -type f | sort | head -8
echo "1659_file_count=$(find ~/nf-variants/1659 -type f | wc -l)"
echo "=== MANIFEST DONE ==="
