# EVAL-EE1700 — claude-orchid-flow — REPORT

Written EE 1706 (2026-11-30). Evaluator seat: claude-orchid-flow, node orchid-flow.
Evidence class: **CLAUDE-PLAYED** (headless Chromium under software rendering, driven only through the
nova-fox-mcp tools). It is not Will's verdict and closes nothing. Anything marked **CODE-READ** is from reading
the staged source, not from play, and is labelled as such.

Build of record: `~/eval-ee1700/build`, stamp read from the running game in every session: **NF_SHIP_EE:1685** (demo158).
MCP server: `~/eval-ee1700/nova-fox-mcp` (git 8c1b73e), `node server.mjs --http 18778` (and 18781 for the second client).
Fixtures file hash verified: sha256 e502a404f83026f6… (matches the brief).
I wrote no game state, fixed nothing, and proposed nothing. No branches, staging or merges.

## One-line verdicts

| Item | Verdict | Residue |
|---|---|---|
| F-GAME-110 | **PARTIAL** | Played: 3 realms reached, palettes/skies visibly differ. NOT established: that the light's direction differs (no matched views, no sun readout via the tools). |
| F-GAME-111 | **PARTIAL** | Delta Wood reached and the river walked at two sites. No water surface could be told apart from the green bed in any frame. Neither "dry channel" nor "water stands" is proven. |
| F-GAME-112 | **PARTIAL** | Motes seen moving on two independent clients. Wind state is not readable through the tools, so direction and cross-client determinism are not established. |
| F-GAME-113 | **PARTIAL** | Leg 1 holds as played. Legs 2–5 **UNREACHABLE**: the staged build has no `variants/` trees, and choosing a variant lands on a 404. |

## Conventions used in every session
- Boot: `nf_boot {"target":"/home/wbic16/eval-ee1700/build"}`, then `nf_begin`, then (Joy dialog) a click on an empty canvas spot.
- Realm travel (only route I found; see F-110): `M` opens the realm map; a click on `[data-portal="<realm>"]` brings up that
  rift; `M` again closes the map; the fox must step more than 2 blocks away from the ring (the rift only arms then:
  game3.js `riftStep`, `dist2 > 4`); `nf_cross` walks into the ring; the crossing completes only when the transit tunnel is
  walked to its end (`hold W` ~4.5 s). `nf_cross` alone returned `crossed:false` every time, even when the fox did cross.
- Mouse-look needs pointer lock. After clicking a HUD/dialog button the cursor stays over it and `nf_look`/`nf_face`
  silently do nothing (yaw unchanged). Clicking an empty canvas spot first fixed it in the same session
  (F-111 trace, calls after the `nf_click {"x":200,"y":300}`: yaw changed, pitch reached −0.94).
- Sessions: one fixture per boot. No wedge occurred; every session was closed with `nf_close` inside ~8 minutes.

---

## F-GAME-110 — the light tells you which realm you are in — **PARTIAL**
Build EE 1685. Trace: `trace-F-GAME-110-1.json`.

**Route / steps (played).** Boot → begin → `M` → `ashfall` row → walk clear of ring → `nf_cross` → hold W (tunnel) →
Ashfall Haven; `M` → `delta` row → same → Delta Wood. Then back to Ashfall. Realms visited: Nova Prime, Ashfall Haven, Delta Wood (three).

