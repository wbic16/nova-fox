#!/usr/bin/env python3
import pathlib
p = pathlib.Path.home() / "nf-env/areas/demo35/engine/integration/game3.js"
t = p.read_text(encoding="utf-8")

def sub(old, new, n=1):
    global t
    assert t.count(old) == n, f"count {t.count(old)} != {n} for: {old[:80]!r}"
    t = t.replace(old, new)

# --- B1) the dash binding -------------------------------------------------
sub(
"""  { id: "fly", label: "Fly", def: "KeyH" }, // EE 1034 (item 5): H is no note key and no scheme key""",
"""  { id: "fly", label: "Fly", def: "KeyH" }, // EE 1034 (item 5): H is no note key and no scheme key
  { id: "dash", label: "Dash", def: "KeyJ" }, // EE 1037 (item 4): J likewise — no note, no scheme key""")

# --- B2) state fields -------------------------------------------------------
sub(
"""  wardCharge: 0, // the Ward Charm's one turned blow""",
"""  wardCharge: 0, // the Ward Charm's one turned blow
  // EE 1037 (item 4): the fight skills — the dash and the charged
  // strike. dashUntil/dashCdUntil are performance.now() stamps;
  // the charge lives between a strike press and its release.
  dashUntil: 0, dashCdUntil: 0, dashDirX: 0, dashDirZ: 0, dashQueued: false,
  charging: false, chargeStart: 0, chargeReady: false, swingCharged: false,""")

# --- B3) sfx.slam ------------------------------------------------------------
sub(
"""  battleIn() {""",
"""  slam() {
    // EE 1037 (item 3): the Shadow's fall — weight, not volume: a
    // low sine dropping, and the room's noise under it.
    this.noise({ peak: 0.3, decay: 0.28, freq: 220 });
    this.tone(52, { type: "sine", peak: 0.22, decay: 0.34, slide: -14 });
  },
  battleIn() {""")

# --- B4a) the skills machinery, before tryStrike ------------------------------
sub(
"""function tryStrike() {""",
"""// ---------- the fight skills (EE 1037, item 4) --------------------------
// Will: "need actual fight skills for enemies." Three, each grown
// from a system the game already has — the design record lives in
// FEEDBACK-1037-REPORT.md:
//   the DASH — the movement system, turned to the fight: a 220 ms
//     burst at 15 blocks/s along the wish (or the facing), through
//     the ordinary collision path, briefly untouchable, on a 1.6 s
//     cooldown. Bound like every verb, from the same store.
//   the CHARGED STRIKE — the strike, held: the tap lands as it
//     always has; keep holding past 550 ms and the weapon gathers
//     (a chime; the skills line says so); release and the blow
//     lands charged: +1 damage everywhere, and the one thing that
//     cracks the Shadow's shuttered Heart short of its fall.
//   the WARD TURNED OUTWARD — the Ward Charm's charge, spent on the
//     move instead of the block: dash THROUGH a thing of the dark
//     and the ward strikes it as you pass. A glance (the shuttered
//     Heart) does not spend the charge; landed damage does.
const DASH_MS = 220, DASH_SPEED = 15, DASH_CD_MS = 1600, CHARGE_MS = 550;
let dashHitDone = new Set();

function tryDash() {
  if (state.dead || state.transit) return;
  const now = performance.now();
  if (now < state.dashCdUntil || now < state.dashUntil) return;
  state.dashQueued = true;
  state.dashCdUntil = now + DASH_CD_MS;
}
function chargeBegin() {
  if (state.dead || state.charging) return;
  state.charging = true;
  state.chargeReady = false;
  state.chargeStart = performance.now();
}
function chargeEnd() {
  if (!state.charging) return;
  const ready = state.chargeReady;
  state.charging = false;
  state.chargeReady = false;
  state.chargeStart = 0;
  if (ready) tryStrike({ charged: true });
}
// A landed blow's whole consequence — the same flow tryStrike ends
// in (kill word, beats, banter, the scarred chunk), factored so the
// dash's ward-strike lands with the same weight as a held strike.
function applyStrikeHit(m, landed) {
  let killed = false;
  for (let d = 0; d < landed && !killed; d++) killed = sub.strikeMonster(m);
  monsterHitAt.set(m.id, performance.now());
  if (killed) {
    sfx.strikeKill();
    playBeat(m.kind === "guardian" ? "BEAT-guardian-kill" : "BEAT-strike-kill");
    banterFire({ type: "kill", kind: m.kind, guardian: m.kind === "guardian",
      sinceGlimpseMs: performance.now() - (banterVisSince.get(m.id) || performance.now()) });
    damagePopup("struck out", "#ff9d5c");
    const p = monsterWorldPos(m);
    const cx = Math.floor(p.x / CHUNK), cz = Math.floor(p.z / CHUNK);
    dirtyChunks.add(chunkKey(cx, cz));
    for (const [dx, dz] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
      dirtyChunks.add(chunkKey(cx + dx, cz + dz));
    }
    if (m.kind === "wisp") {
      state.wispKills++;
      toast("That's fighting, start to finish: get close, face it, strike when it shows itself.", 7000);
    } else {
      toast(BEAT_LINES[m.kind === "guardian" ? "BEAT-guardian-kill" : "BEAT-strike-kill"]);
    }
    guideNotify("strike");
  } else {
    sfx.strikeHit();
    playBeat("BEAT-strike-hold");
    banterStruck.add(m.id);
    damagePopup(`-${landed} · it holds`, "#d8f4ff");
  }
  syncReadout();
  syncHud();
}
// The dash's ward-strike, stepped per frame while the burst lasts:
// each thing of the dark is struck at most once per dash, through
// the same gate the held strike answers to.
function stepDashCombat() {
  if (performance.now() >= state.dashUntil) return;
  if (!state.charms.ward || state.wardCharge <= 0) return;
  const weapon = state.weapon === "lance" ? ITEM_DEFS.lance
    : state.weapon === "sword" ? ITEM_DEFS.sword : null;
  const dmg = weapon ? weapon.damage : 1;
  for (const m of sub.monsters) {
    if (!m.alive || m.realmId !== state.realm || dashHitDone.has(m.id)) continue;
    if (!familiarSeen(m)) continue;
    const p = monsterWorldPos(m);
    const dx = state.pos.x - p.x, dz = state.pos.z - p.z;
    if (dx * dx + dz * dz > 2.1) continue;
    dashHitDone.add(m.id);
    const gated = m.kind === "guardian"
      ? guardianStrikeDamage(m, { damage: dmg, charged: false }) : dmg;
    if (gated <= 0) {
      damagePopup("its heart is shuttered", "#8d99b0");
      sfx.noise({ peak: 0.1, decay: 0.08, freq: 700 });
      continue; // a glance does not spend the ward
    }
    applyStrikeHit(m, gated);
    state.wardCharge = 0;
    damagePopup("the Ward turns outward", "#aef4ff");
    sfx.tone(660, { type: "sine", peak: 0.12, decay: 0.22, slide: 220 });
    syncHud();
  }
}

function tryStrike() {""")

