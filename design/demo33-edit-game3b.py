#!/usr/bin/env python3
# demo34 (EE 1034 batch) game3.js, part B: items 2-5.
# 2 item purpose · 3 monster threat + battle audio · 4 the visible
# purse · 5 flight. All glue over world.js/economy.js machinery.
import sys

def rep(src, old, new, n=1):
    c = src.count(old)
    assert c == n, f"anchor count {c} != {n} for: {old[:70]!r}"
    return src.replace(old, new)

for d in sys.argv[1:]:
    p = d + "/game3.js"
    s = open(p).read()

    # ---------- item 5: flight -----------------------------------------
    s = rep(s,
      '  { id: "equip", label: "Equip weapon", def: "KeyZ" },\n];',
      '  { id: "equip", label: "Equip weapon", def: "KeyZ" },\n'
      '  { id: "fly", label: "Fly", def: "KeyH" }, // EE 1034 (item 5): H is no note key and no scheme key\n];')
    s = rep(s,
      '  weapon: null, // null = bare strike; "lance" = the Star Lance',
      '  flying: false, // EE 1034 (item 5): flight — gated by flightUnlocked (paid, or the dragon)\n'
      '  weapon: null, // null = bare strike; "lance" = the Star Lance')
    s = rep(s,
      '  if (state.hp <= 0) {\n    state.dead = true;',
      '  if (state.hp <= 0) {\n    state.flying = false;\n    state.dead = true;')
    s = rep(s,
      '  if (e.code === BIND.equip) { equipWeapon(); return; }',
      '  if (e.code === BIND.equip) { equipWeapon(); return; }\n'
      '  if (e.code === BIND.fly) { toggleFlight(); return; }')
    # toggleFlight, beside equipWeapon (anchored on tryStrike's head)
    s = rep(s, 'function tryStrike() {',
      '// EE 1034 (item 5): flight, gated exactly as Will ruled\n'
      '// (2026-11-27 00:53 CST): "flight is gated on being a paid\n'
      '// member or having killed the dragon". The predicate is\n'
      '// economy.js flightUnlocked; the dragon flag is the world\'s\n'
      '// (sub.dragonKilled — Beat 2 sets it in play; nothing does\n'
      '// yet, and that is correct). A locked fox who asks is told\n'
      '// plainly what flight belongs to.\n'
      'function toggleFlight() {\n'
      '  if (state.dead || state.transit) return;\n'
      '  if (state.flying) {\n'
      '    state.flying = false;\n'
      '    toast("You settle back to the ground\'s word.", 1600);\n'
      '    return;\n'
      '  }\n'
      '  const gate = flightUnlocked(eco, sub.dragonKilled);\n'
      '  if (!gate.ok) {\n'
      '    sfx.tone(120, { type: "sine", peak: 0.12, decay: 0.3, slide: -40 });\n'
      '    toast("Flight is not yours yet — it belongs to those who have bought the game, and to whoever kills the dragon.", 4200);\n'
      '    return;\n'
      '  }\n'
      '  state.flying = true;\n'
      '  toast(gate.via === "dragon"\n'
      '    ? "The dragon is dead, and the sky is yours. Hold jump to rise; release to hover."\n'
      '    : "Your key bought the sky too. Hold jump to rise; release to hover.", 3200);\n'
      '}\n'
      '\n'
      'function tryStrike() {')
    # the physics: while flying, the gravity term is replaced
    s = rep(s,
      '  // Gravity — the scroll\'s word, not the view\'s.\n'
      '  state.vel.y -= 23 * state.gravDir * dt;\n'
      '  if (state.vel.y > 26) state.vel.y = 26;\n'
      '  if (state.vel.y < -26) state.vel.y = -26;',
      '  // Gravity — the scroll\'s word, not the view\'s. In flight\n'
      '  // (EE 1034, item 5) the gravity term is replaced: hold the\n'
      '  // jump key to rise AWAY from the gravity surface (in an\n'
      '  // inverted realm, rising is toward the ground\'s far side —\n'
      '  // vel.y follows gravDir), release it to hover. Collision is\n'
      '  // the same moveAxis machinery either way.\n'
      '  if (state.flying) {\n'
      '    const target = (keys.has(BIND.jump) ? 5.5 : 0) * state.gravDir;\n'
      '    state.vel.y += (target - state.vel.y) * Math.min(1, dt * 8);\n'
      '  } else {\n'
      '    state.vel.y -= 23 * state.gravDir * dt;\n'
      '    if (state.vel.y > 26) state.vel.y = 26;\n'
      '    if (state.vel.y < -26) state.vel.y = -26;\n'
      '  }')

    # ---------- item 3: contact telegraph + recoil + battle audio -------
    s = rep(s,
      'function showSwing() {',
      '// EE 1034 (item 3): contact must DWELL before it can land —\n'
      '// the telegraph a fox can read and step out of. First-touch\n'
      '// times by monster id; an entry dies the frame the touch does.\n'
      'const contactDwell = new Map();\n'
      '\n'
      '// EE 1034 (item 3): battle mode, heard. Combat is a surface\n'
      '// thing or the guardian engaged with the fox — aggroed, or\n'
      '// hunting its grudge — within 12 blocks, in this realm. The\n'
      '// edges cue (in: two low tones; out: a soft fall) and a quiet\n'
      '// detuned drone rides underneath while it lasts. All from\n'
      '// the existing sfx kit; no new assets.\n'
      'let battleOn = false;\n'
      'function battleStep(now) {\n'
      '  const px = Math.floor(state.pos.x), pz = Math.floor(state.pos.z);\n'
      '  let on = false;\n'
      '  if (!state.dead) {\n'
      '    for (const m of sub.monsters) {\n'
      '      if (!m.alive || m.realmId !== state.realm || m.kind === "wisp") continue;\n'
      '      if (!m.engaged && !(m.aggroUntil > sub.tickCount)) continue;\n'
      '      const p = monsterWorldPos(m);\n'
      '      const dx = p.x - state.pos.x, dz = p.z - state.pos.z;\n'
      '      if (dx * dx + dz * dz <= 144) { on = true; break; }\n'
      '    }\n'
      '  }\n'
      '  if (on === battleOn) return;\n'
      '  battleOn = on;\n'
      '  if (on) { sfx.battleIn(); sfx.battleDrone(true); }\n'
      '  else { sfx.battleOut(); sfx.battleDrone(false); }\n'
      '}\n'
      '\n'
      'function showSwing() {')
    s = rep(s,
      '      hurtPlayer(2, p, m.kind === "guardian"',
      '      // EE 1034 (item 3): the telegraph — a touch must dwell\n'
      '      // ~0.35 s before it can land. A fox who keeps moving is\n'
      '      // grazed, not hit; a fox who stands in it is reached.\n'
      '      // (The guardian encounter above has already begun at the\n'
      '      // touch itself — the hint stands while the blow gathers.)\n'
      '      const dwellSince = contactDwell.get(m.id);\n'
      '      if (dwellSince === undefined) { contactDwell.set(m.id, performance.now()); continue; }\n'
      '      if (performance.now() - dwellSince < 350) continue;\n'
      '      hurtPlayer(2, p, m.kind === "guardian"')
    s = rep(s,
      '    if (dx * dx + dz * dz < 1.5 && Math.abs(dy) < 2.1) {',
      '    if (dx * dx + dz * dz >= 1.5 || Math.abs(dy) >= 2.1) contactDwell.delete(m.id);\n'
      '    if (dx * dx + dz * dz < 1.5 && Math.abs(dy) < 2.1) {')
    s = rep(s,
      '      for (let i = 0; i < 3; i++) sub._monsterStepBack(m, away);',
      '      sub._monsterStepBack(m, away); // EE 1034 (item 3): one step back, not three — the pressure stays on')
    s = rep(s,
      '  checkMonsterContact();\n  updateGuardianEncounter();',
      '  checkMonsterContact();\n  battleStep(now); // EE 1034 (item 3): the battle cues ride the frame\n'
      '  updateGuardianEncounter();')
    # sfx: the battle kit, after contactNoise; stats extended
    s = rep(s, '  stats: { melodies: 0, contactNoises: 0 },',
      '  stats: { melodies: 0, contactNoises: 0, battleIns: 0, battleOuts: 0 },')
    s = rep(s,
      '  contactNoise() {\n'
      '    if (!this.ctx || this.muted) return;\n'
      '    this.stats.contactNoises++;\n'
      '    this.noise({ peak: 0.34, decay: 0.22, freq: 240, type: "lowpass" });\n'
      '    this.noise({ peak: 0.16, decay: 0.1, freq: 900 });\n'
      '  },',
      '  contactNoise() {\n'
      '    if (!this.ctx || this.muted) return;\n'
      '    this.stats.contactNoises++;\n'
      '    this.noise({ peak: 0.34, decay: 0.22, freq: 240, type: "lowpass" });\n'
      '    this.noise({ peak: 0.16, decay: 0.1, freq: 900 });\n'
      '  },\n'
      '  // EE 1034 (item 3): the battle cues — quiet, from this same\n'
      '  // kit. In: two low tones, close together. Out: one soft\n'
      '  // falling tone. Underneath, while combat lasts: two detuned\n'
      '  // sines at the edge of hearing.\n'
      '  battleIn() {\n'
      '    if (!this.ctx || this.muted) return;\n'
      '    this.stats.battleIns++;\n'
      '    this.tone(98, { type: "sine", peak: 0.12, decay: 0.5 });\n'
      '    this.tone(147, { type: "sine", peak: 0.08, decay: 0.6, delay: 0.09 });\n'
      '  },\n'
      '  battleOut() {\n'
      '    if (!this.ctx || this.muted) return;\n'
      '    this.stats.battleOuts++;\n'
      '    this.tone(147, { type: "sine", peak: 0.07, decay: 0.5, slide: -49 });\n'
      '  },\n'
      '  droneNodes: null,\n'
      '  battleDrone(on) {\n'
      '    if (!this.ctx) return;\n'
      '    if (on && !this.droneNodes) {\n'
      '      try {\n'
      '        const g = this.ctx.createGain();\n'
      '        g.gain.value = 0;\n'
      '        g.gain.linearRampToValueAtTime(0.03, this.ctx.currentTime + 0.8);\n'
      '        const o1 = this.ctx.createOscillator(); o1.type = "sine"; o1.frequency.value = 55;\n'
      '        const o2 = this.ctx.createOscillator(); o2.type = "sine"; o2.frequency.value = 55.4;\n'
      '        o1.connect(g); o2.connect(g); g.connect(this.master);\n'
      '        o1.start(); o2.start();\n'
      '        this.droneNodes = { g, o1, o2 };\n'
      '      } catch (e) { /* no drone; the edge cues still speak */ }\n'
      '    } else if (!on && this.droneNodes) {\n'
      '      const dn = this.droneNodes; this.droneNodes = null;\n'
      '      try {\n'
      '        dn.g.gain.linearRampToValueAtTime(0, this.ctx.currentTime + 0.4);\n'
      '        dn.o1.stop(this.ctx.currentTime + 0.5); dn.o2.stop(this.ctx.currentTime + 0.5);\n'
      '      } catch (e) { /* already silent */ }\n'
      '    }\n'
      '  },\n'
      '  coinChime() {\n'
      '    // EE 1034 (item 4): a whole credit landing — one soft high\n'
      '    // tone, deliberately quieter than any fanfare.\n'
      '    this.tone(880, { type: "sine", peak: 0.09, decay: 0.5 });\n'
      '    this.tone(1318, { type: "sine", peak: 0.05, decay: 0.6, delay: 0.07 });\n'
      '  },')

    # ---------- item 2: item purpose -------------------------------------
    s = rep(s, 'function applyItemEffect(def) {',
      '// EE 1034 (item 2): what a thing is FOR, in the fox\'s own\n'
      '// terms — the def\'s use line (world.js ITEM_DEFS), with the\n'
      '// how composed from the bindings the fox actually holds, so\n'
      '// a remapped key is the key the sentence names.\n'
      'function itemUseLine(def) {\n'
      '  if (!def || !def.use) return "";\n'
      '  let u = def.use;\n'
      '  if (def.weapon) u += ` In hand it strikes with ${keyName(BIND.strike)}; swap what the hand holds with ${keyName(BIND.equip)}.`;\n'
      '  return u;\n'
      '}\n'
      '\n'
      'function applyItemEffect(def) {')
    s = rep(s,
      '      toast(`${def.name} is yours — ${def.blurb}.`, 7000);',
      '      toast(`${def.name} is yours — ${def.blurb}. ${itemUseLine(def)}`, 9000);')
    # the field guide in the board, rendered with it
    s = rep(s,
      '  renderEco();\n  renderFormPanel();',
      '  renderEco();\n  renderFieldGuide();\n  renderFormPanel();')
    s = rep(s, '// ---------- the purse panel: record, entitlement, faucets ----------------------',
      '// EE 1034 (item 2): the field guide — every ownable thing,\n'
      '// what it is for, and whether it is yours, on the board\n'
      '// beside the shop that sells the rest. Weapons and charms\n'
      '// from ITEM_DEFS; the ladder\'s rungs with their own effect\n'
      '// text (the same words the shop rows carry).\n'
      'function renderFieldGuide() {\n'
      '  const el = document.getElementById("board-guide");\n'
      '  if (!el) return;\n'
      '  const owned = {\n'
      '    sword: state.ownsSword, lance: state.ownsLance,\n'
      '    swift: state.charms.swift, bright: state.charms.bright, ward: state.charms.ward,\n'
      '  };\n'
      '  let html = "";\n'
      '  for (const kind of ["sword", "lance", "swift", "bright", "ward"]) {\n'
      '    const def = ITEM_DEFS[kind];\n'
      '    if (!def) continue;\n'
      '    html += `<div class="realmrow ${owned[kind] ? "here" : ""}"><span class="realmname2">${def.name}</span>` +\n'
      '      `<span class="realmstatus">${itemUseLine(def)}</span>` +\n'
      '      `<span class="realmstatus">${owned[kind] ? "yours" : "out in the world"}</span></div>`;\n'
      '  }\n'
      '  for (const r of LADDER_RUNGS) {\n'
      '    const held = ownsRung(eco, r.id);\n'
      '    html += `<div class="realmrow ${held ? "here" : ""}"><span class="realmname2">${r.name}</span>` +\n'
      '      `<span class="realmstatus">${r.effect}</span>` +\n'
      '      `<span class="realmstatus">${held ? "yours" : `${r.price} credits — the ladder shop, below`}</span></div>`;\n'
      '  }\n'
      '  el.innerHTML = html;\n'
      '}\n'
      '\n'
      '// ---------- the purse panel: record, entitlement, faucets ----------------------')

    # ---------- item 4: the purse, visible --------------------------------
    # the hand names the sword too (it only ever named the Lance)
    s = rep(s,
      '  const inv = [];\n  if (state.weapon === "lance") inv.push("the Star Lance");',
      '  const inv = [];\n'
      '  if (state.weapon === "lance") inv.push("the Star Lance");\n'
      '  if (state.weapon === "sword") inv.push("the Small Sword");\n'
      '  if (state.ownsSword && state.weapon !== "sword") inv.push("Small Sword (carried)");\n'
      '  if (state.ownsLance && state.weapon !== "lance") inv.push("Star Lance (carried)");')
    # the purse element rides every syncHud
    s = rep(s,
      '  $("invline").textContent = inv.length ? "carrying: " + inv.join(" · ") : "";',
      '  $("invline").textContent = inv.length ? "carrying: " + inv.join(" · ") : "";\n'
      '  // EE 1034 (item 4): the purse — its own HUD element, always\n'
      '  // on screen: the balances, the road to the next whole coin,\n'
      '  // and a generator\'s standing, named. It pulses when the\n'
      '  // numbers move, and clicking it opens the board — the\n'
      '  // ladder shop where credits are spent.\n'
      '  const purseEl = $("purse");\n'
      '  if (purseEl) {\n'
      '    const gen = isGenerator(eco);\n'
      '    const frac = gen ? eco.frac.credit : eco.frac.drip;\n'
      '    const key = `${eco.tokens}|${eco.credits}|${gen ? 1 : 0}`;\n'
      '    purseEl.innerHTML =\n'
      '      `<span class="pursecoins">${eco.tokens} flux · ${eco.credits} credit${eco.credits === 1 ? "" : "s"}</span>` +\n'
      '      (gen ? `<span class="pursechip">${eco.entitlement.purchaseNumber ? `Generator № ${eco.entitlement.purchaseNumber}` : "Generator"} · paid in full</span>` : "") +\n'
      '      `<span class="pursetrack"><span class="pursefill" style="width:${Math.round(Math.min(1, frac) * 100)}%"></span></span>` +\n'
      '      `<span class="pursehnt">${keyName(BIND.board)} — the board: the ladder shop</span>`;\n'
      '    if (key !== pursePulseKey) {\n'
      '      pursePulseKey = key;\n'
      '      purseEl.classList.remove("pulse");\n'
      '      void purseEl.offsetWidth;\n'
      '      purseEl.classList.add("pulse");\n'
      '    }\n'
      '    if (gen && !pursePaidToastShown) {\n'
      '      pursePaidToastShown = true;\n'
      '      toast("Paid in full — you are a generator. Your purse fills as you play: flux for everyone, credits from your spew.", 5000);\n'
      '    }\n'
      '  }')
    s = rep(s, 'function syncHud() {',
      '// EE 1034 (item 4): purse pulse memory — module-level so the\n'
      '// 5-second sync and the event syncs agree on what "changed" is.\n'
      'let pursePulseKey = "";\n'
      'let pursePaidToastShown = false;\n'
      '\n'
      'function coinFloater(text) {\n'
      '  const layer = $("coinfloat");\n'
      '  if (!layer) return;\n'
      '  const el = document.createElement("div");\n'
      '  el.className = "coinfloat";\n'
      '  el.textContent = text;\n'
      '  layer.appendChild(el);\n'
      '  setTimeout(() => el.remove(), 2100);\n'
      '}\n'
      '\n'
      'function syncHud() {')
    # accrual, seen as it happens
    s = rep(s,
      '  const minted = accrue(eco, elapsed);\n'
      '  if (minted.tokensMinted || minted.tokensSpewed || minted.creditsMinted) persistEco();',
      '  const minted = accrue(eco, elapsed);\n'
      '  if (minted.tokensMinted || minted.tokensSpewed || minted.creditsMinted) persistEco();\n'
      '  // EE 1034 (item 4): minting is SEEN as it happens — a floater\n'
      '  // for each whole coin that lands, and a soft chime when a\n'
      '  // whole credit does. (Rates untouched: ruled values.)\n'
      '  if (minted.tokensMinted) coinFloater(`+${minted.tokensMinted} flux`);\n'
      '  if (minted.tokensSpewed) coinFloater(`+${minted.tokensSpewed} flux spewed for the world`);\n'
      '  if (minted.creditsMinted) { coinFloater(`+${minted.creditsMinted} credit${minted.creditsMinted === 1 ? "" : "s"}`); sfx.coinChime(); }\n'
      '  if (minted.tokensMinted || minted.tokensSpewed || minted.creditsMinted) syncHud();')
    # the purse is a door
    s = rep(s,
      '$("btn-redeem").addEventListener("click", () => redeemKeyFromField());',
      '$("btn-redeem").addEventListener("click", () => redeemKeyFromField());\n'
      '$("purse").addEventListener("click", () => toggleBoard()); // EE 1034 (item 4): the purse opens the board')

    # ---------- e2e handles ------------------------------------------------
    s = rep(s,
      '  equipState: () => ({ weapon: state.weapon, ownsSword: state.ownsSword, ownsLance: state.ownsLance }),',
      '  equipState: () => ({ weapon: state.weapon, ownsSword: state.ownsSword, ownsLance: state.ownsLance }),\n'
      '  // EE 1034 handles: flight, battle, tunnels, the dragon flag.\n'
      '  flightState: () => ({ flying: state.flying, gate: flightUnlocked(eco, sub.dragonKilled), dragonKilled: sub.dragonKilled }),\n'
      '  setDragonKilled: (v) => { sub.setDragonKilled(!!v); return sub.dragonKilled; },\n'
      '  battleState: () => ({ on: battleOn, ins: sfx.stats.battleIns, outs: sfx.stats.battleOuts }),\n'
      '  tunnelsState: () => ({ standing: sub.tunnels.length, known: tunnelKnownRecords().length,\n'
      '    link: state.riftLink ? (state.riftLink.tunnel ? tunnelKey(state.riftLink.tunnel) : null) : null }),\n'
      '  ecoState: () => ({ tokens: eco.tokens, credits: eco.credits, frac: { ...eco.frac }, generator: isGenerator(eco) }),\n'
      '  ecoAccrue: (seconds) => accrue(eco, seconds),')

    open(p, "w").write(s)
    print("game3.js part B patched OK in", d)
