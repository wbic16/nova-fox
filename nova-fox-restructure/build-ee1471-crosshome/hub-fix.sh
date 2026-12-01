#!/bin/bash
set +e
cd ~/nf-repo/builds/demo93 || exit 9
python3 - <<'PY'
import pathlib
p = pathlib.Path("cdp_test3.mjs")
t = p.read_text()
def rep(old, new, cnt=1):
    global t
    assert t.count(old)==cnt, f"count {t.count(old)} for: {old[:120]}"
    t = t.replace(old, new)

rep("""  for (let attempt = 1; attempt <= 3; attempt++) {""",
"""  // EE 1471 fix (EE 1470 design, probe-confirmed by Jenkins #90):
  // call sites inside the console section run with the in-game
  // console OPEN, and its capture-phase handlers swallow every CDP
  // key event (no tune, no walk) for as long as it stays open. Run
  // the crossing with the console closed, through the console's own
  // exported handle, and re-open it on the way out if it was open on
  // entry, so later console legs are unaffected. The console's
  // capture behavior itself is untouched.
  const consoleWasOpen = await evalJs("NOVA_FOX3.nfConsole.isOpen()");
  if (consoleWasOpen) {
    await evalJs("NOVA_FOX3.nfConsole.close()");
    await sleep(200);
    console.log("  .. crossHomeToNova: console was open on entry - closed for the crossing, re-opens on return");
  }
  try {
  for (let attempt = 1; attempt <= 3; attempt++) {""")

rep("""    if (crossed) return true;
    console.log(`  .. crossHomeToNova attempt ${attempt} failed; retrying`);
  }
  return false;
}""",
"""    if (crossed) return true;
    console.log(`  .. crossHomeToNova attempt ${attempt} failed; retrying`);
  }
  return false;
  } finally {
    if (consoleWasOpen && !(await evalJs("NOVA_FOX3.nfConsole.isOpen()"))) {
      await evalJs("NOVA_FOX3.nfConsole.open()");
      await sleep(200);
      console.log("  .. crossHomeToNova: console re-opened on return (it was open on entry)");
    }
  }
}""")

p.write_text(t)
print("fix edits ok")
PY
echo "py_exit=$?"
node --check cdp_test3.mjs && echo "check_cdp=OK"
cd ~/nf-repo
echo "=== diff demo92 vs demo93 cdp ==="
diff builds/demo92/cdp_test3.mjs builds/demo93/cdp_test3.mjs
echo "=== other files differ? ==="
diff -rq builds/demo92 builds/demo93; echo "rq_exit=$?"
echo "=== unit demo93 (fix) ==="
cd builds/demo93
node test3.mjs > /tmp/nf1471-unit-fix.txt 2>&1; echo "unit_exit=$?"
grep -E "passed, .* failed" /tmp/nf1471-unit-fix.txt | tail -3
echo "index_sha=$(sha256sum index.html | cut -d' ' -f1) stamp_count=$(grep -o 'NF_SHIP_EE:' index.html | wc -l) stamp=$(grep -o 'NF_SHIP_EE:[0-9]*' index.html)"
