#!/usr/bin/env python3
from pathlib import Path
p = Path.home() / "nf-build-ee1710/builds/demo163/test3.mjs"
s = p.read_text(encoding="utf-8")

def rep(old, new, n=1):
    global s
    assert s.count(old) >= n, f"anchor missing: {old[:80]!r}"
    s = s.replace(old, new, n)

# 1) imports: append Honeybear names to the world import (first occurrence of captainRoarHz, is the import line).
rep("captainRoarHz,\n",
    "captainRoarHz,\n  HONEYBEAR_HEAD_BASE_D, HONEYBEAR_HEAD_SCALE, honeybearHeadD, HONEYBEAR_TOTAL_H, HONEYBEAR_HEAD_TILT_DEG, honeybearHeadTiltRad, honeybearHeadTiltAt, HONEYBEAR_STEP_CELLS, HONEYBEAR_HITCH_EVERY, honeybearStepIsHitch, honeybearWalkCycleFrames, honeybearAdvanceSteps, HONEYBEAR_ACCEL_FACTOR, HONEYBEAR_HITCH_ACCEL_FACTOR, honeybearAccelFactor, HONEYBEAR_DECEL_FACTOR, honeybearGesturePhase, HONEYBEAR_GAZE_OFFSET_DEG, honeybearGazeOffsetRad, honeybearGazeYaw, honeybearHeadOpacity, HONEYBEAR_BREATH_MS, honeybearBreathScale, HONEYBEAR_HUM_BASE_HZ, HONEYBEAR_HUM_SEMITONES, HONEYBEAR_HUM_REST_INDEX, HONEYBEAR_HUM_NOTE_MS, HONEYBEAR_HUM_GAIN, honeybearHumPhrase, honeybearHumNoteHz,\n")

