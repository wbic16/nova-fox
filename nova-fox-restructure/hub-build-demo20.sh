#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== HOST ==="; hostname; pwd; ls builds/
echo "=== CHROMIUM CANDIDATES ==="
ls -d /home/wbic16/.cache/ms-playwright/chromium-*/ 2>/dev/null
find /home/wbic16/.cache/ms-playwright -maxdepth 3 -name chrome -type f 2>/dev/null
find /home/wbic16/.cache/ms-playwright -maxdepth 4 -name headless_shell -type f 2>/dev/null
echo "=== NODE ==="; node --version; python3 --version
echo "=== GIT STATUS ==="
git -C /home/wbic16/nf-repo status --porcelain | head -n 100
git -C /home/wbic16/nf-repo branch --show-current
git -C /home/wbic16/nf-repo ls-files builds/demo14 | head -n 50
echo "ls-files demo14 count:"; git -C /home/wbic16/nf-repo ls-files builds/demo14 | wc -l
echo "check-ignore demo20:"; git -C /home/wbic16/nf-repo check-ignore -v builds/demo20/index.html || echo "not ignored"
cat /home/wbic16/nf-repo/.gitignore 2>/dev/null | head -n 100

if [ -e builds/demo20 ]; then echo "ERROR demo20 already exists"; exit 3; fi
cp -a builds/demo14 builds/demo20
echo "=== COPY VERIFY ==="
sha256sum builds/demo14/index.html builds/demo20/index.html builds/demo14/test3.mjs builds/demo20/test3.mjs builds/demo14/cdp_test3.mjs builds/demo20/cdp_test3.mjs
ls -l builds/demo20/index.html
grep -c "NF_SHIP_EE:950" builds/demo20/index.html || true
grep -n "NF_SHIP_EE" builds/demo20/index.html | head

echo "=== EDIT HARNESS ==="
python3 - << 'PYEOF'
import pathlib
p = pathlib.Path("/home/wbic16/nf-repo/builds/demo20/cdp_test3.mjs")
s = p.read_text()

def rep(old, new):
    global s
    assert old in s, f"NOT FOUND: {old[:120]}"
    assert s.count(old)==1, f"COUNT {s.count(old)} for {old[:120]}"
    s = s.replace(old, new)

