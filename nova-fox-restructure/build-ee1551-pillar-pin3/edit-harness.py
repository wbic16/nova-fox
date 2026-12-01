import pathlib, sys
p = pathlib.Path(sys.argv[1])
s = p.read_text()

def rep(old, new, label):
    global s
    n = s.count(old)
    assert n == 1, f"{label}: expected 1 occurrence, found {n}"
    s = s.replace(old, new)

# (1) Out-of-phase leg (EE1550 diagnosis S6): delete the separate pin
# evaluate (demo102 L1797) and fold the full pin into the check
# evaluate (L1798) — one synchronous evaluate: find by guardianId,
# set engaged=false / aggro=false / phase=1, then read
# monsterVisible / familiarSeen / detail fields in the same IIFE.
# The m.boss.state = "guard" reset is dropped entirely (it re-armed
# the guard->stalk transition that fired in the pin->check gap,
# Jenkins #111). Detail string and assertion condition unchanged.
rep('''  // state first, exactly as the glimpses leg below does (clear
  // engaged/aggro, glimpse phase), and reset the boss record to
  // "guard" when one exists.
  await evalJs(`(() => { const m = NOVA_FOX3.sub.monsters.find((x) => x.id === ${guardianId}); if (m) { m.engaged = false; m.aggro = false; m.phase = 1; if (m.boss) m.boss.state = "guard"; } return !!m; })()`);
  const oopDiag = await evalJs(`(() => { const m = NOVA_FOX3.sub.monsters.find((x) => x.id === ${guardianId}); if (!m) return { missing: true, pass: false }; m.phase = 1; const vis = NOVA_FOX3.sub.monsterVisible(m); const fam = NOVA_FOX3.familiarSeen(${guardianId}); return { engaged: m.engaged, bossState: m.boss ? m.boss.state : null, vis, fam, pass: !vis && !fam }; })()`)''',
    '''  // state first, exactly as the glimpses leg below does (clear
  // engaged/aggro, glimpse phase). EE1551 (EE1550 diagnosis S6):
  // the EE1547 pin ran as a SEPARATE evaluate and reset the boss
  // record to "guard" — the one state whose next 650 ms tick
  // re-engages (guard->stalk at distC 2); a tick landing in the
  // pin->check CDP round-trip gap made Jenkins #111 fail with
  // engaged=true bossState=stalk. The pin is now folded into the
  // reading evaluate below — one synchronous evaluate (find ->
  // pin -> read), so no tick can interleave — and the "guard"
  // reset is dropped entirely.
  const oopDiag = await evalJs(`(() => { const m = NOVA_FOX3.sub.monsters.find((x) => x.id === ${guardianId}); if (!m) return { missing: true, pass: false }; m.engaged = false; m.aggro = false; m.phase = 1; const vis = NOVA_FOX3.sub.monsterVisible(m); const fam = NOVA_FOX3.familiarSeen(${guardianId}); return { engaged: m.engaged, bossState: m.boss ? m.boss.state : null, vis, fam, pass: !vis && !fam }; })()`)''',
    "oop-fold")

# (2) Glimpses leg opportunistic hardening (EE1550 diagnosis S6
# item 3): fold its separate pin evaluate (demo102 L1825) into its
# first check evaluate (L1826-1828) the same way — one synchronous
# evaluate. The second conjunct (monsterLit waitFor) is unchanged.
rep('''  await evalJs(`(() => { const m = NOVA_FOX3.sub.monsters.find((x) => x.id === ${guardianId}); if (m) { m.engaged = false; m.aggro = false; m.phase = 1; } return !!m; })()`);
  check("fox vision: putting the sense down restores the glimpses",
    await evalJs(`(() => { const m = NOVA_FOX3.sub.monsters.find((x) => x.id === ${guardianId}); m.phase = 1; return !NOVA_FOX3.familiarSeen(${guardianId}); })()`) === true &&''',
    '''  // EE1551: pin folded into the first check evaluate below (one
  // synchronous evaluate), the same single-evaluate hardening as
  // the out-of-phase leg above; the monsterLit waitFor conjunct
  // is unchanged.
  check("fox vision: putting the sense down restores the glimpses",
    await evalJs(`(() => { const m = NOVA_FOX3.sub.monsters.find((x) => x.id === ${guardianId}); m.engaged = false; m.aggro = false; m.phase = 1; return !NOVA_FOX3.familiarSeen(${guardianId}); })()`) === true &&''',
    "glimpses-fold")

p.write_text(s)
print("EDIT_OK")
