#!/usr/bin/env python3
import pathlib
p = pathlib.Path.home() / "nf-env/areas/demo35/engine/integration/game3.js"
t = p.read_text(encoding="utf-8")

def sub(old, new, n=1):
    global t
    assert t.count(old) == n, f"count {t.count(old)} != {n} for: {old[:80]!r}"
    t = t.replace(old, new)

# --- C1) Joy's fight flare ---------------------------------------------------
sub(
"""  const speaking = !!(typeof narration !== "undefined" && narration && narration.speakingId);
  const target = speaking ? 1.45 : 1.0;
  joyMesh.scale.setScalar(joyMesh.scale.x + (target - joyMesh.scale.x) * Math.min(1, dt * 6));
  u.core.material.color.setHex(speaking ? 0xffffff : 0xfff3c4);""",
"""  const speaking = !!(typeof narration !== "undefined" && narration && narration.speakingId);
  // EE 1037 (item 2): in a fight Joy cups her light the way the
  // devotari figures carry theirs — the gold core kindles toward
  // the declaration's gold, the ring deepens from nova cyan toward
  // a luminous teal, and she swells a little — more at the Shadow
  // than at a lesser dark. (Her voice carries the same direction:
  // item 5.)
  const fight = state.guardianEncounter ? 1 : (battleOn ? 0.6 : 0);
  u.flare = (u.flare || 0) + (fight - (u.flare || 0)) * Math.min(1, dt * 3);
  const target = Math.max(speaking ? 1.45 : 1.0, 1 + u.flare * 0.35);
  joyMesh.scale.setScalar(joyMesh.scale.x + (target - joyMesh.scale.x) * Math.min(1, dt * 6));
  u.core.material.color.setHex(speaking ? 0xffffff : 0xfff3c4)
    .lerp(JOY_GOLD, u.flare * 0.8);
  u.ring.material.color.setHex(0x00d9ff).lerp(JOY_TEAL, u.flare);""")

sub(
"""let joyMesh = null;""",
"""const JOY_GOLD = new THREE.Color(0xf9dd74); // the declaration's gold
const JOY_TEAL = new THREE.Color(0x2fae94); // toward the soul-print's teal, kept luminous
let joyMesh = null;""")

# --- C2) the tunnel motes take the braid --------------------------------------
sub(
"""  const geo = new THREE.BufferGeometry();
  geo.setAttribute("position", new THREE.BufferAttribute(pos, 3));
  const motes = new THREE.Points(geo, new THREE.PointsMaterial({
    color: 0xbfe9ff, size: 0.14, transparent: true, opacity: 0.75, depthWrite: false,
  }));""",
"""  const geo = new THREE.BufferGeometry();
  geo.setAttribute("position", new THREE.BufferAttribute(pos, 3));
  // EE 1037 (item 2): the tunnel's weather takes the braid — the
  // two strands of the corpus's emblem language, burnt orange and
  // steel blue, alternating mote by mote down the bore, breathing
  // on the slow shimmer in stepTransitMotes.
  const cols = new Float32Array(N * 3);
  const braidA = new THREE.Color(0xe28816), braidB = new THREE.Color(0x1f598e);
  for (let i = 0; i < N; i++) {
    const c = i % 2 ? braidA : braidB;
    cols[i * 3] = c.r; cols[i * 3 + 1] = c.g; cols[i * 3 + 2] = c.b;
  }
  geo.setAttribute("color", new THREE.BufferAttribute(cols, 3));
  const motes = new THREE.Points(geo, new THREE.PointsMaterial({
    vertexColors: true, size: 0.14, transparent: true, opacity: 0.75, depthWrite: false,
  }));""")

sub(
"""function stepTransitMotes(T, now) {
  if (!T.motes || !T.moteEnd) return;""",
"""function stepTransitMotes(T, now) {
  if (!T.motes || !T.moteEnd) return;
  // The current within the stillness: the drift breathes, slowly.
  T.motes.material.opacity = 0.58 + 0.22 * (0.5 + 0.5 * Math.sin(now / 900));""")

# --- C3) the charged swing reads larger ----------------------------------------
sub(
"""        const sc = state.weapon === "lance" ? 1.5 : 1;""",
"""        const sc = (state.weapon === "lance" ? 1.5 : 1) * (state.swingCharged ? 1.35 : 1);""")

# --- C4) stepExoDreams: hall air, charge maturation, the skills line ------------
sub(
"""  stepJoy(now, dt); // EE 995 (item 8): Joy keeps her place""",
"""  stepJoy(now, dt); // EE 995 (item 8): Joy keeps her place
  stepStoneHeart(now); // EE 1037 (item 1): the Heart breathes at the stone
  stepExoDreams(now, dt); // EE 1037 (items 2+4): hall air, charge, skills""")

