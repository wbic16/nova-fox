#!/usr/bin/env python3
"""MP-1 game-side patcher: anchored, fail-closed, one tree only."""
import sys

D = "/home/wbic16/nf-env/areas/mp1/builds/demo58"
glue = open("/home/wbic16/mp1-files/mp-glue.js.txt").read()

def patch(path, pairs, insert_before=None):
    s = open(path).read()
    for old, new in pairs:
        assert s.count(old) == 1, "anchor not unique in %s: %r" % (path, old[:70])
        s = s.replace(old, new)
    if insert_before:
        anchor, block = insert_before
        assert s.count(anchor) == 1, "insert anchor not unique in %s: %r" % (path, anchor[:70])
        s = s.replace(anchor, block + "\n" + anchor)
    open(path, "w").write(s)
    print("patched", path)

# ---------------- game3.js ----------------
patch(D + "/game3.js", [
    # G1: the pulse binding, beside the other action keys
    ("""  { id: "shapeStrike", label: "Shaping strike", def: "BracketRight" }, // P-4 (tier 2): "]" — its left twin plays a note; this one shapes
""",
     """  { id: "shapeStrike", label: "Shaping strike", def: "BracketRight" }, // P-4 (tier 2): "]" — its left twin plays a note; this one shapes
  { id: "pulse", label: "Echolocation pulse", def: "Equal" }, // MP-1: "=" — nothing dispatched it; the ping that finds your friends, and heals them
"""),
    # G2: key dispatch beside flip
    ("""  if (e.code === BIND.flip) { flipGravityHere(); return; }
""",
     """  if (e.code === BIND.flip) { flipGravityHere(); return; }
  if (e.code === BIND.pulse) { mpPulse(); return; }
"""),
    # G3: the ward-dash strike takes the bonus too
    ("""    applyStrikeHit(m, gated);
""",
     """    applyStrikeHit(m, mpLanded(gated)); // MP-1: strength in numbers rides the ward-strike too
"""),
    # G4: the held strike takes the bonus
    ("""  const landed = best.kind === "guardian"
    ? guardianStrikeDamage(best, { damage, charged }) : damage + (charged ? 1 : 0);
""",
     """  const baseLanded = best.kind === "guardian"
    ? guardianStrikeDamage(best, { damage, charged }) : damage + (charged ? 1 : 0);
  const landed = mpLanded(baseLanded); // MP-1: strength in numbers
"""),
    # G6: menu focus order
    ("""    return ["menu-newgame", "menu-lan", "menu-savephext", "menu-merge",
""",
     """    return ["menu-newgame", "menu-lan", "menu-mp", "menu-savephext", "menu-merge",
"""),
    # G7: the menu's state line for the room
    ("""  $("menu-lan-state").textContent = LAN.open ? "open" : "closed";
""",
     """  $("menu-lan-state").textContent = LAN.open ? "open" : "closed";
  $("menu-mp-state").textContent = !mp.pref ? "off"
    : !gameToken() ? "on — sign in to join the room"
    : mp.connected ? `on — ${mp.roster.size} fox${mp.roster.size === 1 ? "" : "es"} in earshot`
    : "on — reaching for the room…";
"""),
    # G8: the toggle's click, before Save-the-world's wiring
    ("""$("menu-savephext").addEventListener("click", () => downloadWorldPhext());
""",
     """$("menu-mp").addEventListener("click", () => {
  mp.pref = !mp.pref;
  LS.set(MP_LS_KEY, mp.pref);
  if (!mp.pref) mpDisconnect();
  menuNote(mp.pref
    ? "multiplayer on — your fox announces itself to its realm's room and hears who answers. Your pulse (the echolocation key) heals the friends it finds, and theirs heals you."
    : "multiplayer off — this session is solo. Nothing announces, nothing renders.");
  refreshMenuStates();
});
$("menu-savephext").addEventListener("click", () => downloadWorldPhext());
"""),
    # G9: the per-frame step, beside the monster sync
    ("""  syncMonsterMeshes(dt);
  syncItemMeshes(now);
""",
     """  syncMonsterMeshes(dt);
  mpStep(now, dt); // MP-1: the room, the foxes in it, the pulse
  syncItemMeshes(now);
"""),
    # G10: the test handle's mp surface (probe legs ride these)
    ("""  lanState: () => LAN.state(),
""",
     """  lanState: () => LAN.state(),
  // MP-1 handle: the room as this client judges it — probes assert
  // from the client's own state, never the server's log.
  mpState: () => ({
    pref: mp.pref, connected: mp.connected, id: mp.selfId, realm: mp.realm,
    remotes: [...mp.roster.values()].map((e) => {
      const s = mpSampleAt(e, performance.now());
      return { id: e.id, name: e.name, p: s ? s.p : null, h: s ? s.h : null };
    }),
    together: { ...mp.together }, hp: state.hp, dead: state.dead,
    house: [...mp.house.values()].map((e) => ({ id: e.id, name: e.name, realm: e.realm })),
    lastHeal: mp.lastHeal, pulsesSent: mp.pulsesSent,
  }),
  mpPulse: () => mpPulse(),
  mpHurt: (n) => { hurtPlayer(Number(n) || 0, null, null); return state.hp; },
"""),
], insert_before=("// --- Open to LAN ---", glue))

