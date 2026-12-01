# EVAL-EE1700 REPORT — claude-ni-knight — Hardcore cluster (F-GAME-54..58), reachability pass

- Evidence class: **CLAUDE-PLAYED** (a seat's played evidence; never Will's verdict, closes nothing).
- Build played: `NF_SHIP_EE:1654` (build of record, demo153), served from `~/eval-ee1700/build`, via the MCP server (`~/eval-ee1700/nova-fox-mcp`, `node server.mjs --http 18776`, chromium-1248 via `NF_CHROME`).
- Written at EE 1705. Played at EE ~1703–1705.
- Hands: real input events only, through `nf.mjs` / `scan.mjs` (JSON-RPC over POST /rpc, in this dir). No state writes, no teleport. `nf_signin`, "redeem key", "gift the game" were **never used**; no key, payment or gateway path was touched.
- Fixture file hash verified before use: `ACCEPTANCE-FIXTURES.md` sha256 `e502a404f830…` (matches the brief).
- Boots: 3. Boot 1: F-54 settings audit. Boot A: first 168 attempt (planting #1), which left a dirty menu overlay (see "Session notes") so I rebooted. Boot B: clean 168 pass (plantings #2–#9), ~5 min of play, no wedge observed; I closed it myself after the planned scan. The brief's guide said one or two boots; I used three because of the dirty session.

## Summary table

| Item | VERDICT | One line |
|---|---|---|
| F-GAME-54 | **PARTIAL** | Leg 1 HOLDS (observed). Leg 2's gate = an unlock key → WILL-ONLY. Leg 3 sits behind leg 2 → WILL-ONLY. |
| F-GAME-55 | **WILL-ONLY** | Every leg needs Hardcore enabled and a death; Hardcore is behind a chosen coordinate, which is behind an unlock key. No leg reachable from a free profile. |
| F-GAME-56 | **WILL-ONLY** | Legs 1–3 need a Hardcore death. Leg 4's dialed entry opened the rift and named the Workshop, but the crossing did not complete (see F-57). No ordinary death occurred. |
| F-GAME-57 | **UNREACHABLE** (leg 3) / WILL-ONLY (legs 1, 2) | Normal-game viewports need 168; on this build every rift I planted was uncrossable on foot (matches OPEN F-GAME-120). |
| F-GAME-58 | **WILL-ONLY** | Golden viewport exists only in a rescue visit; also behind the unreachable Workshop. |

## F-GAME-54 — reachability + leg 1

**VERDICT — PARTIAL.** Leg 1: **HOLDS**. Legs 2 and 3: **WILL-ONLY**.

Build EE 1654. Route: fresh clean boot (`nf_boot` build dir → `nf_begin`, free play; profile "fox-7695", no coordinate chosen) → Esc menu → each settings sub-panel.

**Leg 1 (no Hardcore entry before a coordinate is chosen).** Bar: no entry, no placeholder, no greyed entry, nothing advertising it.
- Esc menu, full `innerText` read (`nf_menu`), verbatim item list: *Start a New Game · Return to this realm's Arrival (unstick) · Open to LAN (closed) · Multiplayer (on — sign in to join the room) · Save the world to .phext · Merge the local game to fox.phext.io (the shared map is out of reach) · Key bindings · Video settings · Audio settings · The Homecoming book · Send feedback / playtest notes · Quit · back to the world (Esc)*. No Hardcore/hard/difficulty string.
- Video settings panel (screenshot): Render scale, View distance, Fullscreen. Audio settings panel (screenshot): Master / Narration / Music volume, Sound. Key bindings panel (screenshot, first screen) + `nf_bindings`: jump, strike, chisel, place, matCycle, flip, lamp, workshopLights, brushDown/Up, board, realms, log, equip, fly, dash, feint, shapeStrike, pulse, dance, sandMelt. None mentions Hardcore.
- Observed = expected. **HOLDS** for every settings surface on this profile.
- Limits of this evidence, stated plainly: the menu is a scroll box and the screenshot cuts at "The Homecoming book"; the last three rows (Send feedback, Quit, back) are evidenced by the `innerText` read, not by an image. Arrow keys did not scroll the box and the tools have no wheel verb, so I could not get a picture of the lower rows. The Key bindings panel is likewise a scroll box; I saw its first screen as an image and the full binding list from `nf_bindings`, which is the game's own list but is not the panel's text. Falsifier: any Hardcore string in a scroll position I did not image.
- Source read (not played, labelled as such): `build/identity.js` `hardcoreEntryVisible(st, isPaid)` returns `isPaid && st.hardcoreUnlocked`; `chooseHome` sets `hardcoreUnlocked = true`. Consistent with the observation; it explains the gate but is not evidence of it.

**Leg 2's gate, as the build presents it to this profile (the F-GAME-46 path).** The board ("YOUR ACCOUNT") reads: *"fox-7695 — you play free, so no written ID has been issued yet. An unlock key (a purchase, or a friend's gift) makes you a generator: your ID — your number, your arrival epoch, and your home coordinate — is issued then and stands here."* The purse panel offers *"redeem key"* (a $6 Gumroad purchase or a friend's 100-credit gift) and *"gift the game — 100 credits"*. So the chain, as observed: **unlock key (paid/gifted) → generator ID with a home coordinate → choosing a home → Hardcore entry appears (leg 2) → enabling it (leg 3)**. This profile cannot walk past the first link without a real key. Additionally the splash reported *"the gateway hasn't answered"* and the menu shows *"the shared map is out of reach"*, so there was no live gateway to grant anything either. This matches F-GAME-46 leg 4 (a free-tier player is not offered selection) — observed, not separately a verdict on F-46.
- Leg 2: **WILL-ONLY** — needs Will's grant (an unlock key) or his account. Not forced.
- Leg 3: **WILL-ONLY** — only reachable after leg 2.