sub(
"""function syncHud() {""",
"""// ---------- EE 1037: the hall's air, the charge, the skills line -------------
// Item 2's place register: inside the Unexpected Hall the world's
// air itself takes the corpus's dusk — the fog deepens toward
// Heartcove's violet night (#1f212f) and the sky-light toward the
// soul-print's teal (#466c63) — breathed in over a second or two,
// breathed back out on leaving. Nova's own table is untouched: its
// void is already 0x000000 and its fog already #020814, the
// near-black blue the corpus asks for; the dusk belongs to places.
let hallAir = 0;
const HALL_FOG = new THREE.Color(0x1f212f);
const HALL_TEAL = new THREE.Color(0x466c63);
function stepExoDreams(now, dt) {
  const inside = state.realm === "nova" && inDungeon(state.pos.x, state.pos.z);
  hallAir += ((inside ? 1 : 0) - hallAir) * Math.min(1, dt * 1.6);
  if (scene.fog && hallAir > 0.003) {
    const pal = paletteFor(state.realm);
    scene.fog.color.setHex(pal.fog).lerp(HALL_FOG, hallAir);
    hemi.color.setHex(pal.hemiSky).lerp(HALL_TEAL, hallAir * 0.5);
  }
  // The charge matures: past the gather, the release lands charged.
  if (state.charging && !state.chargeReady && now - state.chargeStart >= CHARGE_MS) {
    state.chargeReady = true;
    sfx.tone(880, { type: "sine", peak: 0.06, decay: 0.18 });
  }
  updateSkillsLine(now);
}
// The skills, on the HUD under the purse (item 4): what you can do,
// what it costs in time, and the keys they answer to — composed from
// the live bindings, so a remap speaks truly here too.
let skillsLineCache = "";
function updateSkillsLine(now) {
  const el = document.getElementById("skills");
  if (!el) return;
  const dash = now < state.dashUntil ? "dashing"
    : now < state.dashCdUntil ? `dash · ${((state.dashCdUntil - now) / 1000).toFixed(1)}s`
    : `dash ${keyName(BIND.dash)}`;
  const charge = state.chargeReady ? "CHARGED — release to strike"
    : state.charging ? "charging…" : `hold ${keyName(BIND.strike)} to charge`;
  const ward = state.charms.ward
    ? (state.wardCharge > 0 ? "ward ready — dash through them" : "ward spent") : null;
  const txt = [dash, charge, ward].filter(Boolean).join(" · ");
  if (txt !== skillsLineCache) { skillsLineCache = txt; el.textContent = txt; }
}

function syncHud() {""")

# --- C5) the field guide carries the skills ---------------------------------------
sub(
"""  for (const r of LADDER_RUNGS) {""",
"""  // EE 1037 (item 4): the skills stand in the same guide — what
  // they are, and the keys they answer to, read from the bindings.
  const skillRows = [
    ["Dash", `${keyName(BIND.dash)} — a burst along your stride (or your facing), briefly untouchable. A breath and a half to gather again.`],
    ["Charged strike", `hold ${keyName(BIND.strike)} past the gather and release — +1 damage, and the blow that cracks a shuttered Heart.`],
    ["The Ward, turned outward", "with the Ward Charm's charge ready, dash through a thing of the dark — the ward strikes it as you pass. A glance does not spend it."],
  ];
  for (const [nm, use] of skillRows) {
    html += `<div class="realmrow"><span class="realmname2">${nm}</span>` +
      `<span class="realmstatus">${use}</span>` +
      `<span class="realmstatus">a skill, not a thing</span></div>`;
  }
  for (const r of LADDER_RUNGS) {""")

# --- C6) probe handles ---------------------------------------------------------------
sub(
"""  setDragonKilled: (v) => { sub.setDragonKilled(!!v); return sub.dragonKilled; },""",
"""  setDragonKilled: (v) => { sub.setDragonKilled(!!v); return sub.dragonKilled; },
  // EE 1037 handles: the Heart's art, the Shadow's fight, the skills.
  heartArt: () => heartArtProfile(),
  bossState: () => {
    const g = sub.monsters.find((m) => m.kind === "guardian");
    return g ? { alive: g.alive, hp: g.hp, phase: guardianPhase(g),
      boss: g.boss ? { state: g.boss.state, slamTick: g.boss.slamTick } : null,
      cell: { gx: g.gx, gy: g.gy } } : null;
  },
  combatState: () => ({ dashCdLeft: Math.max(0, state.dashCdUntil - performance.now()),
    dashing: performance.now() < state.dashUntil,
    charging: !!state.charging, chargeReady: !!state.chargeReady,
    wardCharge: state.wardCharge, charms: { ...state.charms },
    hp: state.hp, dead: state.dead }),
  giveCharm: (kind) => {
    if (kind === "ward") { state.charms.ward = true; state.wardCharge = 1; }
    else if (kind === "swift") state.charms.swift = true;
    else if (kind === "bright") state.charms.bright = true;
    syncHud();
    return { ...state.charms, wardCharge: state.wardCharge };
  },
  monstersNear: () => sub.monsters
    .filter((m) => m.alive && m.realmId === state.realm)
    .map((m) => ({ id: m.id, kind: m.kind, hp: m.hp, gx: m.gx, gy: m.gy })),""")

p.write_text(t, encoding="utf-8")
print("game3c edits applied (item2 surfaces, skills HUD, handles)")
