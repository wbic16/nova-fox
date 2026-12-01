# DIAGNOSIS EE 1403 — Jenkins nova-fox-e2e #72 (demo80, Workshop + #24) — RESULT

Diagnosis ONLY. No code edited, nothing committed/pushed/stamped/staged, no Jenkins
trigger, no e2e re-run. All execution hub-side on aletheia-core (~/nf-repo, HEAD
05bce49) via fleet-ssh.sh pattern scripts in this dir: hub-diag1..5.sh / run-diag*.sh,
outputs diag1.out…diag5.out. Prior evidence read: consumer-ee1401/RESULT.md,
diag-ee1397-harness24/RESULT.md, producer-diagnosis-ee1376-touchflip/RESULT.md,
producer-diagnosis-ee1385-ladder/RESULT.md.

## Verdict: (i) HARNESS / ENVIRONMENT — re-gate the consumer window from the
## hub-local commits db210fb / 05bce49 with a fresh Jenkins trigger

The 8 names are **one harness precursor repeated three times, plus its cascades,
plus a terminal harness abort** — the same shape as EE 1376 (touch) and EE 1397.
No Workshop interaction is proven; every Workshop code path that could touch
these legs is examined and cleared at line level in §3. The micro-mechanism of
the precursor (why individual crossing attempts failed) is undetermined — the
precursor logs no state — but that gap does not block classification, exactly
as in EE 1376 §5: the precursor is a known-flaky harness crossing whose failed
attempts appear in **every** Jenkins run #57–#71, including all passing ones.

## 1. What #72's console actually shows (diag1.out; /tmp/e2e72-console.txt, 261 lines)

Console timestamps are useless per-leg (all harness lines flush at
01:33:21.660Z, buffered at pipeline end — same caveat as EE 1397). Totals:
#72 duration **456,741 ms** vs #71's **381,713 ms** (+75,028 ms, consistent with
the extra retry/timeout time below, not proof of it). Order of the failures:

- Lines 1–195: everything passes, including portal regression veer/slope legs,
  the #24 leg, ladder (delta-fixed), touch crossing (attempt 1, instrumented:
  start nova (8.5,18,8.5) yaw 0 → crossed=true, ashfall). Touch flip set passes
  in Ashfall. Form section passes.
- **L196–198: `crossHomeToNova attempt 1/2/3 failed; retrying`** — the fox-vision
  section's entry crossing (cdp_test3.mjs:1704) exhausts all 3 attempts. The
  return value is ignored by the caller; the section runs anyway, in Ashfall.
- L199–210 fox vision: `Arrival is not the Hall` ok, `N outside` ok,
  **`.. timeout waiting for: hall entry` → FAIL deep room is the Hall**,
  `out of phase, Keeper not seen` ok (vacuous), **FAIL N inside the Hall**,
  **FAIL Keeper revealed**, **`.. timeout waiting for: keeper lit` → FAIL
  Keeper lights up**, then `familiar beyond range stays dark` / `putting the
  sense down` / `leaving the Hall` all ok.
- L211–220 console section: all ok (version, purse, gravity, geometry 1.5571,
  bridge, terrain flat+steep found).
- **L221–223: crossHomeToNova 1/2/3 failed** (the veer leg's Nova-normalization
  crossing, cdp :1862).
- L224–228: veer measures ok, **FAIL veer crosses to Ashfall — detail verbatim:
  `PASS crossed to Nova Prime in 5.3s; closest approach 0.754 of a 1.467 disc`**
  (the crossing happened, in the opposite direction), closest-approach ok,
  no-pre-carve-story ok, straight probe ok (it crossed Nova→Ashfall).
- **L229–231: crossHomeToNova 1/2/3 failed** (the slope leg's normalization
  crossing, cdp :1983 area).
- L232–235: slope runs ok, ring anchoring ok, **FAIL slope crosses** and
  **FAIL slope tells no pre-carve story**, both with the identical gate detail
  `distance 2.200 vs trigger 1.118 — NOT met · height |dy| 3.01 vs 2.4 — NOT met`.
- **L236: FAIL `harness error: CDP timeout: no response to Runtime.evaluate
  (id 2482) within 30s`** — the next evaluation (the `runall` console command
  at cdp :2041) never answered; the run aborts here. L237 is a truncated
  fragment (`ory`), then ALSA noise, then `198 passed, 8 failed`.

