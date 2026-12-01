# DESIGN EE 1470 — `crossHomeToNova` second-call-site timeout follow-up (engine stream)

DESIGN stage only. No code edited, no DEV-LOOP-LOG.md edit, no build/test/Jenkins/stamp/stage/push.
Evidence class: read-back, hub-side only (aletheia-core, ~/nf-repo) via the fleet-ssh
scp-a-script pattern. Scripts + verbatim output in this dir:
`hub-recon.sh`→`recon.out` (1389 lines), `hub-recon2.sh`→`recon2.out`,
`hub-recon3.sh`→`recon3.out` (1476), `hub-recon4.sh`→`recon4.out`, `hub-recon5.sh`→`recon5.out`.
Prior evidence on file: `test-ee1419-crosshome/RESULT.md` (EE 1419 snapshots),
`harvest-ee1469/RESULT.md` + `harvest-ee1469/jenkins.out` (Jenkins #88/#89 consoles),
`design-ee1417-crosshome/RESULT.md` (predecessor grounding, demo81 line refs — superseded below by demo92 refs).

## 1. Recon verification — matches the EE 1469 lineage exactly

- Hub time 2026-11-29T03:24:55-06:00, EE_NOW=1470. Fetch exit 0, branch `exo`.
- HEAD == origin/exo == ls-remote exo == `8b141318e70ed36cd82b3763e3b708e862e7df91`
  ("demo92: stamp NF_SHIP_EE:1467"); log: 8b14131 / 6131851 (demo92 probe-scratch removal) /
  6773936 (demo92 THE STRATUM). Tracked dirty: **0** (untracked only: demo28/74/75/76, hub-verify script).
- `builds/demo92` present; `builds/demo93` absent → **next free tree demo93** (as expected).
- demo92 files: cdp_test3.mjs 2522 lines / 139,751 B / sha256 `5534e33ee30156e5d1db4225fdbacd5a082c05adfe57625f011733b4bff8d127`;
  game3.js 13215 / 600,387 / `40f43ad2bd6f8abe90748f65c733a83c51aaea1bb08f858c4a80601bc18dbd4a`;
  world.js 4799 / 239,848 / `1aca2ab3424e15c28a6d1466dbecd00b2ccc0f979e8269c831bce4c3ccb38d9d`;
  test3.mjs 10399 / 606,809 / `8d91907adc04896605e44c4efd42b96a3f45d76bfedd056e7bd6daf15cc71652`;
  index.html sha256 `4c72a82de74d3efe4dfa55b335048089698e0242dde4363cbe8c427d68b8c4fa`, exactly 1 × `NF_SHIP_EE:1467`.

## 2. `crossHomeToNova` in demo92 cdp_test3.mjs — definition

Helpers first: `crossHomeSnap(tag)` L158–166 (EE 1419 instrumentation, §5);
`walkThroughRift(targetRealm)` L150–157 (keyDown W + `waitFor(realm===target, 60000)`);
CDP input helpers `keyDown/keyUp` L127–134, `key` L135–140 (down, 90 ms, up, 130 ms) —
all are `Input.dispatchKeyEvent` over CDP, i.e. **real DOM key events**.

Definition L172–231 (body L172–230):
- L173 early-out: realm already `"nova"` → return true.
- Attempt loop L194: `for (attempt = 1..3)`.
- Per attempt: gravDir precondition (L195–197, write `gravDir=1` if −1);
  `teleportTo(8, 8)` L198 (current realm's Arrival meadow; does not change realm);
  sleep 300; **start snapshot** L200; tune keys `1`,`4`,`9` L201–203;
  `keyDown("w","KeyW")` L209; poll loop L213 `while (Date.now()-t0 < 30000)` (~30 s, 250 ms cadence):
  realm===nova → crossed/reason=crossed; `state.dead` → reason=dead;
  folded check L220–222 (only 4–10 s window, `!rift && !transit` → reason=folded; **no riftArmed latch**);
  `keyUp` L225; **exit snapshot** L226; crossed → return true; else failure line L228, retry.
- After 3 attempts: return false L230. **All callers ignore the return value.**
- Note what the function does NOT do: it never sets yaw/pitch after teleport
  (contrast the touch loop, §4), and it never checks any UI/panel state.

## 3. Call sites — four in code, two execute per Jenkins run

| Line | Site | Preceding / following context | Guard |
|---|---|---|---|
| 1730 | **Site 1 — FOX VISION entry.** Comment L1724–1729: touch section left fox in Ashfall; Hall legs need Nova. Followed by teleportTo(8,8) + fox-vision checks (L1731ff). | unconditional |
| 1888 | **Site 2 — console section, veer-leg normalization.** Inside `if (terrain.flat)`; comment L1879–1886 (terrain was searched on Ashfall ground; normalize to Nova, re-run terrain search, adopt its flat stance). Followed by veerTerrain re-search, teleport to flat, token stand, `conRun("rift-veer")`. | `if (realm !== "nova")` L1887 |
| 1957 | Site 3 — console section, straight-leg normalization (comment L1946–1955: veer leg crossed fox to Ashfall). Followed by straightTerrain re-search + `conRun("rift-straight")`. | `if (realm !== "nova")` L1956 |
| 2009 | Site 4 — console section, slope-leg normalization (comment L2003–2007). Followed by slopeTerrain re-search + `conRun("rift-slope")`. | `if (realm !== "nova")` L2008 |

**Differing pre-state — the decisive structural fact:** the console section opens the
in-game test console at **L1798** (`key("`","Backquote")`, check L1800–1802 asserts
`nfConsole.isOpen() === true`) and does not close it until **L2073–2076**
(`key("`","Backquote")`, "console: Backquote closes it again"). Therefore:
- Site 1 (1730) executes with the console **closed** — before the section starts.
- Sites 2–4 (1888/1957/2009) all sit **inside the open-console window** (1798–2073).
- Per Jenkins #88/#89 only **two** crossHome sequences execute (14 crossHome lines each):
  site 1, then site 2. Sites 3/4 do not execute — consistent with their realm guards:
  after site 2 fails, the in-page veer probe (§4) still crosses the fox, so by 1957/2009
  the fox is no longer in the guard's `realm !== "nova"` state (inference from the
  guard + line counts, not directly logged — the BUILD probe in §6 settles it).

Snapshot pre-state differences (EE 1419 / #88 / #89, all three runs agree):
site 1 start yaw **0.624**, site 2 start yaw **0.873**; site 2 start `rift:true` in every
attempt (site 1 attempt 1 also `rift:true` in #88/#89, `rift:false` in #76 — a standing
door left by a prior crossing; doors stay standing, §4, and `teleportTo` does not close one).

## 4. Crossing mechanics the function drives (game3.js, demo92)

- Tune → rift: game keydown handler L11185ff — `keys.add(e.code)` at L11222, then
  `if (e.code in NUMBER_KEYS) return playNote(...)` L11236 → playChord → `openRift(target)`
  L7571. `openRift` L7155: `closeRift()` first (folds any standing link), plants both ends
  heading-relative (`riftEnd` L7082: near end 3.4 blocks ahead of the fox along yaw),
  sets `state.riftLink` + `state.rift` via `showRiftEnd("a")` (rift object L7148–7152, `armed:false`).
- Walk → cross: `updatePlayer` L5464 reads the **`keys` Set** (L5463): WASD scheme forward =
  `KeyW` (AWEF: `KeyF`; scheme is pinned WASD by the harness at cdp L377–420 and flipped back).
  `riftStep` L7492: leash fold beyond 30 blocks; crossing arms only after fox steps clear
  (dist2 > 4, L7520–7522); disc trigger (dist2 < disc², |dy| < 2.4) → `beginTransit` L7301
  (tunnel walk, EE 1034) → `crossThroughRift` → `doCross` changes realm. The door **stays
  standing after a crossing** (`showRiftEnd` of the other end, L7271).
- `walkThroughRift` (harness L150) uses the same CDP W-hold, 60 s patience — it is used
  only outside the console window in this suite and its legs pass.
- **The console's own legs bypass DOM keys entirely:** `conRun` invokes
  `NOVA_FOX3.nfConsole.run(...)` via evalJs (cdp L1793–1797); in game3,
  `nfOpenBridgeRift` L12193 calls `playNote` directly, and `nfWalkProbe` L12208 walks by
  **`keys.add(fwdCode)` in-page** (L12240) — never through a key event. That is why the
  veer/straight/slope probes move and cross the fox in the same window where
  crossHomeToNova cannot.
- **Console capture (game3 L12038–12109):** header comment L12039–12043, verbatim in
  substance: *"While the console is open, capture-phase handlers keep every keystroke
  out of the game (no notes sounded, no walking) and the fox's held keys are cleared…
  Closing it hands the keys back untouched."* Implementation: a **capture-phase**
  (`true`, L12106) document keydown listener — if `nfCon.open`, `e.stopPropagation()`
  for every key except Backquote/Escape handling (L12089–12091); a capture-phase keyup
  listener likewise stopPropagates while open (L12107–12109). Opening also
  `keys.clear()`, exits pointer lock, and focuses `#nfconsole-input` (L12070–12074).
  The game's own keydown listener is a bubble-phase document listener, so a capture-phase
  stopPropagation means it **never sees the event at all**: no `keys.add`, no `playNote`.
  This capture is intentional, documented game behavior — the harness itself asserts it
  ("console: typing never reaches the game (no notes, no walking)", cdp L1811–1814).
- `teleportTo` (game3 L13145–13156): sets pos/vel/gravDir only — does **not** close a
  standing rift (only `respawnAtArrival` L5692 calls `closeRift()`), does not change realm,
  does not touch console/panel state.

## 5. Evidence — what the snapshots actually show

EE 1419 (#76): site 1 attempt 1 folded (fox moved: exit pos {−8.97,20,−20.4}), attempt 2
crossed. Site 2: 3 attempts, all `reason=timeout`, start pos == exit pos
{8.5,16,8.5} exactly, yaw 0.873, rift:true, transit:false, dead:false.
Jenkins #88: site 1 attempt 1 folded (exit {−9.24,20,−20.34}), attempt 2 crossed;
site 2: 3 × timeout, x/z identical 8.5/8.5, y only settling (16→16.31→16).
Jenkins #89: site 1 attempt 1 **timeout but the fox walked far** (exit {−97.7,20,−354.7}),
attempt 2 crossed; site 2: 3 × timeout, x/z identical, y 16.23→17→16.
So at site 2 the fox's **horizontal position never changes at all** across 3 × 30 s of
held W, while vertical settling shows the frame loop and gravity are alive. And because
`rift:true` persists through every attempt, the folded early-abort (which needs
`!rift && !transit`) can never fire — every attempt burns the full 30 s as `timeout`.

## 6. Candidate causes — ranked, evidence for/against

**1. TOP — In-game console capture swallows crossHome's CDP key events (harness sequencing defect).**
For: site 2 is the only executed call inside the open-console window (opened L1798,
closed L2073; site 1 at L1730 is outside it and works in every run). The capture-phase
handlers (game3 L12081–12109) stopPropagation **every** keydown/keyup while open, so
(a) Digit1/4/9 never reach `playNote` → no new rift is opened (the `rift:true` in the
snapshots is the leftover standing door, never replaced — `openRift`'s `closeRift()`
never runs), and (b) KeyW never enters the `keys` Set → `updatePlayer` computes fwd=0 →
**zero horizontal movement**, exactly the observed signature (x/z byte-identical;
site 1 attempt 1 in #89 proves the same W-hold moves the fox hundreds of blocks when
the console is closed). The console section's own legs still work because they bypass
DOM keys in-page (§4) — the one asymmetry that explains why everything around site 2
passes while site 2 alone cannot move. Against: none in the current evidence; the
mechanism is documented in the game's own comments and asserted by an existing check.
**Decisive probe (§7) still required before fixing — this is a design ranking, not a fix.**

**2. Leftover standing rift short-circuits the folded check (contributing, not root).**
For: `rift:true` at every site-2 start; teleportTo doesn't close a door; a standing
door's end stands near Arrival after a crossing. It explains `reason=timeout` rather
than `folded` and the full 90 s burn. Against as root cause: site 1 attempt 1 in
#88/#89 also starts `rift:true` and the fox walks and crosses on attempt 2 — a leftover
rift does not stop movement or a fresh tune (openRift folds the old link first).

**3. No heading control in crossHome (yaw inherited, 0.873 vs 0.624).**
For: crossHome never sets yaw/pitch after teleport, unlike the touch loop (cdp L1463
sets yaw=0/pitch=0 — the EE 1398 fix for this exact class); openRift plants the ring
heading-relative, so a wrong yaw misplaces the ring. Against as root cause: a wrong
heading still *moves* the fox (site 1 #89 attempt 1 walked to {−97.7,−354.7});
site 2 shows zero displacement. Remains a real secondary weakness BUILD may address
only if the probe shows movement returning but crossing still failing.

**4. Input focus / pointer lock (generic form) — subsumed by #1, not independent.**
Pointer lock only drives mouse-look (game3 L11004–11006); CDP keys crossed fine at
site 1 with no lock. Focus matters only because the console focuses its input and its
capture handler intercepts — that is candidate 1's mechanism, not a browser-focus fault.

**5. Transit/dead state — ruled out.** Snapshots: `transit:false, dead:false` at both
sites, every attempt, three runs. `beginTransit`'s guard (L7302) is never engaged.

**6. AWEF scheme remapping W to strafe — ruled out on current evidence.** Harness pins
WASD (cdp L377–420, checks assert scheme WASD after flip-back); under AWEF, W is the
*left strafe* key and would still displace the fox sideways. Probe confirms scheme anyway.

**7. Snapshot pos is a start-cell artifact — ruled out.** crossHomeSnap reads live
`state.pos`; site 1 exits in the same runs show moved positions ({−9.24,…}, {−97.7,…}).

**8. Game movement/physics broken at that point — ruled out.** y-settling in site-2
snapshots shows updatePlayer/gravity ticking; in-page nfWalkProbe legs move and cross
the fox in the same window.

## 7. Proposed fix shapes — and the decisive BUILD probe

**Probe first (BUILD's first step, before any fix):** extend the per-attempt snapshot
(§8) for one Jenkins run and check three predictions of candidate 1:
(i) `nfConsole.isOpen()` is **true** at site 2 start and **false** at site 1 start;
(ii) after the 1-4-9 tune at site 2, the standing rift's **link id is unchanged**
(no new rift opened), while at site 1 it changes on the successful attempt;
(iii) a mid-poll sample ~5 s into the W-hold at site 2 shows pos still {8.5,·,8.5}
**and** the game's scheme is WASD. If (i) is false, candidate 1 is falsified — stop,
re-rank (next suspects: candidate 3 heading, then rift `armed`/ring placement), and do
not ship the console fix.

**Fix shape A — harness-first (evidence-supported, expected):** make the console-window
crossings run with the console closed. Variants for BUILD to choose between, all in
cdp_test3.mjs only: (a) crossHomeToNova itself first closes the console if open
(Backquote is the one key the capture handler itself honors — it toggles, L12082–12088;
or the exported console handle if one exists) and the console section re-opens it
afterwards if later legs need it; (b) move the close at L2073 earlier / re-sequence the
normalization crossings outside the window; (c) close-and-reopen around each in-window
call site. Constraint: the existing check "console: typing never reaches the game"
and the Backquote open/close checks must keep passing **unweakened** — the fix changes
*when the harness crosses*, never the console's capture behavior.
**Fix shape B — game-first: rejected on current evidence.** The capture is intentional,
documented, and check-asserted product behavior for real players (typing in the console
must not walk the fox). Exempting CDP keys or weakening capture in game3.js would
weaken a check condition — prohibited by this item's brief — and no evidence indicts
any game movement/rift code: every game mechanism crossHome uses demonstrably works
outside the window (site 1, walkThroughRift legs, nfWalkProbe).

## 8. Per-attempt logging — what exists, what BUILD adds

Exists (shipped EE 1419–1421): `crossHomeSnap` start+exit per attempt —
realm, pos{x,y,z}, yaw, pitch, rift(!!), transit(!!), dead(!!), gravDir — plus the
exit `crossed=/reason=` tag and the unchanged failure line. The touch loop has the
analogue `touchSnap` (+riftArmed in its exit tag).
BUILD adds (probe, kept or retired by the fix's evidence): console-open flag
(`NOVA_FOX3.nfConsole.isOpen()`), rift identity (standing link id + ring x/z/feetY,
e.g. via the existing `portalState()` handle, game3 L13065ff), scheme, and one
mid-poll pos sample per attempt. All as `  .. `-prefixed diagnostic lines — no check
names, counts, or conditions touched (the EE 1417 collision analysis stands).

## 9. Acceptance criteria for BUILD / TEST

- Probe predictions (§7) recorded from a real Jenkins run before the fix is chosen;
  if prediction (i) fails, BUILD stops and returns to DESIGN with the new evidence.
- Second executed call site **crosses** in the Jenkins e2e (snapshot lines show a
  site-2 `exit crossed=true reason=crossed`), or — if a timeout remains — its cause is
  eliminated as evidenced by the new snapshot fields (console closed at attempt start,
  new link id after the tune, mid-poll pos displaced from the start cell).
- Unit suite fully green (hub-side `node test3.mjs`, demo93; lineage count at demo92
  was 1644/0 per commit 6773936 — BUILD records the actual count it runs).
- Jenkins e2e (nova-fox-e2e, Jenkins only): SUCCESS with **no new failure names** vs
  the lineage baseline (empty failure set, 265/0 at #88/#89); snapshot reconciliation
  holds (starts == exits == failed + crossed, every failure carrying a named reason).
- No check condition weakened: no check name/assertion edited, console-capture checks
  and Backquote open/close checks pass as written, crossHome's own conditions
  (30 s poll, folded window, dead abort, 3 attempts) unchanged in strength.
- Fix lands harness-first in demo93 unless the probe falsifies candidate 1, in which
  case the game-first question returns to DESIGN/Will rather than being decided in BUILD.

Hot files: builds/demo93/cdp_test3.mjs (probe + harness fix — the only file expected to change); builds/demo93/game3.js touched ONLY if the §7 probe falsifies the console-capture cause (not expected; game capture behavior must not be weakened); builds/demo93/test3.mjs read-only (no unit pins on cdp_test3.mjs)

## Hard limits observed
DESIGN only: no game/harness code written or edited, no DEV-LOOP-LOG.md edit, no build,
no unit/e2e run, no Jenkins trigger, no NF_SHIP_EE stamp, no staging, no merge/push —
all inspection was read-only hub-side in builds/demo92 at exo head 8b14131 (EE 1470).
