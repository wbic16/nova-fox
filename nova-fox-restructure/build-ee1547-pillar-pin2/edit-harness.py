import pathlib, sys
p = pathlib.Path(sys.argv[1])
s = p.read_text()

def rep(old, new, label):
    global s
    n = s.count(old)
    assert n == 1, f"{label}: expected 1 occurrence, found {n}"
    s = s.replace(old, new)

# (b1) Strike kill loop: iteration counter only — budget (90), cadence
# (sleep 220) and every assertion condition are unchanged.
rep('''  let shadowDown = false;
  for (let i = 0; i < 90 && !shadowDown; i++) {''',
    '''  let shadowDown = false;
  let shadowIters = 0;
  for (let i = 0; i < 90 && !shadowDown; i++) {
    shadowIters = i + 1;''',
    "strike-loop-header")

# (b2) Strike check 1: detail string at loop exit (guardian hp,
# boss state, hurtSeq, fox hp/dead, iterations used). Assertion
# condition unchanged (shadowDown).
rep('''  check("strike hint: the Shadow falls to the fox's own strike", shadowDown);''',
    '''  const shadowDiag = await evalJs(`(() => { const g = NOVA_FOX3.sub.monsters.find((m) => m.kind === "guardian"); return { gHp: g ? g.hp : null, gAlive: g ? g.alive : null, bossState: g && g.boss ? g.boss.state : null, hurtSeq: g ? g.hurtSeq : null, foxHp: NOVA_FOX3.state.hp, foxDead: NOVA_FOX3.state.dead }; })()`);
  check("strike hint: the Shadow falls to the fox's own strike", shadowDown,
    `gHp=${shadowDiag.gHp} gAlive=${shadowDiag.gAlive} bossState=${shadowDiag.bossState} hurtSeq=${shadowDiag.hurtSeq} foxHp=${shadowDiag.foxHp} foxDead=${shadowDiag.foxDead} iters=${shadowIters}`);''',
    "strike-check1")

# (b3) Strike check 2 (chained on check 1): same guardian fields as
# detail, read after the waitFors. Assertion condition unchanged.
rep('''  check("strike hint: the vanquish ends the encounter, and the cap fades",
    await waitFor("!NOVA_FOX3.encounterState().guardian", 20000, "encounter won") &&
    await waitFor("getComputedStyle(document.getElementById('striker')).display === 'none'",
      20000, "cap faded after the kill"));''',
    '''  check("strike hint: the vanquish ends the encounter, and the cap fades",
    await waitFor("!NOVA_FOX3.encounterState().guardian", 20000, "encounter won") &&
    await waitFor("getComputedStyle(document.getElementById('striker')).display === 'none'",
      20000, "cap faded after the kill"),
    await evalJs(`(() => { const g = NOVA_FOX3.sub.monsters.find((m) => m.kind === "guardian"); return "gHp=" + (g ? g.hp : null) + " gAlive=" + (g ? g.alive : null) + " bossState=" + (g && g.boss ? g.boss.state : null) + " hurtSeq=" + (g ? g.hurtSeq : null) + " foxHp=" + NOVA_FOX3.state.hp + " foxDead=" + NOVA_FOX3.state.dead + " iters=" + ${shadowIters}; })()`));''',
    "strike-check2")

# (a) Fox-vision out-of-phase leg: premise pin in a setup evaluate
# immediately before the check, copying the glimpses-leg idiom below
# (clear engaged/aggro, glimpse phase) plus the boss-state reset to
# "guard" when a boss record exists (EE1546 diagnosis S7); the check
# itself gains a detail string reporting engaged, boss.state,
# monsterVisible and familiarSeen at the measured instant. The
# assertion condition (!monsterVisible && !familiarSeen, phase 1)
# is unchanged.
rep('''  check("fox vision: out of phase, the Keeper is not seen the ordinary way",
    await evalJs(`(() => { const m = NOVA_FOX3.sub.monsters.find((x) => x.id === ${guardianId}); m.phase = 1; return !NOVA_FOX3.sub.monsterVisible(m) && !NOVA_FOX3.familiarSeen(${guardianId}); })()`) === true);''',
    '''  // EE1547 pin (EE1546 diagnosis S7; EE1502 S6 second failure of
  // this name, Jenkins #99/#110): this leg pins m.phase = 1 inside
  // its reading evaluate but never pinned the Keeper's engagement —
  // the fox stands at Chebyshev distance 2 from the Keeper's post,
  // inside its wake radius, so one 650 ms tick in the placement ->
  // check gap sets engaged = true and monsterVisible returns true
  // regardless of phase. Put the Keeper back into the leg's premise
  // state first, exactly as the glimpses leg below does (clear
  // engaged/aggro, glimpse phase), and reset the boss record to
  // "guard" when one exists.
  await evalJs(`(() => { const m = NOVA_FOX3.sub.monsters.find((x) => x.id === ${guardianId}); if (m) { m.engaged = false; m.aggro = false; m.phase = 1; if (m.boss) m.boss.state = "guard"; } return !!m; })()`);
  const oopDiag = await evalJs(`(() => { const m = NOVA_FOX3.sub.monsters.find((x) => x.id === ${guardianId}); if (!m) return { missing: true, pass: false }; m.phase = 1; const vis = NOVA_FOX3.sub.monsterVisible(m); const fam = NOVA_FOX3.familiarSeen(${guardianId}); return { engaged: m.engaged, bossState: m.boss ? m.boss.state : null, vis, fam, pass: !vis && !fam }; })()`);
  check("fox vision: out of phase, the Keeper is not seen the ordinary way",
    oopDiag.pass === true,
    `engaged=${oopDiag.engaged} bossState=${oopDiag.bossState} monsterVisible=${oopDiag.vis} familiarSeen=${oopDiag.fam}`);''',
    "foxvision-oop")

p.write_text(s)
print("EDIT_OK")
