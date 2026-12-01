// --- THE SMALL ONE (monster stream, EE 1795-1796 design, F-GAME-90 §4 item 4) -----
{
  console.log("\n== THE SMALL ONE ==");
  const gameSrc = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
  const worldSrc = readFileSync(new URL("./world.js", import.meta.url), "utf8");
  const SMALLONE_FLINCH_LEAD_MS = WORLD.SMALLONE_FLINCH_LEAD_MS ?? -1;
  const SMALLONE_EAR_SCALE = WORLD.SMALLONE_EAR_SCALE ?? -1;
  const SMALLONE_BODY_SCALE = WORLD.SMALLONE_BODY_SCALE ?? -1;
  const SMALLONE_VOICE_HZ = WORLD.SMALLONE_VOICE_HZ ?? -1;
  const SMALLONE_VOICE_HZ2 = WORLD.SMALLONE_VOICE_HZ2 ?? -1;
  const SMALLONE_VOICE_GAIN = WORLD.SMALLONE_VOICE_GAIN ?? -1;
  const SMALLONE_VOICE_MS = WORLD.SMALLONE_VOICE_MS ?? -1;
  const smallOneRises = WORLD.smallOneRises || (() => false);
  const smallOneEarScale = WORLD.smallOneEarScale || (() => -1);
  const smallOneBodyScale = WORLD.smallOneBodyScale || (() => -1);
  const smallOneFlinchPoseAt = WORLD.smallOneFlinchPoseAt || (() => ({ active: false, k: -1 }));

  check("smallone: kind id in the fight tables — stages [5,15] Huddled/Startled/Scattered, actions lunge/spit/guard, base 5",
    JSON.stringify(FIGHT_STAGE_TICKS.smallone) === JSON.stringify([5, 15]) &&
    JSON.stringify(FIGHT_STAGE_NAMES.smallone) === JSON.stringify(["Huddled", "Startled", "Scattered"]) &&
    JSON.stringify(MONSTER_ACTIONS.smallone) === JSON.stringify(["lunge", "spit", "guard"]) &&
    FIGHT_ACTION_BASE_TICKS.smallone === 5 &&
    monsterFightStage("smallone", 4) === 0 && monsterFightStage("smallone", 5) === 1 &&
    monsterFightStage("smallone", 15) === 2 &&
    monsterActionInterval("smallone", 0) === 5 && monsterActionInterval("smallone", 2) === 3);
  check("smallone: the cast is now eighteen kinds — the seventeen shipped plus the small one alone",
    Object.keys(FIGHT_STAGE_TICKS).length === 18 && Object.keys(MONSTER_ACTIONS).length === 18);
  check("smallone: all seventeen existing kinds' fight tables unchanged",
    JSON.stringify(FIGHT_STAGE_TICKS.surface) === "[4,14]" && JSON.stringify(FIGHT_STAGE_TICKS.husk) === "[12,28]" &&
    JSON.stringify(FIGHT_STAGE_TICKS.flicker) === "[5,15]" && JSON.stringify(FIGHT_STAGE_TICKS.bracehold) === "[8,20]" &&
    JSON.stringify(FIGHT_STAGE_TICKS.undercut) === "[4,14]" && JSON.stringify(FIGHT_STAGE_TICKS.stratum) === "[8,20]" &&
    JSON.stringify(FIGHT_STAGE_TICKS.thicket) === "[6,16]" && JSON.stringify(FIGHT_STAGE_TICKS.withe) === "[7,18]" &&
    JSON.stringify(FIGHT_STAGE_TICKS.bloom) === "[9,22]" && JSON.stringify(FIGHT_STAGE_TICKS.reach) === "[7,17]" &&
    JSON.stringify(FIGHT_STAGE_TICKS.pale) === "[6,18]" && JSON.stringify(FIGHT_STAGE_TICKS.pillar) === "[10,20]" &&
    JSON.stringify(FIGHT_STAGE_TICKS.mesa) === "[8,18]" && JSON.stringify(FIGHT_STAGE_TICKS.moss) === "[9,20]" &&
    JSON.stringify(FIGHT_STAGE_TICKS.bouncer) === "[6,18]" && JSON.stringify(FIGHT_STAGE_TICKS.guardian) === "[10,24]" &&
    JSON.stringify(FIGHT_STAGE_TICKS.wisp) === "[]" &&
    JSON.stringify(FIGHT_STAGE_NAMES.bouncer) === JSON.stringify(["Crouched", "Sprung", "Loose"]) &&
    JSON.stringify(FIGHT_STAGE_NAMES.surface) === JSON.stringify(["Glimpse-true", "Kindled", "Unbound"]) &&
    JSON.stringify(FIGHT_STAGE_NAMES.pale) === JSON.stringify(["Dusted", "Shaled", "Bared"]) &&
    JSON.stringify(FIGHT_STAGE_NAMES.moss) === JSON.stringify(["Creeping", "Spreading", "Smothering"]) &&
    JSON.stringify(MONSTER_ACTIONS.bouncer) === JSON.stringify(["lunge", "spit", "guard"]) &&
    JSON.stringify(MONSTER_ACTIONS.husk) === JSON.stringify(["spit", "lunge", "brace"]) &&
    JSON.stringify(MONSTER_ACTIONS.guardian) === JSON.stringify(["shadow-spit", "roar"]) &&
    JSON.stringify(MONSTER_ACTIONS.wisp) === "[]" &&
    FIGHT_ACTION_BASE_TICKS.surface === 5 && FIGHT_ACTION_BASE_TICKS.husk === 7 && FIGHT_ACTION_BASE_TICKS.guardian === 6 &&
    FIGHT_ACTION_BASE_TICKS.wisp === 0 && FIGHT_ACTION_BASE_TICKS.bouncer === 5 && FIGHT_ACTION_BASE_TICKS.mesa === 6);
  check("smallone: hp 2 — the flicker/mesa/pale/bouncer class (monsterMaxHp and spawn agree)",
    monsterMaxHp("smallone") === 2);
  check("smallone: MONSTER_ACCEL entry 2.0 — very fast, at the shipped ceiling (the flicker/withe spool)",
    MONSTER_ACCEL.smallone === 2.0 && monsterAccelFor({ kind: "smallone" }) === 2.0 &&
    MONSTER_ACCEL.flicker === 2.0 && MONSTER_ACCEL.withe === 2.0 && MONSTER_ACCEL.bouncer === undefined);
  check("smallone: NO monsterVisible branch of its own — the default phase-0 visibility (source pin)",
    !worldSrc.includes('m.kind === "smallone") return'));
  check("smallone: the spit-range ternary is NOT extended — the default range 11 stands (source pin)",
    worldSrc.includes('const range = m.kind === "guardian" ? 12 : (m.kind === "husk" || m.kind === "withe" || m.kind === "reach" || m.kind === "mesa") ? 9 : 11;'));
  check("smallone: NO role-chain entry — he takes the kind-name fallback, never hunter, never stalker (source pin)",
    !worldSrc.includes('kind === "smallone" ? "hunter"') && !worldSrc.includes('kind === "smallone" ? "stalker"'));

  check("smallone: the rise hash is deterministic on the scroll's identity",
    smallOneRises("nova-prime", 3, 5) === smallOneRises("nova-prime", 3, 5) &&
    smallOneRises("nova-prime", 3, 5) === (kernels.hash("nova-prime|smallone|3,5") % 4 === 0) &&
    smallOneRises("nova-prime", 7, 2) === (kernels.hash("nova-prime|smallone|7,2") % 4 === 0));
  {
    let rises = 0;
    for (let sx = 0; sx < 16; sx++) for (let sy = 0; sy < 16; sy++)
      if (smallOneRises("nova-prime", sx, sy)) rises++;
    check("smallone: the rise hash says so about one time in four (nova-prime)",
      rises >= 32 && rises <= 96, `rises=${rises}/256`);
  }
  check("smallone: the riseKind chain names flickerRises BEFORE bouncerRises BEFORE smallOneRises (source ordering pin — earlier kinds keep precedence in Nova Prime)",
    worldSrc.indexOf('realmId === "nova" && flickerRises') >= 0 &&
    worldSrc.indexOf('realmId === "nova" && bouncerRises') > worldSrc.indexOf('realmId === "nova" && flickerRises') &&
    worldSrc.indexOf('realmId === "nova" && smallOneRises') > worldSrc.indexOf('realmId === "nova" && bouncerRises'));
  {
    // Effective rate: P(!flicker && !bouncer && smallone) = (4/5)(3/4)(1/4) = 3/20.
    let eff = 0, flick = 0, bounc = 0;
    for (let sx = 0; sx < 16; sx++) for (let sy = 0; sy < 16; sy++) {
      if (flickerRises("nova-prime", sx, sy)) flick++;
      else if (bouncerRises("nova-prime", sx, sy)) bounc++;
      else if (smallOneRises("nova-prime", sx, sy)) eff++;
    }
    check("smallone: in Nova Prime its effective rise is 3/20 (flicker and bouncer branches first, independent hash words)",
      eff >= 16 && eff <= 72, `eff=${eff}/256 flicker=${flick}/256 bouncer=${bounc}/256`);
  }
  {
    const s = new Subspace();
    for (let sy = 0; sy < 8; sy++) for (let sx = 0; sx < 8; sx++) s.getScroll("nova", sx, sy);
    const us = s.monsters.filter((m) => m.kind === "smallone");
    check("smallone: small ones rise in Nova Prime scrolls", us.length > 0, `smallones=${us.length}`);
    check("smallone: every scroll-open small one in Nova Prime stands where flicker and bouncer said no and its own hash said so",
      us.every((m) => m.realmId === "nova" &&
        !flickerRises("nova-prime", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N)) &&
        !bouncerRises("nova-prime", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N)) &&
        smallOneRises("nova-prime", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N))));
    const sL = new Subspace();
    for (let sy = 0; sy < 3; sy++) for (let sx = 0; sx < 3; sx++) sL.getScroll("logos", sx, sy);
    const sA = new Subspace();
    for (let sy = 0; sy < 3; sy++) for (let sx = 0; sx < 3; sx++) sA.getScroll("ashfall", sx, sy);
    check("smallone: no small one rises in Logos Prime or Ashfall (sole native to Nova Prime)",
      !sL.monsters.some((m) => m.kind === "smallone") &&
      !sA.monsters.some((m) => m.kind === "smallone"));
  }
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    s.spawnMonster("nova", 10, 10, "smallone");
    s.spawnMonster("nova", 12, 10, "smallone");
    s.spawnMonster("nova", 14, 10, "surface");
    check("smallone: the realm surface count counts small ones", s._realmSurfaceCount("nova") === 3);
    const s2 = new Subspace();
    s2.getScroll("nova", 0, 0);
    s2.monsters.length = 0;
    for (let i = 0; i < REALM_SURFACE_CAP; i++) {
      const u = s2.spawnMonster("nova", 200 + i, 200, "smallone");
      u.engaged = true;
    }
    const before = s2.monsters.length;
    s2.getScroll("nova", 7, 7);
    check("smallone: a realm full of small ones is at the cap — a new scroll rises nothing",
      s2.monsters.length === before, `monsters=${s2.monsters.length}`);
  }
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("nova", 10, 10, "smallone");
    check("smallone: it rises with 2 hp and the kind-name role fallback (never hunter, never stalker)",
      u.hp === 2 && u.role === "smallone" && u.role !== "hunter" && u.role !== "stalker");
    check("smallone: one bare strike holds, the second fells it (sword x2)",
      s.strikeMonster(u) === false && u.alive && s.strikeMonster(u) === true && !u.alive);
  }
  {
    // The mercy shape: he does NOT engage on sight — the fox can
    // stand beside him forever and no fight begins. Only a strike
    // (strikeMonster's universal aggro) starts one.
    const s = new Subspace();
    s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("nova", 10, 10, "smallone");
    const fox = { realmId: "nova", bx: 21, bz: 21 };
    for (let i = 0; i < 6; i++) s.tick(fox);
    const evs0 = s.drainFightEvents().filter((e) => e.monsterId === u.id);
    check("smallone: standing beside the fox engages nothing — no sight aggro, no hunt, no fight events",
      !u.engaged && !u.aggro && evs0.length === 0,
      `engaged=${u.engaged} aggro=${u.aggro} evs=${evs0.length}`);
    s.strikeMonster(u);
    check("smallone: struck, he aggros and engages by the universal rule — the fight is the fox's choice, made by striking",
      u.aggro === true && u.engaged === true);
    for (let i = 0; i < 8; i++) s.tick(fox);
    const evs = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action !== "morph");
    check("smallone: once struck, his first fight action is the lunge (lunge leads the cycle)",
      evs.length >= 1 && evs[0].action === "lunge",
      `evs=${JSON.stringify(evs.map((e) => e.action))}`);
    for (let i = 0; i < 7; i++) s.tick(fox);
    check("smallone: he morphs on his fight clock — Scattered at 15 fight ticks",
      u.fightStage === 2 && u.fightTicks === 15, `stage=${u.fightStage} ticks=${u.fightTicks}`);
  }
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("nova", 10, 10, "smallone");
    s.tickCount = 100;
    u.actionSeq = 1; u.nextActionTick = 100;
    s._fightTick(u, 21, 10);
    const evs11 = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action === "spit");
    check("smallone: its spit reaches at the default range 11", evs11.length === 1 && evs11[0].damage === 1,
      `evs=${JSON.stringify(evs11)}`);
    u.actionSeq = 1; u.nextActionTick = 100;
    s._fightTick(u, 22, 10);
    const evs12 = s.drainFightEvents().filter((e) => e.monsterId === u.id && e.action === "spit");
    check("smallone: its spit does NOT reach at range 12", evs12.length === 0,
      `evs=${JSON.stringify(evs12)}`);
  }
  // Solitary, like the mesa and the bouncer: no pack in either direction.
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("nova", 12, 12, "smallone");
    const pal = s.spawnMonster("nova", 15, 12, "surface");
    s.strikeMonster(u);
    check("smallone: striking a small one wakes no pack — he is solitary",
      u.aggro === true && !pal.aggro && !pal.engaged);
    const s2 = new Subspace();
    s2.getScroll("nova", 0, 0);
    s2.monsters.length = 0;
    const m2 = s2.spawnMonster("nova", 12, 12, "surface");
    const u2 = s2.spawnMonster("nova", 15, 12, "smallone");
    s2.strikeMonster(m2);
    check("smallone: a struck glimmer's pack call never reaches a small one",
      m2.aggro === true && !u2.aggro && !u2.engaged);
    s2._noteSeen(m2, 12, 12);
    check("smallone: the pack's shared memory is NOT told to a small one",
      u2.lastKnown === null && u2.mode === null);
  }
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("nova", 12, 12, "smallone");
    u.guardTicks = 3;
    const hp0 = u.hp;
    check("smallone: a guarded strike glances — no damage, guard spent, no recoil (the shared guard rule)",
      s.strikeMonster(u) === false && u.hp === hp0 &&
      u.guardTicks === 0 && (u.recoilTicks || 0) === 0);
    check("smallone: the glance spends the guard — the next strike lands true",
      s.strikeMonster(u) === false && u.hp === hp0 - 1);
  }
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("nova", 12, 12, "smallone");
    u.engaged = false;
    u.phase = 0;
    check("smallone: it shows on phase 0 — one phase in three, like a glimmer", s.monsterVisible(u) === true);
    u.phase = 1;
    check("smallone: it is hidden on phase 1 — visible phase 0 only (the default)", s.monsterVisible(u) === false);
    u.phase = 2;
    check("smallone: it is hidden on phase 2 — visible phase 0 only", s.monsterVisible(u) === false);
  }
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0); s.getScroll("ashfall", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("nova", 12, 12, "smallone");
    check("smallone: it can be carried through a rift, like a surface thing",
      s.carryMonster(u, "ashfall", 40, 41) === true && u.realmId === "ashfall");
    check("smallone: carrying never rewrites where it rose", u.nativeRealmId === "nova");
    for (let i = 0; i < 2; i++) s.strikeMonster(u);
    const bx = 40 * 2 + 1, bz = 41 * 2 + 1, by = heightAt("ashfall", bx, bz) + 1;
    check("smallone: on death it leaves the scar, and only the scar (no drop system)",
      !u.alive && s.getOverride("ashfall", bx, by, bz) === BLOCK.SCAR);
    check("smallone: fallen abroad, its scar line names Nova Prime as where it rose",
      s.wal.some((wr) => wr.op === "scar" && (wr.detail || "").includes("Nova Prime")));
  }
  {
    // THE BOOK REMEMBERS: killed at home, his scar line names him —
    // a distinction no other kind has; the generic path stands for all.
    const s = new Subspace();
    s.getScroll("nova", 0, 0);
    s.monsters.length = 0;
    const u = s.spawnMonster("nova", 12, 12, "smallone");
    for (let i = 0; i < 2; i++) s.strikeMonster(u);
    check("smallone: killed at home, the book remembers — his scar line names the Small One",
      s.wal.some((wr) => wr.op === "scar" && wr.detail === "the Small One was struck out of the world; the book remembers"),
      `wal=${JSON.stringify(s.wal.filter((w) => w.op === "scar").map((w) => w.detail))}`);
    const g = s.spawnMonster("nova", 20, 20, "surface");
    for (let i = 0; i < 3; i++) s.strikeMonster(g);
    check("smallone: every other kind's home scar stays the generic line (the distinction is his alone)",
      s.wal.some((wr) => wr.op === "scar" && wr.detail === "struck out of the world; the place keeps the scar"));
  }

  // --- The measures (world.js constants + pure helpers) ---------------------
  check("smallone: the pinned measures — flinch lead 120 ms, ear scale 1.25, body scale 0.6",
    SMALLONE_FLINCH_LEAD_MS === 120 && SMALLONE_EAR_SCALE === 1.25 && SMALLONE_BODY_SCALE === 0.6 &&
    smallOneEarScale() === 1.25 && smallOneBodyScale() === 0.6);
  check("smallone: the flinch pose is a 120 ms full-body startle — rises, peaks mid-window, gone at the window's end",
    smallOneFlinchPoseAt(-5).active === false && smallOneFlinchPoseAt(0).active === true &&
    Math.abs(smallOneFlinchPoseAt(0).k) < 1e-9 &&
    Math.abs(smallOneFlinchPoseAt(60).k - 1) < 1e-9 &&
    smallOneFlinchPoseAt(119).active === true && smallOneFlinchPoseAt(119).k > 0 &&
    smallOneFlinchPoseAt(120).active === false && smallOneFlinchPoseAt(5000).active === false);
  {
    // MESH-ONLY: in world.js the flinch pose is read nowhere outside
    // its own measures block; in game3.js its only reader is syncSmallOne.
    const sStart = worldSrc.indexOf("THE SMALL ONE (F-GAME-90");
    const sEnd = worldSrc.indexOf("THE BRACEHOLD: its own pace — slow by nature");
    const outside = worldSrc.slice(0, sStart) + worldSrc.slice(sEnd);
    const ss = gameSrc.slice(gameSrc.indexOf("function syncSmallOne"), gameSrc.indexOf("function syncMonsterMeshes"));
    check("smallone: the flinch is mesh-only — no movement, velocity, fight or strike code reads the pose (source pin)",
      sStart >= 0 && sEnd > sStart &&
      !outside.includes("smallOneFlinchPoseAt") && !outside.includes("SMALLONE_FLINCH") &&
      ss.includes("smallOneFlinchPoseAt(now - ts)") &&
      (gameSrc.match(/smallOneFlinchPoseAt\(/g) || []).length === 1 &&
      !ss.includes("m.px") && !ss.includes("m.vx") && !ss.includes("strikeMonster") && !ss.includes("spawnMonster"));
  }
  check("smallone: the flinch is keyed to the swing — the timestamp Map is written at the swing moment in tryStrike and applyStrikeHit, for this kind only (source pin)",
    gameSrc.includes("const smallOneFlinchAt = new Map()") &&
    gameSrc.includes('if (best && best.kind === "smallone") smallOneFlinchAt.set(best.id, performance.now());') &&
    gameSrc.includes('if (m.kind === "smallone") smallOneFlinchAt.set(m.id, performance.now());') &&
    gameSrc.indexOf("smallOneFlinchAt.set(best.id") > gameSrc.indexOf("function tryStrike") &&
    gameSrc.indexOf("smallOneFlinchAt.set(m.id") > gameSrc.indexOf("function applyStrikeHit") &&
    gameSrc.indexOf("smallOneFlinchAt.set(m.id") < gameSrc.indexOf("function tryStrike"));
  check("smallone: the voice fires from syncSmallOne on the flinch, exactly once per startle, Map-gated (source pin)",
    gameSrc.includes("function syncSmallOne") &&
    gameSrc.indexOf("function syncSmallOne") > gameSrc.indexOf("function syncBouncer") &&
    gameSrc.includes("const smallOneVoicedAt = new Map()") &&
    gameSrc.includes("smallOneVoicedAt.get(m.id) !== ts") &&
    gameSrc.includes("sfx.smallOneVoice()") &&
    gameSrc.includes('if (m.kind === "smallone") syncSmallOne(m, mesh, now, dt);'));
  check("smallone: mesh source — a very small figure at body scale 0.6, ears at 1.25x, ears that never move, NO PointLight of its own",
    gameSrc.includes('if (kind === "smallone") {\n    // THE SMALL ONE (F-GAME-90 §4 item 4, EE 1795-1796): a NEW') &&
    gameSrc.includes("g.scale.setScalar(SMALLONE_BODY_SCALE)") &&
    gameSrc.includes('m.kind === "smallone" ? SMALLONE_BODY_SCALE') &&
    gameSrc.includes("SMALLONE_EAR_SCALE") &&
    gameSrc.includes("g.userData.smallOneEars") &&
    !gameSrc.slice(gameSrc.indexOf("a very small figure after Shepard"), gameSrc.indexOf("g.userData.mats = mats")).includes("THREE.PointLight"));
  check("smallone: the intro card stands under his own name, with the mercy teaching",
    gameSrc.includes('smallone: { name: "THE SMALL ONE"') &&
    gameSrc.includes("not everything in subspace is a threat") &&
    gameSrc.includes('if (kind === "smallone") return "smallone"'));
  check("smallone: its sounds — hurt yip, morph entries, and the bespoke voice-shaped noise that never becomes a word",
    gameSrc.includes("smallOneVoice()") && gameSrc.includes("SMALLONE_VOICE_HZ") && gameSrc.includes("SMALLONE_VOICE_HZ2") &&
    gameSrc.includes("this.stats.smallOneVoices") &&
    gameSrc.includes('kind === "smallone" ? 150') && gameSrc.includes('kind === "smallone" ? 700') &&
    SMALLONE_VOICE_HZ > 0 && SMALLONE_VOICE_HZ2 > SMALLONE_VOICE_HZ && SMALLONE_VOICE_GAIN > 0 && SMALLONE_VOICE_MS > 0 && SMALLONE_VOICE_MS <= SMALLONE_FLINCH_LEAD_MS);
  check("smallone: cuteMotion exemption — the generic charm hop writes mesh.position.y and would double the flinch dip (source pin)",
    gameSrc.slice(gameSrc.indexOf("function cuteMotion"), gameSrc.indexOf("function syncWhistler")).includes('if (m.kind === "smallone") return;'));
  check("smallone: the Prince's ear-flick and F-GAME-95's landed flinch are untouched — his startle is a separate, swing-keyed pose (source pin)",
    gameSrc.includes("princeEarFlickDue") &&
    (worldSrc.match(/STRIKE_FLINCH_TICKS/g) || []).length >= 2 &&
    !worldSrc.slice(worldSrc.indexOf("THE SMALL ONE (F-GAME-90"), worldSrc.indexOf("THE BRACEHOLD: its own pace — slow by nature")).includes("_lastSoundAt") &&
    !gameSrc.slice(gameSrc.indexOf("function syncSmallOne"), gameSrc.indexOf("function syncMonsterMeshes")).includes("_lastSoundAt"));
}