**Checks that never ran: exactly 59** (265 − 206; diag1.out set diff vs #71):
console runall + Backquote-closes + play-resumes (3), the whole menu section
(34), speedrun (6), idea door (15), roadmap (4), `no page console errors` (1) —
minus the harness-error line itself which is extra in #72. None of these was
failed; they were truncated by the abort. The fox-vision and carve failures
occur **before** any sign of CDP distress — the timeout is the last event, not
the cause of the earlier failures.

## 2. The precursor: crossHomeToNova exhaustion (diag5.out)

`crossHomeToNova()` (cdp_test3.mjs:163–218): no-op if already in Nova; else up
to 3 attempts of teleportTo(8,8) in the *current* realm + bridge tune 1-4-9 +
hold W polling for `realm === 'nova'`, ~30 s/attempt, early abort on dead fox
or a folded rift in the 4–10 s window. It logs **only** `attempt N failed` —
no pos/yaw/rift/transit/dead state (unlike the touch crossing, which #24
instrumented). Its callers ignore the boolean return.

Failed-attempt counts per Jenkins build (diag5.out): #57:4, #59:4, #60:3,
#61:3, #62:3, #63:3, #64:4, #65:4, #66:4, #67:4, #68:4, #69:4, #70:3,
**#71:4 (265/0 PASS — one call exhausted 3/3 at its L221–223 and the legs
still passed)**, **#72:9 — all three calls exhausted 3/3, a first**.
Failed crossHome attempts are the normal background noise of this harness;
#72 is the tail event where all three normalization crossings failed in one
run and the downstream legs' starting-realm premises were all wrong at once.

Cascade mechanics, code-proven (diag3/diag5.out):

