import pathlib, sys
p = pathlib.Path(sys.argv[1])
s = p.read_text()

def rep(old, new, label):
    global s
    n = s.count(old)
    assert n == 1, f"{label}: expected 1 occurrence, found {n}"
    s = s.replace(old, new)

# (0) A2-HARNESS comment coherence: the tick now re-writes the pin, not 4242.
rep("  // later tick re-writes 4242 instead of destroying the premise.",
    "  // later tick re-writes the pin instead of destroying the premise.",
    "comment")

# (a) Premise: pin above any reachable session score.
rep('''  await evalJs("NOVA_FOX3.standings.best = 4242; " +
    "localStorage.setItem('nova-phox-standings', JSON.stringify({ ...NOVA_FOX3.standings, best: 4242, score: 4242 }))");''',
    '''  // EE1543 pin: a fixed 4242 pin is reachable — recordStandings() is
  // monotonic-up and the session's own score can pass it inside the
  // premise window (Jenkins #106/#109). Pin strictly above the live
  // score instead, through the same A2-HARNESS write path above.
  const menuPin = (await evalJs("NOVA_FOX3.scoreNow()")) + 100000;
  await evalJs(`NOVA_FOX3.standings.best = ${menuPin}; ` +
    `localStorage.setItem('nova-phox-standings', JSON.stringify({ ...NOVA_FOX3.standings, best: ${menuPin}, score: ${menuPin} }))`);''',
    "premise")

# (c)+(a) Check 1: assert against pin, with detail string at the failing instant.
rep('''  check("menu: a new game asks first — nothing is wiped yet",
    await evalJs("NOVA_FOX3.menuState().newGameArmed") === true &&
    (await evalJs("JSON.parse(localStorage.getItem('nova-phox-standings')).best")) === 4242);''',
    '''  const menuDiag1 = await evalJs("(() => ({ armed: NOVA_FOX3.menuState().newGameArmed, lsBest: JSON.parse(localStorage.getItem('nova-phox-standings')).best, memBest: NOVA_FOX3.standings.best, score: NOVA_FOX3.scoreNow() }))()");
  check("menu: a new game asks first — nothing is wiped yet",
    menuDiag1.armed === true && menuDiag1.lsBest === menuPin,
    `armed=${menuDiag1.armed} lsBest=${menuDiag1.lsBest} memBest=${menuDiag1.memBest} score=${menuDiag1.score} pin=${menuPin}`);''',
    "check1")

# (c)+(a) Check 2: same.
rep('''  check("menu: keeping playing disarms the gate, record intact",
    await evalJs("NOVA_FOX3.menuState().newGameArmed") === false &&
    (await evalJs("JSON.parse(localStorage.getItem('nova-phox-standings')).best")) === 4242);''',
    '''  const menuDiag2 = await evalJs("(() => ({ armed: NOVA_FOX3.menuState().newGameArmed, lsBest: JSON.parse(localStorage.getItem('nova-phox-standings')).best, memBest: NOVA_FOX3.standings.best, score: NOVA_FOX3.scoreNow() }))()");
  check("menu: keeping playing disarms the gate, record intact",
    menuDiag2.armed === false && menuDiag2.lsBest === menuPin,
    `armed=${menuDiag2.armed} lsBest=${menuDiag2.lsBest} memBest=${menuDiag2.memBest} score=${menuDiag2.score} pin=${menuPin}`);''',
    "check2")

# (b) Confirming wipe check: !== pin.
rep('''    (await evalJs("JSON.parse(localStorage.getItem('nova-phox-standings') || '{}').best || 0")) !== 4242 &&''',
    '''    (await evalJs("JSON.parse(localStorage.getItem('nova-phox-standings') || '{}').best || 0")) !== menuPin &&''',
    "confirm")

p.write_text(s)
print("EDIT_OK")
