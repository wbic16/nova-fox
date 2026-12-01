import pathlib
p = pathlib.Path.home() / "nf-build-ee1736/builds/demo169/test3.mjs"
s = p.read_text()

def rep(old, new, n=1):
    global s
    assert s.count(old) == n, f"anchor count {s.count(old)} != {n}: {old[:80]!r}"
    s = s.replace(old, new)

# 1) Imports.
rep("  HONEYBEAR_HEAD_BASE_D, HONEYBEAR_HEAD_SCALE, honeybearHeadD, HONEYBEAR_TOTAL_H, HONEYBEAR_HEAD_TILT_DEG, honeybearHeadTiltRad, honeybearHeadTiltAt, HONEYBEAR_STEP_CELLS, HONEYBEAR_HITCH_EVERY, honeybearStepIsHitch, honeybearWalkCycleFrames, honeybearAdvanceSteps, HONEYBEAR_ACCEL_FACTOR, HONEYBEAR_HITCH_ACCEL_FACTOR, honeybearAccelFactor, HONEYBEAR_DECEL_FACTOR, honeybearGesturePhase, HONEYBEAR_GAZE_OFFSET_DEG, honeybearGazeOffsetRad, honeybearGazeYaw, honeybearHeadOpacity, HONEYBEAR_BREATH_MS, honeybearBreathScale, HONEYBEAR_HUM_BASE_HZ, HONEYBEAR_HUM_SEMITONES, HONEYBEAR_HUM_REST_INDEX, HONEYBEAR_HUM_NOTE_MS, HONEYBEAR_HUM_GAIN, honeybearHumPhrase, honeybearHumNoteHz,\n",
    "  HONEYBEAR_HEAD_BASE_D, HONEYBEAR_HEAD_SCALE, honeybearHeadD, HONEYBEAR_TOTAL_H, HONEYBEAR_HEAD_TILT_DEG, honeybearHeadTiltRad, honeybearHeadTiltAt, HONEYBEAR_STEP_CELLS, HONEYBEAR_HITCH_EVERY, honeybearStepIsHitch, honeybearWalkCycleFrames, honeybearAdvanceSteps, HONEYBEAR_ACCEL_FACTOR, HONEYBEAR_HITCH_ACCEL_FACTOR, honeybearAccelFactor, HONEYBEAR_DECEL_FACTOR, honeybearGesturePhase, HONEYBEAR_GAZE_OFFSET_DEG, honeybearGazeOffsetRad, honeybearGazeYaw, honeybearHeadOpacity, HONEYBEAR_BREATH_MS, honeybearBreathScale, HONEYBEAR_HUM_BASE_HZ, HONEYBEAR_HUM_SEMITONES, HONEYBEAR_HUM_REST_INDEX, HONEYBEAR_HUM_NOTE_MS, HONEYBEAR_HUM_GAIN, honeybearHumPhrase, honeybearHumNoteHz,\n"
    "  LONGEARS_EAR_FOX_LAG_MS, LONGEARS_EAR_BEHIND_LAG_MS, longearsEarLagMs, longearsEarTarget, LONGEARS_BEHIND_CELLS, longearsBehindPoint, longearsLaggedYaw, LONGEARS_FACE_D, LONGEARS_LEFT_EYE_CLOSE_DIR, LONGEARS_RIGHT_EYE_CLOSE_DIR, LONGEARS_BLINK_CYCLE_MS, LONGEARS_BLINK_CLOSE_MS, longearsEyeClose, longearsFaceOpacity, LONGEARS_REST_TICKS, longearsBinaryAccel, longearsStrideVelocity, LONGEARS_TICK_RANGE_CELLS, LONGEARS_TICK_COUNT, LONGEARS_TICK_HZ, LONGEARS_TICK_GAIN, LONGEARS_TICK_CYCLE_MS, longearsTickOffsetsMs, longearsTickAudible, LONGEARS_EAR_H,\n")

# 2) The intro-card pin follows the redesign's rename (slice precedent).
rep("""  check("pillar: the intro card stands under its own name",
    gameSrc.includes('pillar: { name: "THE PILLAR"') &&""",
    """  check("pillar: the intro card stands under its own name",
    gameSrc.includes('pillar: { name: "THE LONG-EARS"') &&""")