- **Fox vision (a→c):** `inHall` is `state.realm === "nova" && inDungeon(x,z)`
  (game3.js foxVisionState). Stranded in Ashfall, `teleportTo(8,8)` and
  `pos.set(52.5, 5.01, 35.5)` move within Ashfall; inHall can never become
  true → `hall entry` waitFor (5 s) times out → deep-room FAIL. Every
  following Hall/Keeper assertion presupposes that entry: N-inside FAIL,
  revealed FAIL (the guardian is spawned into the *nova* subspace while the
  fox's view is in Ashfall), keeper-lit waitFor (30 s) times out → FAIL.
  The three fox-vision checks that do not presuppose entry all pass.
  This is the EE 1376 touch cascade shape verbatim: one crossing failure,
  dependent legs failing deterministically in the wrong realm.
- **Veer (c):** the leg's own A2-HARNESS comment (cdp :1857ff) documents this
  exact inversion: measured from Ashfall ground "the same probe crosses and
  the leg inverts" — hence the crossHome normalization at :1862. It failed
  3/3, the terrain re-search never adopted a Nova stance, and the probe
  crossed Ashfall→Nova: the FAIL detail `crossed to Nova Prime in 5.3s`
  is the inverted crossing, printed by the probe itself.
- **Slope (c):** same pattern one leg later (cluster-D comment, cdp :1978ff):
  straight crossed the fox to Ashfall, the slope normalization crossHome
  failed 3/3 (:229–231), so the slope probe ran on Ashfall ground, not the
  Nova standable rise the leg asserts — both gate measurements miss
  (2.200 vs 1.118; |dy| 3.01 vs 2.4) and the second FAIL is the same probe
  output re-asserted for the no-pre-carve-story check.
- **CDP timeout (a):** a harness/environment abort at the `runall` evaluate,
  after all other failures. It caused the 59-check truncation and nothing
  else. Why that one evaluate hung (renderer pace under SwiftShader after
  ~75 s of extra retry/timeout load is the standing candidate from prior
  diagnoses) is **undetermined (d)** — no evidence in the console separates
  page-hang from CDP-transport stall, and it does not need separating for
  the verdict: it is not a game assertion and it postdates every failure.

Same-run proof the accused systems work (diag1.out): portal-regression veer
and slope legs pass (L101–107), the bridge/standing-door crossings pass
repeatedly (L53–100), geometry check passes against the live function
(L217–218), terrain flat+steep found (L220), straight probe crosses (L228).

## 3. Workshop delta — examined, cleared at line level (diag2/diag3/diag5.out)

demo79↔demo80 diff is exactly the Workshop 6 files (world.js, game3.js,
page3.html, test3.mjs, index.html, _built_module3.mjs); cdp_test3.mjs is
byte-identical (sha256 674bfa2f… both). Every Workshop change that touches a
shared enumeration or the failing legs' dependencies:

- **REALMS:** `workshop` is **appended at the end** (after `trust`,
  world.js demo80:108). Nova stays index 0, Ashfall index 1 — every existing
  realm's index, coordinate, and seed is unchanged, so `worldToPhext`'s
  `book = i+2` mapping, `subspaceDelta(nova, ashfall)` (geometry check
  passes live in #72), and ring sizing are unmoved. Workshop gets book 13,
  new only.
- **Palette / P-5-style fingerprint:** REALM_PALETTES is a separate keyed
  table, unchanged; #72 L19 `the palette table has exactly 10 entries`
  passes. Workshop colors go through the new `workshopPalette` /
  `viewPalette` seam, which for every non-workshop realm returns
  `paletteFor(realmId)` exactly as before (game3.js viewPalette).
- **Hall / Keeper / DUNGEON:** the world.js diff's only DUNGEON-adjacent
  hunks are `realmId !== "workshop"` guards (barrow raise in heightAt,
  growth in genChunk). `DUNGEON`, `inDungeon`, `inTheHall`, and Nova's
  heightAt path are otherwise byte-identical; game3.js `inHall` is
  unchanged. No Workshop code runs unless realmId is `workshop` — a realm
  the suite never enters (no 1-6-8 tune is ever played; the new portal
  code 168 chord is [1,6,8], and crossHome plays 1-4-9, whose
  `chordTarget`/`portalCodeFor` path gains only a workshop-kind branch
  that 1-4-9 cannot take).
- **Generation / monsters / muffin spots:** all new branches are
  workshop-only early-outs (`muffinSpotsFor` returns [] only for workshop;
  spawn/rise guards only skip the workshop realm; crafting-table stamps
  iterate a spot table that is empty for every other realm). Nova
  generation is unmoved.
- **Tunnel/carve:** TUNNEL_BLOCKS gains a `workshop: BLOCK.CRYSTAL` entry;
  existing linings unchanged. The carve/transit code itself has no
  Workshop hunk.

Conclusion: there is no code path by which the Workshop delta can move
crossHomeToNova, the Hall, or the Nova/Ashfall carve probes. A Workshop
regression is not merely unproven — the candidate mechanisms are excluded
by the diff. (What is *not* excluded, and not claimed: that any heavy new
realm could add ambient load. Workshop is never generated in this run, so
even that has no foothold in the evidence.)

## 4. Unit evidence (diag4.out; consumer-ee1401 gates.out)

demo80 unit: **1373 passed, 0 failed**, including the fox-vision pins on the
world module (hall floor inside / hill above not inside / outside footprint /
void below; toggle opens only inside the Hall; familiar revealed in a dark
phase; beyond-range stays dark; dead not revealed; range = haunt radius 24)
and the carve/bore pins (bore is world geometry stamped from standing
tunnels; shaft carved at mouth level; EE 1119 slope/Arrival tunnel
resolution; S-2b veer/slope gate pins). The pure functions the e2e legs
accuse are unit-green on the exact demo80 tree.

## 5. Classification per failure name

| # | Name | Class |
|---|------|-------|
| 1 | fox vision: the deep room is the Hall | (c) cascade from crossHome exhaustion §2; underlying precursor (a) harness artifact |
| 2 | fox vision: N inside the Hall wakes the sense | (c) same cascade (never entered the Hall) |
| 3 | fox vision: the Keeper stands revealed in a dark phase | (c) same cascade |
| 4 | fox vision: the revealed Keeper lights up in the view | (c) same cascade (keeper-lit waitFor timeout) |
| 5 | console: veer probe crosses to Ashfall Haven (the carve) | (c) cascade — inverted crossing from Ashfall stance, detail proves direction |
| 6 | console: slope probe crosses on a standable rise (the carve) | (c) cascade — probe ran on Ashfall ground after crossHome 3/3 |
| 7 | console: slope probe tells no pre-carve story | (c) same probe output as #6, re-asserted |
| 8 | harness error: CDP timeout (Runtime.evaluate id 2482) | (a) harness/environment abort; micro-cause (d) undetermined, named in §2 |

No name is classified (b). No name requires a game-code or Workshop fix.

## 6. Recommended next tick

**Consumer re-gate (verdict i):** re-attempt the consumer window from the
hub-local commits already landed — landing db210fb + build 05bce49,
builds/demo80 as-is (unit 1373/0 evidence stands; do not rebuild the tree) —
with **one fresh Jenkins nova-fox-e2e trigger** (TREE=builds/demo80,
HARNESS=cdp_test3.mjs, a free PORT). If it introduces no new failure names
vs the 265/0 baseline, stamp/stage/push per the normal consumer rules; the
Workshop and #24 features ship on that build. Caveat, stated honestly as
in EE 1385/1397: crossHomeToNova is a live flake (failed attempts in every
run on record), so a re-gate can lose the same coin again — that is a
reason to schedule the follow-up below, not a reason to block this ship,
because the gate standard charges new names to the build and this build's
names are now diagnosed as harness cascade, not content.

**Named follow-up producer item (separate tick, not a gate blocker):**
instrument crossHomeToNova the way #24 instrumented the touch crossing —
log realm/pos/yaw/rift/transit/dead/gravDir at each attempt's start and
exit — and consider raising its per-attempt patience / control, on that
instrumented evidence. Until then, do not charge crossHome-cascade name
sets (fox-vision ×4, veer/slope inversions after 3/3 retry lines) to any
feature or consumer build again; check the retry lines first.

## Evidence index (this directory)
- diag1.out — #72 full console numbered; #71 summary; per-check ordered
  lists for #71/#72; the 59 missing names; build durations/results.
- diag2.out — HEAD/log; demo79↔demo80 and demo78↔demo79 diff -rq; per-file
  sha256; full world.js and game3.js Workshop diffs.
- diag3.out — REALMS/grep maps both trees; Hall/Keeper sites; cdp check
  locations for fox-vision/carve.
- diag4.out — unit log tail + Hall/Keeper/carve unit pins in demo80
  test3.mjs; fox-vision/carve history in Jenkins logs #57–#71; timeout
  markers in #72.
- diag5.out — crossHome failed-attempt counts #57–#72 (#71: 4, #72: 9);
  crossHomeToNova source; fox-vision and console-probe cdp sections
  verbatim; DUNGEON diff check; REALMS full text both trees; book
  enumeration; palette table sites.
- Hub scripts: hub-diag1.sh…hub-diag5.sh, run-diag1.sh…run-diag5.sh.