rep(
'import { mkdtempSync, readFileSync } from "node:fs";',
'import { existsSync, mkdtempSync, readFileSync } from "node:fs";'
)
rep(
'import { join } from "node:path";',
'import { dirname, join } from "node:path";\nimport { fileURLToPath, pathToFileURL } from "node:url";'
)
rep(
'const CHROME = "/opt/meta-chromium/chrome";',
'const CHROME = process.env.NF_CHROME || "/opt/meta-chromium/chrome";'
)
# PORT line is long with comment; replace the const PORT prefix
rep(
'const PORT = 9353;',
'const PORT = Number(process.env.NF_PORT || 9361);'
)
rep(
'const URL = "file:///home/hatch/workspace/nova-fox/demo14/index.html";',
'const URL = process.env.NF_URL || pathToFileURL(join(dirname(fileURLToPath(import.meta.url)), "index.html")).href;'
)
rep(
'''const POLICY =
  "/var/lib/hatch-browser/rootfs-base/usr/share/hatch/chromium/webgl-allowed-domains.txt";
const policySha = createHash("sha256").update(readFileSync(POLICY)).digest("hex");
const chrome = spawn(CHROME, [
  "--headless=new", "--no-sandbox", "--disable-dev-shm-usage",
  "--enable-unsafe-swiftshader", "--use-angle=swiftshader",
  "--autoplay-policy=no-user-gesture-required",
  `--hatch-webgl-allowed-domains-file=${POLICY}`,
  `--hatch-webgl-allowed-domains-sha256=${policySha}`,
  `--remote-debugging-port=${PORT}`, `--user-data-dir=${profile}`,
  "about:blank",
], { stdio: ["ignore", "ignore", "pipe"] });''',
'''const POLICY = process.env.NF_POLICY ||
  "/var/lib/hatch-browser/rootfs-base/usr/share/hatch/chromium/webgl-allowed-domains.txt";
const policyExists = existsSync(POLICY);
const policySha = policyExists
  ? createHash("sha256").update(readFileSync(POLICY)).digest("hex")
  : null;
const chromeArgs = [
  "--headless=new", "--no-sandbox", "--disable-dev-shm-usage",
  "--enable-unsafe-swiftshader", "--use-angle=swiftshader",
  "--autoplay-policy=no-user-gesture-required",
];
if (policyExists) {
  chromeArgs.push(
    `--hatch-webgl-allowed-domains-file=${POLICY}`,
    `--hatch-webgl-allowed-domains-sha256=${policySha}`,
  );
}
chromeArgs.push(
  `--remote-debugging-port=${PORT}`, `--user-data-dir=${profile}`,
  "about:blank",
);
const chrome = spawn(CHROME, chromeArgs,
  { stdio: ["ignore", "ignore", "pipe"] });'''
)
p.write_text(s)
print("edit ok")
PYEOF
echo "edit exit: $?"
echo "=== DIFF vs demo14 (cdp only) ==="
diff -u builds/demo14/cdp_test3.mjs builds/demo20/cdp_test3.mjs || true
echo "=== OTHER FILES UNCHANGED CHECK ==="
sha256sum builds/demo14/index.html builds/demo20/index.html builds/demo14/test3.mjs builds/demo20/test3.mjs
diff -q builds/demo14/test3.mjs builds/demo20/test3.mjs && echo "test3 identical"
diff -q builds/demo14/index.html builds/demo20/index.html && echo "index identical"

echo "=== NODE CHECK ==="
cd /home/wbic16/nf-repo/builds/demo20 && node --check cdp_test3.mjs; echo "node-check exit: $?"
echo "=== UNIT ==="
node test3.mjs > /tmp/demo20-unit.log 2>&1; echo "unit exit: $?"; tail -n 30 /tmp/demo20-unit.log; grep -E "passed|failed" /tmp/demo20-unit.log | tail -n 20

echo "=== BUILD CHECK ==="
python3 build3.py > /tmp/demo20-build.log 2>&1; echo "build exit: $?"; tail -n 30 /tmp/demo20-build.log
sha256sum index.html; ls -l index.html; grep -c "NF_SHIP_EE:950" index.html; grep -n "NF_SHIP_EE" index.html | head
# After build, verify still identical to demo14 (build should be deterministic / no-op if already built)
sha256sum /home/wbic16/nf-repo/builds/demo14/index.html index.html

echo "=== E2E ==="
CHROME_BIN=$(find /home/wbic16/.cache/ms-playwright -maxdepth 4 -name chrome -type f 2>/dev/null | sort | tail -n 1)
if [ -z "$CHROME_BIN" ]; then CHROME_BIN=$(find /home/wbic16/.cache/ms-playwright -name chrome -type f 2>/dev/null | head -n 1); fi
echo "CHROME_BIN=$CHROME_BIN"
ls -l "$CHROME_BIN" 2>/dev/null || true
"$CHROME_BIN" --version 2>&1 | head || true
NF_CHROME="$CHROME_BIN" timeout 600 node cdp_test3.mjs > /tmp/demo20-e2e.log 2>&1; echo "e2e exit: $?"
echo "--- e2e tail ---"; tail -n 80 /tmp/demo20-e2e.log
echo "--- e2e FAIL lines ---"; grep -n "^FAIL" /tmp/demo20-e2e.log || echo "no FAIL lines"
echo "--- e2e counts ---"; grep -c "^  ok" /tmp/demo20-e2e.log || true; grep -c "^FAIL" /tmp/demo20-e2e.log || true
wc -l /tmp/demo20-e2e.log /tmp/demo20-unit.log
echo "=== DONE ==="
