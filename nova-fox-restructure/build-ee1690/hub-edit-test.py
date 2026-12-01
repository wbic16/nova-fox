#!/usr/bin/env python3
"""EE 1690 BUILD — The Captain (F-GAME-90 slice 2): test3.mjs pins."""
from pathlib import Path
p = Path("builds/demo159/test3.mjs")
s = p.read_text(encoding="utf-8")

def rep(old, new, label):
    global s
    n = s.count(old)
    assert n == 1, f"{label}: anchor count {n}"
    s = s.replace(old, new)
    print(f"ok: {label}")

rep(
"""WHISTLE_GAIN, whistleNoteHz, whistleGainAt,
""",
"""WHISTLE_GAIN, whistleNoteHz, whistleGainAt,
  CAPTAIN_HEAD_BASE_D, CAPTAIN_HEAD_SCALE, captainHeadD, CAPTAIN_TOTAL_H, CAPTAIN_STRIDE_CELLS, CAPTAIN_LIMP_WHOLE_FACTOR, CAPTAIN_LIMP_PEG_FACTOR, captainStrideIsPeg, captainAccelFactor, captainAdvanceStride, captainBlinkState, CAPTAIN_HEAD_LAG_MS, captainHeadYaw, CAPTAIN_STILL_MS, captainStillActive, captainGripClose, captainFaceFor, CAPTAIN_MOUTH_OPEN_MS, captainMouthOpen, CAPTAIN_NOTE_INTERVAL_SEMITONES, CAPTAIN_NOTE_HOLD_MS, CAPTAIN_NOTE_GAIN, captainNoteHz, CAPTAIN_STEP_CYCLE_MS, CAPTAIN_PEG_LATE_FRACTION, captainPegStrikeDelayMs, CAPTAIN_HALL_RESONANCE_HZ, CAPTAIN_ROAR_CENTS, captainRoarHz,
""", "imports")