# ---------------- page3.html ----------------
patch(D + "/page3.html", [
    # P1: HUD styles beside the purse's
    ("""  #purse .pursefill { display: block; height: 100%; background: #ffd97a; border-radius: 2px; transition: width .6s ease; }
""",
     """  #purse .pursefill { display: block; height: 100%; background: #ffd97a; border-radius: 2px; transition: width .6s ease; }
  #together { display: none; margin-top: 4px; font-size: 12.5px; color: #ffc2d1; }
  #pulsecd { display: none; margin-top: 4px; max-width: 120px; height: 3px; background: rgba(255,194,209,.18); border-radius: 2px; overflow: hidden; }
  #pulsefill { display: block; height: 100%; width: 100%; background: #ffc2d1; border-radius: 2px; }
"""),
    # P2: the HUD chips under the purse
    ("""  <div id="purse" title="your purse — click for the board and the ladder shop"></div>
""",
     """  <div id="purse" title="your purse — click for the board and the ladder shop"></div>
  <div id="together" title="strength in numbers — the foxes near you lift your strike"></div>
  <div id="pulsecd" title="your echolocation pulse — it finds your friends, and heals them"><span id="pulsefill"></span></div>
"""),
    # P3: the menu row, right under Open to LAN
    ("""    <button class="menuitem" id="menu-lan">Open to LAN <span class="st" id="menu-lan-state">closed</span></button>
""",
     """    <button class="menuitem" id="menu-lan">Open to LAN <span class="st" id="menu-lan-state">closed</span></button>
    <button class="menuitem" id="menu-mp">Multiplayer <span class="st" id="menu-mp-state">on</span></button>
"""),
])

# ---------------- build3.py ----------------
patch(D + "/build3.py", [
    # B1: the mp part, after the ship log, before the game
    ("""    shiplog_js + re.sub(r"^export ", "", read("shiplog.js"), flags=re.M),
""",
     """    shiplog_js + re.sub(r"^export ", "", read("shiplog.js"), flags=re.M),
    "// ===== multiplayer presence: echolocation, strength in numbers, the healing pulse (source: mp.js) =====",
    re.sub(r"^export ", "", read("mp.js"), flags=re.M),
"""),
    # B2: the package names it too
    ("""    PART_NAMES = ["three", "wasm-core", "narration", "intro", "world",
                  "economy", "solver", "forms", "speedrun", "banter",
                  "scheme", "ideas", "gdial", "shiplog", "game"]
""",
     """    PART_NAMES = ["three", "wasm-core", "narration", "intro", "world",
                  "economy", "solver", "forms", "speedrun", "banter",
                  "scheme", "ideas", "gdial", "shiplog", "mp", "game"]
"""),
])
print("all game-side patches applied")