# --- B4b) tryStrike: the charged flag ---------------------------------------
sub(
"""function tryStrike() {
  if (state.dead) return false;
  showSwing();""",
"""function tryStrike(opts = {}) {
  if (state.dead) return false;
  const charged = !!opts.charged; // EE 1037 (item 4)
  state.swingCharged = charged;
  showSwing();""")

# --- B4c) tryStrike: the Heart's gate ----------------------------------------
sub(
"""  if (!best) return false;
  let killed = false;
  for (let d = 0; d < damage && !killed; d++) killed = sub.strikeMonster(best);""",
"""  if (!best) return false;
  // EE 1037 (item 3): the Shadow's Heart is shuttered except in its
  // exposure — the gate lives in subspace (guardianStrikeDamage);
  // here it becomes the read: a glance is a grey word and a clang,
  // never the flash of a landed blow. A charged blow (item 4) adds
  // its point everywhere else, and cracks the shutter itself.
  const landed = best.kind === "guardian"
    ? guardianStrikeDamage(best, { damage, charged }) : damage + (charged ? 1 : 0);
  if (landed <= 0) {
    damagePopup("its heart is shuttered", "#8d99b0");
    sfx.noise({ peak: 0.14, decay: 0.09, freq: 700 });
    syncHud();
    return true; // the strike WAS this click's verb — no chisel follows
  }
  let killed = false;
  for (let d = 0; d < landed && !killed; d++) killed = sub.strikeMonster(best);""")

# --- B4d) tryStrike: the popup speaks the landed number -----------------------
sub(
"""    damagePopup(`-${damage} · it holds`, "#d8f4ff");""",
"""    damagePopup(`-${landed} · it holds`, "#d8f4ff");""")

