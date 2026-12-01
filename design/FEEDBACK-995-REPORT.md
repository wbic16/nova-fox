# FEEDBACK-995-REPORT — Nova Fox EE 995 feedback batch (eleven items)

Trigger: Will playtested the EE 995 build (demo26, live) and issued ten directives (eleven items) 2026-11-26 ~21:07 CST. All are build orders in his words.

## Numbering — collision found and avoided (estate precedent)

The brief named the phone-fix build "demo27" and this build "demo28". On the hub, `builds/demo27` is the dev loop's tree — it has since been committed to exo as 630cf54 (demo25 lineage, index sha 0c6ebfa8…, idea-door harness work — NOT a demo26 copy and NOT the phone fix). The phone fix is renumbered to `builds/demo28` (copy of demo26 + phone fixes + inverted playability). Following the estate's collision precedent (demo23→demo24, demo27→demo28): **this feedback build seeds from the phone-fix tree `builds/demo28` once it lands on exo, and builds in `builds/demo29`.** demo26/demo27/demo28 are never edited by this task. (Seed-change instruction from the parent agent, 2026-11-26 21:27 CST, confirms this numbering.)

## Stage log
- EE ~1003: report opened. Phone-fix (demo28) still in flight — pre-fix Jenkins reproduction done (nova-fox-e2e-demo28-touch #1: 11/16), fixes planned in PHONE-FIX-REPORT.md, not yet landed. Polling exo for the demo28 commit; investigation + design legs proceed meanwhile.
- EE ~1005–1010: investigation + design complete (below). Phone-fix gates so far: full suite Jenkins nova-fox-e2e-demo28 #1 = 79/8 (the baseline set); touch probe #2 finished FAILURE on one leg (vault walk to the shaft column, pos −6.3,46,−1.0) — the phone-fix agent is still working it. A dev-loop commit (630cf54, demo27 harness) landed meanwhile — not the seed. Watching specifically for the builds/demo28 commit.
- EE ~1010–1030: still waiting on the seed. Phone-fix touch probe converged 11/16 → 22/6 (#3) → 24/4 (#4) → 24/4 (#5): the remaining four legs are all its IP-1 inverted-rift chain (shaft exit to the vault; vault ring crossing to Ashfall; return landing on the vault ×2). Unit stands 454/454 and the full suite at baseline; the agent is iterating on the IP-1 legs. Seeding early is not an option — items 5+6 rewrite exactly that rift machinery, and forking mid-repair would compound it. Watch restarted.

## The eleven items (Will's words)
1. Intro only plays once per game.
2. Esc menu must actually open (desktop Esc flow + touch menu button).
3. Worlds must be visibly distinct — not coordinate relabels of one template.
4. Quick/easy way to bring up the 10 rift portals (portal panel).
5+6. Traversable rift: warp/wormhole as a cylinder curving spacetime — kaleidoscope of fun-house mirrors; players walk through it like an underground aquarium.
7. Every world gets its own color scheme — ROYGBIV-coded.
8. Joy present, visually, in-world.
9. Enemies spawn at random intervals; once in the player's sphere they never despawn/fade — stay targetable and visible.
10. Powerup pickup: sound effect + center-screen text announcement.
11. A small sword placed near the player's spawn, immediately, pickable-uppable.

## Investigation log

### Item 2 — Esc menu: DIAGNOSIS CONFIRMED (code-provable)
The menu machinery is complete (demo13, merged demo24): `openPanel/closeMenu/handleMenuKey`, `case "Escape": toggleMenu()` in the keydown dispatch, and a `#btn-menu` ghost button (page3.html:616, click handler game3.js:5366). The failure is the pointer-lock seam, exactly the one demo13's report named but did not close: clicking the world requests pointer lock (`lockPointer()`); while locked, the browser **spends Esc on exiting the lock and the page never receives the keydown**. The `pointerlockchange` handler (game3.js:5417) only sets `pointerLocked = false` — nothing opens the menu. So from actual gameplay, Esc = silently lose mouse-look, no menu. Will's report verbatim.
FIX: on `pointerlockchange`, when the lock is LOST while in-world (not splash, no menu panel already open, console closed, no binding capture), open the menu (`openPanel("menu")`). When the menu closes via its "back to the world" path or Esc while unlocked, re-request the lock from that user gesture (the existing `lockPointer()` already swallows the post-Esc re-lock cooldown rejection). Touch: `#btn-menu` already exists — verify it fires under the phone-fix TOUCH_UI regime in demo28 and pin it in the probe; it stays the touch route, labelled "menu (Esc)".

### Item 1 — intro once per game: DIAGNOSIS CONFIRMED
The guide (Joy's lesson, GUIDE at game3.js:3680, wake = N-01) keeps `guideStep/guideDone` only in memory (state init: `guideStep: 0, guideDone: false`) — never persisted. Every load restarts the lesson from "Wake up, Fox!" no matter how long the player has played. (The Arrival film is separate: opt-in by aiming at the intro screen — not autoplay, untouched.)
FIX: persist `{step, done}` at `nova-phox-guide` (the LS pattern `state.introduced` already uses), restore at boot, save on every advance/dismiss, and add the key to `startNewGame`'s reset list (game3.js:5187) — so the intro plays exactly once per game: a new game replays it; a continuing game never does.

### Items 3+7 — identical worlds: DIAGNOSIS CONFIRMED
- Terrain: `heightAt` uses ONE formula for every realm (11 + n1·7 + n2·2.5, per-realm seed) except Ashfall (ridged). Same landform language everywhere; only the noise layout differs.
- Dressing: `baseBlockAt` gives every non-Ashfall realm the identical grass/moss/sandstone/dirt/stone; `genChunk` grows crystal spines everywhere and plants bare trunks everywhere (canopy only in Nova).
- Palettes exist per realm (REALM_PALETTES) but were tuned as departures, not as a rainbow; and **eight realms are shut** (`open: false`) — unreachable at all.
FIX: per-realm terrain profiles + ROYGBIV palette re-code + all ten realms opened (below).

### Item 4 — portal panel: DIAGNOSIS
Tunes reach only Nova↔Ashfall (BRIDGE_CHORD in `chordTarget`); every other chord opens an in-realm pocket. The realms panel (M / btn-realms) is display-only. `portalDestInfo` already lands any realm target at its Arrival (fallback {8,8}), and `openRift({type:"realm", realmId})` plants both ends — the machinery for the panel already exists; only the panel action and the realms' `open` flags are missing.
FIX: the realms panel becomes the portal panel (design below).

### Items 5+6 — rift traversal: current state
A rift is a ring + live-view disc (`showRiftEnd`); stepping into the disc's radius teleports instantly (`riftStep` → `crossThroughRift` → `doCross`). No passage exists. Design below.

### Item 9 — enemies: DIAGNOSIS CONFIRMED
- Spawn: only at scroll genesis (one surface familiar per new scroll, seeded) — no ongoing spawns.
- Fade: every tick advances `m.phase = (phase+1) % 3`; `monsterVisible` = phase 0 only (wisp excepted). Enemies literally blink out of the world two ticks in three; strike targeting (`familiarSeen` = monsterVisible || Fox Vision) blinks with them.
- Despawn: a familiar resting at its rise-place, unwatched (player ≥2 scrolls away or in another realm), for >150 ticks is removed ("sinks back into the dark", v5 feedback #1).
FIX: engagement latch + random-interval spawns (design below).

### Item 10 — powerups: current state
Pickups exist (ITEM_DEFS: the Star Lance + three charms, `pickupItem`): walk-into → `sfx.chime()` + a two-note melody + a **toast** (bottom text). No center announcement, no dedicated powerup sound.
FIX: dedicated `sfx.powerup()` + a center-screen announcement card on the warp-text method (`#warpcard` pattern, own card `#powercard`), naming what was found; the toast keeps the blurb.

### Item 11 — small sword: current state
The only weapon is the Star Lance (ITEM_SPOTS: nova 15,12 — in sight of Arrival at 8,8, but it is the Lance, with its own canon weight and dormant-tier baggage). No small sword exists.
FIX: new item `sword` — "the Small Sword" — ITEM_DEFS + ITEM_SPOTS at nova (11,10), a few steps from Arrival; weapon below the Lance (range 4.5 vs bare 4.4 is wrong — see build notes: bare strike range is 4.4/damage 1; the sword gets range 5.2, damage 1, and `applyItemEffect` never downgrades a held Lance). Own mesh in `buildItemMesh` (blade/guard/grip in the lance's glow idiom, smaller). No tiers, no price — it is found, not sold. The Lance is untouched.

### Item 8 — Joy visual: current state
Joy exists only as voice (narration queue, `narration.speakingId`) and guide text. No mesh, no presence. Design below.

## Design — per-item build plan

### Item 4 — the portal panel (realms panel, upgraded)
- All ten ranch realms get `open: true`; the panel lists all eleven realms in **rainbow order** (below), each row: color chip (the realm's band color), name, status ("you are here" / "bring up its portal").
- Choosing a row (click/touch, or arrows + Enter while the panel is up) closes the panel and calls `openRift({type:"realm", realmId})` — the rift stands a few steps ahead wearing that realm's color, exactly like a tune-opened rift, and the walk-through (items 5+6) takes the player there. Nova Prime's row works from anywhere (the way home).
- The panel keeps its existing doors: M key, btn-realms touch button. One action from panel-open to a standing portal — that is the "quick / easy way".

### Item 7 — ROYGBIV coding (ten realms, one rainbow)
The atlas tiles sit on a ~210° blue register; a realm's band is set by its atlas hue-rotation = bandHue − 210°, with accent/fog/hemi/sun tuned onto the same band. OLED-dark discipline kept; fog/accent/hue stay pairwise distinct (existing unit pins).
| Realm | Band | Accent | Atlas hue |
|---|---|---|---|
| Trust Fall | RED | #ff2e2e | 150° |
| Ashfall Haven | ORANGE | #ff7a00 | 180° |
| Logos Prime | YELLOW | #ffd21f | 205° |
| Best Willow | CHARTREUSE (yellow→green) | #b6ff2e | 230° |
| Elven Path | GREEN | #2eff7a | 270° |
| Delta Wood | TEAL (green→blue) | #00ffd0 | 325° |
| Halycon Vector | BLUE | #3fa9ff | 10° |
| Ni-Knight | INDIGO | #6a5cff | 45° |
| Orchid Flow | VIOLET | #b45cff | 75° |
| Plain View | WHITE — all bands at once (its no-hue identity, kept: sat 0.12) | #f2f2f2 | 0° |
Nova Prime keeps the home v4 palette (cyan — home is the reference, not a stop on the rainbow).

### Item 3 — distinct worlds (terrain profiles, world.js)
A `REALM_TERRAIN` table keyed by realm: height language + surface dressing + tree form. **Nova and Ashfall reproduce their current generation exactly** (the played world and its scars/overrides stay valid; their profiles encode the existing formulas).
- **Ni-Knight (indigo):** terraced plateau — heights quantized to steps of 3, STONE surface, standing stone pillars instead of trees.
- **Logos Prime (yellow):** wide mesas — long-scale noise, heights quantized to steps of 2, SANDSTONE surface, sparse snags.
- **Elven Path (green):** deep shade — gentle rolls, MOSS-dominant surface, dense tall trees with full canopies.
- **Orchid Flow (violet):** low meadow — small amplitude, GRASS surface, growth blooms frequent (bloom threshold eased for orchid only), few trees.
- **Halycon Vector (blue):** ice flats — very low amplitude at long scale, SANDSTONE-pale surface (reads as snow/ice under its pale light), no trees.
- **Delta Wood (teal):** river country — a winding channel carved by a second noise (columns in the channel drop to a sandstone bed), medium trees.
- **Best Willow (chartreuse):** rolling hills, GRASS/MOSS surface, willow trees — taller trunks, wide drooping canopies (canopy radius 2).
- **Plain View (white):** the plain — amplitude ~1 at vast scale, GRASS, rare trees, standing stones stay.
- **Trust Fall (red):** cliff country — ridged heights at higher amplitude (Ashfall's ridge, pushed), REDROCK/BASALT strata dressing (its own palette makes it read red, not ember).
Implementation: `heightAt` reads the profile (mode: roll/ridge/terrace/flat/channel + params); `baseBlockAt`'s surface branch reads the profile's surface rule; `genChunk`'s tree pass reads tree density + canopy style. Dungeon/vault/Arrival rules unchanged and Nova-only where they already are.

### Item 9 — enemy lifecycle (world.js tick + spawnMonster)
- **Engagement latch:** in the monster step, when a surface familiar is within FAMILIAR_RANGE_CELLS (48 cells — "the player's sphere", the same radius Fox Vision and the haunt already use) of the player, set `m.engaged = true` — permanent for that monster's life. Engaged monsters: phase stops advancing and pins to 0 (always visible — `monsterVisible` true, render opacity 1, strike targetable via `familiarSeen`), and the reaper skips them (no sink-back despawn, ever). Unengaged monsters keep the v5 behavior exactly (Will's sentence scopes the change to sphere-entered enemies). The guardian and the wisp are untouched (the guardian never faded by phase in its hall role — it is `kind:"guardian"`, excluded from the latch's phase pin? No: the latch applies to surface familiars; guardian/wisp behavior unchanged, stated plainly).
- **Random-interval spawns:** a spawn clock on the subspace: `nextSpawnAt` drawn per spawn from a seeded RNG over an interval range (240–720 ticks ≈ every 8–24 s at the game's ~30 ticks/s — verify tick rate in build; the draw is irregular by construction). On the clock, if the player is in a realm and fewer than 5 unengaged+engaged surface familiars haunt the player's neighborhood, spawn one at a seeded cell 18–40 cells from the player (inside the sphere's approach, outside striking reach), on passable ground (`_monsterPassable` rules). It rises unengaged; entering the sphere latches it like any other.

## Design — traversable rift (items 5+6)
**The object:** when a rift link stands, each end keeps its ring (Leg A geometry, destination accent). The disc stops being a teleport trigger and becomes a **door into the wormhole**: stepping into the disc (the existing trigger: disc radius + |dy| gate + armed) begins a **transit** instead of `crossThroughRift`'s instant jump.

**The passage:** a dedicated pocket built in the current realm's space at a reserved far scroll (the transit scroll, placed far outside play: scroll (512, 512) of the realm the fox is leaving — chunks there are generated on demand like any other; nothing in play reaches it). In it stands the wormhole: a straight cylindrical tube, ~16 blocks long, radius ~2.2, axis along +X:
- **Walls:** an open-ended cylinder mesh (THREE.CylinderGeometry, openEnded, BackSide) wearing a generated kaleidoscope texture — a canvas of mirrored triangular rainbow wedges (fun-house mirror tiling), repeated around and along the tube, its colors blending from the entry realm's band at the mouth to the destination's band at the far end (two textures cross-faded by a second, destination-tinted cylinder segment, or vertex-colored gradient — build-time call, simplest that reads).
- **Motion in the glass:** the texture offset scrolls slowly toward the far end and its hue cycles a few degrees per second; three torus ribs inside the tube (entry band, mid blend, destination band) turn slowly — spacetime visibly curving around the walker.
- **The aquarium:** the tube is glass, not wall — outside it there is no world, only the rift void: a dark field of slow motes (Points) in the two realms' colors, drifting. You see out; there is nothing to stand on but the tube's floor path: a walkway strip along the tube's bottom (solid blocks laid in the pocket, or a mesh floor with collision via a floor clamp inside transit — build uses real blocks in the pocket so physics/collision are the game's own).
- **Entry:** transit start records the link + end + the carried-monster set (as `crossThroughRift` computes it), places the fox at the tube's mouth on the walkway, facing down the tube. Gravity inside is the tube's own (normal) — the wormhole's frame, restored on exit. The world rift stays standing (leash suspended during transit; a 90 s transit ceiling returns the fox to the entry end's ground, rift still standing).
- **Exit:** at the tube's far end stands the exit ring + disc wearing the destination's accent, its disc showing the live portal view of the destination landing (the existing portal-view machinery, retargeted). Stepping into it completes the crossing: exactly `crossThroughRift`'s arrival (doCross viaLink / same-realm step-out, carried monsters, showRiftEnd of the other end) — the door you exit is at your back, as today.
- **Turning back:** stepping back into the ENTRY disc from inside returns the fox to the entry end's ground, no crossing, rift still standing. A wormhole you can walk out of is a door, not a trap.
- Monsters keep their own instant blunder-crossing (they are of the dark; the passage is the player's) — unchanged.

**Why a pocket, not in-place:** the ring stands on arbitrary terrain (slopes, the vault, the hall mouth); a 16-block horizontal tube from the ring would intersect the world. The pocket keeps the passage identical everywhere, keeps physics real (blocks, walking, jumping), and keeps the world rift's placement rules untouched. The cost — a loading-free teleport into the pocket at entry — is masked by the existing `flashPortal()` seam flash.

## Design — Joy, visually (item 8)
**Choice: an aperture wisp.** A small hovering companion built from the game's own glow idiom: a bright core (small octahedron, warm white-cyan) inside a thin turning ring — an aperture — Joy's title made visible ("Joy, your aperture shift"). She hovers at the fox's shoulder (offset behind-right of the facing), follows with a soft lag (lerp, never a snap), bobs gently, and **brightens and opens (ring scale + emissive up) while she is speaking** (`narration.speakingId` non-null) — you can see her talking. During the guide she stays closer (she is teaching); after handover she keeps a looser orbit. She is not a monster: no phase, no strike target, no collision — a presence. Why this form: the world already speaks in rings (rifts, the aperture of the intro screen) and glow-gems (items); a disembodied voice was the gap Will named — a small aperture of light is Joy in the world's own vocabulary, cheap to render (two meshes), and readable at phone size.

## Build log
- **SEQUENCING CHANGE (Will, 2026-11-26 22:12 CST, verbatim): "when work is queued, don't wait to get started — plan to implement and then immediately rebase — dispatch demo29 now."** The wait for demo28 is over: demo29 seeds NOW from the current exo lineage (demo26 + GTM), builds in full, and REBASES onto demo28 the moment it lands (fetch, replay, preserve both sides, re-run unit + Jenkins legs before stamping/staging; before/after counts recorded here).
- Build runs in an isolated hub clone (~/nf29) — the shared ~/nf-repo working tree is the phone-fix agent's active surface (untracked builds/demo28) and is not touched.
- Seed verified: builds/demo29 copied from engine/integration @ origin/exo 0b2222f; GTM snippet (GTM-WKWHLW6B) inserted into page3.html head (it lived only in demo26's built file — a rebuild would have dropped it); unmodified build = seed bytes + exactly the 6 GTM lines. Unit baseline 435/435.
- All eleven items implemented (world.js: realms open ×11 + ARRIVALs, ROYGBIV palettes, REALM_TERRAIN + per-realm surfaces/tree forms, sword def+spot, engagement latch + random rises, transit pocket generation; game3.js: guide persistence, Esc-via-unlock + relock, portal panel, transit machinery, Joy wisp, powerup sound+card, sword hand/mesh/strike; page3.html: #powercard, realm chips, panel copy).
- **Regression proof:** a sampling harness (heights, surface blocks, full chunk hashes over Nova + Ashfall) run against the seed's world.js and demo29's — byte-identical output after one fix (Ashfall's historical heightAt returns before the Deep Stone barrow bump; the shared tail had applied it). The played worlds did not move.
- Two forked-context captures proved stale against the files (renderRealms status line; the whole rift API — real one is state.riftLink + state.rift view record + crossThroughRift(carriedPre)); the transit block was rewritten against the real API, and a completed transit arrives through crossThroughRift itself with the carried list computed at step-in. CHUNK is 16, not 32 (pocket chunk coords corrected in pins).
- Unit: **466 passed, 0 failed** (435 baseline + 31 new pins; one pre-existing pin updated — the home scroll now also places the sword, item 11 working as stated).
- E2E: tree synced to /home/wbic16/nf-repo/builds/demo29 (Jenkins execution surface; sha256 matches the clone build 634c83bb…). Jenkins job `nova-fox-e2e-demo29-probe` disk-installed (one-shot TimerTrigger 22:40 hub time; Jenkins restarted to load it, the estate's pattern tonight). Full-suite job follows the probe.
- demo28 status at last check (22:34 hub): still NOT on origin/exo (HEAD 0b2222f) — the rebase leg remains pending its landing.
- **Probe run #1 (22:40): 21 passed, 2 failed** — the walk through the passage never completed; the abort leg then crashed on a null panel row (cascade). Debug probes (velocity injection + exception capture) found the root cause: **`sfx.rift is not a function`** — beginTransit called a sound method that does not exist; the TypeError propagated through animate and killed three.js's animation loop permanently (velocity injected afterward never integrated; position frozen at placement). Fixed: `sfx.rift()` → `sfx.portal()` (the door sound openRift itself uses). Unit still 466/466; tree resynced (sha256 2374c826…).
- **Probe run #2 (23:06): 29 passed, 0 failed** — all legs green: Joy at the shoulder + follows the walk; ROYGBIV accents + Trust fog; Small Sword pickup + powerup card; guide persists across reload (intro does not restart); menu via touch button AND via Esc/pointer-unlock, closes both ways; portal panel 11 rows / 10 portals; Ashfall ring planted; walk-through transit begins (not a teleport), pocket is elsewhere, crosses to Ashfall Haven; second transit aborted by stepping back, uncrossed; door re-arms after stepping clear; walk home crosses to Nova Prime; sphere-entered enemy engaged + visible + stays visible/targetable; zero console errors.
- Full suite: Jenkins job `nova-fox-e2e-demo29` disk-installed (cdp_test3.mjs, one-shot 23:12 hub), running.
- **INFRA UPDATE (parent, 2026-11-26 23:11 CST): the Jenkins LDAP realm is FIXED** — uid=admin exists, token-authenticated REST verified working (whoAmI 200, REST trigger 201, nova-fox-e2e #11 started). Direction: trigger e2e through the REST API / hub-japi.sh from now on; STOP disk-installing one-shot jobs and STOP restarting Jenkins (restart churn killed other builds' runs tonight). The demo29 full-suite job above was installed and fired before this update arrived; it is running to completion as-is. Any re-runs will go through REST. If a REST trigger fails, it gets reported here rather than silently falling back to a disk install.
- demo28 status at 23:10 hub: STILL not on origin/exo (HEAD 0b2222f, no builds/demo28 commits). The rebase leg remains the one open item; demo29 ships on the demo26+GTM lineage it was built on, and the rebase is owed the moment demo28 lands (before/after unit counts to be recorded here: demo29-on-demo26-base = 466; demo28's own base = 454).

## Gates
- Unit (demo29 tree): **466 passed, 0 failed** (demo26-lineage baseline 435 + 31 new pins; 1 pre-existing pin updated for the sword at spawn). Re-run post-stamp: 466/466 in both builds/demo29 and engine/integration.
- Jenkins probe (nova-fox-e2e-demo29-probe #2): **29 passed, 0 failed** (run #1: 21/2 — sfx.rift defect, fixed).
- Jenkins full suite (nova-fox-e2e-demo29 #1): **79 passed, 8 failed = the baseline set, verified by direct log diff** — demo26's, demo28's, and demo29's logs fail the identical 8 legs word-for-word (the harness-environment portal cluster). No leg that passed on the seed fails in demo29.

## Ship record (EE 1023, 2026-11-26 23:17 CST)
- Stamped NF_SHIP_EE:1023 — exactly one occurrence in game3.js and in the built index.html; GTM-WKWHLW6B present (1).
- Commits on wbic16/nova-fox@exo: **0ae6f78** (demo29 tree + engine/integration sync) and **47a60e6** (docs/FEATURE-STATUS.md: 9 new SHIPPED-STAGED rows + Esc row fix evidence). Pushed (fetch+rebase clean, never forced); ls-remote verifies exo = 47a60e6337362eb6cb1b339794dff3ecf6220d8f.
- Staged hub→awsbox at `~/fox-phext-launch/site/index.html`, superseding the demo26 staging. **sha256 4c0e795e71110dd178146e1133309f9109e3ddf995e0f6be30078bbc26e575a7 both ends** (7,125,824 B). NOT installed into the webroot — Will's sudo step: `sudo install -o www-data -g www-data -m 644 ~/fox-phext-launch/site/index.html /sites/web/fox.phext.io/index.html`.
- **The one open leg: the demo28 rebase.** demo28 had still not landed on exo at ship time (origin/exo was 0b2222f before this push; no builds/demo28 commits). Per Will's dispatch-now ruling, demo29 shipped on its demo26+GTM lineage. When demo28 lands: fetch, replay demo29's changes over it preserving demo28's phone fixes (console close/input release, touch rift entry, small-screen layout, gravity traversability), re-run unit (expected ≈ 454 + 31 − overlaps) and both Jenkins gates via REST (LDAP fixed — hub-japi.sh; no disk installs, no Jenkins restarts), re-stamp, re-stage.