# 2) the Honeybear pin block, before the Bracehold block.
BLOCK = r'''
// --- THE HONEYBEAR (F-GAME-90 slice 3, EE 1709): the glimmer redesigned --
{
  console.log("\n== THE HONEYBEAR (glimmer redesign, F-GAME-90) ==");
  const gameSrc = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
  const worldSrc = readFileSync(new URL("./world.js", import.meta.url), "utf8");
  const meshSrc = gameSrc.slice(gameSrc.indexOf("function buildMonsterMesh"), gameSrc.indexOf("const MONSTER_INTROS"));
  const sb = meshSrc.slice(meshSrc.indexOf('if (kind === "surface")'), meshSrc.indexOf('if (kind === "husk")'));
  const syncHb = gameSrc.slice(gameSrc.indexOf("function syncHoneybear"), gameSrc.indexOf("function syncMonsterMeshes"));

  // Proportion: head 10% too large (§3.2).
  check("honeybear: head is 10% too large (honeybearHeadD = base x 1.10)",
    HONEYBEAR_HEAD_SCALE === 1.10 && Math.abs(honeybearHeadD() - HONEYBEAR_HEAD_BASE_D * 1.10) < 1e-12 &&
    honeybearHeadD() > HONEYBEAR_HEAD_BASE_D, `headD=${honeybearHeadD()}`);

  // The tilt: 6 degrees, and it never corrects.
  check("honeybear: head tilt is 6 degrees and never corrects (same at every time)",
    HONEYBEAR_HEAD_TILT_DEG === 6 && Math.abs(honeybearHeadTiltRad() - 6 * Math.PI / 180) < 1e-12 &&
    honeybearHeadTiltAt(0) === honeybearHeadTiltRad() && honeybearHeadTiltAt(999999) === honeybearHeadTiltRad() &&
    honeybearHeadTiltAt(-5000) === honeybearHeadTiltRad());

  // The hitch: every fourth step; its walk cycle is one frame short.
  check("honeybear: a hitch every fourth step — steps 3, 7, 11 hitch; the rest do not",
    HONEYBEAR_HITCH_EVERY === 4 &&
    honeybearStepIsHitch(0) === false && honeybearStepIsHitch(1) === false && honeybearStepIsHitch(2) === false &&
    honeybearStepIsHitch(3) === true && honeybearStepIsHitch(4) === false && honeybearStepIsHitch(7) === true &&
    honeybearStepIsHitch(11) === true && honeybearStepIsHitch(12) === false);
  check("honeybear: the hitch step's walk cycle is one frame short (3 frames, not 4)",
    honeybearWalkCycleFrames(0) === 4 && honeybearWalkCycleFrames(3) === 3 && honeybearWalkCycleFrames(7) === 3);
  {
    const m = { _honeybearStep: 0, _honeybearStepAcc: 0 };
    const a = honeybearAdvanceSteps(m, 0.3);
    const b = honeybearAdvanceSteps(m, 0.4);
    const c = honeybearAdvanceSteps(m, HONEYBEAR_STEP_CELLS);
    check("honeybear: the step ledger advances by travelled distance only — a step per 0.6 cells, never by time or intent",
      a === 0 && b === 1 && c === 2 && m._honeybearStep === 2 &&
      honeybearAdvanceSteps(m, 0) === 2 && honeybearAdvanceSteps(null, 5) === 0,
      `a=${a} b=${b} c=${c}`);
  }
  check("honeybear: step advance is wired into _monsterMove's post-constraint return, and the enterable pass stands (displacement composition)",
    worldSrc.includes('if (m.kind === "surface") honeybearAdvanceSteps(m, movedCells);') &&
    worldSrc.includes("!this._monsterEnterable(m, c1x, c1y)") &&
    worldSrc.includes("return this._monsterPassable(m, cx, cy);"));
  check("honeybear: his gesture clock holds on the hitch step (the cycle one frame short, worn in the gait)",
    honeybearGesturePhase(1.3, true, 0.5, 0) === 1.3 + 3.0 && honeybearGesturePhase(1.3, true, 0.5, 3) === 1.3 &&
    honeybearGesturePhase(1.3, false, 0.5, 0) === 1.3);

  // Honey-slow accel, heavy decel — composed inside _monsterMove.
  check("honeybear: honey-slow accel factors — 0.55 plain, 0.30 on the hitch step; heavy decel 2.4x",
    HONEYBEAR_ACCEL_FACTOR === 0.55 && HONEYBEAR_HITCH_ACCEL_FACTOR === 0.30 && HONEYBEAR_DECEL_FACTOR === 2.4 &&
    honeybearAccelFactor(0) === 0.55 && honeybearAccelFactor(3) === 0.30 && honeybearAccelFactor(4) === 0.55);
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const m = s.spawnMonster("nova", 12, 12, "surface");
    m.px = 12; m.py = 12; m.gx = 12; m.gy = 12; m.vx = 0; m.vy = 0;
    s._monsterMove(m, 20, 12, 1, { hunt: true });
    const vPlain = Math.hypot(m.vx, m.vy);
    m.vx = 0; m.vy = 0; m._honeybearStep = 3;
    s._monsterMove(m, 20, 12, 1, { hunt: true });
    const vHitch = Math.hypot(m.vx, m.vy);
    m._honeybearStep = 0; m.vx = 1.0; m.vy = 0;
    s._monsterSettle(m);
    check("honeybear: _monsterMove spools him honey-slow (0.55), slower on the hitch step (0.30), and he stops like a dropped weight (full stop in one settle)",
      Math.abs(vPlain - 0.55) < 1e-9 && Math.abs(vHitch - 0.30) < 1e-9 && m.vx === 0 && m.vy === 0,
      `vPlain=${vPlain} vHitch=${vHitch} vx=${m.vx}`);
  }

  // The solid head: fully solid whenever the body has any presence.
  check("honeybear: head solid while body shimmers — head opacity 1 at any body presence, 0 at none",
    honeybearHeadOpacity(0.22) === 1 && honeybearHeadOpacity(0.5) === 1 && honeybearHeadOpacity(1) === 1 &&
    honeybearHeadOpacity(0) === 0);

  // The gaze: ~4 degrees past the fox, always.
  check("honeybear: gaze offset is ~4 degrees past the fox, worn on the heading",
    HONEYBEAR_GAZE_OFFSET_DEG === 4 && Math.abs(honeybearGazeOffsetRad() - 4 * Math.PI / 180) < 1e-12 &&
    Math.abs(honeybearGazeYaw(1.0) - (1.0 + 4 * Math.PI / 180)) < 1e-12 &&
    Math.abs(honeybearGazeYaw(0) - honeybearGazeOffsetRad()) < 1e-12);

  // The hum: rests where notes should be, once per phrase.
  check("honeybear: the hum's phrase has exactly one rest, where a note should be (slot 2 of 5)",
    honeybearHumPhrase().length === 5 && honeybearHumPhrase().filter((x) => x === null).length === 1 &&
    honeybearHumPhrase()[HONEYBEAR_HUM_REST_INDEX] === null && HONEYBEAR_HUM_REST_INDEX === 2);
  check("honeybear: the hum's notes keep their order and pitch around the rest",
    JSON.stringify(honeybearHumPhrase().filter((x) => x !== null)) === JSON.stringify([0, 4, 4, 0]) &&
    JSON.stringify(HONEYBEAR_HUM_SEMITONES) === JSON.stringify([0, 4, 7, 4, 0]));
  check("honeybear: hum notes sound at the bear's register; the rest slot is silent",
    honeybearHumNoteHz(0) === HONEYBEAR_HUM_BASE_HZ && HONEYBEAR_HUM_BASE_HZ === 196 &&
    Math.abs(honeybearHumNoteHz(1) - 196 * Math.pow(2, 4 / 12)) < 1e-9 &&
    Math.abs(honeybearHumNoteHz(3) - 196 * Math.pow(2, 4 / 12)) < 1e-9 &&
    honeybearHumNoteHz(2) === null && honeybearHumNoteHz(9) === null);

  // Breath moves the belly, not the head.
  check("honeybear: breath is a belly swell on its own slow clock (scale varies, period 3.6 s)",
    HONEYBEAR_BREATH_MS === 3600 && honeybearBreathScale(0) === 1 &&
    honeybearBreathScale(900) > 1.04 && honeybearBreathScale(2700) < 0.96);

  // The shipped glimmer fight stands: kind, hp, stages, repertoire, tables.
  check("honeybear: fight tables untouched — kind surface, hp 3, stage ticks/names, action repertoire, base ticks, shipped accel entry",
    MONSTER_ACCEL.surface === 1.0 &&
    JSON.stringify(MONSTER_ACTIONS.surface) === JSON.stringify(["lunge", "spit", "guard"]) &&
    JSON.stringify(FIGHT_STAGE_TICKS.surface) === JSON.stringify([4, 14]) &&
    JSON.stringify(FIGHT_STAGE_NAMES.surface) === JSON.stringify(["Glimpse-true", "Kindled", "Unbound"]) &&
    FIGHT_ACTION_BASE_TICKS.surface === 5 && monsterMaxHp("surface") === 3);
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const m = s.spawnMonster("nova", 12, 12, "surface");
    check("honeybear: a spawned glimmer is still the glimmer — kind surface, hp 3",
      m.kind === "surface" && m.hp === 3 && m.maxHp === 3);
  }

  // View-source pins: the care is IN the mesh and the sync.
  check("honeybear: the mesh is built whole in the surface branch (cleared shared parts, Honeybear measures)",
    sb.includes("g.clear()") && sb.includes("THE HONEYBEAR") && sb.includes("honeybearHeadD()") && sb.includes("HONEYBEAR_TOTAL_H"));
  check("honeybear: stitch-vs-dot eyes — one eye a point, the other an X of two crossed bars",
    sb.includes("the dot eye: a point") && sb.includes("the stitch eye: an X where the other is a point") &&
    sb.includes("g.userData.honeybearEyes") && sb.includes("honeybearEyes.dot") && sb.includes("honeybearEyes.stitch"));
  check("honeybear: head materials are built OUTSIDE the fade's mat list (solid head), stored for the sync",
    sb.includes("NOT via mat(): the head stays solid while the body shimmers") &&
    sb.includes("g.userData.honeybearHeadMats") && sb.includes("honeybearHeadMats = [headMatH, headSoftH, eyeDarkH]"));
  check("honeybear: belly seam — a thread line with alternating cross-stitches down the belly",
    sb.includes("belly seam") && sb.includes("seamLine") && sb.includes("hand-sewn: the crosses alternate") &&
    sb.includes("g.userData.honeybearBelly"));
  check("honeybear: paw pads — a main pad and three toe pads per foot",
    sb.includes("Paw pads: one main pad and three toe pads") && sb.includes("mainPad") && sb.includes("toePad"));
  check("honeybear: unclothed — no shirt is built anywhere in his branch (the absence is the wrong note)",
    !sb.includes("shirt") || sb.includes("no shirt: the absence is the first"));
  check("honeybear: syncHoneybear wears the design — tilt, solid head, gaze, belly-only breath, hitch gait",
    syncHb.includes("u.honeybearHead.rotation.z = honeybearHeadTiltRad();") &&
    syncHb.includes("honeybearHeadOpacity(u.opacity || 0)") &&
    syncHb.includes("honeybearGazeOffsetRad()") &&
    syncHb.includes("honeybearBreathScale(now)") && syncHb.includes("u.honeybearBelly.scale.set") &&
    syncHb.includes("honeybearGesturePhase(u.honeybearGesture || 0, moved > 0.001, dt, m._honeybearStep || 0)"));
  check("honeybear: his voice is synthesized in the sfx kit and fired on a glimpse, with a per-thing cooldown",
    gameSrc.includes("honeybearHum()") && gameSrc.includes("honeybearHumPhrase()") && gameSrc.includes("honeybearHumNoteHz(i)") &&
    gameSrc.includes("sfx.honeybearHum();") && gameSrc.includes("honeybearHumAt.get(m.id)"));
  check("honeybear: the Whistler's and Captain's measures are NOT reused — no whistle, split blink, held grin, limp, or never-blink in his sync or mesh",
    !syncHb.includes("whistler") && !syncHb.includes("Whistle") && !syncHb.includes("captain") && !syncHb.includes("Captain") &&
    !sb.includes("whistler") && !sb.includes("captain"));
  check("honeybear: his intro card names him THE HONEYBEAR, with the teaching addition",
    gameSrc.includes('surface: { name: "THE HONEYBEAR"') &&
    gameSrc.includes("not everything slow is safe, and not everything familiar is itself"));
}

'''
rep("""
// --- THE BRACEHOLD (monster stream, EE 1409 design)""", BLOCK + """
// --- THE BRACEHOLD (monster stream, EE 1409 design)""")

p.write_text(s, encoding="utf-8")
print("test3.mjs edited ok")
