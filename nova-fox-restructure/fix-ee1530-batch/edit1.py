import pathlib
D = pathlib.Path.home()/"nf-ee1522/builds/demo101"
w = (D/"world.js").read_text()
old = '''  sword: {
    kind: "sword", name: "the Small Sword", weapon: true,
    range: 5.2, damage: 1,
    blurb: "a small sword, bright and ready — it reaches a little farther than your bare paw",
    use: "A weapon. Swung, it hits for 1 at 5.2 blocks — three landed swings fell a glimmer.",
  },'''
new = '''  sword: {
    kind: "sword", name: "the Small Sword", weapon: true,
    range: 5.2, damage: 2,
    blurb: "a small sword, bright and ready — it reaches a little farther than your bare paw",
    use: "A weapon. Swung, it hits for 2 at 5.2 blocks — two landed swings fell a glimmer.",
  },'''
assert old in w; w = w.replace(old, new)
# F-GAME-69 note above ITEM_DEFS sword: record Lance distinction in the def comment block
old2 = """// ---------- things placed in the world: a weapon, three charms --------"""
new2 = """// F-GAME-69 (EE 1531): the Small Sword's damage rises 1 -> 2 — a real
// step up from the bare paw (damage 1). The Star Lance keeps its own
// distinction, read from this same table and the view: its reach is
// 7.5 blocks against the sword's 5.2, and its swing renders at 1.5x
// scale in the fox's hand (game3.js showSwing). Damage parity at 2
// does not collapse the Lance: it is the longer arm, found deeper in
// Nova Prime's spawn scroll, and the guardian's shuttered-Heart gate
// (guardianStrikeDamage) answers both weapons by the same rule.

// ---------- things placed in the world: a weapon, three charms --------"""
assert old2 in w; w = w.replace(old2, new2, 1)
old3 = """      // the sword and the bare paw take three landed strikes, the
      // Lance (damage 2) two — so a fought glimmer lives past its"""
new3 = """      // the bare paw takes three landed strikes, the sword and
      // the Lance (damage 2) two — so a fought glimmer lives past its"""
assert old3 in w; w = w.replace(old3, new3)
old4 = "THE FLICKER is hp 2 — the lightest fighting thing in the cast (sword/paw x2, Star Lance dmg x1)"
new4 = "THE FLICKER is hp 2 — the lightest fighting thing in the cast (paw x2, sword dmg x1, Star Lance dmg x1)"
assert old4 in w; w = w.replace(old4, new4)
(D/"world.js").write_text(w)

t = (D/"test3.mjs").read_text()
oldt = 'check("the sword\'s use names the swing and its three-swing kill (F-GROK-9)", ITEM_DEFS.sword.use.includes("Swung") && ITEM_DEFS.sword.use.includes("three landed swings"));'
newt = 'check("the sword\'s use names the swing and its two-swing kill (F-GROK-9, damage raised by F-GAME-69)", ITEM_DEFS.sword.use.includes("Swung") && ITEM_DEFS.sword.use.includes("two landed swings"));'
assert oldt in t; t = t.replace(oldt, newt)
pins = r'''
// --- F-GAME-69: the Small Sword damages monsters more -----------------------
// Will's feedback (EE 1522 playtest, verbatim): "small sword should
// damage monsters more". Baseline: sword damage 1 == bare paw 1.
// Fix: ITEM_DEFS.sword.damage = 2. The Star Lance keeps its
// distinction: range 7.5 vs the sword's 5.2 (and its 1.5x swing
// scale in the view). TTKs pinned against the shipped hp table
// (flicker hp 2, surface glimmer hp 3), a strike landing as
// `damage` strikeMonster applications — the game's own loop.
{
  console.log("\n== F-GAME-69: Small Sword damage ==");
  const strike = (s, m, dmg) => {
    let killed = false;
    for (let d = 0; d < dmg && !killed; d++) killed = s.strikeMonster(m);
    return killed;
  };
  check("F-GAME-69: sword damage is 2 — strictly stronger than the bare paw (1)",
    ITEM_DEFS.sword.damage === 2 && ITEM_DEFS.sword.damage > 1);
  check("F-GAME-69: the Lance distinction stands — lance range 7.5 > sword range 5.2, both damage 2",
    ITEM_DEFS.lance.damage === 2 && ITEM_DEFS.lance.range === 7.5 &&
    ITEM_DEFS.sword.range === 5.2 && ITEM_DEFS.lance.range > ITEM_DEFS.sword.range);
  const s = new Subspace();
  s.getScroll("nova", 0, 0);
  s.monsters.length = 0;
  const fPaw = s.spawnMonster("nova", 10, 10, "flicker");
  check("F-GAME-69 TTK: flicker (hp 2) takes 2 paw strikes",
    fPaw.hp === 2 && strike(s, fPaw, 1) === false && fPaw.alive &&
    strike(s, fPaw, 1) === true && !fPaw.alive);
  const fSw = s.spawnMonster("nova", 12, 12, "flicker");
  check("F-GAME-69 TTK: flicker (hp 2) falls to 1 sword strike",
    strike(s, fSw, ITEM_DEFS.sword.damage) === true && !fSw.alive);
  const gPaw = s.spawnMonster("nova", 14, 14, "surface");
  check("F-GAME-69 TTK: glimmer (hp 3) takes 3 paw strikes",
    gPaw.hp === 3 && strike(s, gPaw, 1) === false && strike(s, gPaw, 1) === false &&
    strike(s, gPaw, 1) === true && !gPaw.alive);
  const gSw = s.spawnMonster("nova", 16, 16, "surface");
  check("F-GAME-69 TTK: glimmer (hp 3) falls to 2 sword strikes",
    strike(s, gSw, ITEM_DEFS.sword.damage) === false && gSw.alive && gSw.hp === 1 &&
    strike(s, gSw, ITEM_DEFS.sword.damage) === true && !gSw.alive);
}

'''
anchor = 'console.log(`\\n${pass} passed, ${fail} failed`);'
assert anchor in t; t = t.replace(anchor, pins + anchor)
(D/"test3.mjs").write_text(t)
print("edit1 ok")