# 3) The longears section, before THE MESA.
block = """
// --- THE LONG-EARS (monster stream, F-GAME-90 slice 4, EE 1731 design) -----
{
  console.log("\\n== THE LONG-EARS (pillar redesign) ==");
  const gameSrc = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
  const worldSrc = readFileSync(new URL("./world.js", import.meta.url), "utf8");
  const pb = gameSrc.slice(gameSrc.indexOf("tall and narrow"), gameSrc.indexOf('if (kind === "mesa")'));
  const syncLE = gameSrc.slice(gameSrc.indexOf("function syncLongEars"), gameSrc.indexOf("function syncMonsterMeshes"));

  check("longears: ear lags are 0.3 s and 0.9 s, each ear its own",
    LONGEARS_EAR_FOX_LAG_MS === 300 && LONGEARS_EAR_BEHIND_LAG_MS === 900 &&
    longearsEarLagMs("fox") === 300 && longearsEarLagMs("behind") === 900 &&
    longearsEarLagMs("fox") !== longearsEarLagMs("behind"));
  check("longears: ear target discipline — one ear tracks the fox, one tracks behind the fox",
    longearsEarTarget("fox") === "fox" && longearsEarTarget("behind") === "behind" &&
    pb.includes("longearsEars.fox") && pb.includes("longearsEars.behind") &&
    syncLE.includes("longearsBehindPoint") && syncLE.includes("LONGEARS_BEHIND_CELLS"));
  check("longears: the behind point is behind the fox on his facing line",
    (() => { const b = longearsBehindPoint({ x: 10, z: 10 }, { x: 1, z: 0 }, 6);
      return b.x === 4 && b.z === 10 && LONGEARS_BEHIND_CELLS === 3; })());
  check("longears: lagged yaw — each ear wears its target's yaw from its own lag ago",
    (() => { const hist = [{ t: 0, yaw: 0 }, { t: 500, yaw: 1 }, { t: 1000, yaw: 2 }];
      return longearsLaggedYaw(hist, 1000, 300) === 1 && longearsLaggedYaw(hist, 1000, 900) === 0 &&
        longearsLaggedYaw(hist, 1000, 0) === 2 && longearsLaggedYaw([], 1000, 300) === null &&
        longearsLaggedYaw([{ t: 5, yaw: 7 }], 100, 300) === 7; })());
  check("longears: binary accel — 0 or the ceiling rate, nothing between",
    longearsBinaryAccel(false) === 0 && longearsBinaryAccel(true) === MONSTER_SPEED_CEILING &&
    MONSTER_SPEED_CEILING === MONSTER_CEILING_NORMAL);
  check("longears: a stride's desired velocity is at ceiling, in the asked direction only",
    (() => { const v = longearsStrideVelocity(3, 4);
      return Math.abs(Math.hypot(v.x, v.y) - MONSTER_SPEED_CEILING) < 1e-12 &&
        Math.abs(v.x - 0.6 * MONSTER_SPEED_CEILING) < 1e-12 &&
        longearsStrideVelocity(0, 0).x === 0 && longearsStrideVelocity(0, 0).y === 0; })());
  {
    const s = new Subspace();
    s.getScroll("delta", 0, 0); s.getScroll("delta", 1, 0); s.getScroll("delta", 2, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("delta", 30, 10, "pillar");
    const moves = [];
    for (let i = 0; i < 8; i++) moves.push(s._monsterMove(u, 50, 10, 1).moved);
    check("longears: exactly one stride per translation — one ceiling stride, the stillness, then one more",
      moves[0] > 1.5 && moves[0] <= MONSTER_SPEED_CEILING + 1e-9 &&
      moves.slice(1, 7).every((mv) => mv === 0) && moves[7] > 1.5,
      `moves=${moves.map((mv) => mv.toFixed(2)).join(",")}`);
    check("longears: a spent stride starts the stillness (rest ticks are the gate's state)",
      LONGEARS_REST_TICKS === 6 && (u._longearsRestTicks || 0) === LONGEARS_REST_TICKS);
    const u2 = s.spawnMonster("delta", 30, 12, "pillar");
    const rA = s._monsterMove(u2, 30.5, 12, 1);
    check("longears: a final approach inside one cell lands ON the target — the stride never overshoots home",
      Math.abs(u2.px - 30.5) < 1e-9 && Math.abs(rA.moved - 0.5) < 1e-9, `px=${u2.px} moved=${rA.moved}`);
    const u3 = s.spawnMonster("delta", 30, 14, "pillar");
    const rH = s._monsterMove(u3, 50, 14, 1, { hunt: true });
    check("longears: the hunt path is NOT gated — the shipped fight spool stands (1.0 from rest, as F-GAME-51 pins it)",
      Math.abs(rH.moved - 1.0) < 1e-9 && !(u3._longearsRestTicks > 0), `moved=${rH.moved}`);
    const u4 = s.spawnMonster("delta", 30, 16, "pillar");
    const rS = s._monsterMove(u4, 50, 16, 0);
    check("longears: body pillar-still — at rest with nothing asked, no spool, no drift; only ears and eyes move",
      rS.moved === 0 && u4.vx === 0 && u4.vy === 0 && u4.gx === 30);
  }
  check("longears: the binary gate is wired into _monsterMove for the pillar's non-hunt gaits, hunt exempt (source)",
    worldSrc.includes('const longEars = m.kind === "pillar" && !opts.hunt;') &&
    worldSrc.includes("longearsStrideVelocity(Dx, Dy)") &&
    worldSrc.includes("if (leStride) m._longearsRestTicks = LONGEARS_REST_TICKS;") &&
    worldSrc.includes("_monsterEnterable"));
  check("longears: eyes close top-down on the left, bottom-up on the right (named directions)",
    LONGEARS_LEFT_EYE_CLOSE_DIR === "top-down" && LONGEARS_RIGHT_EYE_CLOSE_DIR === "bottom-up" &&
    longearsEyeClose(0).leftDir === "top-down" && longearsEyeClose(0).rightDir === "bottom-up");
  check("longears: the eye close is one slow blink — shut mid-window, open outside it, both eyes together in time",
    longearsEyeClose(0).left === 0 && Math.abs(longearsEyeClose(LONGEARS_BLINK_CLOSE_MS / 2).left - 1) < 1e-9 &&
    longearsEyeClose(LONGEARS_BLINK_CLOSE_MS / 2).left === longearsEyeClose(LONGEARS_BLINK_CLOSE_MS / 2).right &&
    longearsEyeClose(1000).left === 0 && LONGEARS_BLINK_CYCLE_MS === 4700);
  check("longears: the face stands lit whenever the body is present (off-realm light, presentation split)",
    longearsFaceOpacity(0.22) === 1 && longearsFaceOpacity(1) === 1 && longearsFaceOpacity(0) === 0 &&
    pb.includes("NOT via mat()") && pb.includes("longearsFaceMats"));
  check("longears: the mesh — two black ear columns above a white 1928 face, vertical-oval eyes, the worried seam",
    pb.includes("THE LONG-EARS") && pb.includes("a black ear column") && pb.includes("LONGEARS_EAR_H") &&
    pb.includes("the white 1928 face") && pb.includes("a vertical oval") &&
    pb.includes("the seam where ear meets head, worried smooth") && pb.includes("LONGEARS_FACE_D"));
  check("longears: lids built from the close directions — left hangs from the top, right stands on the bottom (mesh source)",
    pb.includes("left lid hangs from the top; right lid stands on the bottom") &&
    pb.includes("longearsEyeLids.left") && pb.includes("longearsEyeLids.right") &&
    syncLE.includes("u.longearsEyeLids.left.scale.y") && syncLE.includes("u.longearsEyeLids.right.scale.y") &&
    syncLE.includes("longearsEyeClose(now)"));
  check("longears: sync wears the ears from the lagged targets (sync source)",
    syncLE.includes("longearsLaggedYaw(u.longearsFoxHist, now, LONGEARS_EAR_FOX_LAG_MS)") &&
    syncLE.includes("longearsLaggedYaw(u.longearsBehindHist, now, LONGEARS_EAR_BEHIND_LAG_MS)") &&
    syncLE.includes("u.longearsEars.fox.rotation.y") && syncLE.includes("u.longearsEars.behind.rotation.y") &&
    gameSrc.includes('if (m.kind === "pillar") syncLongEars(m, mesh, now, dt);'));
  check("longears: no sound at range, and exactly two ticks never three inside 6 cells (pure discipline)",
    LONGEARS_TICK_RANGE_CELLS === 6 && LONGEARS_TICK_COUNT === 2 &&
    JSON.stringify(longearsTickOffsetsMs()) === JSON.stringify([300, 900]) &&
    longearsTickOffsetsMs().length === 2 &&
    longearsTickAudible(6) === true && longearsTickAudible(5.9) === true &&
    longearsTickAudible(6.01) === false && longearsTickAudible(40) === false &&
    LONGEARS_TICK_GAIN === 0.05);
  check("longears: his voice is synthesized in the sfx kit from the tick offsets, fired by the sync inside range",
    gameSrc.includes("longearsTick()") && gameSrc.includes("longearsTickOffsetsMs()") &&
    gameSrc.includes("LONGEARS_TICK_GAIN") && syncLE.includes("longearsTickAudible(distCells)") &&
    syncLE.includes("sfx.longearsTick();") && syncLE.includes("longearsTickAt.get(m.id)"));
  check("longears: the body is exempt from charm motion — pillar-still, only ears and eyes move (source)",
    gameSrc.includes('m.kind !== "flicker" && m.kind !== "pillar") cuteMotion'));
  check("longears: fight tables untouched — kind pillar, stages [10,20] Flagged/Posted/Pillared, actions guard/lunge/spit, base 6, no accel entry of its own",
    JSON.stringify(FIGHT_STAGE_TICKS.pillar) === JSON.stringify([10, 20]) &&
    JSON.stringify(FIGHT_STAGE_NAMES.pillar) === JSON.stringify(["Flagged", "Posted", "Pillared"]) &&
    JSON.stringify(MONSTER_ACTIONS.pillar) === JSON.stringify(["guard", "lunge", "spit"]) &&
    FIGHT_ACTION_BASE_TICKS.pillar === 6 &&
    MONSTER_ACCEL.pillar === undefined && monsterAccelFor({ kind: "pillar" }) === 1.0);
  {
    const s = new Subspace();
    s.getScroll("ni-knight", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("ni-knight", 12, 12, "pillar");
    check("longears: a spawned pillar is still the pillar — kind id pillar unchanged, hp 3, sole native seeding stands",
      u.kind === "pillar" && u.hp === 3 && pillarRises("ni-knight", 3, 5) === (kernels.hash("ni-knight|pillar|3,5") % 4 === 0));
  }
  check("longears: the earlier slices' measures are NOT reused — no held grin, no whistle, no limp, no stitch eye, no gaze offset, no hitch, no hum in his mesh or sync",
    !pb.includes("whistl") && !pb.includes("Whistl") && !pb.includes("grin") && !pb.includes("limp") &&
    !pb.includes("stitch") && !pb.includes("hitch") && !pb.includes("hum") &&
    !syncLE.includes("whistl") && !syncLE.includes("Whistl") && !syncLE.includes("grin") && !syncLE.includes("limp") &&
    !syncLE.includes("stitch") && !syncLE.includes("hitch") && !syncLE.includes("hum") &&
    !syncLE.includes("captain") && !syncLE.includes("honeybear") && !pb.includes("captain") && !pb.includes("honeybear"));
  check("longears: his intro card names him THE LONG-EARS, with the teaching addition",
    gameSrc.includes('pillar: { name: "THE LONG-EARS"') &&
    gameSrc.includes("stillness is a posture, not an absence"));
}

"""
rep("// --- THE MESA (monster stream, EE 1584 design)", block + "// --- THE MESA (monster stream, EE 1584 design)")

p.write_text(s)
print("test3.mjs edited OK", len(s))