block = '''
// --- THE CAPTAIN (F-GAME-90 slice 2, EE 1689): the guardian redesigned --
{
  console.log("\\n== THE CAPTAIN (guardian redesign, F-GAME-90) ==");
  const gameSrc = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
  const worldSrc = readFileSync(new URL("./world.js", import.meta.url), "utf8");
  const meshSrc = gameSrc.slice(gameSrc.indexOf("function buildMonsterMesh"), gameSrc.indexOf("const MONSTER_INTROS"));
  const gb = meshSrc.slice(meshSrc.indexOf('if (kind === "guardian")'), meshSrc.indexOf('if (kind === "husk")'));

  // Proportion: head 8% too small for the bulk (§3.3).
  check("captain: head is 8% too small (captainHeadD = base x 0.92)",
    CAPTAIN_HEAD_SCALE === 0.92 && Math.abs(captainHeadD() - CAPTAIN_HEAD_BASE_D * 0.92) < 1e-12 &&
    captainHeadD() < CAPTAIN_HEAD_BASE_D, `headD=${captainHeadD()}`);

  // The limp: accel 100% on the whole-leg stride, 62% on the peg stride.
  check("captain: limp is 100%/62% per stride, alternating from the whole leg",
    CAPTAIN_LIMP_WHOLE_FACTOR === 1.0 && CAPTAIN_LIMP_PEG_FACTOR === 0.62 &&
    captainAccelFactor(0) === 1.0 && captainAccelFactor(1) === 0.62 &&
    captainAccelFactor(2) === 1.0 && captainAccelFactor(3) === 0.62 &&
    captainStrideIsPeg(0) === false && captainStrideIsPeg(1) === true && captainStrideIsPeg(7) === true);
  check("captain: the limp composes inside monsterAccelFor — fresh guardian at shipped 1.0, peg stride at 0.62, other kinds untouched",
    MONSTER_ACCEL.guardian === 1.0 && monsterAccelFor({ kind: "guardian" }) === 1.0 &&
    Math.abs(monsterAccelFor({ kind: "guardian", _captainStride: 1 }) - 0.62) < 1e-12 &&
    monsterAccelFor({ kind: "guardian", _captainStride: 2 }) === 1.0 &&
    monsterAccelFor({ kind: "surface", _captainStride: 1 }) === 1.0);
  {
    const m = { _captainStride: 0, _captainStrideAcc: 0 };
    const a = captainAdvanceStride(m, 0.4);
    const b = captainAdvanceStride(m, 0.7);
    const c = captainAdvanceStride(m, CAPTAIN_STRIDE_CELLS);
    check("captain: the stride ledger advances by travelled distance only — a stride per cell, never by time or intent",
      a === 0 && b === 1 && c === 2 && m._captainStride === 2 &&
      captainAdvanceStride(m, 0) === 2 && captainAdvanceStride(null, 5) === 0,
      `a=${a} b=${b} c=${c}`);
  }
  check("captain: stride advance is wired into _monsterMove's post-constraint return, and the enterable pass stands (F-GAME-114 composition)",
    worldSrc.includes("if (m.kind === \\"guardian\\") captainAdvanceStride(m, movedCells);") &&
    worldSrc.includes("!this._monsterEnterable(m, c1x, c1y)") &&
    worldSrc.includes("return this._monsterPassable(m, cx, cy);"));

  // He never blinks — at any time, in any state.
  {
    let anyClosed = 0;
    for (let t = 0; t < 60000; t += 37) { const b = captainBlinkState(t); if (b.leftClosed || b.rightClosed) anyClosed++; }
    check("captain: he never blinks (blink state open at every sampled time)",
      anyClosed === 0, `closed=${anyClosed}`);
  }

  // Head lag: a half-second behind while turning, then all at once.
  check("captain: head lag is a half-second — lagged while the body turns, arrived all at once when it stops",
    CAPTAIN_HEAD_LAG_MS === 500 &&
    captainHeadYaw(2.0, 1.4, true) === 1.4 && captainHeadYaw(2.0, 1.4, false) === 2.0 &&
    captainHeadYaw(-0.5, 0.9, true) === 0.9 && captainHeadYaw(-0.5, 0.9, false) === -0.5);

  // The still phase: a full 3 s; the grip closes across exactly it.
  check("captain: the still phase is a full 3 s",
    CAPTAIN_STILL_MS === 3000 && captainStillActive(0) === true && captainStillActive(2999) === true &&
    captainStillActive(3000) === false && captainStillActive(null) === false && captainStillActive(-1) === false);
  check("captain: during the still phase the grip closes on nothing, slowly — shut exactly as the phase ends",
    captainGripClose(0) === 0 && captainGripClose(1500) === 0.5 && captainGripClose(3000) === 1 &&
    captainGripClose(9000) === 1 && captainGripClose(null) === 0);

  // The face does not change at all when the Heart bares.
  check("captain: face unchanged at heart-bare (same descriptor, no blink, either way)",
    JSON.stringify(captainFaceFor(true)) === JSON.stringify(captainFaceFor(false)) &&
    captainFaceFor(true).blink === false && captainFaceFor(true).expression === "unchanged");

  // The mouth opens only for the roar.
  check("captain: the mouth opens only for the roar (shut without one, open inside its window, shut after)",
    captainMouthOpen(null) === 0 && captainMouthOpen(-5) === 0 && captainMouthOpen(60) === 0.5 &&
    captainMouthOpen(300) === 1 && captainMouthOpen(CAPTAIN_MOUTH_OPEN_MS) === 0);

  // Sound: the held note a fifth below the Whistler's first note.
  check("captain: the held note is a fifth below the Whistler's first note (784 Hz x 2^(-7/12))",
    CAPTAIN_NOTE_INTERVAL_SEMITONES === -7 &&
    Math.abs(captainNoteHz() - whistleNoteHz(0) * Math.pow(2, -7 / 12)) < 1e-9 &&
    Math.abs(captainNoteHz() - 523.2511306011972) < 1e-6 && captainNoteHz() < whistleNoteHz(0),
    `captain=${captainNoteHz()} whistler=${whistleNoteHz(0)}`);
  check("captain: the peg strikes a sixteenth late against his step cycle",
    CAPTAIN_PEG_LATE_FRACTION === 1 / 16 && captainPegStrikeDelayMs(1600) === 100 &&
    captainPegStrikeDelayMs(CAPTAIN_STEP_CYCLE_MS) === CAPTAIN_STEP_CYCLE_MS / 16);
  check("captain: the roar is pitched a quarter-tone under the Hall's own resonance",
    CAPTAIN_ROAR_CENTS === -50 &&
    Math.abs(captainRoarHz() - CAPTAIN_HALL_RESONANCE_HZ * Math.pow(2, -50 / 1200)) < 1e-9 &&
    captainRoarHz() < CAPTAIN_HALL_RESONANCE_HZ, `roar=${captainRoarHz()} hall=${CAPTAIN_HALL_RESONANCE_HZ}`);

  // The shipped fight stands: kind id, phases, gate, repertoire, hp.
  check("captain: the shipped guardian fight stands — kind, exact-thirds phases, Heart gate, repertoire, hp 30",
    MONSTER_ACCEL.guardian === 1.0 && JSON.stringify(MONSTER_ACTIONS.guardian) === JSON.stringify(["shadow-spit", "roar"]) &&
    monsterMaxHp("guardian") === 30);
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const g = s.spawnMonster("nova", 27, 19, "guardian");
    check("captain: a spawned guardian is still the guardian — phases at the exact thirds, gate as shipped",
      g.kind === "guardian" && g.hp === 30 && guardianPhase(g) === 1 &&
      (g.hp = 20, guardianPhase(g) === 2) && (g.hp = 10, guardianPhase(g) === 3) &&
      guardianStrikeDamage(g, { damage: 1, charged: false }) === 0 &&
      guardianStrikeDamage(g, { damage: 2, charged: true }) === 1);
  }

  // View-source pins: the care is IN the mesh and the sync, not promised.
  check("captain: the mesh is built whole in the guardian branch (cleared shared parts, Captain measures)",
    gb.includes("g.clear()") && gb.includes("THE CAPTAIN") && gb.includes("captainHeadD()") && gb.includes("CAPTAIN_TOTAL_H"));
  check("captain: the peg's care — wood grain rings stood proud and an iron shoe, on the wrong side",
    gb.includes("the wood grain: growth rings stood proud") && gb.includes("the iron shoe") &&
    gb.includes("the peg leg — the wrong side, by design") && gb.includes("g.userData.captainPeg"));
  check("captain: hands that can fully close — four fingers per hand, stored for the grip",
    gb.includes("the 1928 count: four fingers") && gb.includes("g.userData.captainFingers"));
  check("captain: teeth behind the mouth — an upper row, slightly uneven",
    gb.includes("toothHeightsC") && gb.includes("[0.04, 0.052, 0.036, 0.048, 0.042]") && gb.includes("g.userData.captainTeeth"));
  check("captain: the chest Heart is rebuilt in the Captain branch exactly as shipped (heartMesh)",
    gb.includes("g.userData.heartMesh = heart") && gb.includes("heartTexture()"));
  check("captain: breath fog from the mouth only, never the nose",
    gb.includes("from the mouth only, never the") && gb.includes("g.userData.captainFog") && !gb.includes("noseFog") && !gb.includes("nostril"));
  check("captain: syncCaptain wears the design — head lag, never-blink, still phase, grip, fog, peg strike, roar-mouth",
    gameSrc.includes("function syncCaptain(m, mesh, now, dt)") &&
    gameSrc.includes("captainHeadYaw(curH, u.captainHeadingHist[0].h || 0, bodyTurning)") &&
    gameSrc.includes("captainBlinkState(now)") && gameSrc.includes("captainStillActive(stillMs)") &&
    gameSrc.includes("captainGripClose(stillMs)") && gameSrc.includes("captainStrideIsPeg(stride)") &&
    gameSrc.includes("captainMouthOpen(roarAt === undefined ? null : now - roarAt)") &&
    gameSrc.includes("captainFaceFor(!!(m.boss && m.boss.state === \\"exposed\\"))"));
  check("captain: his voice is synthesized in the sfx kit — held note, peg-late strike, own roar, still-phase breath",
    gameSrc.includes("captainHeldNote()") && gameSrc.includes("captainNoteHz()") &&
    gameSrc.includes("captainPegStrike()") && gameSrc.includes("captainPegStrikeDelayMs(CAPTAIN_STEP_CYCLE_MS)") &&
    gameSrc.includes("captainRoar()") && gameSrc.includes("captainRoarHz()") && gameSrc.includes("captainBreath()") &&
    gameSrc.includes("sfx.captainHeldNote();") && gameSrc.includes("sfx.captainRoar();"));
  check("captain: the Whistler's measures are NOT reused — no whistle, no split blink in the Captain's sync or voice",
    !gameSrc.slice(gameSrc.indexOf("function syncCaptain"), gameSrc.indexOf("function syncMonsterMeshes")).includes("whistler") &&
    !gameSrc.slice(gameSrc.indexOf("function syncCaptain"), gameSrc.indexOf("function syncMonsterMeshes")).includes("whistleNoteHz"));
  check("captain: his intro card names him THE CAPTAIN",
    gameSrc.includes('guardian: { name: "THE CAPTAIN"'));
}

'''
rep(
"""// --- THE BRACEHOLD (monster stream, EE 1409 design) -------------------------""",
block + """// --- THE BRACEHOLD (monster stream, EE 1409 design) -------------------------""",
"captain test block")

p.write_text(s, encoding="utf-8")
print("test3.mjs written", len(s))
