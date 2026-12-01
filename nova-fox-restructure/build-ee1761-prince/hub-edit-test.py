import pathlib
p=pathlib.Path("builds/demo173/test3.mjs")
s=p.read_text()
def rep(old,new,n=1):
    global s
    assert s.count(old)>=1, f"anchor missing: {old[:90]!r}"
    s=s.replace(old,new,1)

rep("LONGEARS_EAR_H,\n", "LONGEARS_EAR_H,\n  PRINCE_ANTLER_POINTS_LEFT, PRINCE_ANTLER_POINTS_RIGHT, princeAntlerPoints, PRINCE_HEAD_TURN_DEG_PER_S, princeHeadTurnRadPerS, princeHeadYaw, PRINCE_SPECULAR_PER_EYE, princeSpecularCount, PRINCE_SHADOW_SUN_OFFSET_DEG, princeShadowAzimuthDeg, PRINCE_RING_WIDTH_CELLS, princeRingIndex, princeRingCrossed, PRINCE_WATCH_HALF_ANGLE_DEG, princeFoxCanWatch, princeRepositionAllowed, PRINCE_BRANCH_SNAP_PAN_OFFSET_DEG, PRINCE_BRANCH_SNAP_HZ, PRINCE_BRANCH_SNAP_GAIN, princeBranchSnapPanDeg, princeBranchSnapShouldFire, princeMarkBranchSnapFired, PRINCE_EAR_FLICK_DELAY_MS, princeEarFlickAt, princeEarFlickDue, PRINCE_BREATH_RATE_FACTOR, PRINCE_RESTING_BREATH_MS, PRINCE_COLD_REALMS, princeBreathPeriodMs, princeBreathVisible, princeBreathScale,\n")

