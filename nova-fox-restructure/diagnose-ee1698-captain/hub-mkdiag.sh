#!/bin/bash
set +e
SRC=~/nf-consumer-ee1693/builds/demo160
cd "$SRC" || { echo ABORT_NO_SRC; exit 1; }
cp cdp_test3.mjs diag-captain-reentry.mjs
python3 - <<'PYEOF'
import io
p = "diag-captain-reentry.mjs"
s = io.open(p, encoding="utf-8").read()

header = ("// DIAG VARIANT (EE 1698, diagnose-ee1698-captain): full cdp_test3.mjs suite,\n"
          "// unmodified except the re-entry wait ('guardian encounter again') is\n"
          "// instrumented with an in-page 250 ms sampler + rAF heartbeat installed\n"
          "// at the second meetShadow(); samples are dumped to the console as\n"
          "// DIAG-SAMPLE / DIAG-SUMMARY lines after the wait resolves. No game\n"
          "// code, no check, no timeout is changed.\n")
s = header + s

install = '''
  // DIAG EE1698: install rAF heartbeat + 250 ms sampler at re-entry meet time.
  await evalJs(`(() => {
    window.__rafN = 0;
    const rafTick = () => { window.__rafN++; requestAnimationFrame(rafTick); };
    requestAnimationFrame(rafTick);
    window.__diagSamples = [];
    window.__diagStop = false;
    window.__diagT0 = performance.now();
    const sample = () => {
      try {
        const S = window.NOVA_FOX3;
        const g = S.sub.monsters.find((m) => m.kind === "guardian");
        const bs = S.bossState();
        const rec = { t: Math.round(performance.now() - window.__diagT0),
          raf: window.__rafN, enc: S.encounterState().guardian };
        if (g) {
          const wx = (g.px !== undefined ? g.px : g.gx) * 2 + 1.5;
          const wz = (g.py !== undefined ? g.py : g.gy) * 2 + 1.5;
          const dx = wx - S.state.pos.x, dz = wz - S.state.pos.z;
          rec.g = { px: g.px, py: g.py, gx: g.gx, gy: g.gy, alive: g.alive,
            engaged: !!g.engaged, boss: g.boss ? g.boss.state : null,
            phase: bs ? bs.phase : null,
            d2: Math.round((dx * dx + dz * dz) * 1000) / 1000 };
        }
        rec.fox = { hp: S.state.hp, dead: S.state.dead, realm: S.state.realm,
          x: Math.round(S.state.pos.x * 100) / 100,
          y: Math.round(S.state.pos.y * 100) / 100,
          z: Math.round(S.state.pos.z * 100) / 100 };
        window.__diagSamples.push(rec);
      } catch (e) { window.__diagSamples.push({ err: String(e) }); }
      if (!window.__diagStop) window.__diagTimer = setTimeout(sample, 250);
    };
    sample();
    return true;
  })()`);
'''

anchor_a = '  check("strike hint: the Shadow is there to be met again", await meetShadow() === true);'
assert s.count(anchor_a) == 1, "anchor A count %d" % s.count(anchor_a)
s = s.replace(anchor_a, anchor_a + "\n" + install)

dump = '''
  // DIAG EE1698: stop the sampler and dump every sample to the console.
  await evalJs("window.__diagStop = true; true");
  await sleep(300);
  const diagDump = await evalJs(`(() => {
    const sm = window.__diagSamples || [];
    const lines = sm.map((r) => "DIAG-SAMPLE " + JSON.stringify(r));
    const d2s = sm.filter((r) => r.g).map((r) => r.g.d2);
    const encAt = sm.find((r) => r.enc);
    const bossSeen = [...new Set(sm.filter((r) => r.g).map((r) => String(r.g.boss)))];
    lines.push("DIAG-SUMMARY samples=" + sm.length +
      " rafFirst=" + (sm.length ? sm[0].raf : null) +
      " rafLast=" + (sm.length ? sm[sm.length - 1].raf : null) +
      " encLatchMs=" + (encAt ? encAt.t : -1) +
      " d2min=" + (d2s.length ? Math.min(...d2s) : null) +
      " d2max=" + (d2s.length ? Math.max(...d2s) : null) +
      " d2last=" + (d2s.length ? d2s[d2s.length - 1] : null) +
      " bossSeen=" + bossSeen.join(","));
    return lines.join("\\n");
  })()`);
  console.log(diagDump);
'''

anchor_b = '''  check("strike hint: re-entering the encounter raises the cap again",
    await waitFor("NOVA_FOX3.encounterState().guardian", 30000, "guardian encounter again"));'''
assert s.count(anchor_b) == 1, "anchor B count %d" % s.count(anchor_b)
s = s.replace(anchor_b, anchor_b + "\n" + dump)

io.open(p, "w", encoding="utf-8").write(s)
print("PATCH_OK")
PYEOF
echo "patch_exit=$?"
node --check diag-captain-reentry.mjs && echo "SYNTAX_OK"
echo "--- verify cdp_test3.mjs untouched ---"
git -C ~/nf-repo status --porcelain -- builds/demo160 2>/dev/null | head -3
sha256sum cdp_test3.mjs
diff <(grep -c "" cdp_test3.mjs) <(grep -c "" diag-captain-reentry.mjs) >/dev/null; echo "orig_lines=$(wc -l < cdp_test3.mjs) diag_lines=$(wc -l < diag-captain-reentry.mjs)"
grep -n "DIAG-SAMPLE\|__rafN\|DIAG EE1698" diag-captain-reentry.mjs | head
echo "--- materialize into nf-repo (consumer mechanism) ---"
rm -rf ~/nf-repo/builds/demo160
cp -a ~/nf-consumer-ee1693/builds/demo160 ~/nf-repo/builds/demo160; echo "materialize_exit=$?"
echo "nf_repo_demo160_index_sha=$(sha256sum ~/nf-repo/builds/demo160/index.html | awk '{print $1}')"
ls ~/nf-repo/builds/demo160/diag-captain-reentry.mjs
echo "=== MKDIAG DONE ==="