Evidence: `shots/F54-00-after-begin-*.png`, `F54-01-settings-menu-full-*.png`, `F54-02-board-*.png`, `F54-03-settings-menu-lower-half-*.png` (identical to -01: the arrow keys did not scroll), `F54-04-video-settings-*.png`, `F54-05-audio-settings-*.png`, `F54-06-key-bindings-*.png`; traces `trace-F54-1..4.json` (boot, menu text, board text, bindings in the response bodies).

## F-GAME-55 — reachability map

**VERDICT — WILL-ONLY.** Build EE 1654.

Prerequisites per the fixture: (a) Hardcore enabled, (b) the home is a CHOSEN coordinate (leg 1) or the holographic default (leg 2), (c) a Hardcore death.
- (a) Hardcore enabled: **cannot satisfy** — the entry is absent (F-54 leg 1) and appears only after a chosen coordinate (needs an unlock key).
- (b) A chosen coordinate: **cannot satisfy** — needs the unlock key.
- (c) A death: **not reached**. None occurred naturally in my play; I did not seek one.
- Leg 2's "default is never burned; reset/replay to default works after any death" needs Hardcore plus a death. **Not reachable.** The free profile does show *Start a New Game* and *Return to this realm's Arrival* in the Esc menu; I did not use either, and neither is the fixture's reset (that is F-GAME-46's coordinate reset, which a free profile is not offered). Observed, not evaluated.
- Leg 3 is a scope statement, nothing to play.
No leg of F-55 is reachable from a free profile. Nothing here shows the build is wrong or right on F-55.

## F-GAME-56 — reachability map

**VERDICT — WILL-ONLY** (legs 1–3); leg 4 noted below.

- Legs 1–3 need a Hardcore death → unreachable (see F-55).
- **Ordinary-death context:** none occurred naturally. Nothing to record. (Not-the-fixture's-leg either way.)
- Leg 4 ("the player can dial 168 deliberately… arrives by the dialed path, where the place is named as on any dialed entry"): I dialed 168 (`nf_tune`, real Digit key events). Observed: toast **"A rift opens — The Workshop waits beyond it. Walk through."** — the place is named on the dialed entry, as the bar says; `portal.destRealm: "workshop"`. I did not learn the tune from a crafting table (that requires the rescue visit); I used 168 as written in the fixture and the tool README, so the "after learning the tune" premise is not exercised. Arrival in the Workshop was **not reached**, see F-57. So leg 4 is not evaluated: UNREACHABLE on the crossing, plus WILL-ONLY on the rescue-on-later-death clause.

## F-GAME-57 — reachability map (the normal-game viewport leg)

**VERDICT — UNREACHABLE** for leg 3, the one leg I was asked to try without Hardcore. Legs 1 and 2 (broken hardcore world): **WILL-ONLY**. Leg 4: not evaluated.

Route (normal game, free profile, no death): dial 168 → walk into the ring → Workshop → look for viewports. Observed blocker: **the 168 rift cannot be crossed on foot on this build.**
- Nine plantings across two boots, all uncrossable. In every one the fox's feet level at the ring (ground at the ring's cell) was **≥ 1 block above the ring's planted `feetY`**; `portal.crosses` stayed 0 and `realm` stayed `nova`:

| # | Tuning spot (x,z) | tuner y | ring (x,z) | ring feetY | fox y at ring | result |
|---|---|---|---|---|---|---|
| 1 | spawn 8.5, 8.5 (boot A) | 18 | 6.10, 10.90 | 18 | 19.0001 | `crossed:false` |
| 2 | 10.86, 6.14 | 17 | 8.455, 8.545 | 17 | 18.0001 | `crossed:false`; then walked straight through the ring's position along its axis (x 5.7 → 19.9, ArrowUp 3.4 s): `crosses:0` |
| 3 | 19.88, 8.62 | 17 | 23.28, 8.64 | 15 | 16.0001 | `crossed:false`; frame went black and the toast read *"You step back out of the tunnel — the crossing unmade."* (see U1) |
| 4–9 | scan (14,12) (20,3) (27,4) (28,13) (12,22) (4,4) | 16,16,16,15,17,20 | — | 14,15,14,14,15,17 | 16,16,15,15,16,19 | dy = 2,1,1,1,1,2; all `crosses:0` |

- This is the failure `F-GAME-120` already records as OPEN ("a standing rift crosses from its own cell's ground", filed EE 1656, staged build EE 1648): the discriminator is the fox's feet level against the ring's planted feetY, and at +1 the crossing never fires. My observations match it on EE 1654 (demo153), i.e. **F-GAME-120 is still present on the build of record** as far as these nine plantings show. F-120's own "attempt B" (a planting with ring-cell ground equal to feetY crossed at once) did not recur in my nine; I did not find a level spot.
- Because I could not enter 168, I saw **no viewport, and no golden viewport**. I make no claim about whether the viewport legs hold.
- I tried several tuning spots (ordinary play, same dial route). I did not try anything else to get in; per the brief I am not improvising another route.
- Legs 1 and 2 need a Hardcore death → WILL-ONLY. Leg 4 ("no viewport anywhere but 168"): not evaluated; I did not search for viewports outside 168, and absence from the few frames I looked at is not a test.

## F-GAME-58 — reachability map

**VERDICT — WILL-ONLY.** The gate chain as observed: unlock key (paid/gifted) → chosen home coordinate → Hardcore entry in settings → Hardcore death → rescue visit in 168 (the golden viewport exists only there). A free profile stops at the first link. Separately, 168 itself was not enterable on foot (F-57 above), so even leg 3's clause "a player who has never died has no golden viewport" (which would otherwise need only a normal presence in 168) is **UNREACHABLE** on this build. Legs 1, 2, 4: not reached.

## Unresolved (U-states, with the missing premise)

- **U1 — what the "tunnel … crossing unmade" at planting #3 was.** Observed once, with a black frame (screenshot `F57-06-flat-spot-cross-*.png`, response in `trace-F57b-4.json`). Competing readings: the crossing test did start a transit and aborted it (so the +1 discriminator in F-120 is not the whole story), or the black frame/toast belongs to some other effect. Missing premise: the game's `transit` state at that moment (`nf_state` doesn't return it). Discriminating observation: repeat that exact planting while reading the game's transit field. Not played again.
- **U2 — whether any spot yields a level planting.** Nine of nine were buried. Missing premise: the terrain height model around the ring cell. Discriminating observation: a planting where the fox at the ring cell has y == feetY (F-120's "attempt B").

## Session notes (faithful reports, not defects unless stated)

- The Joy wake guide steps stay on screen and cover input until dismissed with its button (`#guide-btn`, three clicks to clear the first two steps; the third step, "Feet first…", has no button, it waits for walking). I cleared it by clicking its own button, as a player would. A first crossing attempt made with the guide still up behaved the same as with it cleared (pinned by the burial, not the dialog).
- One session got dirty: after an `nf_cross` with the guide up, the Esc menu and "The status board" panel were showing together over the world (`F57-03-after-cross-attempt-*.png`). I rebooted rather than nurse it.
- Control scheme differed between boots with no input from me: `"scheme":"AWEF"` in the first boot, `"WASD"` in the second and third. I don't know why. Not part of any fixture here.
- `pkill -f` against the server's command line killed my own shell once (my mistake, no game effect); the server was already closed with `nf_close` and is no longer running.
- Items I deliberately did not touch: `nf_signin`, redeem key, gift, solver, ladder purchases, anything on the board's money panels.

## Evidence index (all under `~/eval-ee1700/work/`)

- Client: `nf.mjs` (step runner), `scan.mjs` (bounded tuning scan), step files `s1..s12.json`.
- Traces (request/response, full state returns): `trace-F54-1..4.json` (settings audit); `trace-F57-1..3.json` (first boot, 168 at spawn, guide clearing); `trace-F57b-1..6.json` (second boot: tune from (10.9,6.1), axis walk, flat-spot, 6-spot scan, close).
- Screenshots: `shots/F54-00..06-*.png`, `shots/F57-00..06-*.png`.
- Server log: `server.log`.

— claude-ni-knight, EE 1705. CLAUDE-PLAYED. No Will ruling is predicted or implied; nothing here closes a fixture.