block = r'''
// --- THE PRINCE (mesa redesign, F-GAME-90 slice 5) ------------------
{
  console.log("\n== THE PRINCE (mesa redesign) ==");
  const worldSrcP = readFileSync(new URL("./world.js", import.meta.url), "utf8");
  const gameSrcP = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
  check("prince: left antler exactly one point more than right and left odd",
    PRINCE_ANTLER_POINTS_LEFT === PRINCE_ANTLER_POINTS_RIGHT + 1 && PRINCE_ANTLER_POINTS_LEFT % 2 === 1 &&
    princeAntlerPoints("left") === PRINCE_ANTLER_POINTS_LEFT && princeAntlerPoints("right") === PRINCE_ANTLER_POINTS_RIGHT);
  check("prince: head faces fox at constant 12 deg/s at any distance",
    PRINCE_HEAD_TURN_DEG_PER_S === 12 && Math.abs(princeHeadTurnRadPerS() - 12 * Math.PI / 180) < 1e-12 &&
    Math.abs((princeHeadYaw(0, Math.PI / 2, 1) - 0) - 12 * Math.PI / 180) < 1e-9 &&
    Math.abs((princeHeadYaw(0, Math.PI / 2, 0.5)) - 6 * Math.PI / 180) < 1e-9 &&
    princeHeadYaw(0, 0.05, 1) === 0.05);
  check("prince: two specular points per eye",
    PRINCE_SPECULAR_PER_EYE === 2 && princeSpecularCount(2) === 4 && gameSrcP.includes("PRINCE_SPECULAR_PER_EYE"));
  check("prince: shadow 10 degrees off the realm sun",
    PRINCE_SHADOW_SUN_OFFSET_DEG === 10 &&
    Math.abs(princeShadowAzimuthDeg("logos") - ((sunDirFor("logos").azimuthDeg + 10) % 360)) < 1e-9 &&
    gameSrcP.includes("princeShadowAzimuthDeg"));
  check("prince: no approach — reposition only on a ring crossing",
    PRINCE_RING_WIDTH_CELLS === 4 && princeRingIndex(3.9) === 0 && princeRingIndex(4) === 1 &&
    princeRingCrossed(3.9, 4) === true && princeRingCrossed(4.1, 7.9) === false &&
    princeRepositionAllowed({ prevDistCells: 5, nextDistCells: 6, fox: { x: 0, y: 0 }, foxHeadingRad: 0, candidate: { x: -3, y: 0 }, passable: () => true, occupied: [] }) === false);
  check("prince: reposition only inside a blind interval (never where the fox can watch)",
    princeFoxCanWatch({ x: 0, y: 0 }, 0, { x: 5, y: 0 }) === true &&
    princeFoxCanWatch({ x: 0, y: 0 }, 0, { x: -5, y: 0 }) === false &&
    princeRepositionAllowed({ prevDistCells: 3, nextDistCells: 5, fox: { x: 0, y: 0 }, foxHeadingRad: 0, candidate: { x: -3, y: 0 }, passable: () => true, occupied: [] }) === true &&
    princeRepositionAllowed({ prevDistCells: 3, nextDistCells: 5, fox: { x: 0, y: 0 }, foxHeadingRad: 0, candidate: { x: 3, y: 0 }, passable: () => true, occupied: [] }) === false);
  check("prince: reposition never through walls, occupied ground, or onto the fox",
    princeRepositionAllowed({ prevDistCells: 3, nextDistCells: 5, fox: { x: 0, y: 0 }, foxHeadingRad: 0, candidate: { x: -3, y: 0 }, passable: () => false, occupied: [] }) === false &&
    princeRepositionAllowed({ prevDistCells: 3, nextDistCells: 5, fox: { x: 0, y: 0 }, foxHeadingRad: 0, candidate: { x: -3, y: 0 }, passable: () => true, occupied: [{ x: -3, y: 0 }] }) === false);
  check("prince: branch-snap exactly once and panned ~40 degrees off position",
    PRINCE_BRANCH_SNAP_PAN_OFFSET_DEG === 40 && princeBranchSnapPanDeg(10) === 50 &&
    (() => { const mm = {}; const a = princeBranchSnapShouldFire(mm); princeMarkBranchSnapFired(mm); return a === true && princeBranchSnapShouldFire(mm) === false; })() &&
    gameSrcP.includes("princeBranchSnapShouldFire") && gameSrcP.includes("princeBranchSnapPanDeg"));
  check("prince: ear flicks 0.5 s after their causing sound",
    PRINCE_EAR_FLICK_DELAY_MS === 500 && princeEarFlickAt(1000) === 1500 &&
    princeEarFlickDue(1000, 1499) === false && princeEarFlickDue(1000, 1500) === true && princeEarFlickDue(null, 9999) === false);
  check("prince: breath cold-realms only at 0.8x resting rate",
    PRINCE_BREATH_RATE_FACTOR === 0.8 && princeBreathPeriodMs() === PRINCE_RESTING_BREATH_MS / 0.8 &&
    princeBreathVisible("logos") === false && PRINCE_COLD_REALMS.every((r) => princeBreathVisible(r)) &&
    princeBreathScale("logos", 1234) === 1 && princeBreathScale(PRINCE_COLD_REALMS[0], princeBreathPeriodMs() / 4) > 1);
  check("prince: fight tables untouched — kind mesa, hp/stages/actions/base/spit/accel stand",
    JSON.stringify(FIGHT_STAGE_TICKS.mesa) === JSON.stringify([8, 18]) &&
    JSON.stringify(FIGHT_STAGE_NAMES.mesa) === JSON.stringify(["Sanded", "Stepped", "Tabled"]) &&
    JSON.stringify(MONSTER_ACTIONS.mesa) === JSON.stringify(["guard", "lunge", "spit"]) &&
    FIGHT_ACTION_BASE_TICKS.mesa === 6 && MONSTER_ACCEL.mesa === undefined && monsterAccelFor({ kind: "mesa" }) === 1.0);
  check("prince: mesh source — stag head, individual antlers, doubled speculars, off-sun shadow",
    gameSrcP.includes("princeAntlerPoints(side)") && gameSrcP.includes("g.userData.princeHead") &&
    gameSrcP.includes("g.userData.princeAntlers") && gameSrcP.includes("g.userData.princeSpeculars") && gameSrcP.includes("g.userData.princeShadow"));
  check("prince: sync source — head at 12 deg/s, snap once, ear delay, cold breath",
    gameSrcP.includes("function syncPrince") && gameSrcP.includes("princeHeadYaw(cur, targetYaw, dt)") &&
    gameSrcP.includes("princeEarFlickDue") && gameSrcP.includes("princeBreathVisible(state.realm)") &&
    gameSrcP.includes('if (m.kind === "mesa") syncPrince(m, mesh, now, dt);'));
  check("prince: earlier redesign measures not reused in the Prince sources",
    !worldSrcP.slice(worldSrcP.indexOf("THE PRINCE (F-GAME-90 slice 5"), worldSrcP.indexOf("THE PRINCE (F-GAME-90 slice 5") + 9000).match(/split blink|held grin|whistle|limp|never-blink|head scale|stitch|gaze offset|fourth-step|mis-gapped|two-tick/) &&
    gameSrcP.includes('mesa: { name: "THE PRINCE"'));
  check("prince: intro card renamed on his own card with the watching teaching",
    gameSrcP.includes('mesa: { name: "THE PRINCE"') && gameSrcP.includes("they are watching you, which is different, and worse"));
}

'''
anchor = "// --- THE MESA (monster stream, EE 1584 design) -----------------------------"
assert anchor in s, "mesa anchor missing"
s = s.replace(anchor, block + anchor, 1)
p.write_text(s)
print("test ok", len(s))