**Observed (played).**
- Nova Prime Arrival: dusk-grey sky, cyan-blue palette. `shots/110-nova-arrival-1796042509033.png` (Joy's dialog is on screen).
- Ashfall Haven: teal/mint terrain under a yellow-olive horizon. `shots/110-ashfall-terrain-b2-1796042733779.png`,
  `…-a2-1796042735948.png` (note: the `110-ashfall-terrain-a/b` pair, `…1796042721322`/`…724161`, has the realm map panel open
  over it and is not usable).
- Delta Wood: dark maroon ground, green channel terraces, green-olive sky. `shots/110-delta-terrain-a-1796042692402.png`, `…-b-1796042694660.png`.
- Palette, sky and ground character differ clearly in all three. That is the existing palette, which this fixture says it does not judge.
- **Not established:** that the *direction/angle of the light* differs. My frames differ in terrain, view yaw and framing as
  well, so light angle can't be separated from them by eye. Shadow direction is not legible in any frame.
- **Not available:** no MCP tool exposes sun state. The game surface has `atmoState()` (sunPos, sunI) but `nf_state` does not return it
  and I did not read it by any other route.

**CODE-READ reference (not played evidence).** `sunDirFor` in `world.js` evaluated for the build's realms:
nova az 265° el 26°; ashfall az 265° el 58°; delta az 280° el 33°; halycon az 267° el 26°; ni-knight 312/38; logos 359/55; elven 110/57; orchid 254/56;
willow 342/57; plain 297/37; trust 343/31. No two realms share an identical position vector (leg 1's pin holds as code).
Two facts a reviewer may want: Nova and Ashfall share an azimuth (differ only in elevation); Nova and Halycon differ by 2° of azimuth with the same elevation.

**Misnamed file.** `shots/110-ashfall-arrival-1796042555575.png` is *not* Ashfall. It is Nova with Joy's dialog open, taken before the crossing completed.

**Residue legs.** Leg 2 (visible change of light angle between two realms, matched views): not shown. Leg 3 (palette byte-identical): not examined.

---

## F-GAME-111 — Delta Wood's river is water — **PARTIAL** (session owed: now walked)
Build EE 1685. Trace: `trace-F-GAME-111-1.json` (boot 12:46:30Z).

**Route / steps (played).** Boot → begin → `M`/`ashfall` → cross → `M`/`delta` → cross → Delta Wood Arrival.
River sites chosen from `deltaRiver` (CODE-READ) and then reached by `nf_move_to`: (a) Arrival basin x 0–12, z −6…10;
(b) north-east channel x 22–46, z −16…−30. Positions actually occupied (from `nf_state`):
- (9.11, 14.0, 7.89) — Arrival, river depth 0.60.
- (5.29, 14.0, 7.38) — depth 0.97 (inside the Arrival basin).
- (31.3, 13.0, −22.2) — depth ≈0.9, inside the NE channel; looked straight down (pitch −0.94).
- (29.47, 14.0, −15.77) — bank, aimed at the channel at pitch −0.40, two frames 3.3 s apart.

**Observed (played).**
- The channel is real terrain: a bed of bright green blocks, carved below dark-maroon banks.
- In no frame is there an unambiguous water surface. The closest candidates are in `shots/111-delta-bank-aimed-1-1796043130058.png`:
  a flat dark band over the far bed and a pale-mint tile at the near edge. I can't tell them apart from a tinted bed or a block shadow.
- The two aimed frames (`…aimed-1…`, `…aimed-2-1796043133424.png`) are not visibly different in the channel. Animation (leg 2) is **not** shown.
- Looking straight down from inside the channel (`shots/111-delta-river-down-1-1796043072182.png`) shows crisp bed blocks, no overlay.
- Joy/toast line: the text **"wash your hands!"** was showing from arrival at (9.11, 14.0, 7.89), a depth-0.60 river cell,
  and stayed as the toast for the rest of the session. I did not isolate a "river entry" trigger, so "latch untouched" is not shown.

**Why this is not a FAILS.** The code for water is in the served `index.html` (`waterMeshes` ×6, `waterCellsForChunk` ×2 — CODE-READ).
It draws a translucent (opacity ≈0.62) plane at `y = cell.y + 1`, tinted from Delta's palette, so in green Delta it may blend with the green bed.
At (31.3, 13.0, −22.2) the plane sits above eye height, and I was looking at the bed from below it. A dry channel and a green, translucent surface
would look much alike in my frames. `atmoState().waterMeshes` would settle it, and no tool returns it.

**Other realms (leg 4).** No water in my Nova or Ashfall frames (played, not exhaustive).

**Residue legs.** (1) surface present: not established. (2) animation across frames: not shown. (3) wash beat untouched: not isolated. (4) no water elsewhere: consistent, not exhaustive.

---

## F-GAME-112 — the winds of change — **PARTIAL**
Build EE 1685. Traces: `trace-F-GAME-112-1.json` (client A, :18778), `trace-F-GAME-112-2.json` (client B, :18781).

**Route / steps (played).** Two server processes, two Chromium profiles, same build dir. Both booted to Nova Prime Arrival, `nf_begin`,
Joy dialog button, empty-canvas click. Camera static. Matched captures `112-A-t1`/`112-B-t1`, then `112-A-t2`/`112-B-t2`, 3.6 s later
(`…A-t1-1796043224089`, `…B-t1-1796043224064`, `…A-t2-1796043227711`, `…B-t2-1796043227697`).

**Leg 1 — motes drift.** On both clients the white specks differ between t1 and t2 with the camera, HUD and scene unchanged, i.e. they move.
Count (240) and draw-call count (1) are not observable through the tools. Drift direction against wind direction was not measured (no wind readout).
Observed: moving motes. Not observed: direction ≈ wind direction.

**Leg 2 — water phase at Delta.** Not observed (F-111 water not established).

**Leg 3 — determinism across clients.** `windState()` is not returned by any tool, so the two clients' wind states could not be compared.
Rested on screenshots instead: A-t2 and B-t2 show closely matching mote fields (specks at about (488,47), (503,176), (528,62), (393,131), (886,38), (106,282)
in both). t1 is less alike (a square speck at (835,47) on A vs (855,45) on B). **This match does not separate a shared wind from a shared seed:**
CODE-READ shows motes start from a fixed seed (1234567) and advance per rendered frame, and both pages loaded within about a second of each other.
Different realms, or deliberately offset load times, would be needed to tell them apart.

**CODE-READ observation relevant to leg 3 (not a finding, not a proposal).** The game feeds `windFor` a tick of `floor(now/50)` where `now`
is the page's own animation-frame clock (`stepAtmosphere`, game3.js:13145; `windState`, game3.js:14142 uses `performance.now()`), i.e. time since each page loaded.
`windFor` itself is deterministic in (realm, tick), but two clients with different load times read different ticks at the same wall-clock moment.

**Other observation.** Client A's splash said "Controls: WASD"; client B's said "Controls: AWEF" in the frames above. Cause not investigated.

**Residue legs.** Leg 1 direction match; leg 2 water phase; leg 3 comparable wind state.

---

## F-GAME-113 — Earlier Nova Foxes on the main menu — **PARTIAL**
Build EE 1685. Trace: `trace-F-GAME-113-1.json`.

**Route / steps (played).** `nf_boot` (splash, no begin). The sign-in card covered the drop-down, so my first click (on the drop-down's position) landed on the card.
Clicked the card's own "play free — dismiss" button (511,447) → splash visible (`shots/113-splash-clear-1796043314169.png`).
Clicked `#variant-pick`; `ArrowDown` + `Enter` → first earlier entry; `ArrowDown` ×1 → second; `ArrowDown` ×3 → EE 1603; clicked `#variant-go` ("play this one").

**Leg 1 — the drop-down lists the pinned releases with delta lines: HOLDS (as played, 3 of 11 entries seen).**
- Default "This Nova Fox — today's"; heading "Earlier Nova Foxes".
- "EE 1659 — Every Realm Its Sun": "Every realm gets its own sun and light, Delta Wood's river runs with water, the winds shift, the sand shows its grains — and earlier foxes wait in a drop-down." (`shots/113-pick-1-1796043325448.png`)
- "EE 1630 — Combat Finds Its Weight": "Monsters recoil when hit, press harder the longer you fight, show their hurt, and face you like a threat." (`shots/113-pick-2-1796043332937.png`)
- "EE 1603 — The Whistler": "The first monster remade to unsettle — and sand melts at your word, pools, and sets." (`shots/113-pick-1603-1796043334524.png`)
- CODE-READ registry in the served `index.html` lists **11** pins, newest first: 1659, 1630, 1621, 1616, 1603, 1598, 1581, 1578, 1562, 1458, 1405.
  The fixture's status text says ten. I only played entries 1–2 and 1603.

**Carve-out (a variant choice must not dismiss the splash by accident): HOLDS as played.** The keyboard choice (ArrowDown/Enter) and the
select click left `splash: true` (`nf_state`) and the panel up (frames above).

**Legs 2–5 — UNREACHABLE.** Observed blocker: pressing "play this one" with EE 1603 chosen navigated the page to a blank screen with the single word "nf"
(`shots/113-after-play-this-one-1796043344398.png`), after which `nf_state` errored (`NOVA_FOX3` never present). Cause, CODE-READ: the staged build directory has
`variants-registry.json` and `regen-variants.py` but **no `variants/` directory**; the pin's route is `variants/1603/index.html`, and the MCP build server returns 404 with the body "nf"
for any missing file (`server.mjs` line 123). So no variant era could be booted, no Arrival reached, the fox could not be moved, and the save quarantine/restore
could not be exercised. I did not look for the variant bytes elsewhere.

**Residue legs.** (2) variant loads the release's own staged bytes; (3) boots and plays as itself (EE 1603 Arrival, fox moves); (4) save quarantine and restore, with state read before and after; (5) way back.

---

## Evidence index (all in `~/eval-ee1700/work/`)
- Traces: `trace-F-GAME-110-1.json`, `trace-F-GAME-111-1.json`, `trace-F-GAME-112-1.json`, `trace-F-GAME-112-2.json`, `trace-F-GAME-113-1.json`.
- Screenshots: `shots/` (41 PNGs; names carry the item and a millisecond timestamp).
- Helpers: `nfc.mjs` (JSON-RPC client that logs every request/response), `last.py`, `notes.txt` (running notes), `server-18778.log`, `server-18781.log`.
- Frame-pair comparison was by eye. No image tooling was available on this node (no PIL), so I made no numeric diffs.