# --- B5) the slam lands (boss view) --------------------------------------------
sub(
"""function checkMonsterContact() {""",
"""// EE 1037 (item 3): the Shadow's slam, applied. subspace raises the
// blow (boss.slamTick, boss.slamCell — the cell it read when the fall
// began); here it lands: a ring at its feet, the low thud, and hurt
// for a fox standing in the fall's reach with his feet near the
// hall's floor. Height is the dodge the game already teaches — a
// jump, a ledge, flight — and the dash's untouchable breath covers
// the rest (hurtPlayer honors both, and the ward).
let slamSeenTick = -1, slamRing = null, slamRingUntil = 0;
function stepGuardianSlam(now) {
  const g = sub.monsters.find(
    (m) => m.kind === "guardian" && m.realmId === state.realm && m.alive);
  if (g && g.boss && g.boss.slamTick > slamSeenTick) {
    slamSeenTick = g.boss.slamTick;
    const p = monsterWorldPos(g);
    if (!slamRing) {
      slamRing = new THREE.Mesh(
        new THREE.RingGeometry(0.7, 1.05, 40),
        new THREE.MeshBasicMaterial({ color: 0xf9dd74, transparent: true,
          opacity: 0.85, side: THREE.DoubleSide, depthWrite: false }));
      slamRing.rotation.x = -Math.PI / 2;
      scene.add(slamRing);
    }
    slamRing.position.set(p.x, DUNGEON.floorY + 1.06, p.z);
    slamRing.visible = true;
    slamRingUntil = now + 420;
    sfx.slam();
    const sc = g.boss.slamCell;
    const fc = { x: cellOfBlock(Math.floor(state.pos.x)), y: cellOfBlock(Math.floor(state.pos.z)) };
    const inReach = sc && Math.abs(fc.x - sc.gx) <= 1 && Math.abs(fc.y - sc.gy) <= 1;
    const lowEnough = state.pos.y < DUNGEON.floorY + 2.6;
    if (inReach && lowEnough && !state.dead) {
      hurtPlayer(4, p, "The Shadow's slam catches you.");
    }
  }
  if (slamRing && slamRing.visible) {
    if (now > slamRingUntil) slamRing.visible = false;
    else {
      const k = 1 - (slamRingUntil - now) / 420;
      slamRing.scale.setScalar(0.6 + k * 2.6);
      slamRing.material.opacity = 0.85 * (1 - k);
    }
  }
}

function checkMonsterContact() {""")

# --- B6) updatePlayer: the dash burst --------------------------------------------
sub(
"""  const run = keys.has("ShiftLeft") || keys.has("ShiftRight");""",
"""  // EE 1037 (item 4): the dash begins — along the wish if there is
  // one, else along the facing; the burst itself is velocity, set
  // after the ordinary clamp below, through the same collision.
  if (state.dashQueued) {
    state.dashQueued = false;
    let dx = wishX / wishLen, dz = wishZ / wishLen;
    if (!(fwd || strafe)) { dx = -sin; dz = -cos; }
    state.dashDirX = dx; state.dashDirZ = dz;
    const dnow = performance.now();
    state.dashUntil = dnow + DASH_MS;
    state.invulnUntil = Math.max(state.invulnUntil, dnow + 300);
    dashHitDone = new Set();
    sfx.noise({ peak: 0.05, decay: 0.18, freq: 900 });
  }
  const run = keys.has("ShiftLeft") || keys.has("ShiftRight");""")

sub(
"""  // Gravity — the scroll's word, not the view's. In flight""",
"""  // While the dash lasts, the horizontal velocity IS the dash.
  if (performance.now() < state.dashUntil) {
    state.vel.x = state.dashDirX * DASH_SPEED;
    state.vel.z = state.dashDirZ * DASH_SPEED;
  }
  // Gravity — the scroll's word, not the view's. In flight""")

# --- B7) input: charge on strike press/release, dash verb --------------------------
sub(
"""  if (e.code === BIND.strike) {
    // In AWEF, F walks forward — while the strike is bound to F,
    // it lives on the click there, as before.
    if (!(state.scheme === "AWEF" && BIND.strike === "KeyF")) tryStrike();
    return;
  }""",
"""  if (e.code === BIND.strike) {
    // In AWEF, F walks forward — while the strike is bound to F,
    // it lives on the click there, as before.
    if (!(state.scheme === "AWEF" && BIND.strike === "KeyF")) {
      // EE 1037 (item 4): the tap lands now, as it always has; the
      // HOLD is the charge — release past the gather fires charged.
      if (!e.repeat) { tryStrike(); chargeBegin(); }
    }
    return;
  }""")

sub(
"""  if (e.code === BIND.fly) { toggleFlight(); return; }""",
"""  if (e.code === BIND.fly) { toggleFlight(); return; }
  if (e.code === BIND.dash) { tryDash(); return; }""")

sub(
"""document.addEventListener("keyup", (e) => {
  keys.delete(e.code);""",
"""document.addEventListener("keyup", (e) => {
  keys.delete(e.code);
  if (e.code === BIND.strike) chargeEnd(); // EE 1037 (item 4)""")

sub(
"""      if (!tryStrike()) tryChisel();
    }
  }
});
document.addEventListener("mouseup", (e) => {""",
"""      // EE 1037 (item 4): a struck thing begins the charge, like
      // the key does; a chisel click does not.
      if (!tryStrike()) tryChisel(); else chargeBegin();
    }
  }
});
document.addEventListener("mouseup", (e) => {""")

sub(
"""document.addEventListener("mouseup", (e) => {
  if (e.button === 0) state.flute = null;
});""",
"""document.addEventListener("mouseup", (e) => {
  if (e.button === 0) state.flute = null;
  if (e.button === 0) chargeEnd(); // EE 1037 (item 4)
});""")

# --- B8) animate wiring --------------------------------------------------------------
sub(
"""  checkMonsterContact();
""",
"""  checkMonsterContact();
  stepDashCombat(); // EE 1037 (item 4): the ward, turned outward
  stepGuardianSlam(now); // EE 1037 (item 3): the Shadow's fall lands
""")

p.write_text(t, encoding="utf-8")
print("game3b edits applied (skills, gate, slam)")
