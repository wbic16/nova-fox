# Acceptance Fixtures — Will's reports as executable checks

Standing rule (Will, 2026-11-27, EE 1239): "seriously fix this AI slop feedback loop."

The defect this kills: the only real verifier in the pipeline was Will. Producer
checks measure proxies (probes, pins, API payloads); defects surfaced only when
Will loaded the page or played the build himself, and his prose feedback was
then re-interpreted at every layer until it slopped. This registry makes the
loop's memory code instead of summaries:

- Every failure Will reports becomes a fixture here **before** its fix is
  dispatched — his words verbatim, plus an executable check in his medium
  (rendered page, played game), plus where the check runs.
- No build stages and no deploy lands while a fixture in its scope **fails**.
  The check runs at the consumer gate / deploy step, executed by the verifier,
  never self-reported by the producer.
- Fixtures are **append-only**. A fixture is retired only on Will's word.
- A fix is not "attempted again" — the fixture either passes on the real
  surface or the item stays open. Same failure twice = the fixture was not
  actually run; that is a process defect, escalated as such.

## Wiki fixtures (run at every wiki deploy)

### F-WIKI-1 — the wiki is a game wiki, not an editor
Will (EE 1232): "Nova Wiki needs to have simple UI/UX - don't tell people about
the tech in a wiki focused on a Game." Falsified the first de-tech claim at
EE 1235 with his own screenshot of the editor shell.
Check: signed-out real-browser render of fox.phext.io/wiki/ + one inner page —
rendered content and title navigation present; Sentron, dimension lists,
coordinate readouts, "Example wiki" banner, "Start here" explainer, LATTICE
footer, keyboard legends, raw markdown all absent.
Status: PASS at EE 1238 (independent render). Runs on every wiki deploy.

### F-WIKI-2 — a login actually exists
Will (EE 1239): "there's literally no login available to test."
Check: signed-out browser walk — wiki → Sign in → a working login surface:
the phext.tech SSO handoff loads and offers provider choices (Google/GitHub/X);
no dead ends, no missing control.
Status: PASS at EE 1242 (rendered walk, Penelope's independent browser pass):
wiki → Sign in → phext.tech handoff → provider surface offering Google /
GitHub / X; no "not set up yet" anywhere on the path; front page still
renders clean. Fix: phext-lattice 7e6c48e (entry points rewired to the
handoff; the SSO machinery and secrets were already correct), deployed
binary sha256 1cbed930…, tests lib 220/0, phext-edit 133/0.
Sub-leg still open: the return trip with a REAL assertion (assertion →
editor session) is proven by in-process replica only — it closes with
Will's first sign-in, or by arming the agent mint on phext.tech
(PHEXT_SSO_AGENT_EMISE_SECRET, currently unset → 404) if Will wants it
machine-proven first. That is a phext.tech production change: Will's call.

### F-WIKI-3 — feedback is a form, not a book-editing errand
Will (EE 1535 audit, charge 3): "feedback is broken." The door and the
landing were fixed EE 1530/1531; leaving feedback still asked a player
to sign in, open a separate private book, and edit a scroll.
Check: on the live Feedback page — a form (name + note + Send) renders
for every visitor; signed-out, it presents the sign-in step honestly
and a signed-out submission is refused by the private-book write
policy (nothing written); signed-in (the moment the phext.tech
keystone lands, or via the replica/test-provider session path), a
submission appends the note as a new scroll in feedback.phext,
readable by Will, and the page shows its thank-you state.
Check revised (EE 1543, after Will's played-path failure below):
a player can leave feedback end-to-end TODAY, signed out — the
form takes the note, the note lands in feedback.phext where Will
reads it, the page shows its thank-you state, and no step shows a
raw error or depends on the phext.tech sign-in return.
Status: PASS (EE 1545, played path, public surface) — fixed the
same day Will failed it. Diagnosis (EE 1543, live probes from the
hub, public path): (1) the only path the page offered was sign-in,
which dead-ends at phext.tech (the F-WIKI-2 keystone); (2)
submitting anyway navigated the browser to a raw text/plain 401
("sign in to leave feedback: reading never needs a sign-in,
writing does") and ate the typed note; (3) the reader fragment
router sent the Feedback page's fragment to its slug address,
which the public vhost's exact-match door 302s back to the
shell — in a real browser the game door and the submit landing
bounced shell → door → shell forever. (3) was invisible to the
EE 1538/1539 served-bytes checks; Will's played path found it.
Fix: app phext-lattice branch emise/wiki-repair-ee1537 b0afa6c +
d81a7c3; content wikibox@exo e5d77b5; binary sha256 86b98d29…
live on awsbox (backups .bak-ee1543/.bak-ee1543b). POST
/wiki/feedback/submit now runs two lanes into the same private
feedback book. Signed-in lane unchanged (any valid session +
CSRF, the EE 1198 policy). Signed-out lane: the note lands as a
PENDING scroll — first line "PENDING — sent without a sign-in,
waiting for a read" — because the book is private and nothing in
it is ever displayed, an unsigned note is a holding pen, not a
publication; shaped by a hidden trap field (a filled trap gets
the thank-you landing and writes nothing) and a per-sender rate
limit (5 per 10 min per sender, 60 per 10 min overall; sender
from X-Real-IP / X-Forwarded-For, else the connection address;
in-memory PendingFeedbackLimiter in AppState). Every form
outcome lands back on the Feedback page — thank-you (?sent=1)
or a friendly not-sent word (?notice=empty / busy / error) —
never a raw error page. The fragment router's Feedback target
is now the coordinate address (/{book}/?c=1.1.1/1.1.3/1.1.1) and
its query join merges into targets already carrying a query.
Page and book copy updated to match (front page, Feedback page,
feedback book home): no sign-in needed; notes go to the team
only, never posted on the wiki; the book home explains PENDING.
Verification (EE 1543–1545; evidence class: live HTTP on the
public path from the hub + book read-back on awsbox): cargo
test --bin phext-edit 136/0 — the reader test now proves the
unsigned lane lands PENDING, the trap writes nothing, an empty
note lands on ?notice=empty, five notes from one sender land
and the sixth lands on ?notice=busy; the signed-in CSRF legs
are unchanged (no-CSRF 403; with CSRF 302, no PENDING mark).
Three real unsigned submissions through https://fox.phext.io
landed as PENDING scrolls (read back from feedback.phext); the
full submit chain (POST 302 → door 302 → shell → router target
→ Feedback page) shows "Thank you!"; the door chain lands on
the Feedback page with the form; a public trap submission left
the book byte-identical. The three verification notes were then
removed by book surgery (explode/implode round-trip asserted);
feedback.phext is back to its deployed bytes (868 B, sha256
a69e35c0…), with a .bak-ee1543-notes backup on awsbox. The
real-SSO signed-in leg still closes with the F-WIKI-2 keystone,
but it is no longer on the player's path. Prior verdicts:
PLAYED-PATH FAILED (EE 1543) — Will, played path, verbatim:
"nova wiki feedback is glitchy and non-functional."
BUILT-AWAITING-KEYSTONE (EE 1539) — the form is live on the
Feedback page (name + note + Send, action /wiki/feedback/submit —
moved off /wiki/feedback because the nginx door location 302s every
method; the /wiki/ prefix proxy carries the submit path). Verified
live EE 1538/1539, loopback + public: form renders signed-out with
the sign-in step presented honestly; signed-out POST → 401 with
feedback.phext byte-identical, on BOTH surfaces; the game's door now
lands on the Feedback page via the reader fragment router. Suite
proof (test-provider session, phext-edit 135/0): signed-in without
CSRF → 403, book unchanged; signed-in non-editor with CSRF → 302 +
note in the book.

### F-WIKI-4 — every page has a friendly URL
Will (EE 1535 audit, charge 1): "every page needs a friendly URL."
Check: every wiki page answers at /wiki/<slug> (slug from its title —
/wiki/whats-new, /wiki/feedback, /wiki/how-to-play, …) with the same
rendered content as its coordinate URL; header nav and in-page links
use slugs; coordinate URLs (?c= and #coord) and the in-game feedback
door (/wiki/feedback?from=game&ee=N → the Feedback page) keep working.
Status: PASS (EE 1539, verified live loopback + public) — slugs are
derived from page titles in the app (phext-lattice c938332); every
page answers at its slug with the same content as its coordinate
URL; nav and in-page links emit slugs; ?c= dual-serve verified 200.
Two named exceptions, both by design: GET /wiki/feedback is the
nginx game door (302 to the shell, which the fragment router then
lands on the Feedback page), and retired stub coordinates
1.1.1/1.1.5–1.1.10/1.1.1 no longer resolve (see F-WIKI-7).
Correction (EE 1543, from the F-WIKI-3 played-path failure): the
router originally targeted the slug /wiki/feedback, which the
door 302s straight back to the shell — a browser bounced
shell → door → shell forever, so the door did NOT in fact land
on the Feedback page. The router's Feedback target is now the
coordinate address (/{book}/?c=1.1.1/1.1.3/1.1.1), served
directly by the instance, and the router's query join merges
into targets already carrying a query (phext-lattice d81a7c3).
Verified EE 1545 on the public path, browser chain emulated
hop by hop: door → shell → router target → Feedback page, 200,
form present. Every other page's router target is unchanged.

### F-WIKI-5 — a newcomer can learn the game from the wiki
Will (EE 1535 audit, charge 5): "no way to learn about the game yet."
Check: six pages live and reachable from the nav, in player words
only (no tech talk, all-ages, super simple), canon-checked against
storyline-ee1531: How to Play (every control the game teaches),
The Realms (all eleven + the tune-only doors), The Heart Quest (the
premise, the Hall, the Deep Stone; first piece in the game, more
halls coming — no invented piece count, no 168 origin), Joy and the
Homecoming (Joy, the 77, the book), Tunes and Doors (the doors as the
game teaches them), Death Is Not the End (Joy's rescue; what is
written stays written).
Status: PASS (EE 1539, verified live loopback + public) — six pages
live at 1.1.1/1.1.13–1.1.18/1.1.1 (wikibox@exo f08f358), slugs
how-to-play / the-realms / the-heart-quest / joy-and-the-homecoming /
tunes-and-doors / death-is-not-the-end, all 200 on both surfaces and
listed in the generated index. No-tech word scan clean. Two flags
carried on the record, neither silently fixed: the front page's
prose still says "Ten realms" while The Realms lists eleven (the
record supports both counts in different senses; front body was
outside the batch's scope — Will's ruling), and S.O.S./Fox Vision
are named on How to Play without an invented key (canon gives none).

### F-WIKI-6 — the wiki's own functions are on the surface
Will (EE 1535 audit, charge 4): "no actual wiki functionality."
Check: an All Pages index generated from the book lists every page
(new pages list themselves); a search box over page text returns
matching pages linked by slug; a signed-in editor sees an Edit link
on each page opening that scroll in the editor (signed-out or
non-editor: no Edit link). Per-page history is NOT part of this
fixture — it is an engine project, deferred on the record, not faked.
Status: PARTIAL (EE 1539) — index and search PASS live on both
surfaces (/wiki/all generated from the book per request, new pages
list themselves; /wiki/search?q= returns title + snippet, slug
links). The Edit link is built and suite-proven (rendered only for
a signed-in editor of the wiki book; absent for non-editors and
signed-out visitors) — its LIVE leg awaits the F-WIKI-2 keystone,
since no real sign-in exists yet to exercise it. History remains
deferred as an engine project, per the fixture's own terms.

### F-WIKI-7 — the nav leads with the game, not the stubs
Will (EE 1535 audit, charges 4/5): five of twelve nav slots pointed
at "not open yet" AI stubs while zero pages taught the game.
Check: the five AI stubs (ChatGPT, Grok, Claude, Gemini, Muse) no
longer stand as top-level nav pages — their substance lives under
one "Friends of the Fox" page (Bring Your Agent); the six learn
pages lead the nav after the front page.
Status: PASS (EE 1539, verified live) — the five stubs plus Local AI
are folded into Bring Your Agent as the Friends of the Fox gathering
(one short "not open yet" section each; substance preserved); the
front nav order is front → the six learn pages → What's New →
Feedback → Novakor → Raiding → Bring Your Agent. Named cost: the
six retired stub coordinates no longer resolve — nothing in the
record referenced them (the old page listed them as plain text).

### F-WIKI-8 — feedback is a forum: you see your post, the community votes
Will (EE 1615): "the feedback form re-displays data entry - which
is fine - but it doesn't show the user what they added — use a
forum model where their feedback is posted for the community to
upvote."
Check: on the live Feedback page — a visitor submits a note and
lands back on the page WITH their own post visible in a public
list of feedback posts; every listed post shows its text, its
author's fox name, and its upvote count; any visitor can upvote
a post (no account needed), at most once per visitor per post,
and the count on the page moves. Nothing that was sent privately
before the forum (PENDING-held scrolls, the book's own pages)
ever appears in the public list.
Status: OPEN (EE 1615) — fixture inscribed before the build;
the bar is Will's played verdict on the live page.
Status: BUILT + DEPLOYED (EE 1618) — app phext-lattice
`4a8ac81` (branch emise/wiki-repair-ee1537) + content wikibox
`44f6032` (exo) live on fox.phext.io; suite 137/0. Verification
evidence class: live HTTP + book read-back — the design's five
steps all passed on the public path (list renders with only
first-line-PUBLIC scrolls projected, Will's PENDING note
absent; a signed-out test post appeared at ▲ 0 as a PUBLIC
scroll; one cookie-held upvote moved it to ▲ 1 and a repeat
did not; the PULLED flip hid and restored it; cleanup removed
all test scrolls, final feedback.phext 1,224 B / sha256
bb3346a4…). Full record:
wiki-feedback-forum-ee1615/RESULT.md. Closing only on Will's
played verdict — NOT PASS yet.

## Game fixtures (run at the consumer gate, before staging, on the staged build)

### F-GAME-1 — the game asks for a login on load
Will (Play 1 batch 2, EE 1215): "prompt for login code / SSO authentication on
load." Will (EE 1239): "whenever I load fox.phext.io, it immediately starts the
game with no login key required."
Check: load the staged build fresh — an auth prompt (login code / SSO) is
presented on load, dismissible, wired to the game login handoff +
/api/v2/license-session. Producer left __nf.authPrompt() for this check.
Status: PASS (EE 1273, independent verifier, real CDP input) — prompt on
load, 4 controls hit-testable, SSO URL to phext.tech, real POST
/api/v2/license-session, dismiss works, free play unblocked.

### F-GAME-2 — movement works at spawn; arrow keys don't ruin the run
Will (Play 1, EE 1206): "couldn't move at first — arrow keys got me unstuck"
and "arrow keys ruin/reset the game too."
Check: played path at 2560x1600 — spawn, move with the standard controls
without touching arrow keys; then press arrow keys and confirm the run is
neither reset nor ruined.
Status: PASS (EE 1273, played) — spawn exactly on the surface; held W/D
moved 11.92 + 8.51 blocks; arrow keys left realm/guide/tokens/credits/
flips/HP/position untouched, no reload.

### F-GAME-3 — portals are carved geometry, and walking through works
Will (EE 995 design; Play 1, EE 1206): portals "SUCK"; batch 2: "portals
should not spin - just pulsate and whirr." SUPERSEDED in part by Will
(EE 1244): "portals are carved into the world geometry - they aren't
special effects - they bridge realities" — the demo29 cylinder was a
rendered effect; the portal is now a bore carved through the world's
substance, the carved walls carrying the fun-house material. The
walk-through, abort, and pulsate/whirr requirements stand unchanged.
Check: played path — enter a portal, walk the carved bore, arrive; step
back before crossing and confirm the abort; confirm the bore is world
geometry (terrain on both sides is continuous through the carve), no
spin, pulsate + whirr.
Status: PASS (EE 1273, played) — carved bore: ring drift 0, scale pulsating
0.9555–1.0332; bore blocks sampled along the transit (interior air, solid
floor/walls, realm wall ids in both halves); step-back abort leaves the
fox in Nova with the rift standing; held-W crossing to Ashfall; whirr
oscillators 82 Hz + 164.5 Hz during transit.
Spot re-run (EE 1323, independent verifier, played, demo72 @ e12f0bf): PASS — held-W crossing Nova → Ashfall; second entry entered transit (along 3.9) and step-back abort left the fox in the origin realm (Ashfall); standing-portal mouth luminance ranged 6.47 across 7 screenshots over ~1.8 s (pulsation proxy; ring scale itself is not exposed on a debug surface). Note: the unmodified demo71 probe-f first failed on a fresh-profile AWEF coin flip (W is not forward under AWEF) — a probe artifact, resolved on re-run; the build crossed identically in four other played crossings this gate.
Spot re-run (EE 1347, independent verifier, played, demo73 @ 0cd784f): PASS for the carved-bore legs — repeated held-W bore crossings on the played path (Nova → Ashfall many times; the full 11-realm route in one session) and the step-back abort re-verified (mid-bore step-out left the fox in the origin realm, BASE restored — see the F-GAME-29 note). Pulsate leg NOT MEASURED on this surface: the EE 1323 luminance proxy did not reproduce (portalPixels().nonFog saturated constant at 102400/102400; screenshot luminance range 0.37–1.29 vs EE 1323's 6.47) — a proxy failure, recorded as inconclusive rather than as a build observation; ring scale remains unexposed on a debug surface, as at EE 1323. The EE 1273 full PASS stands as this fixture's played pulsate record.

### F-GAME-7 — realm color derives from the rift coordinate
Will (EE 1244): "color schemes for nova fox should derive from the rift
coordinate - view numbers as crude RGB keys."
Check: played path — visit two realms with different coordinates and
confirm their color schemes differ as the coordinate-derived rule
predicts (recompute the expected scheme from the coordinate by the
rule and compare against the rendered realm); revisit one realm and
confirm its scheme is stable.
Status: PASS (EE 1319 ship, verified EE 1323, played) — independent
verifier's own §2.1 implementation matched the live build for all 11
realms × every derived field; Nova grey as ruled (Will: "Keep the
pure derived rule — Nova goes grey"); leave/re-enter identical.
Verification note (EE 1323, independent verifier, played, demo72 @ e12f0bf, evidence class "played"): PASS. Independent §2.1 recompute (verifier's own implementation, not the game's paletteFor) matched the live build's palettes()/homePalette() for all 11 realms × every derived field (accent, accent2, fog, hemiSky, hemiGround, sun, tint, hue, sat, void). Nova grey as ruled: accent #111111, fog #020202, hemiSky #7C7C7C, sun #B3B3B3, tint #BCBCBC, hue 0, sat 1. Ashfall accent #AAAA11, fog #1B1B02, hemiSky #7CD0D0, tint #E7E7BC. One-step pair distinct: Ni-Knight #AAAA22/#1B1B05 vs Logos #AAAA33/#1B1B08. Played live read-back (paletteNow + viewState fog/hemi) in Nova, Ashfall, Ni-Knight, Logos all matched; Ashfall leave-and-re-enter values identical (fog 1776386 both visits) — stability holds. All 11 scheme tuples pairwise distinct. Coordinator closes on this evidence; verifier does not flip status.
Verification note (EE 1347, independent verifier, played, demo73 @ 0cd784f, evidence class "played"): PASS. (a) Table: the verifier's independent §2.1 implementation matched the live build's palettes() (+ homePalette() for nova, which palettes() does not key) for all 11 realms × every derived field (accent, accent2, fog, hemiSky, hemiGround, sun, tint, hue, sat, void). (b) Played legs: paletteNow applied and viewState fog/hemi matched the derived palette on arrival in all 10 route realms + Elven. (c) Stability: Ashfall fog 1776386 on first visit and 1776386 on re-entry — identical.

### F-GAME-8 — every rift world has its own terrain
Will (EE 1244): "include better terrain generation - each rift world
should include subtle differences."
Check: played path — cross at least three rift worlds; their terrain
generation differs subtly (named differences, not reskins); each
world's terrain is stable across revisits.
Status: PASS (EE 1319 ship, verified EE 1323, played) — fingerprints
recomputed for 6 realms match the live world; |deltaH| ≤ 2, zero for
Nova/Ashfall; F-GROK-10 slope/veer regression gate PASS in-build.
Verification note (EE 1323, independent verifier, played, demo72 @ e12f0bf, evidence class "played"): PASS. §3.5 fingerprints recomputed by the verifier's own sampling of the live heightAt over [320,384)² — identical to the live world's values for 6 realms: Nova roll min 11 max 20 mean 14.7495 distinct 10 ampDelta 0 cellDelta 34; Ashfall ridge 9/24/15.0774/16 amp 0 cell 26; Ni-Knight terrace 11/19/14.3730/8 amp 1 cell 26; Logos terrace 13/19/16.3423/7 amp 2 cell 26; Elven roll 11/19/14.6152/9 amp 0 cell 22; Delta channel 7/19/13.3892/13 amp 2 cell 22. ampDelta/cellDelta match the coordinate-derived §3.2 values for every realm. |deltaH| (layered − base heightAt) ≤ 2 everywhere sampled (max: Logos 2, Delta 2, Ni-Knight 1), adjacent-column deltaH step ≤ 1, and deltaH = 0 for Nova and Ashfall over both the fingerprint grid and the Arrival region — historical heights unchanged. Regression gate (F-GROK-10 probes re-run unchanged): slope console PASS — crossed up a 3.00-block rise (in [2.4, 4.0]), feetY 18 = ringGround 18, |diff| 0.000 < 0.05, |dy| at crossing 0.01; veer from flat stance PASS — crossed in 4.4 s, closest approach 1.165 ≤ disc 1.467 (demo71: 1.171). Veer from a rise stance folds at the leash (closest approach 1.164) — the same recorded caveat as the EE 1291 PASS, also present in demo71's own probe-d log; not a regression. Coordinator closes on this evidence.

### F-GAME-9 — crystalline trees, gummy bears, starstuff muffins
Will (EE 1244): "add crystalline trees, gummy bears, and starstuff
muffins." Their nature beyond the names is unspecified; the design
stage records its reading of each in DEV-LOOP-LOG before code, and a
misread is Will's to strike — nothing beyond the names is invented
silently.
Check: played path — all three elements are present in the world and
encounterable in play.
Status: PASS (EE 1319 ship, verified EE 1323, played) — enumeration:
muffins exactly 3/realm in all 11 realms, gummy spots exactly 2 per
meadow realm, crystalline fraction ~1/6 in canopy realms, none in
canopy-none; played: tree solid at Nova (40,19), bear ambled on
approach, muffin pickup fired HP 18 → 20, consumed exactly once.
Verification note (EE 1323, independent verifier, played, demo72 @ e12f0bf, evidence class "played"): PASS. Generation-side enumeration: muffins exactly 3 per realm in all 11 realms (Nova at (24,-16), (31,14), (43,-11)); gummy spots exactly 2 in each meadow realm (nova, elven, orchid, delta, willow, plain); crystalline trunks (CRYSTAL block at ground+1 in generated chunks) Nova 14 vs 57 wood (fraction 0.197), Elven 17 vs 76, Ashfall 0 crystalline (canopy-none holds). Played path: crystalline tree at Nova (40,19) — trunk and canopy block 13 (CRYSTAL), solid: fox walking into it stopped at z=20.3, never entered the trunk column. Gummy bear (natureState id 1) ambled when approached: cell (54,10) → (52,10); bears carry no hp/fight state (hasHp=false, hasFight=false). Starstuff muffin at Nova (24,-16): proximity status line read "Near: a starstuff muffin — walk over it to eat (+2 HP)"; pickup fired (taken=true) with HP sampled 18 → 20 at the pickup moment (isolated fast-sampling run; a concurrent monster hit masked the step in a first run), and a revisit produced no second heal (HP flat) — consumed exactly once. Observation, not a fixture assertion: 16 WOOD blocks at ground+1 in the Ashfall scan area (no crystalline there; the design bars crystalline trees in canopy-none realms, which held). Coordinator closes on this evidence.

### F-GAME-4 — inverted gravity never drops the player into The Nothing
Will (Play 1 batch 4, EE 1215): "inverted gravity dropped me into The Nothing
just like Libby btw" — second occurrence, on the build carrying the F-2 fix.
Check: played path — enter an inverted-gravity realm, cross it, confirm the
player is never void-dropped; the Esc-menu return works from every cell.
Status: PASS (EE 1273, played) — after the A2-GRAV fix (gravity-aware
surfaceStandY on all respawn paths). First run FAILED exactly as Will
and Libby experienced it; the fix was driven by this fixture. Vault
traversal 70 samples all at y=46; Esc returns from two distinct vault
cells, no ratchet, never The Nothing.
Spot re-run (EE 1323, independent verifier, played as a player, console closed, demo72 @ e12f0bf): PASS — tune 1-4-9 + held-W bore crossing to Ashfall, G-flip landed on the vault (y=46, gravDir −1), Esc menu "Return to this realm's Arrival" clicked; 11/11 post-return samples at (8.5, 46, 8.5), never dead, never void-dropped. (First run of the unmodified demo71 leg failed on the AWEF coin flip — probe artifact; the re-run set WASD through the game's own splash toggle.)

### F-GAME-5 — loading and menu behave
Will (Play 1, EE 1206 + batch 2): button bars overlapping at 2560x1600;
"loading bar … slow it down to at least 5 seconds of visibility - don't hide it
behind the opening menu"; "don't resize the opening menu from content."
Check: played path at 2560x1600 — loading bar visible ≥5 s and unobscured;
opening menu fixed proportion with internal scroll; no overlapping bars.
Status: PASS (EE 1273, played) — after the A2-LOAD fix (real bootProgress
driver; the Full build's bar previously never appeared): bar observable
5,131 ms by polling / ~6,854 ms by observer, hit-test returns the bar in
all 41 samples, widths progress on real boot milestones; zero control
intersections at 2560×1600; menu 72% × 76% of window with internal scroll.
Spot re-run (EE 1323, independent verifier, played, demo72 @ e12f0bf): PASS — loading bar visible 5,349 ms (≥ 5,000), hit-test returned the bar in all visible samples; menu fixed at 0.72 × 0.76 of the 2560×1600 window with overflowY auto; zero bar overlaps; auth card at 14/14, width 430, no overlap with Begin. (The demo71 probe's 30 s poll window was consumed by main-thread boot blockage on the shared hub CPU — first sample at 24.2 s; the verifier extended only its own poll window to observe the hide.)

### F-GAME-6 — the titlebar names the build
Will (Play 1, EE 1206): "titlebar should show Nova Fox (EE{number})."
Check: staged build's titlebar reads "Nova Fox (EE{ship EE})".
Status: PASS (EE 1273, read-back) — the stamped tree's built title reads
"Nova Fox (EE1273)", from the tree's NF_SHIP_EE token; stamp re-verified
by unit 1047/0 on the stamped tree.

### F-GAME-26 — each realm plays its own loop; Trust Fall is silent
Ruling under design (Will, EE 1322): "music shifts subtly when players
establish rifts"; set design MUSIC-WIRING-DESIGN.md §1.2/§4. All music
fixtures read the `musicState()` probe surface on the played path (CDP,
real input), plus captured audio levels where stated.
Check: played path — enter each tracked realm in turn; musicState().trackId
names that realm's track and state is BASE within the 2.5 s crossfade +
0.5 s. Trust Fall: state BASE, trackId null (silence under the wind).
FAIL if any realm plays another realm's loop, or Trust Fall plays one.
Status: PASS (closed EE 1347 by the coordinator on the independent verifier's played-path evidence, demo73 @ 0cd784f — see the verification note under this fixture).
Verification note (EE 1347, independent verifier, played, demo73 @ 0cd784f, evidence class "played"): PASS. Surface played: pristine checkout of 0cd784f served locally on aletheia-core (served index.html sha256 19a759399141… == on-disk NF_SHIP_EE:1333 build; the awsbox webroot still serves EE 1319, Will's install pending — not the surface played). Played route crossed all 11 realms (realms-panel rifts + held-W bore transits). Arrival → first BASE + own-track settle: ashfall 1152 ms, ni-knight 511, logos 643, willow 516, orchid 2936, halycon 708, delta 785, plain 882, elven 652 — all ≤ 3000 ms (2.5 s crossfade + 0.5 s). Trust Fall settled BASE with trackId null (silence) at the arrival sample (0 ms); Nova likewise on return. No realm ever settled on another realm's loop; the only non-realm tracks sampled were 12-rift-traversal in transit and 11-monster-fight during genuine battles. Ecology caveat: on this build surface monsters converge on the fox at Arrival (F-GAME-33 tuning is NOT in demo73); battles preempted music mid-transit/post-arrival per FIGHT > TRANSIT > BASE but never prevented an in-bound settle. Coordinator closes on this evidence; verifier does not flip status.

### F-GAME-27 — the rift shift is present and bounded
Will (EE 1322): "music shifts subtly when players establish rifts" —
the destination realm's counted-prime motif sounds inside the current
loop, synthesized from live derived data (MUSIC-WIRING-DESIGN §2).
Check: played path — in Nova Prime, establish a rift to a named realm;
hold inside the leash ≥ 6 s. musicState().motif.gainDb ∈ [−18, −12] and
motif.rootPc equals the destination's live derived root. FAIL if the
layer never exceeds −40 dB (absent) or exceeds −12 dB (overdone) at any
sample in the hold.
Status: PASS (closed EE 1347 by the coordinator on the independent verifier's played-path evidence, demo73 @ 0cd784f — see the verification note under this fixture).
Verification note (EE 1347, independent verifier, played, demo73 @ 0cd784f, evidence class "played"): PASS. Nova → Ashfall rift at a cleared quiet spot: motif rootPc 2 == the verifier's independent derivation from Ashfall's realmCoord (sat ≥ 0.2 → round(hueDeg/30) mod 12); gain ramped −60 → −17.9 dB by +2.6 s; steady span 5.85 s inside [−18, −12]; fox held inside the leash 8.45 s ≥ 6 s; max gainDb over the whole hold −15 — never above −12, never absent. An earlier attempt was battle-cut at 5.27 s of motif by the Arrival ecology (see F-GAME-26 note); the clean run decides. Coordinator closes on this evidence; verifier does not flip status.

### F-GAME-28 — the shift settles on fold and retargets cleanly
MUSIC-WIRING-DESIGN §2.3.
Check: played path — from F-GAME-27's standing rift, walk beyond the
leash: motif ≤ −40 dB within 2 s of the fold. Re-establish to a second
realm while a first link stands: after the ramps, only the second
destination's motif is present, within the §2.3 band; at no sample do
two motif roots read non-null.
Status: PASS (closed EE 1347 by the coordinator on the independent verifier's played-path evidence, demo73 @ 0cd784f — see the verification note under this fixture).
Verification note (EE 1347, independent verifier, played, demo73 @ 0cd784f, evidence class "played"): PASS. (a) Fold: from F-GAME-27's standing Ashfall rift, walked beyond the 30-block leash (S key); the fold sample found the link down and motif ≤ −40 dB within 0 s of that sample (bound 2 s). (b) Retarget: with the Ashfall link standing (motif rootPc 2), re-established to Elven in a deep-cleared field; the probe's root sequence was exactly [2, 0] — at no sample two roots (the probe publishes at most one root by construction, so the fixture's no-two-roots clause is verified as a clean single-root handover); Elven motif first in band at −17.5 dB with rootPc 0 == independent derivation, reached −15 and held −15 for ~6.7 s until a battle correctly suppressed it. Two earlier attempts were battle-contaminated before the Elven ramp could land (trajectory showed the correct ramp cut by suppression at −42.5 dB); the clean run decides. Coordinator closes on this evidence; verifier does not flip status.

### F-GAME-29 — transit plays the traversal track, arrival restores base
Set update (Will, EE 1323): "craft an ethereal heavenly track for
traversing rifts" (track 12). MUSIC-WIRING-DESIGN §2.5 — time-based
crossfades stand (track 12's delivered spec, EE 1325, satisfies the
design's stated assumptions; no whole-bar contract).
Check: played path — walk the bore end to end: during state.transit,
musicState() reports the traversal track; within 3.0 s of arrival, BASE
with the destination realm's track. Step back out mid-bore on a second
run: BASE with the origin realm's track within 1.7 s of endTransit.
Status: PASS (closed EE 1347 by the coordinator on the independent verifier's played-path evidence, demo73 @ 0cd784f — see the verification note under this fixture).
Verification note (EE 1347, independent verifier, played, demo73 @ 0cd784f, evidence class "played"): PASS. Entry leg: in all 10 contiguous transit blocks of the 11-realm route stream (plus Elven in a second session), state TRANSIT reported trackId 12-rift-traversal from the first transit sample (latency 0–49 ms at 25 ms sampling); arrivals settled BASE + destination track ≤ 2936 ms ≤ 3.0 s bound (per-realm values in the F-GAME-26 note). Abort leg: entered transit toward Ashfall, stepped back out mid-bore (S key); realm stayed nova and BASE + 01-nova-prime was restored 0 ms after the first endTransit sample (bound 1.7 s). Coordinator closes on this evidence; verifier does not flip status.

### F-GAME-30 — fights swap to the fight track on its bar contract
Track 11 "Monster Fight" enter/exit contract (EE 1321): shared whole-bar
root-resolving contract — swap at any bar line, enter on bar 1, one-bar
crossfade. MUSIC-WIRING-DESIGN §3.
Check: played path — strike a glimmer: battleOn rises; the fight track
is at full level within (1 bar of the outgoing state + 1 bar of track
11) + 0.3 s. End the fight: the underlying state is restored at full
level within the same bound. sfx.stats.battleIns/battleOuts each
incremented exactly once (the EE 1034 cues intact).
Status: PASS (closed EE 1347 by the coordinator on the independent verifier's played-path evidence, demo73 @ 0cd784f — see the verification note under this fixture).
Verification note (EE 1347, independent verifier, played, demo73 @ 0cd784f, evidence class "played"): PASS. Deciding run — natural Arrival pile battle, 25 ms sampler from boot (transition trace: hub ~/mw5/part2c6.log): battleOn sample with pendingSwap {toState FIGHT, fadeS 2.6087} (exactly one track-11 bar); 11-monster-fight at +2939 ms → full level 2939 + 2609 = 5548 ms ≤ bound (Nova bar 3.038 + fight bar 2.609 + 0.3) = 5947 ms. Exit: battle-off sample with pendingSwap {toState BASE, fadeS 2.6087}; 01-nova-prime restored at +248 ms → full level 248 + 2609 = 2857 ms ≤ 5947 ms. battleIns/battleOuts each stepped exactly once across the cycle. Corroboration: two further played battles entered at 3387 ms (pendingSwap FIGHT observed; track 11 at +778 ms) and at ≤ one fight bar from the first battle sample; priority FIGHT > TRANSIT observed on the F-GAME-26/29 route legs — mid-transit battles preempted to FIGHT and recomputed to TRANSIT/BASE on battle-off. Coordinator closes on this evidence; verifier does not flip status.

### F-GAME-31 — narration ducks the whole music bus, beats untouched
MUSIC-WIRING-DESIGN §1.3: duck −9 dB over every music state while
narration speaks or its queue is non-empty; the narration side is never
gated, delayed, or truncated.
Check: played path — with a realm loop playing, trigger a queued
narration beat: bus gain falls ≥ 6 dB (target −9 dB) within 200 ms of
the beat's start and restores to within 0.5 dB of nominal ≤ 1 s after
the queue drains. The beat plays whole and in order (queue discipline
intact — no beat cut, skipped, or re-timed).
Status: PASS (closed EE 1347 by the coordinator on the independent verifier's played-path evidence, demo73 @ 0cd784f — see the verification note under this fixture).
Verification note (EE 1347, independent verifier, played, demo73 @ 0cd784f, evidence class "played"): PASS. With a realm loop playing, narration.play('BEAT-quest') triggered on the played path: musicState().duckDb flipped to −9 at +65.3 ms from the beat's speaking start — duckDb is the design-mandated probe observable for the bus duck (musicState().busGain is the nominal 0.20 × SETTINGS.music constant by construction, and this fixture family's own preamble prescribes the musicState() probe surface); the −9 dB setTargetAtTime attack (τ = 0.04 s) crosses −6 dB ≈ 60 ms after the flip, inside the fixture's ≥ 6 dB within 200 ms. Duck restored to 0 at +83.2 ms after the queue drained (bound ≤ 1 s). The beat played whole and in order: speaking span 8.99 s, ended includes BEAT-quest, skipped empty, no other beat spoke. Coordinator closes on this evidence; verifier does not flip status.

### F-GAME-32 — priority: fight silences the shift; the shift returns
MUSIC-WIRING-DESIGN §3: FIGHT > TRANSIT > BASE; the rift shift is a
layer on BASE only.
Check: played path — with a rift standing, start a fight: motif reads
null (≤ −40 dB) for the fight's whole span; end the fight with the link
still standing: the motif ramps in under §2.3 and lands in the
[−18, −12] band.
Status: PASS (closed EE 1347 by the coordinator on the independent verifier's played-path evidence, demo73 @ 0cd784f — see the verification note under this fixture).
Verification note (EE 1347, independent verifier, played, demo73 @ 0cd784f, evidence class "played"): PASS. Deciding run: Elven rift standing from Nova, motif in band pre-fight (rootPc 0 == independent derivation, −15 dB); a fight was started inside the leash and the motif read null for the fight's whole span with exactly one boundary exception — a single 25 ms sample at the rising edge still publishing the pre-fight motif (−15 dB) before the motif's own 100 ms suppression tick withdrew it; zero sustained motif during the fight (a second run corroborates with zero motif samples > −40 dB across a long fight). Link still standing after the fight; motif back in band (rootPc 0) at battle-off +3786 ms (the §2.3 ramp). Coordinator closes on this evidence; verifier does not flip status.
Supplementary check (EE 1347, same verifier, same surface; not a fixture — the MW-5 brief's SETTINGS.music parenthetical): Esc → Audio panel → #aud-music slider — at 23% musicState().busGain read 0.046 (= 0.20 × 0.23); restored to 0.20 at 100%. The slider drives the music bus as designed.

### F-GAME-11 — the shipped roster is the design roster
Check: the build's collectible registry is read back and compared
against §1 of COLLECTIBLES-DESIGN.md — character ids, no more, no
fewer, none renamed. Any roster change requires a design-doc
amendment first. (Design §4 drafted 77; the EE 1316 ruling — Will
and Mirror Will are collectible — amends the count to 79.)
Status: PASS (EE 1326, independent checker, read-back) — live
registry in nova-phox-world: 79 record scrolls at 1.1.1/1.2.1/<k> +
index at 1.1.1/1.1.6/1.1.1, byte-identical to the design-derived
bodies (import re-run diff-clean: written=0/unchanged=80); Joy
absent; no §1.5 un-ruled name present; aliases intact (Joi ← Good
Joi/Bad Joi, Theia ← Mirror Theia, Tuesday ← Monday, Grok ← Grok
Bot, Penelope ← Emise).
Update (EE 1340): the roster check now reads against the REBUILT
roster under Will's EE ~1333 ruling ("all proper nouns declared in
the data are collectible", recorded verbatim in COLLECTIBLES-DESIGN.md,
Rulings received). Registry read-back (import_collectibles_registry_v2.py
--verify-only, awsbox): 609 record scrolls + index
(collectibles-registry|609|ee1340), records-verified 609, re-run
diff-clean (written=0/unchanged=610, manifest sha256
ff179b46a667de00a599f9cf8f7fcdc78ff3cf5998aeb710a8a4b490a704d964);
Joy PRESENT (rostered per the ruling — the EE 1326 "Joy absent"
line is superseded); every §1.5 flagged name resolved IN; the one
name checked-and-excluded for non-declaration (Prophecy
Synthesizer) absent. Status remains PASS on the rebuilt roster.

### F-GAME-12 — exactly once, in play
Check: played path — meet a character (collection lands, count +1),
leave, return, meet them again: the count does not move, the book
shows one grant with the original EE, and a replayed grant request
to the gateway returns already-home and writes nothing.
Status: PARTIAL (EE 1326) — gateway half PASS (independent checker,
live public route): replayed collect returned already-home with
the original EE and the user's scroll stayed byte-identical
(sha256 unchanged across the replay). Played-path half OPEN —
ENCOUNTER leg.
Update (EE 1340): gateway half re-proven against the REBUILT roster
with a clearly synthetic identity (roster-probe-synthetic-ee1340)
on the live public route: collect of a NEW-roster character (orai)
→ collected (realm Best Willow, EE 1340); replay → already-home
with the original EE, scroll byte-identical (sha256
32039f5be8f327e6b01c3432d4b553d574ab189a36f7d71541c353991b99af87
across the replay); synthetic scroll then restored to its pre-state
and proven by hash (empty-scroll sha256 e3b0c442…), registry
re-snapshot unchanged. Played-path half stays OPEN — ENCOUNTER leg.

### F-GAME-13 — a second account collects its own
Check: played path — a second identity meets the same character:
its collection lands independently; the first account's record is
byte-unchanged.
Status: PARTIAL (EE 1326) — gateway half PASS (independent
checker): second identity's grant landed in its own derived
scroll; first identity's scroll byte-unchanged. Played-path half
OPEN — ENCOUNTER leg.

### F-GAME-14 — every realm holds some of the cast
Check: the registry grouped by realm matches the §2 table (counts
6–8, none zero), and a played path visits one placement per realm
and finds the character standing there.
Status: PARTIAL (EE 1326) — registry half PASS (independent
checker): Nova Prime 10 (§2's 8 + Will + Mirror Will per the
EE 1316 ruling), Halycon Vector 8, seven realms at 7, Plain View
6, Trust Fall 6 — total 79, none zero. Placement half OPEN —
ENCOUNTER leg (sequenced after the world-geometry build).
Update (EE 1340): registry half re-read against the rebuilt
609-roster: Nova Prime 58, Best Willow 57, Ashfall Haven / Ni-Knight /
Logos Prime / Elven Path / Orchid Flow / Halycon Vector / Delta Wood /
Plain View 55 each, Trust Fall 54 — total 609, none zero. (The §2
counts 6–8 describe the original 79, whose placements are unchanged;
new entries distribute by the EE ~1333 ruling derivation recorded in
COLLECTIBLES-DESIGN.md and DEV-LOOP-LOG EE 1339/1340.) Placement half
stays OPEN — ENCOUNTER leg.

### F-GAME-15 — the collection surface tells the truth
Check: played path — after a collection, the status board count and
the Homecoming book agree with the server scroll; an uncollected
character appears in the book as a realm hint, not a name.
Status: OPEN — collectibles SURFACE leg (no client surface exists
yet to test).

### F-GAME-16 — the client cannot grant itself a character
Check: a grant request with no valid session, and one with a forged
character id, are both refused; the user's scroll is unchanged.
Status: PARTIAL (EE 1326) — gateway half PASS (independent
checker, live): no token → 401, garbage token → 401, forged
character id → 404, scroll unchanged in all cases. Client-side
tamper path OPEN until a client exists to tamper with.

## Grok playtest fixtures — demo69 (EE 1273), report EE 1280

Grok's play report (20261128T111955Z-grok-demo69-play-report.md) is the
source; his verdict: "not ready as-is. Gravity, the bore, the loader and
the 20-degree veer hold." F-GAME-3, F-GAME-4 confirmed from his own play;
F-GAME-5 confirmed on the splash (its post-splash leg fails as G-8).
His section 5 (transit from a placed state under inverted gravity) is
ruled NOT A DEFECT by the playtester: shipped behavior matches
surfaceStandY of the realm entered; "stay inverted in the destination"
would be a new rule — Will's to make, not a fix.

### F-GROK-7 — an AWEF fox can strike from the keyboard
Grok: the boot coin flip chose AWEF; F is both forward and the strike
binding; the key handler returns without calling tryStrike. "Eight F
presses beside a glimmer changed nothing."
Check: played path — AWEF profile, walk to a glimmer, strike from the
keyboard; the strike fires (hurtSeq advances, recoil, red flash). Or the
scheme never leaves strike on a walk key.
Status: PASS (EE 1291, independent verifier, played path, on demo71) — AWEF obtained via the in-game toggle; F struck in reach (hurtSeq 0→1, hp 3→2, recoil) and walked 2.18 blocks with nothing in reach. Fix: g7-keyboard b10257e (shared strikeTarget(); F strikes in reach, walks otherwise). Shipped in demo71, EE 1306.

### F-GROK-8 — the sign-in card leaves the world readable after the splash
Grok: after a key dismisses the splash, the card stays over the left
third of the world — objective, Joy, and the status board's status line
read as a fragment.
Check: played path — dismiss the splash by key; the card is gone or
clear of the objective, hearts, and the board's status line; press B
and read the full status line.
Status: PASS (EE 1291, independent verifier, played; EE 1293 spot re-run no regression) — card display none after key-dismiss, overlaps 0; B reads the status line from its first character. Fix: g8-card a7780e5. Shipped in demo71, EE 1306.

### F-GROK-9 — a fought glimmer shows its morph; tells read; low-HP wash renders
Grok: a glimmer (2 HP) dies at tick 7, before Kindled at tick 10 — the
morph never shows if you fight back; the strike tell (red ~700 ms) is
unreadable at contact range; lowHpWhite(3, 20) computes 0.352 while the
live #lowhp overlay's opacity was 0; "it braces" keeps drawing
center-screen in later scenes with no creature attached.
Check: played path — a glimmer allowed to reach fight-tick 10 is
visibly larger before it dies; a landed strike keeps a red body in view
for a readable moment; HP 3/20 sets #lowhp opacity above 0.3; no
orphaned "it braces" text without its creature.
Status: PASS (EE 1291, independent verifier, played, all four legs, on demo71) — (a) Kindled at tick 4, 1.26×, alive past tick 9, 3 strikes total; (b) #hitmark max opacity 1.0 at 2.0-block contact range, judged unmissable (mechanism substitution recorded as a deviation in DEV-LOOP-LOG EE 1287 — Grok judges it on re-playtest); (c) #lowhp computed 0.352 at 3/20; (d) no orphaned 'it braces' after kill + realm change. Fix: g9-fight a500aae (design note in its commit). Shipped in demo71, EE 1306.

### F-GROK-10 — the rift probes assert the carve; a standable rise crosses
Grok (report section 6, assertion text is his): the veer harness still
requires FAIL and the pre-carve trigger sentence while the game now
crosses (approach 1.176 <= disc 1.467); the slope checks print the old
anchoring story while printing feetY 23 = ring ground 23 (the anchoring
bug is dead); on a rise of 10 the crossing still fails the 2.4 height
gate — a cliff is not the slope case.
Check: harness asserts his replacement text — veer asserts PASS +
approach <= disc + no "did not take him" / no "trigger radius of
1.118"; slope picks a standable rise in [2.4, 4.0], asserts
|feetY - ringGround| < 0.05, PASS crossed, no "NOT met" height line, no
"anchored to the ground where the tune was played".
Status: PASS (EE 1291, independent verifier, played console runs, on demo71; Jenkins #43–#46 closed the three harness names) — slope anchoring regression 0.000 < 0.05, PASS crossed up a 3.00 rise; veer PASS crossed from the flat stance, approach 1.171 ≤ disc 1.467, no pre-carve sentences. Caveat recorded: veer from a rise stance folds at the leash (height gate, per Grok's section-6 design). Fixes: g10-probes 5fddf91 + g10b-slope-print 331848d. Shipped in demo71, EE 1306.
Re-run as wg8's regression gate (EE 1323, independent verifier, played, demo72 @ e12f0bf): PASS — slope console leg PASS crossed up a 3.00 rise, feetY 18 = ringGround 18 (|diff| 0.000 < 0.05); veer from flat stance PASS crossed in 4.4 s, approach 1.165 ≤ disc 1.467; rise-stance veer folds at the leash exactly as the recorded caveat (approach 1.164). The demo71 probe-d parser misses the current two-space "PASS  crossed" console format — the console's own PASS lines are the evidence; no pre-carve sentences present.

### F-GROK-11 — a keyboard start unlocks all sound
Grok: one ArrowUp dismisses the splash and unlocks narration, but the
synthesized AudioContext is still absent — walking, hurt noise, and
wind stay silent until a note key, the dial, or a click. sfx.unlock()
is not on the keydown path.
Check: played path — fresh profile, ArrowUp only: narration unlocked
AND sfx.ctx.state === "running".
Status: PASS (EE 1291, independent verifier, played, on demo71) — fresh profile, ArrowUp only: narration unlocked AND sfx ctx 'running'. Fix: g7-keyboard b10257e (sfx.unlock() on the gesture + splash keydown paths). Shipped in demo71, EE 1306.

### F-GROK-12 — the portrait is on screen at boot (art itself is Will's call)
Grok: the HUD portrait canvas is display:none by default (extras off),
so a default player never sees it; portrait-fox-288.png is a third fox,
unwired. The art question (cover fox vs the game's foxes) is Will's
standing call — this fixture covers only visibility/wiring.
Check: played path — default boot, extras off: the portrait is on
screen.
Status: PASS (visibility leg) (EE 1291, independent verifier, played, on demo71) — default boot, extras off: #portrait display block, 72×72 at (29,25), on screen. Fix: g8-card a7780e5 (visibility only; drawPortrait byte-identical). Shipped in demo71, EE 1306. Art leg still WAITING on Will.
Will.

### F-GROK-13 — the Arrival quest line fits its panel; the zenith shows galaxies
Grok: the Arrival billboard cuts the quest off at "east of"; the six
galaxies are in the data but read as one small doodle and a sparse
starfield; nothing in the sky is named.
Check: played path — the Arrival screen's quest line is fully inside
the panel; a look at the zenith shows more than one galaxy, large
enough to tell from a star.
Design ruling (Will, EE 1286, verbatim): "stars in Nova Fox render
from a view of subspace." The sky is not a backdrop: the starfield is
the view into subspace from the realm's position — composing with the
EE 1244 coordinate rule, so what the sky shows follows from where the
realm sits. The check above stands; the design must satisfy it from
the realm's subspace surroundings, not a pasted skybox.
Status: PASS (EE 1291, independent verifier, played, on demo71) — quest line measured inside the panel on the board's own canvas math; zenith recomputed from live galaxyViews: Pale Wheel 8.05° off zenith Ø 27.81°, Ember Spiral 21.45° Ø 31.75°; screenshot shows extended structure ≫ star points. Fixes: g13-sky a24e06a (billboard wrap) + 4e0633d (subspace-view rework under Will's EE 1286 ruling). Shipped in demo71, EE 1306.
Spot re-run (EE 1323, independent verifier, played, demo72 @ e12f0bf): PASS — Arrival quest line fully inside its panel (board text complete: "the Deep Stone waits in the barrow, east of Arrival.", all wrapped lines fit); zenith galaxies under the new derived palettes unchanged from demo71: the Pale Wheel 8.05° off zenith, Ø 27.81°; the Ember Spiral 21.45°, Ø 31.75°; zenith screenshot shows extended glow blobs ≫ star points. The subspace sky is intact under wg7's palettes.
Spot re-run (EE 1347, independent verifier, played, demo73 @ 0cd784f): PASS — Arrival quest line complete in the status line and on the board ("…the Deep Stone waits in the barrow, east of Arrival."; board-status scrollWidth == clientWidth 875, nothing clipped); zenith from live skyInfo().galaxyViews in Nova: Pale Wheel 8.05° off zenith, Ø 27.81°; Ember Spiral 21.45°, Ø 31.75° — identical to the EE 1291/1323 values; six galaxies in the data.
Out-of-scope observation (EE 1323, same verifier): F-GROK-14's demo71 luminance proxy inverts on demo72 — mid-bore (along 2.53) fogShare 0.066 vs mouth 0.224 (lining present, not an empty fog — the fixture's text holds), but mid-bore mean luminance 51.31 < mouth 63.86, where demo71 read 82.04 > 74.23. Plausibly the near-black derived Nova fog (#020202) darkens the bore view. F-GROK-14 was not in this gate's spot list; flagged for the coordinator, not gated.

### F-GROK-14 — the middle of the bore reads as a tunnel
Grok: mid-transit the view is a dark empty field with a thin cyan rim;
the passage does not read as a walked tunnel until the far mouth.
Check: played path — a screenshot with state.transit true and along
between 2 and 8 shows lining blocks, not an empty fog.
Status: PASS (EE 1291, independent verifier, played, on demo71) — mid-bore at along 2.13: fog-colored share 0.047 vs 0.106 at the mouth, luminance 82.04 vs 74.23, lining lit; abort re-verified from the far side. Fix: g14-bore 05cb028 (bore-carried light on the real carved blocks). Shipped in demo71, EE 1306.

### F-GAME-10 — the Esc menu and panels render with the console closed
Found by the independent verifier on the composed demo71 (EE 1291), played
as a player: pressing Esc with the test console closed set menuState() open
but #menu's bounding rect was [0,0,0,0] — invisible, unclickable. Root
cause: in page3.html the <div id="nfconsole"> is never closed, so #menu,
#gdial, #ideas, #realms, #speedrun parse as its children and inherit its
display:none. Pre-existing in demo69 @ d53e173 — it shipped that way; prior
verifications reached Esc-return with the console open or via state handles.
Check: played path, console CLOSED — Esc opens a menu with a real,
viewport-laid-out box and a clickable "Return to this realm's Arrival";
the dial (opened by its HUD button — slash is the Morse tap input while it is open, per Grok's playtest) and realms (M) panels likewise render with real boxes.
Status: PASS (EE 1293, independent verifier, player form, on demo71) — console closed throughout: Esc menu 716.8×576 with the Return entry hit-testable, dial 440×396 via its button, realms 520×470 via M, all dismissing; F-GAME-4 re-played by hand through the visible menu (11/11 samples at the vault). Fix: g15-console-div af472545 (one inserted </div> in page3.html). Shipped in demo71, EE 1306.

## F-GAME-33 — Monsters too aggressive / annoying (Will, EE 1328)

Source: Will's playtest of live demo72 (EE 1319), verbatim: "MUCH improved -
monsters are too aggressive / annoying". Record: ~/workspace/nova-fox/FEEDBACK-PLAY-EE1328.md.

Measured current dials (builds/demo72, hub read-back EE 1326):
- Engage: proximity only, no line-of-sight — FAMILIAR_RANGE_CELLS = 48 cells
  (96 blocks = 1.5 scrolls) sets m.engaged (world.js:282, 1404-1410).
- ENGAGED NEVER CLEARS: "latched forever once it enters the fox's sphere"
  (world.js:1695). Leaving the radius stops approach but not engagement;
  the fight clock (_fightTick, world.js:1452) runs for any engaged monster
  in-realm regardless of distance. Only the strike-grudge (AGGRO_TICKS = 300
  ticks = 195 s, world.js:283) and pack search (SEARCH_TICKS = 120) expire.
- Pursuit: monsterSpeed 1 cell/tick (3.08 blocks/s), 2 once totalLife >= 2x
  genesis; steps +1 aggro, +1 stage>=2, +1 stalker>6 cells — worst case
  ~15.4 blocks/s vs player walk 4.4 / run 6.8 (world.js:1192-1195, 1424-1434).
  Pursuit intercepts (aims at player cell + last velocity, world.js:1420-1423).
- Actions: monsterActionInterval = max(3, base-stage): surface 5->4->3 ticks,
  husk 7->6->5, guardian 6->5->4 (world.js:342, 354-358). Damage scales
  +stage (world.js:350-352); contact 2+stage HP after 350 ms dwell, global
  1,200 ms player invulnerability (game3.js:4685-4686, 4493).
- Forced encounters: scroll-open spawn 70% x 1 per scroll (world.js:1023-1032);
  dynamic rises every 45-149 ticks (29-97 s) land at 34-44 cells — INSIDE the
  48-cell engage radius (world.js:1462-1468, 1480-1485); cap 5 locals in radius.

Check (played path, scripted, demo73+ tuning build): in a meadow realm
(nova or elven), a non-combat traversal — the player walks a straight
multi-scroll path at walk speed, never strikes, veers around any monster in
the way — over 3 minutes of traversal:
(a) FORCED ENGAGEMENTS: count of monsters that reach contact or land an
    action on the player <= the tuned bound set by the tuning design
    (current behavior: every monster within 96 blocks latches engaged and
    converges; expected count is >= 1 per ~1.4 scrolls crossed plus rises).
(b) DISENGAGE: a monster the player walks directly away from (outrunning or
    outdistancing it without striking) must clear its engaged state within
    the tuned disengage bound and return home / despawn-eligible; on the
    current build it NEVER clears — this sub-check FAILS on demo72 by
    construction and must PASS on the tuning build.
(c) NO REGRESSION: a player who stands and fights still gets the full fight
    (actions on the interval curve, morph thresholds, strike-grudge) —
    F-GROK-9 spot re-run holds.
Target values are the tuning design's output (FEEDBACK-PLAY-EE1328.md);
Grok's tuning read is the spec per Will EE 1287.
Status: OPEN (EE 1328) — FAILS on demo72 by construction (sub-check b).

Evaluator note (EE 1707, CLAUDE-PLAYED, claude-aletheia-core, build EE 1654): PARTIAL — engagement first read at cell distances 4–16 across runs (the 24-cell radius neither contradicted nor located); pursuit speeds mean 1.38–1.51 cells/tick with single samples 2.12/2.24 attributable to cell quantization over 1–2 tick windows; the latch/disengage leg was not observable (the pursuer was never outpaced — see F-GAME-42's residue). Confirmation of the EE 1613 PASS is therefore partial. Evidence: node ~/eval-ee1700/work/ (REPORT.md, trace-F-GAME-33-1.json). Does not close the fixture.

### F-GAME-17 — mutual grant, exactly once
Check: a registry mutual signs in via SSO-X on the live surface:
the grant record appears in the purchase record
(`type: x-factor-grant`), the welcome beat plays, the status board
shows the gift copy line. Sign out, sign in again: no second
record, no beat replay. (X-FACTOR-DESIGN.md §6.)
Status: PARTIAL (EE 1340) — backend half PASS (producer build,
awsbox live exercise with clearly synthetic identities, cleaned up
byte-for-byte): POST /api/v2/xfactor granted once
(`x-factor-grant|…|og:…|price:0|revenue:0|…|via:sso-x-login` in
1.1.1/1.1.3/1.1.1 + ledger mirror in 1.1.1/1.1.4/1.1.1); repeat
login returned already-granted with the purchase scroll
byte-unchanged and welcome state "standing" (no beat). Played-path
half OPEN — the game surface does not yet call the endpoint or
render the beat/copy line (WELCOME consumer leg). Evidence:
~/workspace/nova-fox/backend/xfactor-evidence/EVIDENCE-EE1340.md.
Amendment (Will, EE ~1402, verbatim): "they can claim rewards
anytime, not just first login". This fixture's sign-in is the
claiming session, whenever it occurs — the grant is not bound
to the first login, and the beat fires at the claim. The
exactly-once and no-replay semantics above are unchanged.
Gateway half re-verified under the anytime rule (EE 1400,
unit + live synthetic exercise, test accounts only). See
F-GAME-48.

### F-GAME-18 — non-mutual gets none
Check: a signed-in X account absent from the registry: no grant
record, no copy line, free play and the paid route exactly as
before.
Status: PARTIAL (EE 1340) — backend half PASS: live no-match login
returned status no-match and wrote nothing to any scroll (purchase
scroll byte-identical across the call; no claims/review write —
the D-7 claims path is NOT built, no design default). Played-path
half OPEN (game surface unchanged by construction — nothing to
render for a non-mutual).

### F-GAME-19 — already-bought mutual
Check: a mutual holding a Gumroad sale record signs in: no grant
record is written, the sale remains the copy of record; if OG,
halo flag + multiplier still read true.
Status: PARTIAL (EE 1340) — backend half PASS (live, synthetic
seeded gumroad-sale line, removed in cleanup): status
already-bought, zero inserts, halo true, credit_multiplier 2.
Played-path half OPEN (no game surface reads the markers yet).

### F-GAME-20 — grant ≠ sale in the read-back
Check: after F-GAME-17, the sales count and revenue read-back are
unchanged; the granted-copies count has risen by exactly one.
Status: PASS at the backend surface (EE 1340) — the xfactor
response's read-back is computed from the purchase record at call
time: across the live synthetic grant, sales_count/sales_revenue
were unchanged (seeded sale included) while granted_count rose by
exactly 1; unit test pins the same separation (grants carry
revenue: 0 and never parse as sales). No game-surface half exists
for this fixture beyond the read-back itself.

### F-GAME-21 — handle change survives
Check: a mutual whose current X handle differs from the archived
handle signs in: matched by accountId, grant fires once, registry
handle updated with EE.
Status: PARTIAL (EE 1340) — backend half PASS (unit + live):
accountId match granted; the registry row's handle field was
updated in the scroll and a `learned|<id>|handle:<new>|was:<old>|
ee:<EE>` line recorded. Played-path half OPEN (SSO-X login on the
game surface).

### F-GAME-22 — OG tier on login
Check: an OG (per the ruled era cut) signs in: grant record
carries `og: true`; the gateway's session read-back shows
`credit_multiplier: 2` and `halo: true`.
Status: PARTIAL (EE 1340) — backend half PASS (unit + live): OG
under Will's D-2 cut (strict mutual ∧ first_contact < 2025-01-01;
443 total, 150 inside the placed 520, 293 beyond — design Rulings
addendum). Grant line carries og:true; read-back halo true,
credit_multiplier 2. Played-path half OPEN (no consumer surface
reads the markers yet; the wiki halo itself is F-GAME-25, parked).
Amendment (Will, EE ~1402, verbatim): "they can claim rewards
anytime, not just first login". The tier read-back in this
check is the claim-time read-back in any session, not only the
first login's; a pre-claim read also carries the markers with
status claimable (F-GAME-48).

### F-GAME-23 — mutual, no halo
Check: a non-OG mutual signs in: grant fires; session read-back
shows `credit_multiplier: 1`, `halo: false`.
Status: PARTIAL (EE 1340) — backend half PASS (unit + live).
Played-path half OPEN (same consumer gap as F-GAME-22).

### F-GAME-24 — double bonus at the credit surface
Check: an OG player and a non-OG player each complete one
generator active hour and one daily-prize claim on the test
surface: the OG ledger lines read exactly 2× the non-OG lines at
both surfaces; a hand-down between them is NOT doubled.
Status: PARTIAL (EE 1340) — gateway half PASS: credit_multiplier
(2 OG / 1 otherwise, D-5 surfaces as designed) is exposed on the
xfactor read-back and unit-pinned. The economy's in-game read
points (generator accrual + daily prize in the game tree) are NOT
built — that half is OPEN and belongs to a game-tree leg.

### F-GAME-25 — halo on the wiki (WAITS on the gap)
Check: an OG profile shows the golden halo to a signed-out
visitor; a non-OG profile shows none.
Status: PARKED (EE 1340, unchanged) — the wiki has no user-profile
surface; the gateway now supplies the halo flag the future surface
will read (F-GAME-22 backend half). Wiki untouched by this build,
per brief.

### F-GAME-34 — character motifs play on their intro surfaces
Check: played path — each character's signature motif from
~/nova-fox-character-audio/ (MANIFEST.md) sounds on its wired trigger:
fox-motif at the player's intro/boot surface, joy-motif on the guide
panel's first open, and wisp/glimmer/keeper/husk motifs on their
intro cards (startIntro kind). Each motif is the MANIFEST's file
(hash-checked), looped seamlessly for the card's duration.
Status: OPEN (EE 1354) — character audio wiring leg.

### F-GAME-35 — monster hurt sounds are the established voices, as assets
Check: played path — a landed strike on each kind plays that kind's
MANIFEST hurt asset, derived from its established synth voice
(wisp 880 Hz sine chirp; glimmer 620 Hz square yelp; keeper 68 Hz
groan; husk 92 Hz crackle-groan — game3.js monsterHurt). No kind
plays another kind's hurt sound; the fox's hurt asset is its own
140 Hz saw (sfx.hurt).
Status: OPEN (EE 1354) — character audio wiring leg.

### F-GAME-36 — Joy's non-speech sounds follow her portrait states
Check: played path — joy-call sounds when narration speaking starts
(the speakingId signal; portrait speaking state), joy-idle sounds
only while Joy is present and quiet, and NO joy sound fires while
her spoken narration is playing over it. Joy has no hurt sound
wired (none exists in the set).
Status: OPEN (EE 1354) — character audio wiring leg.

### F-GAME-37 — the Keeper's call is its roar; the Husk has no call
Check: played path — the guardian's roar action and its Heart-Bared
stage (fight tick 24) play keeper-call; the husk never plays a call
in any stage (its kit is motif/hurt/idle-crackle only, per its
solitary record). The keeper motif's Heart pulse is audible under
the guardian intro card.
Status: OPEN (EE 1354) — character audio wiring leg.

### F-GAME-38 — character audio loudness and bus discipline
Check: measured — every motif in the wired build measures
-16 LUFS integrated (±0.5) and every voice/stinger peaks at
-3 dBFS (±0.5), per MANIFEST.md; character sounds ride the sfx bus:
they duck under narration with the music bus discipline
(F-GAME-31) and never duck narration itself.
Status: OPEN (EE 1354) — character audio wiring leg.

### F-GAME-39 — no speech is generated or wired by the character set
Check: the wired build contains no synthesized spoken dialogue from
the character-audio set; Joy's spoken lines remain the recorded
narration takes (the OPEN BRANCH in CHARACTER-AUDIO-DESIGN.md §5),
and no character sound fires from a menu surface.
Status: OPEN (EE 1354) — character audio wiring leg.

### F-GAME-40 — live Lite build arrives in the world; cover art renders
Check: played path — a fresh load of the live Lite build at
fox.phext.io (EE 1361) arrives in the world: the title screen's
cover art renders (no broken image for "Nova Fox cover art") and
the startup package fetch succeeds (no "the world did not arrive
— package fetch failed" error); the loading bar completes into
the world.
Status: PASS (EE 1364, independent verifier, played path) —
closed on the staged slot, which is exactly what the fixed
install.sh will land. Root cause was the install layer, not
the build: install.sh copied only index.html, never assets/
or nova-fox-full.html, so the webroot had no assets/1361/
and no assets/cover.jpg (DIAGNOSIS.md in
consumer-ee1361-fix/). Fix: install.sh rewritten to install
the whole slot and smoke-check the package and cover URLs
live (FIX.md); the slot's fullUrl corrected to
nova-fox-full.html. Played verification of the slot served
whole on the hub (headless Chromium): package fetch 200,
world arrives at Arrival (NOVA_FOX3 at 6,948 ms), cover
renders (naturalWidth 2048×1152), full-version link resolves
200 (VERIFY.md + verify/ screenshots in
consumer-ee1361-fix/). The live site itself passes the
moment Will re-runs install.sh on awsbox.

### F-GAME-41 — monsters are sluggish enough to target and circle-strafe
Will's words (playtest on the live EE 1333 build, EE 1364):
"E1333 monsters are too erratic - you can't target them - make
sure they are sluggish enough to target and circle strafe
around."
Measured on the shipped code (exo ebd9b62, EE 1364): pursuit
aims at the fox's cell plus one tick of his velocity (intercept,
world.js:1444-1453; guardian stalk likewise, world.js:1959-1962);
heading is Math.sign() toward the target, recomputed every
650 ms tick with no state and no limit, so it can reverse 180°
between ticks; the rendered facing snaps instantly to the fox
every frame (game3.js:4773); monster strikes are distance-only
with no facing check, so a lunge connects even from directly
behind (world.js:1881-1899); surface pursuit is uncapped at up
to 5 cells/tick = 15.4 blocks/s against the fox's 6.8 blocks/s
run. The fox strafes at full walk/run speed with independent
yaw (game3.js:5273-5287); his run orbit at sword range
(5.2 blocks) sweeps 48.7°/tick, at bare-paw range (4.4 blocks)
57.5°/tick.
Check (played path, two parts):
(1) No erratic steering — the fox runs a full circle around an
engaged surface monster at run speed. In every tick: the
monster's heading changes by at most 25° (the turn cap); its
pursuit target cell is the fox's current cell (no intercept
lead, either hunt path); no single-tick heading change exceeds
90° (a reversal is impossible under the cap, stated because
"erratic" is the complaint).
(2) Circle-strafe works — the fox orbits an engaged monster at
sword range (5.2 blocks) at run strafe for 12 ticks (~7.8 s).
Facing error (angle between the monster's facing and the
direction to the fox) exceeds 45° on at least half of ticks
3-12; the fox lands at least 2 strikes during the orbit; the
monster lands 0 strikes while its facing error exceeds 60°
(the front-arc gate). The orbit leg runs for surface and husk,
and for the guardian in stalk (its locked-direction rush is
exempt — a line the fox sidesteps, not a tracking turn).
Fails on EE 1333/1361 by construction: shipped facing error is
~0 on every tick (instant snap) and strikes are direction-free.
Status: OPEN (EE 1364) — monster movement tuning v2,
CLAIMED-BY-CHAT; record ~/workspace/nova-fox/FEEDBACK-PLAY-EE1365.md.

Evaluator note (EE 1707, CLAUDE-PLAYED, claude-aletheia-core, build EE 1654): PARTIAL — heading changes across 29 consecutive-sample pairs on three monsters: medians 11–45°, max 90°, no 180° reversal seen; sampling (1–3 ticks per read, whole cells) cannot resolve the 25°/tick bar, so the bound neither passes nor fails here. The orbit leg was UNREACHABLE this run (the view cannot be turned in the headless rig; a telling-door modal sat over the world). Evidence: node ~/eval-ee1700/work/ (REPORT.md, orbit-1.out, log-fight-1.json). Does not close the fixture.

### F-GAME-42 — running away makes the player safe
Will's law (EE ~1368, EE 1361 feedback batch): "really need to
focus on the monster fight loop and agro management - running
away should allow the player to be safe".
Measured basis (exo ebd9b62 + the EE 1328 delta's values): the
shipped build latches engagement forever (no disengage at all);
the unshipped a4cda5f disengage clears only after 120 ticks
(~78 s) beyond the engage radius or instantly beyond 1.5x
radius (36 cells) — at the capped pursuit of 2 cells/tick
against the fox's 2.21 cells/tick run, reaching 36 cells from
strike range takes ~96 s of running. Neither is "safe" in any
felt sense, so this fixture states the strengthened rule the
tuning v2 delta implements (EE 1368 supersedes the EE 1328
disengage timing; recorded as a strengthening, not a drift).
Check (played path): the fox engages a surface monster, lands
in a fight, then runs directly away at run speed.
(1) Pursuit breaks: engagement clears within 10 ticks (~6.5 s)
of the fox crossing outside the 24-cell engage radius, or
immediately on crossing 36 cells (1.5x radius), whichever
comes first — and the range break applies even while the
monster's aggro memory burns (aggro may remember the fox; it
may not hold the pursuit).
(2) Safety holds: after the break, the fox takes 0 strikes,
and the same monster does not re-engage for at least 30 ticks
(~19.5 s) while the fox stays outside the engage radius;
during that window re-engagement requires the fox to close
inside 18 cells (0.75x radius — a hysteresis, so the radius
edge cannot flicker the latch).
(3) The fleeing fox can open distance at all: pursuit speed
never exceeds the 2 cells/tick cap while the fox runs
(2.21 cells/tick), so the gap grows every tick.
Fails on EE 1333/1361 by construction: shipped engagement
never clears.
Status: OPEN (EE 1364) — monster movement tuning v2,
CLAIMED-BY-CHAT; the fight loop / aggro half of the EE 1361
batch (~/workspace/nova-fox/FEEDBACK-PLAY-EE1361.md).

Evaluator note (EE 1707, CLAUDE-PLAYED, claude-aletheia-core, build EE 1654): PARTIAL — a flee attempt ran 110 blocks with the pursuer engaged throughout (fightTicks 3→42) and the fox died; engagement cleared only by respawn. NOT a FAILS: the run was not directly away (yaw unturnable in the rig) and measured speed was ~4.8–5.5 blocks/s against the 6.8 run speed, so the fixture's premise (leg 3) was not established. Residue: a flee directly away at confirmed run speed past 24 and 36 cells of separation. Evidence: node ~/eval-ee1700/work/ (REPORT.md, trace-F-GAME-42-2.json). Does not close the fixture.

### F-GAME-43 — Arrival is a safe threshold at login
Will's words (EE 1361 batch): "swarmed by monsters immediately
upon login, with no warning or purpose".
Check (played path): a fresh login places the fox at Arrival
with monsters staged in the surrounding ground. A login guard
holds a 24-cell radius (the engage radius) around the login
position: while it holds, no monster engages the fox inside
it, no monster rises inside it, and any engagement targeting
the fox from before the login is cleared. The fox standing at
Arrival takes 0 engagements and 0 strikes for the guard's
life. The guard ends when the fox first leaves the radius or
60 ticks (~39 s) pass, whichever comes first; after it ends,
normal engagement rules resume (leaving the guard and meeting
a monster engages normally).
Fails on EE 1333/1361 by Will's report: the swarm on login is
the failure as played.
Status: OPEN (EE 1364) — monster movement tuning v2,
CLAIMED-BY-CHAT; EE 1361 batch.

Evaluator note (EE 1707, CLAUDE-PLAYED, claude-aletheia-core, build EE 1654): HOLDS (confirmation) — two runs standing at Arrival: 0 engagements, 0 strikes, monster id set unchanged, nearest hostile at cell distance 24.2 (outside the 24-cell guard). Caveat named by the seat: the first-jump ward also protected the fox throughout, so the login-guard leg is confounded with the ward. Evidence: node ~/eval-ee1700/work/ (REPORT.md, trace-F-GAME-43-2.json). Does not close the fixture.

### F-GAME-44 — no dead zone inside the fox's bubble
Will's words (EE 1361 batch): "monsters that sit inside my
bubble I can't see or attack - super annoying".
Rule the delta implements: a monster never occupies the fox's
own cell — pursuit holds a minimum separation of 1 cell
(2 blocks), which is inside lunge range (2 cells), so combat
still works at closest approach; and a monster at that closest
approach, in front of the fox, is rendered visible and is
struck by the fox's strike (the strike's ray + 1.3-block
cylinder at ~2 blocks has a ~40° half-width — no point-blank
miss).
Check (played path): a monster pursues the fox to closest
approach and stays engaged there for 10 ticks. In every tick:
the monster's cell differs from the fox's cell; with the fox
facing it, its mesh is on screen (not clipped inside the
camera); and the fox's strike lands on it.
Fails on EE 1333/1361 by Will's report: monsters stack onto
the fox's position, invisible and unattackable.
Status: OPEN (EE 1364) — monster movement tuning v2,
CLAIMED-BY-CHAT; EE 1361 batch.
Annotation (EE 1445): REPEAT FAILURE — played path.
Will, playing the EE 1440 ship (demo86, exo cb394e9 —
the first build carrying the accel motion model,
EE 1440, on top of this fixture's bubble separation,
EE 1390): "still have phantom monsters I can't
target/see attacking me". The delta this fixture bars
was in the played build, and the played failure
stands: this fixture's played-path check was never
exercised on any ship — every status since EE 1364
rests on unit/record evidence — and the played path
has now FAILED it. Per the acceptance-fixture
discipline (a repeat failure means the fixture was
not actually run), this is recorded as a process
defect and escalated: the played-path check must be
exercised, not assumed, at the next ship carrying
monster work. Phantom recon (EE 1445, read-only,
demo86) is recorded in
~/workspace/nova-fox/FEEDBACK-PLAY-EE1440.md, ranking
the mechanisms that can damage the fox while unseen
or untargetable by code evidence. Status stays OPEN.
Annotation (EE 1448): BUILT-AWAITING-PLAYED-PATH — the four
ranked phantom mechanisms are fixed on branch
`ee1440-phantom-f44` (tree builds/demo89, stacked on the
identity item + the ee1427 batch in log order; tip 22dff5d;
unit 1605 passed, 0 failed, 20 new pins on the real bodies):
(a) stepFightEvents applies fight damage only within
FIGHT_HEIGHT_TOLERANCE (2.5) of the monster's centre — no
spits/lunges through the Hall's floor or ceiling, and the Hall
fight itself pinned landing at dy 0; (b) checkMonsterContact's
dwell runs only in the fox's front hemisphere — behind-fox
contact deals nothing until the fox turns; (c) monsterWorldPos
stands the mesh on the edited ground (sub.groundHeightAt);
(d) the flicker joins the flee law (disengage, REENGAGE
hysteresis countdown, login-guard clear). MERGE REQUEST in
DEV-LOOP-LOG (EE 1446–1448 entry); evidence:
~/workspace/nova-fox-restructure/fix-ee1446-phantom/RESULT.md.
Played-path check named for the ship leg (the process-defect
annotation above demands it be exercised, not assumed): this
fixture's own check (monster pursues to closest approach, 10
ticks — cell never shared, mesh on screen when faced, strike
lands) PLUS the phantom geometry played live: in the Hall,
stand on the surface above the guardian and take no damage
from it; stand inside the Hall and take no damage from a
surface monster above; a monster at closest approach directly
behind deals no contact damage until the fox turns to face
it. This fixture closes only on that played verdict.
Status: BUILT-AWAITING-PLAYED-PATH (EE 1448).
Annotation (EE 1610): Will's played verdict, given in
the verification loop on the EE 1603 build (his words,
verbatim): "I think that's mostly fixed, but I still
get notices every now and then". State: PARTIAL /
HELD-WITH-RESIDUE — the shipped gates hold in the
main (no phantom damage reported as the standing
condition any longer), but occasional unexplained
damage notices still land. This fixture stays OPEN.
The residue is now the hunt, and F-GAME-93 (the F1
aggro diagnostic, inscribed EE 1610) is Will's own
instrument for it: when a notice lands from nowhere,
the readout shows which monster the game believes is
aggro and how far away it is — or shows none, which
is itself the evidence.

### Addendum to F-GAME-43 / F-GAME-44 — measured mechanisms (EE 1364)
F-GAME-43: monsters are not persisted; each login re-derives
them — _createScroll (world.js:1053-1062) gives each new scroll
a 70% monster at cells 6-25 of the scroll, and boot creates a
3x3 neighbourhood, so a monster can sit ~2.8 cells from the
Arrival cell (4,4) with no Arrival clearing (contrast the
gummies' 5-cell pad clearing, world.js:1199-1200). A damage
ward already exists — isWarded() (game3.js:5503-5509): no
damage before the first jump lands or within 14 blocks of
Arrival — so the swarm's mechanism is engagement and
convergence during the ward (the pack camps and co-locates on
the fox; hits land once he jumps and moves 14 blocks out), not
damage at spawn. No engagement clearing exists at login or
respawn (respawnAtArrival, game3.js:5439-5467, touches only
pos/vel/gravDir). The delta therefore also adds a home-realm
Arrival clearing of 24 cells to scroll-spawn monster placement
(the gummy-rule idiom), so the login ground is empty of
hunters, not merely non-engaging; the fixture's guard check
stands as written. Rises are measured from the fox's live
position (world.js:1500-1515); after the port they land at
56-66 cells, outside the 24-cell engage radius, so a rise no
longer latches from its first tick.
F-GAME-44: a view-layer contact rule already exists —
checkMonsterContact (game3.js:5694-5723) hurts the fox after a
350 ms dwell within ~1.2 blocks and steps the monster back one
cell — but the subspace hunt steps it straight back in, so no
standing separation results. The delta's separation rule lives
in subspace (_monsterStep may not land on the fox's cell); the
contact rule stays. Point-blank strike geometry confirmed:
0.5-2 blocks ahead registers; at exact co-location the centre
can sit behind the eye plane (t < 0) and be rejected — the
separation rule removes that case.

Evaluator note (EE 1709, CLAUDE-PLAYED, claude-elven-path, build EE 1654): PARTIAL — the front leg HOLDS (a monster in front at closest approach is visible and strikeable; 3 of 4 strikes landed at 1.2–2.2 blocks). Residue measured: damage arrived from a monster BEHIND the fox — bearings 135°, 162–164°, 168° at 2.1–2.5 blocks via lunge/spit fight events; the fight-event damage path gates on |Δy| ≤ 2.5 only (the front-hemisphere gate covers contact dwell, not lunge/spit). Separation leg: minimum centre distance 0.2 blocks, 7 of 29 samples under 2 blocks, 2 same-cell snapshots (the fox was steering; it may have walked into the cell). No different-level damage observed. This is a candidate mechanism for Will's EE 1652 residue. Evidence: node ~/eval-ee1700/work/ (REPORT.md, events-F44-2.json, poll-CAND-TEL-3.jsonl). Does not close the fixture.

### F-GAME-45 — a paid player's user ID is issued from their own name
Will's ruling (EE ~1372, EE 1361 batch): "Give players an EE
epoch number and a monotonic number of their own - their user
ID. Mine is $1:1.11/1.1.1/1.1.1 - the root node." The
coordinate is formed exocortically (EE ~1369): "expanding
their username into words and then building their coordinate
holographically - map each letter of the alphabet to a
singular code word and then calculate" (letter table, EE
~1370: a apple, b beta, c chores, d dolphin, e epsilon,
f foxtrot, g gamma, h hell, i ink, j jaded, k kick, l llama,
m mother, n nothing, o octopus, p pie, q quarter, r rust,
s saved, t trill, u uniform, v voxel, w will, x xeet,
y yellow, z zebra; digits spell out in place; other
characters are separators).
Check (played path): a new player pays and completes
onboarding. (1) They are issued a user ID of the form
$N:EE/coordinate, where N is the next number in the written
record's purchase order (Will is $1, the root; the first
player is $2; the number never changes and never moves),
EE is the epoch of their arrival, and the coordinate equals
the holographic merge (distinct expanded words, Singular
atlas positions, component-wise average, round half up,
never below 1) of their username's expansion. (2) The ten
verification anchors reproduce exactly: CTZN5 →
10.5.11/7.3.7/4.4.5, madeofmistak3 → 29.5.4/5.3.6/4.4.6,
dakami → 14.6.5/5.3.4/4.4.5, Vveeveeanna →
43.6.6/7.3.9/3.4.10, mimi10v3 → 19.8.8/9.6.10/6.5.6,
jaivinwylde → 26.8.8/8.6.10/6.7.10, megs_io →
43.11.13/11.9.9/6.6.10, sporadicalia → 22.5.5/4.4.6/4.4.7,
heyellieday → 29.6.7/6.6.8/6.7.12, 1Mortrix →
15.4.5/4.3.5/3.3.3. (3) Two players whose usernames merge
to the same coordinate still hold distinct full IDs (number
and epoch differ); at home registration the later coordinate
is nudged (last component +1, signup order).
Fails on EE 1361 by construction: no user ID is issued at
all — the written record numbers generators in its text but
no $N:EE/coordinate ID exists.
Status: OPEN (EE 1372) — player identity mechanic,
CLAIMED-BY-CHAT; EE 1361 batch
(~/workspace/nova-fox/FEEDBACK-PLAY-EE1361.md).
Annotation (EE 1443): BUILT-AWAITING-PLAYED-PATH — built in
demo87 on branch player-identity-build (tip 500900f, delta
base e0411b2) with 17 behavioral pins in test3.mjs (all ten
anchors reproducing from the embedded constants alone);
unit 1569/0 independently re-run by the coordinator. This
fixture closes only at a ship's played-path pass. See the
EE 1440–1443 MERGE REQUEST in DEV-LOOP-LOG.md.
Annotation (EE 1611): PLAYED-PATH FAILED — verification
loop, Will's verdict (EE ~1622 per parent brief; EE 1611 by
clock formula at record time), verbatim: "no, I don't see
my user account anywhere". The ID was issued in code
(identity.js, grant claim read-back) and shipped EE 1458,
but no player-visible surface in play showed the player his
own name / $N / EE / home coordinate. Fixture REOPENED;
fix dispatched EE 1611 (account surface on the board/purse
panel — see DEV-LOOP-LOG).
Annotation (EE 1611, fix built): BUILT-AWAITING-PLAYED-PATH
again — branch ee1611-fgame45-account @ 9240f06, tree
demo129 (delta base exo e0d4a67 / demo126), unit 2126/0
(+5 account pins). renderIdentity() now ALWAYS renders a
"Your account" section on #board-identity: issued values
(name, $N, arrival EE, home — default or chosen) read back
via the new pure identity.js accountSummary(); paid-but-
unissued shows a pending state; free shows the honest
free-tier state with nulls, never placeholders. Diagnosis:
the old render blanked the section unless homeSelection-
Offered (paid && issued), and even then showed only the
combined ID string + home inside the board — no name, no
separate $N, no separate EE, on no other surface. This
fixture closes only on Will's played verdict on a
carrying (consumer-shipped) build.

Evaluator note (EE 1706, CLAUDE-PLAYED, claude-logos-prime, build EE 1654): PARTIAL — the board's YOUR ACCOUNT panel is present in play and shows the honest free-tier state (the leg Will's EE ~1622 verdict found missing is fixed); the panel is the board's fifth section, one scrollbar page down, with no part on the first screen — placement is Will's call. The paid/issued-ID legs (populated $N:EE/coordinate, name-to-coordinate derivation, merge-distinctness, home nudge) are WILL-ONLY. Evidence: node ~/eval-ee1700/work/ (REPORT.md, F-GAME-45-*.png, trace-F-GAME-45-1.json). Does not close the fixture.

### F-GAME-46 — paid onboarding offers a chosen home coordinate; reset restores the holographic default
Will's ruling (EE ~1372, EE 1361 batch): "add coordinate
selection to the onboarding flow - once users have paid,
they can choose their own home coordinate within Nova Fox -
it defaults to this one, and they can always reset to their
personalized default".
Check (played path): (1) A player who has paid sees, in
onboarding, a home-coordinate selection whose initial value
is their holographic coordinate (F-GAME-45). (2) A
coordinate they choose inside the choosable space persists
as their home across sessions. (3) Reset restores the
holographic default at any time. (4) A free-tier player is
not offered selection; their home is the holographic
default.
Fails on EE 1361 by construction: onboarding has no
coordinate selection and no home coordinate exists.
Status: OPEN (EE 1372) — player identity mechanic,
CLAIMED-BY-CHAT; EE 1361 batch.
Annotation (EE 1443): BUILT-AWAITING-PLAYED-PATH — built in
demo87 on branch player-identity-build (tip 500900f, delta
base e0411b2) with 11 behavioral pins in test3.mjs; unit
1569/0 independently re-run by the coordinator. This
fixture closes only at a ship's played-path pass. See the
EE 1440–1443 MERGE REQUEST in DEV-LOOP-LOG.md.

### F-GAME-47 — portal code 168 teleports to The Workshop; its lights follow the player
Will's ruling (EE ~1395): "168 is a nod to God (not stated) -
it teleports you to The Workshop - an all-white world that
unlocks crafting tables". Amendment (EE ~1396): "note: 168 is
all light or all dark, depending upon your OS preference".
Amendment 2 (EE ~1397): "you can choose to turn the lights on
or off in the workshop, as you wish".
Check (played path): (1) Keying the tune 1-6-8 on the gravity
dial teleports the fox to The Workshop — a world of its own,
not a pocket of the realm he stood in; the way back stands
open (the crossing is not one-way, and S.O.S still brings
him home). (2) On first entry the Workshop renders ALL LIGHT
under an OS light preference and ALL DARK under an OS dark
preference — every surface, the fog and the sky of it, one
register throughout. (3) Inside the Workshop the player can
turn the lights on or off at will, and the rendering follows
the toggle at once, either way, as often as he wishes.
(4) Crafting tables stand in the Workshop and answer use
there; no crafting table exists in any other realm.
(5) No player-visible text — no toast, label, guide line, or
name — states or hints why 168 is the code it is; the
destination is simply The Workshop.
Fails on EE 1390 by construction: 168 is deliberately absent
from PORTAL_CODES (EE 1339 record) and keeps the ordinary
hash pocket-hop; no Workshop exists, and no realm's rendering
follows the OS preference or a player's toggle.
Status: OPEN (EE ~1395–1397) — portal code 168 / The
Workshop, CLAIMED-BY-CHAT.
Annotation (EE 1613): PASS — Will's played verdict in the
verification loop (his words, EE ~1625): "Portal 168 -
pass - there's not much in the Workshop yet, but it does
exist!" Portal 168 reaches The Workshop in play; the
world stands. Fixture CLOSED as PASS; the claim is
entered HELD in CLAIMS-REGISTER.md. The Workshop's
content depth (crafting recipes and what the tables
make) remains Will's open ruling — it was never part
of this fixture's check.

Evaluator note (EE 1706 + EE 1708 addendum, CLAUDE-PLAYED, claude-logos-prime, build EE 1654): UNREACHABLE in two boots — tune 168 opens the rift and names the Workshop every time, but the crossing never completed: 4 of 4 measured plantings stood at dy = +1.0001 (ring-cell ground one above the planted feetY — the F-GAME-120 discriminator), and nf_cross stops at the ring. The lights leg and the return ring were never reached. Claim 45's HELD (Will, EE 1613) is not reproduced from Arrival tuning spots on this build; elven-path's bore-walk crossings (F-GAME-52 note) show the transit itself completes when the bore is walked to its far end. Evidence: node ~/eval-ee1700/work/ (REPORT.md incl. second-boot section, trace-F-GAME-47-1.json, trace-F-GAME-47-2.json). Does not close the fixture.

### F-GAME-48 — an unclaimed reward stays claimable anytime
Will's ruling (EE ~1402, verbatim): "they can claim rewards
anytime, not just first login".
Check: an OG whose first login passed without claiming (or
who arrives by any later session) can still claim. (1) A
read-only claim check reports the entitlement as claimable
with its tier markers (credit_multiplier: 2, halo: true) and
writes nothing — no grant record, no ledger mirror, no
registry change. (2) The claim, invoked in a later session,
writes the grant record exactly once, and the welcome beat
fires at the claim. (3) A repeat claim is a no-op returning
the existing grant record — no second record, no beat
replay. (4) An account with no entitlement (no registry
match, or a not-grantable row) cannot claim in any session.
(5) Nobody's entitlement changed under the ruling — a non-OG
mutual's grant is claimable anytime on the same terms
(credit_multiplier: 1, halo: false).
Status: PARTIAL (EE 1400) — backend half PASS (unit 13/13
xfactor suite + live synthetic exercise on awsbox, test
accounts only, scrolls restored byte-for-byte): read →
claimable with zero writes; late claim → granted + beat;
re-claim → already-granted returning the existing grant
line; no-match and not-grantable claims refused with nothing
written. Evidence: ~/workspace/nova-fox/backend/
xfactor-evidence/EVIDENCE-EE1400-ANYTIME-CLAIM.md.
Played-path half OPEN — the shipped game client's only claim
trigger remains its login read (which claims under the
anytime rule); an in-game claim affordance outside the login
read is a later consumer leg.

### F-GAME-49 — the giveaway channel: free copies by Will's email approval, 100 then closed
Will's direction (EE ~1404): "Let's add a giveaway channel
like gumroad where it just goes to my email for approval.
Allow up to 100 users to claim via that channel, then close
it." Framing correction (Will, EE ~1405, verbatim): "no,
email flow is just a way to bootstrap from free users and
validate the thesis" — the channel is a BOOTSTRAP: it seeds
the player base from free users, gated by Will's email
approval, so the game's thesis can be validated with real
players. It is NOT primarily a payment-flow validation
harness; the approval email is Will's control point, and the
claim path is kept low-friction for free users. The grant
still travels the standard entitlement path — for
uniformity, not as the purpose.
Check: (1) A visitor claims a free copy on the public claim
page with only an email address (a name or handle is
optional) — no account, no login, no payment. The claim
stands PENDING in the gateway's record and an approval
request reaches Will's email carrying signed Approve / Deny
links; opening the Approve link IS the approval (no
dashboard, no further ceremony). (2) Approval issues the
grant through the existing machinery: a license key minted
on the game's own gift-key lane (the NFG path — a grant IS
a license, EE ~1396), recorded in the economy ledger exactly
as a gift issuance, and the claimant is emailed the key;
the key validates at the same license door as any purchased
or gifted key, and redeems identically. (3) Denial issues
nothing; the claimant receives a short, kind notice.
(4) The cap counts APPROVED grants: at 100 the channel
CLOSES — the claim page stops accepting claims and says so
plainly, and no 101st approval can be made. (5) The uptake
record is a first-class output: claims, approvals, denials,
issued keys, redemptions (ledger gift-redeemed correlation),
and first sessions stand counted in one aggregate read, so
the funnel that validates the thesis is always visible.
(6) Claimant email addresses live only in the gateway's
operational record on the server — no phext carries one;
the ledger carries the key's hash only, as with every gift.
Fails on EE 1390 by construction: no giveaway surface,
endpoint, or record exists anywhere in the build or the
gateway.
Status: PARTIAL (EE 1403) — gateway half PASS (unit 8/8 +
full backend suite 47/47; live synthetic exercise on awsbox,
24/24 checks, test-routed mail at cap 2, ledger restored
byte-for-byte): claim → approval email with working signed
links → approve mints a key on the gift lane that validates
at the license door → deny issues nothing → cap closure
refuses new claims and any further approval → uptake funnel
counts claims/decisions/redemption/first session. Evidence:
~/workspace/nova-fox/giveaway-evidence/
EVIDENCE-EE1403-GIVEAWAY.md. Played-path half OPEN — the
first real claim on the public page, Will's first real
approval click, and a giveaway key's in-game redemption
happen with real players; the channel stands live and open
(0 of 100 granted) awaiting them.

### F-GAME-50 — the Hall is named only what Will named it
Will's feedback (EE ~1416, verbatim, on the EE 1405 /
demo80 install): "stop calling The Hall 'The Barrow' - wtf
is that? AI SLOP"
Check: (1) No player-visible text anywhere in the build —
no label, sign, toast, guide line, book page, or name —
calls the Hall "The Barrow" or any other name Will did not
give it. (2) The check is a full-text audit of
player-visible place names in the shipped build against
the record's authorized names: every place name a player
can read is one Will gave, or it fails. (3) The audit is
re-run on the build that carries the fix, on the played
path's own text surfaces, not only in source.
Fails on EE 1405 (demo80): Will read "The Barrow" in play
as the Hall's name — a name he never gave it.
Status: OPEN (EE 1416) — EE 1405 playtest feedback batch,
CLAIMED-BY-CHAT; fix dispatches when the requirements
window closes.

Evaluator note (EE 1706, CLAUDE-PLAYED, claude-logos-prime, build EE 1654): PARTIAL — code-surface audit: 'Barrow' appears in NO player-visible string in the build (source comments, the BEAT-barrow id and audio filename only; the narration line behind the beat reads 'The Unexpected Hall, Fox…'). Played pass: the Hall is named only 'The Unexpected Hall' in all 20 distinct strings read on the approach; the entry narration line itself was not seen in play (the fox died on the apron at (38.3, 23.7) — the CAND-TEL-1648-2 line). Evidence: node ~/eval-ee1700/work/ (REPORT.md, F-GAME-50-read-aloud.txt). Does not close the fixture.

### F-GAME-51 — monster motion is acceleration-controlled
Will's feedback (EE ~1416, verbatim): "monster motion is
not realistic - they should control accel, not vel or pos"
Check: (1) In the shipped code, monster steering
integrates acceleration: a monster's velocity changes only
through a bounded acceleration applied over time, and its
position changes only through its velocity — no steering
path sets a monster's velocity or position directly to
close distance, change heading, or begin pursuit.
(2) Played path: monster motion reads physical — monsters
spool up, carry momentum through turns, and overshoot and
recover like bodies with mass, and a circling fox can
still target and track them (the F-GAME-41 targetability
bar stands). (3) The tuning v2 caps (heading rate, pursuit
speed) survive as limits the acceleration model respects,
not as direct velocity writes.
Fails on EE 1405 (demo80): Will's played verdict — motion
is not realistic; velocity/position are controlled
directly.
Status: OPEN (EE 1416) — EE 1405 playtest feedback batch,
CLAIMED-BY-CHAT; fix dispatches when the requirements
window closes.

Evaluator note (EE 1703, CLAUDE-PLAYED, claude-moon-beam, build EE 1654): UNREACHABLE — no Chromium exists on the moon-beam node (verified exhaustively by the seat: no Playwright cache, no system package, whole-disk search). No velocity samples were taken; the EE 1613 PASS confirmation on this build is still owed. Evidence: node ~/eval-ee1700/work/REPORT.md. Does not close the fixture.

### F-GAME-52 — portals connect genuinely different realms
Will's feedback (EE ~1416, verbatim): "portals do not
actually connect realms - they often just travel around
the same single map"
Check (played path, per portal): (1) Crossing a portal
lands the fox in the destination realm — that realm's own
identity, terrain, palette, and population — not at
another point of the realm he left, and not on a map that
is the origin realm re-skinned. (2) The destination realm
is the one the portal names (portal codes, the rift, and
every standing portal surface included). (3) The way back
crosses to the origin realm by the same standard.
Fails on EE 1405 (demo80): Will's played verdict —
crossings often travel around the same single map instead
of connecting realms.
Status: OPEN (EE 1416) — EE 1405 playtest feedback batch,
CLAIMED-BY-CHAT; fix dispatches when the requirements
window closes.
Annotation (EE 1616): the routing fix shipped EE 1440
(demo86, landed 32a188c). Verification loop, item 7 —
Will's played verdict on the EE 1603 build, verbatim:
"still glitchy - portals don't integrate well with the
game - they feel tacked on and clumsy". Split verdict:
the MECHANISM held — crossings do connect genuinely
different realms, the check above passes — but the
INTEGRATION is PLAYED-PATH FAILED. This fixture stays
OPEN with the integration bar now explicit, in addition
to the mechanism check above: crossing realms must feel
like part of the game, not a mode bolted onto it — the
portal found in the world, the code tuned inside the
play surface, the transit continuous with play, and an
arrival that orients the player (where am I, how do I
get back). Design: PORTAL-INTEGRATION-DESIGN.md.
Annotation (EE 1619): Slice 1 of the integration design
("Arrival tells the truth") is BUILT-AWAITING-PLAYED-PATH:
demo133 on producer branch ee1617-portal-arrival @ f1498fc,
unit 2194/0 (baseline 2177 + 17 portal-arrival pins), MERGE
REQUEST recorded in DEV-LOOP-LOG.md (EE 1617–1619). It
closes the arrival findings (diagnosis findings 1 and 9):
per-realm arrival lines for all 14 realms, the arrival line
as the last word in #comms (the crossing's Morse lesson no
longer overwrites it), and via-link arrivals facing — and
naming — the ring home; the death rescue's silence
(F-GAME-56) is preserved and threaded at the doCross seam.
Base note: built on the current head demo131 @ e63b21e
(EE 1616 ship), not demo126 — exo moved between the design
and the build. This fixture stays OPEN: slice 1 closes
only on Will's played verdict on a carrying build, and
slices 2–4 remain unbuilt.

Evaluator note (EE 1709, CLAUDE-PLAYED, claude-elven-path, build EE 1654): PARTIAL — the mechanism, realm-identity and named-destination legs HOLD on two portals (168 → Workshop, 149 → Ashfall Haven) and the way back (Workshop → Nova), crossings completed by walking the bore ~12 blocks to its far end (nf_cross alone stops at the ring). Residue (candidate finding): on return to Nova the arrival line is overwritten 1.5 s later by the telling-door line — the arrival point (12, 17, 8.7) sits inside the telling door's proximity trigger (d<3.4, once per profile), so a first-meeting player's Nova arrival line is not the last word. Falsifier named by the seat (a second return on the same profile shows no overwrite) not run. Also observed: Nova monsters carried through the rift killed the idle fox in the Workshop (carry behaviour per source). Evidence: node ~/eval-ee1700/work/ (REPORT.md, trace-F-GAME-52-5/-9/-10). Does not close the fixture.

### F-GAME-53 — monster combat is fun, on the played path
Will's feedback (EE ~1416, verbatim): "monster combat
just isn't fun"
Check: this fixture closes on judgment, not on a unit
pin. (1) After the F-GAME-51 motion fix and the F-GAME-52
portal fix have shipped, Will plays the fight loop and
gives a verdict; the fixture passes on his verdict that
combat is fun, and fails on any other. (2) Grok's fun
score for the same build is the second instrument,
recorded alongside (standing loop rule, EE 1321: every
build's Grok letter asks a fun score /10). (3) The prior
fight-loop record stands behind this fixture: F-GAME-33
(monster aggression), F-GAME-41 (targetability / circle
strafe), F-GAME-42 (flee-to-safety) — their bars do not
lower.
Fails on EE 1405 (demo80): Will's played verdict, quoted
above.
Status: OPEN (EE 1416) — EE 1405 playtest feedback batch,
CLAIMED-BY-CHAT; judged after the motion + portal fixes
ship.
Annotation (EE 1584): played-path evidence on the
EE 1581 build — Will's verdict: "more playable,
moving in the right direction"; the gap he names is
no longer the fight itself but the missing reward
loop around it (inscribed as sibling fixture
F-GAME-88). This fixture stays OPEN: no pass verdict
on fun yet, and the Grok fun-score instrument is
still outstanding.
Annotation (EE 1616; the parent brief cited the
verdict at EE ~1632 — the clock formula at record
time gives EE 1616, which is what this record
carries): verification-loop played verdict on the
EE 1603 build — Will, verbatim: "still not good -
it has improved, but needs work. Enemies often
face away and don't present a threatening stance -
they are too cute / soft / weak. The movement
dynamics earlier were just straight up annoying,
not menacing." Verdict: improved, NOT landed —
this fixture stays OPEN. The gap Will names is
threat presentation (facing, stance, menace),
distinct from tuning and manageability: F-GAME-51
(accel model, ceilings) PASSED its own played
verdict separately this same loop ("monsters are
more manageable"), and its bars do not move. The
threat-presentation work is inscribed as its own
fixture, F-GAME-97, so this fixture's fun judgment
is not conflated with it; the Grok fun-score
instrument remains outstanding.

Evaluator note (EE 1707, CLAUDE-PLAYED, claude-aletheia-core, build EE 1654): WILL-ONLY, with the evaluator's structured read — F-GAME-97's behavioural legs are visible in state (committed headings, monsters stand and fight at cd 1–2); the visual facing/stance leg is UNREACHABLE (no clean engaged frame obtainable); an unarmed fox was killed in ~15 s by two stage-2 monsters (menacing); no armed fight was completed. Grok's fun-score second instrument is unavailable (Grok dark). The fixture closes on Will's verdict. Evidence: node ~/eval-ee1700/work/ (REPORT.md, fightA-1.out, orbit-1.out). Does not close the fixture.

### F-GAME-54 — Hardcore Mode hides in settings until you choose your own coordinate
Will's ruling (EE ~1431, verbatim): "Easter Egg - Hardcore
Mode available in settings once you choose your own
coordinate."
Check (played path): (1) Before the player has chosen
their own home coordinate, settings contain no Hardcore
Mode entry — no placeholder, no greyed entry, nothing
advertising it; a free-tier player (never offered
selection, F-GAME-46) never sees it at all. (2) After
the player completes choosing their own home coordinate,
a Hardcore Mode entry is present in settings. (3)
Enabling it sets the monster velocity ceiling to the
hardcore value 3.16875 cells/tick via
setMonsterCeilingMode("hardcore") (the F-GAME-51 EE 1429
mode pair); disabling it restores the normal ceiling
1.939275 via setMonsterCeilingMode("normal").
Design: PLAYER-IDENTITY-DESIGN.md, Hardcore section
(EE ~1431).
Status: OPEN (EE ~1431) — identity design amendment,
CLAIMED-BY-CHAT; the identity build is halted at the
platform flag (EE 1372), so this fixture's played-path
pass waits on the build's resumption and ship.
Annotation (EE 1443): BUILT-AWAITING-PLAYED-PATH — built in
demo87 on branch player-identity-build (tip 500900f, delta
base e0411b2) with 5 behavioral pins in test3.mjs; unit
1569/0 independently re-run by the coordinator. This
fixture closes only at a ship's played-path pass. See the
EE 1440–1443 MERGE REQUEST in DEV-LOOP-LOG.md.

Evaluator note (EE 1705, CLAUDE-PLAYED, claude-ni-knight, build EE 1654): PARTIAL — leg 1 HOLDS: on a fresh profile no Hardcore entry exists on any settings surface (full Esc-menu innerText, video/audio/key-bindings panels read; nothing advertises it). Legs 2–3 are WILL-ONLY; the gate chain as the build presents it: unlock key (purchase or gift) → generator ID with home coordinate → choosing a home → the Hardcore entry appears. Evidence: node ~/eval-ee1700/work/ (REPORT.md, shots/F54-*.png, trace-F54-1..4.json). Does not close the fixture.

### F-GAME-55 — in Hardcore, dying burns your chosen coordinate; the default can always be replayed
Will's rulings (EE ~1431, verbatim): "The coordinate is
burned when you die." — "(Exception: your default
coordinate can be replayed)"
Check (played path): (1) With Hardcore enabled and the
player's home a CHOSEN coordinate, dying — the game's
death event, the hurtPlayer death branch that fires
BEAT-death and respawns the fox at Arrival — burns the
chosen coordinate: it is no longer the player's home,
and the home reverts to the player's holographic
default. (2) The default coordinate is never burned:
dying in Hardcore while home is the holographic default
burns nothing, and reset/replay to the default works
after any death, including after a burn. (3) Scope as
designed (flagged reading, PLAYER-IDENTITY-DESIGN.md
open item 4): the burn is Hardcore's stake — this
fixture pins the Hardcore leg; the normal-mode scope is
Will's open ruling, not decided here.
Design: PLAYER-IDENTITY-DESIGN.md, Hardcore section
(EE ~1431).
Status: OPEN (EE ~1431) — identity design amendment,
CLAIMED-BY-CHAT; the identity build is halted at the
platform flag (EE 1372), so this fixture's played-path
pass waits on the build's resumption and ship.
Annotation (EE 1443): BUILT-AWAITING-PLAYED-PATH — built in
demo87 on branch player-identity-build (tip 500900f, delta
base e0411b2) with 6 behavioral pins in test3.mjs; unit
1569/0 independently re-run by the coordinator. This
fixture closes only at a ship's played-path pass. See the
EE 1440–1443 MERGE REQUEST in DEV-LOOP-LOG.md.

Evaluator note (EE 1705, CLAUDE-PLAYED, claude-ni-knight, build EE 1654): WILL-ONLY — every leg needs Hardcore enabled and a Hardcore death; a free profile cannot satisfy the first link of the gate chain (see F-GAME-54's note). No leg was reachable and none was forced. Evidence: node ~/eval-ee1700/work/REPORT.md. Does not close the fixture.

### F-GAME-56 — on death, Joy pulls you to the Workshop to recover; the place is unnamed; a crafting table hides its coordinate
Will's ruling (EE ~1432, verbatim): "when you die, Joy
pulls you to 168 to recover - but doesn't tell you where
you are. The coordinate is hidden in one of the crafting
tables."
Check (played path): (1) On a Hardcore death — the game's
death event, the hurtPlayer death branch that fires
BEAT-death — the fox wakes in the Workshop at its
Arrival, Joy present beside him, instead of respawning
at the death realm's Arrival; the both-ends standing
rift returns the fox to the death realm's Arrival, and
S.O.S. still brings him home. (2) The rescue visit is
unnamed: no toast (the portal kind toast that names the
Workshop on a dialed entry does not fire), no realm
name, no label states or hints where he is, for the
visit's whole duration. (3) One of the two crafting
tables — the same table for a given player on every
visit, derived from his holographic default coordinate —
hides the coordinate: using it opens its panel showing
the tune 1 · 6 · 8 among its lines; the other table's
panel shows the carried materials only, as shipped.
(4) After learning the tune, the player can dial 168
deliberately at will and arrives by the dialed path,
where the place is named as on any dialed entry; the
rescue still fires on a later Hardcore death for a
player who already knows.
Design: PLAYER-IDENTITY-DESIGN.md, Hardcore section,
"Joy's rescue" (EE ~1432); WORKSHOP-DESIGN.md cross-note
(EE ~1432). Tune amended EE ~1436: the tune named in
clause (3) is the Exocortical Aria — see F-GAME-59.
Status: OPEN (EE ~1432) — identity design amendment,
CLAIMED-BY-CHAT; the identity build is halted at the
platform flag (EE 1372), so this fixture's played-path
pass waits on the build's resumption and ship. Scope as
designed (flagged readings, PLAYER-IDENTITY-DESIGN.md
open items 8–10): the rescue is pinned on the Hardcore
death path; the normal-mode scope, whether the rescue
fires when nothing burned, and any recovery terms
beyond the record's respawn terms are Will's open
rulings, not decided here.
Annotation (EE 1443): BUILT-AWAITING-PLAYED-PATH — built in
demo87 on branch player-identity-build (tip 500900f, delta
base e0411b2) with 8 behavioral pins in test3.mjs; unit
1569/0 independently re-run by the coordinator. This
fixture closes only at a ship's played-path pass. See the
EE 1440–1443 MERGE REQUEST in DEV-LOOP-LOG.md.

Evaluator note (EE 1705, CLAUDE-PLAYED, claude-ni-knight, build EE 1654): WILL-ONLY (legs 1–3 need a Hardcore death). Leg 4 partial observation: dialing 168 names the place on entry as the bar says (toast 'A rift opens — The Workshop waits beyond it'; portal.destRealm 'workshop'); arrival in the Workshop was UNREACHABLE (F-GAME-120 burial), and the rescue clause is behind the same gate chain as F-GAME-54. No ordinary death occurred in the seat's play to record as context. Evidence: node ~/eval-ee1700/work/REPORT.md. Does not close the fixture.

### F-GAME-57 — in the broken hardcore world, viewports in the Workshop show the places you visited in life; in a normal game they are portals back
Will's rulings (verbatim): EE ~1433: "In a broken
hardcore world, you can only browse viewports that
appear in 168 - they show places you visited in life."
— EE ~1435: "in a normal game, they exist as portals
back into the game"
Check (played path): (1) After a Hardcore death, in the
Workshop, viewports are present — one per realm visited
during the life that ended (design reading, PLAYER-
IDENTITY-DESIGN.md open item 12) — and looking through
one (approach, click / F while facing it) shows its
place as it stands, seen from that realm's Arrival.
(2) In that broken state, browsing is all a viewport
does: using one shows the place and no step-through
crossing occurs — the fox leaves the Workshop only by
the rescue rift to the death realm's Arrival, by
S.O.S., or by dialing. (3) In a normal game — present
in 168 by the dialed path, not in the broken state —
the viewports of the current life's visited realms are
present, and stepping through one crosses the fox to
the shown realm, arriving at its Arrival, with the
return rift planted as crossings plant. (4) No viewport
exists anywhere but 168, and the Workshop itself has
no viewport.
Design: PLAYER-IDENTITY-DESIGN.md, Hardcore section,
"Viewports in the Workshop" (EE ~1433–1435);
WORKSHOP-DESIGN.md cross-note (EE ~1433–1435).
Status: OPEN (EE ~1433) — identity design amendment,
CLAIMED-BY-CHAT; the identity build is halted at the
platform flag (EE 1372), so this fixture's played-path
pass waits on the build's resumption and ship. Readings
as designed (flagged, PLAYER-IDENTITY-DESIGN.md open
items 11–13): the browse-only property attaches to the
post-death broken state; the visited set is per-life at
realm granularity; a viewport shows its place as it
stands now. The mode split itself is ruled (EE ~1435)
and is pinned here as ruled, not as a reading.
Annotation (EE 1443): BUILT-AWAITING-PLAYED-PATH — built in
demo87 on branch player-identity-build (tip 500900f, delta
base e0411b2) with 8 behavioral pins in test3.mjs; unit
1569/0 independently re-run by the coordinator. This
fixture closes only at a ship's played-path pass. See the
EE 1440–1443 MERGE REQUEST in DEV-LOOP-LOG.md.

Evaluator note (EE 1705, CLAUDE-PLAYED, claude-ni-knight, build EE 1654): UNREACHABLE (leg 3) — nine dialed-168 plantings across two boots, all uncrossable on foot: the fox's feet level at the ring stood ≥1 above the ring's planted feetY every time, crosses stayed 0 (F-GAME-120, reconfirmed on this build). Legs 1–2 (the broken hardcore world) are WILL-ONLY. One planting produced a black frame and the toast 'You step back out of the tunnel — the crossing unmade' (recorded as unresolved U1: a transit may start and then abort; the game's transit state is not exposed). No viewport or golden viewport was seen. Evidence: node ~/eval-ee1700/work/ (REPORT.md, trace-F57*.json, shots/F57-*.png). Does not close the fixture.

### F-GAME-58 — a golden viewport exists with the moment of your death
Will's ruling (EE ~1434, verbatim): "a golden viewport
exists with the moment of your death"
Check (played path): (1) In the rescue visit created
by a Hardcore death, among the Workshop's viewports
one is golden — its frame in Joy's flare gold — and
looking through it shows the moment of the death that
brought the fox here: the death place at the death
instant, held still. (2) There is one golden viewport:
a later death replaces the moment it holds; golden
viewports do not accumulate. (3) A player who has
never died has no golden viewport; for a player who
has died, it persists in later presences in 168,
holding the most recent death's moment. (4) In the
broken visit it is browse-only, like the other
viewports.
Design: PLAYER-IDENTITY-DESIGN.md, Hardcore section,
"Viewports in the Workshop — the golden viewport"
(EE ~1434).
Status: OPEN (EE ~1434) — identity design amendment,
CLAIMED-BY-CHAT; the identity build is halted at the
platform flag (EE 1372), so this fixture's played-path
pass waits on the build's resumption and ship. Terms
as designed (flagged readings, PLAYER-IDENTITY-
DESIGN.md open items 14–15): the moment is held, not
replayed, and one golden viewport holds the latest
death — the alternatives are Will's open rulings; and
whether the golden viewport is a portal in a normal
presence (the design reads it as following the mode
rule — a portal to the place of death, arriving at the
death realm's Arrival) is likewise Will's to rule, not
decided here.
Annotation (EE 1443): BUILT-AWAITING-PLAYED-PATH — built in
demo87 on branch player-identity-build (tip 500900f, delta
base e0411b2) with 7 behavioral pins in test3.mjs; unit
1569/0 independently re-run by the coordinator. This
fixture closes only at a ship's played-path pass. See the
EE 1440–1443 MERGE REQUEST in DEV-LOOP-LOG.md.

Evaluator note (EE 1705, CLAUDE-PLAYED, claude-ni-knight, build EE 1654): WILL-ONLY — the golden viewport exists only inside a rescue visit; the gate chain (unlock key → chosen home → Hardcore entry → Hardcore death → rescue) stops a free profile at the first link. Leg 3's clause is additionally UNREACHABLE while 168 cannot be entered on foot (F-GAME-120). Evidence: node ~/eval-ee1700/work/REPORT.md. Does not close the fixture.

### F-GAME-59 — the tune for 168 is the Exocortical Aria; the hiding table's reveal teaches it; playing it opens the Workshop
Will's ruling (EE ~1436, verbatim): "Use the Exocortical
Aria tune for 168."
Check (played path): (1) The tune of record for portal
code 168 is the Exocortical Aria: playing the Aria on
the instrument opens the Workshop rift, and walking
through it crosses to the Workshop's Arrival, as on any
dialed entry. (2) The hiding table's reveal (F-GAME-56,
clause 3) teaches this tune: the reveal presents the
Aria as the way the hidden coordinate is played — the
coordinate is the secret's substance, the Aria is how
it is played. (3) After learning it, the player can
play the Aria deliberately at will to reach the
Workshop by the dialed path, where the place is named
as on any dialed entry.
Design: PLAYER-IDENTITY-DESIGN.md, Hardcore section,
"The tune for 168 — the Exocortical Aria" (EE ~1436);
WORKSHOP-DESIGN.md cross-note (EE ~1436).
Status: OPEN (EE ~1436) — identity design amendment,
CLAIMED-BY-CHAT; the identity build is halted at the
platform flag (EE 1372), so this fixture's played-path
pass waits on the build's resumption and ship.
Assumptions and open terms, stated plainly: this
fixture assumes the Aria is the tune of record for 168.
The Aria's definition — its notes/sequence — is NOT in
the record (searched: the phexts, the game's tune/dial
record, the music record, the dated memory notes; the
only "Aria" in the record is the narration voice), so
the played-path check runs against the Aria once Will
provides its definition (PLAYER-IDENTITY-DESIGN.md
open item 16); no substitute tune is composed or
pinned in its place. Whether the plain 1-6-8 chord
still opens the Workshop alongside the Aria, or the
Aria is the only tune in, is likewise open (open
item 17) and is not decided by this fixture.
Annotation (EE ~1437): Will located the Aria in the
audio — "The Exocortical Aria can be heard throughout
the early Exo Dreams songs. It is an emergent feature
of how Emi and I handed songs off to Suno." An
extraction over the earliest 15 Exo Dreams songs
produced a CANDIDATE definition
(~/workspace/nova-fox/EXOCORTICAL-ARIA-EXTRACTION.md),
status: awaiting Will's ratification. This fixture's
played-path check runs once the RATIFIED definition
lands; the candidate is not pinned here and no part of
this fixture is satisfied by it.

### F-GAME-60 — after defeating the Hall boss, the player can climb out of the Hall dungeon and can port out — never stuck
Will's feedback (EE 1440, played on the EE 1427 build,
verbatim): "unable to climb out of the hall
dungeon...unable to port...stuck after defeating the
boss"
Check (played path, on the shipping build): enter the
Hall dungeon by the entrance shaft, defeat the
guardian, and then leave by EACH designed exit in
turn: (1) climb out of the dungeon on foot through the
shaft, from the hall floor to the surface, using only
the world's own footholds and the fox's ordinary jump —
no flight, no carving, no teleport; (2) port out by
playing a tune and walking through the rift it opens
inside the Hall; (3) dial out via the morse dial.
Every exit works; at no point after the boss's fall is
the player without a working way out. The boss's death
itself changes no exit (recon: it never did — it
writes one scar override and nothing else).
Recon (EE 1440, ~/workspace/nova-fox/FEEDBACK-PLAY-
EE1427.md, probe-executed on the EE 1427 tree): the
climb's foothold spiral (world.js dungeonBlockAt) is
laid only above the ceiling (y > ceilY) — the first
foothold stands 7 levels above the hall floor with no
intermediate standable cell, so the climb cannot
start; the spiral's top steps are carved where a
perimeter column's surface undercuts the center's; the
tune port's rift grounds itself on heightAt (the
terrain surface ~16 blocks overhead), so its
walk-through trigger can never be met underground;
the morse-dial arrival path functions but is not the
taught travel path.
Status: OPEN (EE 1440) — EE 1427 playtest batch,
CLAIMED-BY-CHAT; a requirements window is open and NO
fix is dispatched; when the window closes this item
dispatches FIRST (softlock-first re-sequencing).
Status update (EE 1443): BUILT-AWAITING-PLAYED-PATH —
producer commit f5511e3 on branch ee1427-fixes, tree
demo88, unit 1509/0 (6 new pins; the BFS standable-path
pin FAILS on the pre-fix geometry and PASSES on the
fixed tree; the hall-floor rift pin passes; surface
rift behavior unchanged, existing pins unedited). The
shaping strike's Hall refusal (game3.js) is left in
place by name — the foothold fix makes carving
unnecessary. Closes only on a ship's played-path pass
over all three exits (climb, tune rift, morse dial).
Annotation (EE 1445): repeat reported — Will, playing
the EE 1440 ship: "same Hall stranded scenario". That
build (demo86, exo cb394e9) PREDATES this fixture's
fix (producer commit f5511e3, demo88, EE 1441–1443,
in production under the EE 1427 batch): the repeat is
a sequencing fact about which build he played, not a
failure of the fix. Played-path verification is still
owed on the first build that carries the fix.

Evaluator note (EE 1709, CLAUDE-PLAYED, claude-elven-path, build EE 1654): UNREACHABLE — the Hall entrance shaft was never reached in 4 boots: the fox stalls at a terrain face at x≈38 on the z=23.7 line, jump-loops, and is killed there by surface monster #5 (the CAND-TEL-1648-2 finding, confirmed in the same sessions). The boss fight and both exits were not played; no verdict on them. Evidence: node ~/eval-ee1700/work/ (REPORT.md, poll-F-GAME-60-1.jsonl, poll-CAND-TEL-1..3.jsonl). Does not close the fixture.

### F-GAME-61 — the Hall boss fight is a real challenge
Will's feedback (EE 1440, verbatim): "fight was far
too easy" (of the Hall boss, the guardian/Keeper).
Check: Will's played verdict on the shipping build is
the bar — the boss fight must read as a real challenge
to the player who just found the minor monsters
"better". As a tuning instrument behind that verdict,
recon PROPOSES this measurable proxy (a proposal, not
a ruling — Will has not set these numbers): under a
reference play pattern (Star Lance; charged strikes
released only inside the Heart's exposure windows; no
healing items), the fight's time-to-kill is at least
60 fight ticks and the fox takes at least 4 HP of
damage before the kill. A fix tuned to the proxy still
passes or fails on Will's played verdict.
Recon numbers (EE 1440): guardian hp 6 true strikes;
the Heart gate (guardianStrikeDamage) — shuttered,
only a charged blow scores 1; exposed, weapon damage
(+1 charged); exposure lasts 3 ticks (2 at phase 3)
per slam/rush cycle; boss stages at [10, 24] fight
ticks; shadow-spit damage 2. The design's own note
(world.js): "The number is not the difficulty; the
shuttered Heart is" — in the EE 1427 played run, the
cadence did not bite.
Status: OPEN (EE 1440) — EE 1427 playtest batch,
CLAIMED-BY-CHAT; no fix dispatched while the
requirements window is open.
Status update (EE 1444): BUILT-AWAITING-PLAYED-PATH —
producer commit d28ccb5 on branch ee1427-fixes, tree
demo88, unit 1512/0. The recon-proposed proxy is now
pinned as a proposal: a deterministic reference-pattern
simulation driving the real guardian code measures
time-to-kill 65 fight ticks and 47 HP of fox damage
taken (pre-fix baseline measured: 11 ticks, 6 HP).
Tuning: guardian hp 6 -> 30, guardianPhase thresholds
kept at the thirds (20/10); no other fight parameter
changed. The fixture itself stays OPEN — Will's played
verdict on the shipping build is the bar, not the pin.
Annotation (EE 1445): repeat reported — Will, playing
the EE 1440 ship: "boss fight way too easy". That
build (demo86, exo cb394e9) PREDATES this fixture's
tuning (producer commit d28ccb5, demo88, EE 1444, in
production under the EE 1427 batch): the repeat is a
sequencing fact about which build he played, not a
failure of the tuning. Played-path verification —
Will's verdict on a build carrying the tuned
guardian (hp 30) — is still owed.
Annotation (EE 1531): PLAYED VERDICT received — Will,
playing the EE 1522 ship (the first build carrying the
tuned guardian, hp 30, to reach his hands): "the boss
fight in 1522 was decent, although the boss didn't
path well". "Decent" is the first played evidence on
the tuned boss and is recorded as such; the fixture's
full bar (a real challenge, by his verdict) stays
Will's call — the fixture remains OPEN. The pathing
half of the verdict is a separate defect, inscribed
as F-GAME-76.
Annotation (EE 1609): PLAYED VERDICT received — Will,
playing the EE 1603 ship (FEEDBACK-PLAY-EE1603.md):
"first boss fight had good pacing, the boss isn't
particularly difficult". Pacing evidence FOR the tuned
fight; difficulty still reads short of the fixture's
bar (a real challenge, by his verdict). The fixture
remains OPEN.

Evaluator note (EE 1711, CLAUDE-PLAYED, claude-ashfall-haven, build EE 1654): UNREACHABLE — the Hall was never entered, so no TTK/HP-lost/phase measurement exists and no claim is made about difficulty either way. The surface walk to the shaft killed the fox 5 times in the band z≈23.7–24.7, x 35–57 (independently corroborating the CAND-TEL-1648-2 death band), and nf_move_to additionally stalled outright at one spot for ~290 s (no pathfinding). Will's EE 1603 read ('good pacing, the boss isn't particularly difficult') stands unmeasured against. Evidence: node ~/eval-ee1700/work/ (REPORT.md, boss-result-1.json, trace-F-GAME-61-1.json, route-rows.json). Does not close the fixture.

### F-GAME-62 — Joy stays in view
Will's feedback (EE 1440, verbatim): "joy hides /
doesn't stay in view"
Check (played path): while Joy is present with the
fox — walking, turning, and in a fight — she remains
within the player's view in ordinary play, without the
player having to turn around to find her. She is a
companion light meant to be seen (EE 995, item 8:
"Joy should be present, visually").
Current mechanism (recon, EE 1440): stepJoy
(game3.js) anchors her BEHIND the fox relative to his
yaw (back 1.15, side 0.95, up 2.35) on an exponential
lag — she is stationed by construction in the view's
blind spot, re-anchored behind every turn, trailing
further out of frame while moving; her form is small
(core r 0.16, ring r 0.34). She is never hidden by any
visibility flag; the anchor geometry is the defect
this fixture bars.
Status: OPEN (EE 1440) — EE 1427 playtest batch,
CLAIMED-BY-CHAT; no fix dispatched while the
requirements window is open.
Status update (EE 1445): BUILT-AWAITING-PLAYED-PATH —
producer commit 1bc8826 on branch ee1427-fixes, tree
demo88, unit 1519/0 (7 new pins, no re-pins). Joy is
re-stationed at a front-quarter anchor (new pure
joyAnchor in world.js: ahead 2.8, right 0.95, up 2.35 —
was 1.15 behind) and her exponential follow is
stiffened 3.2 -> 10; both numbers were forced by cone
simulations against the real camera rig (74° FOV,
37° half-angle): at the old station she sat 135–162°
off the view axis (never in the cone); at the new
station the worst simulated angle across rest, an 8 s
run, and full turns both directions is 32.41° of 37°.
The fixture stays OPEN — Will's played verdict on the
shipping build is the bar.

Evaluator note (EE 1711, CLAUDE-PLAYED, claude-ashfall-haven, build EE 1654): PARTIAL — Joy is in frame in 15 of 18 screenshots across walking, five turns and a fight (all six fight shots); 3 absences coincide with boards/large geometry filling the frame, each bounded under ~7 s by neighbouring shots; occlusion vs off-frame is not distinguished (Joy's position is not exposed by the client). Evidence: node ~/eval-ee1700/work/ (REPORT.md, trace-F-GAME-62-1.json, shots/62-*.png). Does not close the fixture.

### F-GAME-63 — the game's visuals read as current, not aged, by 2027 standards
Will's feedback (EE 1440, verbatim): "graphics are
aged for 2027 standards"
Check: a direction fixture — it records the bar, not
a build. The bar: in Will's played judgment on a
shipping build, the game's visuals read as current
for 2027, not aged. What carries the game to that bar
is scoped in its own design pass (rendering, lighting,
materials, motion — the pass names its own surfaces);
this fixture is satisfied only by the played verdict,
not by any single technique landing.
Status: OPEN (EE 1440) — EE 1427 playtest batch,
CLAIMED-BY-CHAT; direction item — a design pass
follows, no build is implied by this fixture.

### F-GAME-64 — Nova Fox's world substrate is exosand
Will's feedback (EE 1440, verbatim): "exosand
substrate needed"
The tie, recorded: this is Will's standing exosand
direction from the Moots/Scroll Town chats
(EE ~1404–1430) — exosand generates glass fruit; in
the exosand simulator the user inhabits the substrate;
Nova Fox will use exosand; the temperature near Fox
rises and melts sand when he activates his sand power,
and he can also cool sculptures (the Elsa direction).
This fixture records that Nova Fox's world substrate
is to be exosand under that direction: the player
inhabits the substrate, and Fox's sand power heats and
melts the sand near him while cooling sets sculptures.
Check: a direction fixture — it records the bar, not
a build. The bar: a shipping build whose world
substrate is exosand in the terms above, verified on
the played path (the fox in the substrate; sand near
him heating/melting under his power; cooling setting
forms). The design pass that scopes the substrate
work follows separately.
Status: OPEN (EE 1440) — EE 1427 playtest batch,
CLAIMED-BY-CHAT; direction item — a design pass
follows, no build is implied by this fixture.
Annotation (EE 1536): Will elevated this to the game's
headline differentiator (EE ~1546, verbatim): "ExoSand,
geometry — really focus on this to differentiate us
from minecraft." The design pass has LANDED:
~/workspace/nova-fox/EXOSAND-GEOMETRY-DESIGN.md —
thermal field, melt flow, inhabiting, cooling/set
through the shared geometry record, glass fruit
(growth specified; its USE is flagged as Will's
ruling, not in the record), geometry language, engine
seams, and six build slices XS-1…XS-6 carrying
fixtures F-GAME-77…82. This fixture's stated bar is
met by slice XS-3 as scoped; the fixture closes only
on Will's played verdict on a shipping build, as its
text states. Open rulings flagged in the design §7:
glass fruit's use; the sand power's cost/limits;
whole-world vs sand-first scope; sculpture naming;
the melt bound's number.
Annotation (EE 1539): two §7 rulings have landed.
Will (verbatim): "sand power is flux based, Fox
charges when defeating monsters. glass shaping
generates powerups." §7.2 (the power's cost) is
RULED: flux-based, charged by defeating monsters —
XS-2's gate is cleared. §7.1 is ruled in part:
powerup generation attaches to glass shaping (the
set act, XS-3 / F-GAME-79), not to the fruit; the
fruit's own use and the powerup kinds stay unruled.
Still open from §7: whole-world vs sand-first scope;
sculpture naming; the melt bound's number.
Annotation (EE 1540, clock formula; relayed as
EE ~1565–1567): the foundation axiom has landed.
Will (verbatim): "voxels are 9D" — recorded in
EXOSAND-GEOMETRY-DESIGN.md §0.5 as this fixture's
foundation: the substrate's voxels are 9D-addressed
(realm rift coordinate + local position), bounded by
phext's delimiters — Will (verbatim): "delimiters of
unusual size" (the format's own name; a delimiter's
reset span grows with the dimension it bounds —
grounding and its one-byte honesty note in §0.5).
Open derivations D-1…D-3 flagged there, not filled.
Teaching leg: Will (verbatim): "users learn how to
shape subspace directly" — shaping is taught
hands-on in subspace on the guide chain's
just-in-time pattern (design §2.6); each slice
fixture F-GAME-77…82 carries its own teaching leg.

### F-GAME-65 — colors and realms are noticeable: a player can tell realms apart by sight
Will's feedback (EE 1440, verbatim): "colors and
realms aren't very noticeable"
Check (played path): while playing, the realms are
distinguishable by sight — a player crossing between
realms, or looking across a vista, can tell which
realm he is in and that it has changed, from the
world's colors and character alone (not from a label,
a toast, or the readout). The derived palette exists
in the build (world-geometry design: color derived
from the rift coordinate, realm tune root from hue) —
this fixture bars the PLAYED experience of it: the
derivation must read at play distance, in motion, in
the Hall's dusk and out of it.
Status: OPEN (EE 1440) — EE 1427 playtest batch,
CLAIMED-BY-CHAT; no fix dispatched while the
requirements window is open; a design-led readability
pass is the expected shape when it dispatches.

### F-GAME-66 — reaching the Hall and its first boss is an easy, direct walk
Will's feedback (EE 1445 by the clock formula; the
chat record carries ~1451 — played on the EE 1440
ship, verbatim): "getting to the Hall is too
convoluted - first boss should be an easy walk in the
park to reach"
Check (played path): a first-time player, from
Arrival, reaches the Hall and its first boss by an
easy, direct walk — the approach is short, legible,
and ungated beyond the walking itself; no convoluted
path stands between a new player and the first boss.
This fixture bars the APPROACH — the reachability and
simplicity of the route — distinct from F-GAME-61,
which bars the fight's difficulty once the boss is
reached: the first boss is a walk in the park to GET
TO; what happens in the room is F-GAME-61's question.
Route recon (EE 1445, read-only, demo86) is recorded
in ~/workspace/nova-fox/FEEDBACK-PLAY-EE1440.md,
tracing the current approach and naming its
convolutions.
Status: OPEN (EE 1445) — EE 1440 playtest batch,
CLAIMED-BY-CHAT; new direction — no fix dispatched
while the requirements window is open; the approach
redesign opens with its own design pass.
Annotation (EE 1446): the design pass has landed —
~/workspace/nova-fox/HALL-APPROACH-DESIGN.md (DESIGN
ONLY, grounded by read-back on demo86). Its shape:
the quest is stated at Joy's opening and in the
objective from the first frame, with the Ashfall
round-trip and the four tutorials demoted to
independently triggered enrichment that gates
nothing; and the Hall gains a ground-level entrance
— the Barrow Door in the barrow's western face at
the Deep Stone's row, a lit tread gallery descending
to the hall floor, the beacon + waypoint re-aimed to
the door — while the shaft-drop remains as a
discovery/shortcut. The fixture stays OPEN; the
build dispatches separately.

### F-GAME-67 — Joy pulses when she talks, driven by her voice stream
Will's feedback (EE 1522 build, received EE 1530, verbatim): "Joy
should pulse when she talks - an emergent property of the voice
stream"
Check (played path): while one of Joy's recorded narration beats is
playing, Joy's visible form pulses in time with the voice stream —
the pulse is DRIVEN by the playing audio (its envelope/amplitude),
an emergent property of the stream, not a fixed metronome animation
and not a timer keyed to the beat's start. When she is not speaking,
no talk-pulse runs.
Current state (recon, EE 1530, demo99 tree): Joy's voice is the
recorded narration (narration state, game3.js:1299 — speakingId +
queue over NARRATION_AUDIO beats; the music duck already keys off
narration.speakingId, game3.js:903-905). Joy's mesh (stepJoy) is
stationed at the F-GAME-62 front-quarter anchor; her core ring
rotates at a constant rate (game3.js:5415). Nothing on her form is
coupled to the voice stream.
Status: OPEN (EE 1530) — EE 1522 playtest batch, CLAIMED-BY-CHAT;
no fix dispatched while the requirements window is open.

Annotation (EE 1534): BUILT-AWAITING-PLAYED-PATH — producer branch ee1522-fixes, commit 50107aa828dbbf5357c5a83e104950ae9a3846cb (demo101). Joy's scale pulses from joyTalkPulse(narration.speaking.currentTime, narration.speaking.duration) — an envelope of the voice stream's own playback position (phrase swell x syllabic ripple), exactly 0 when she is not speaking; JOY_TALK_PULSE_MAX = 0.45. Her F-GAME-62 station and flare identity are unchanged (F-GAME-62 pins re-run green). 5 pins in test3.mjs. Unit suite 1873/0 at the item commit, 1882/0 at batch close. Awaiting the played path on the consumer gate copy.

Annotation (EE 1925): PORTED TO THE REBUILT REPO — this build lived only on archive producer branch ee1522-fixes (demo101) and never reached either exo lineage; re-landed on the rebuilt repo as builds/demo195 (branch penelope/port-lost-features-ee1923) with its pins carried verbatim; unit suite 3031 passed / 0 failed on the ported tree. Status returns to BUILT-AWAITING-PLAYED-PATH; closes only on a played verdict on a carrying build.

### F-GAME-68 — the game's text renders in the Penny v1 font
Will's feedback (EE 1522 build, received EE 1530, verbatim): "use
the Penny v1 font"
Check (played path): the game's rendered text — HUD, menus, panels,
popups — is set in the Penny v1 font (the first cut of Will's
handwriting-program font under the Penny name), visibly distinct
from the system faces it replaces.
Current state (recon, EE 1530, demo99 tree): no custom font is
embedded anywhere in the build — body text is ui-sans-serif /
system-ui (page3.html:19) and display text is Georgia serif
(page3.html, passim).
Status: OPEN (EE 1530) — EE 1522 playtest batch, CLAIMED-BY-CHAT;
no fix dispatched while the requirements window is open.

Annotation (EE 1534): BUILT-AWAITING-PLAYED-PATH — producer branch ee1522-fixes, commit 31cc590feb6d9e0e508876442306a39670059ea4 (demo101). Penny v1 ships in the tree at assets/Penny-v1.woff2 (488404 bytes, sha256 863fe150f32d3a69874c325597550d7fb326cb86c6617c964af45d0c3f1606bc) and is embedded by build3.py as a data URI into the @font-face; "Penny v1" leads the body stack and every Georgia display stack, prior stacks kept as fallback. 4 pins in test3.mjs, including the embedded bytes decoding byte-for-byte to the shipped file. Unit suite 1882/0 at batch close. Awaiting the played path on the consumer gate copy.

Annotation (EE 1925): PORTED TO THE REBUILT REPO — this build lived only on archive producer branch ee1522-fixes (demo101) and never reached either exo lineage; re-landed as builds/demo195 (branch penelope/port-lost-features-ee1923): assets/Penny-v1.woff2 verified byte-for-byte against the sha256 pinned above (863fe150…), build3.py embed + page3.html stacks carried; unit suite 3031 passed / 0 failed. Status returns to BUILT-AWAITING-PLAYED-PATH; closes only on a played verdict on a carrying build.

### F-GAME-69 — the Small Sword damages monsters more
Will's feedback (EE 1522 build, received EE 1530, verbatim): "small
sword should damage monsters more"
Baseline pinned from the code (EE 1530, demo99 tree): the Small
Sword deals 1 damage per landed strike — applyStrikeHit
(game3.js:6478) applies strikeMonster `landed` times, strikeMonster
does m.hp-- per application (world.js:2442ff), and the sword's
landed count is 1, IDENTICAL to the bare paw (world.js:2372: the
flicker's hp 2 is "sword/paw x2, Star Lance dmg x1"; the Star
Lance's landed count is 2).
Check (played path): with the Small Sword in hand, a landed strike
removes more than 1 HP from a monster — the sword is a real step up
from the bare paw, felt in ordinary fights (e.g. the hp-3 surface
glimmer falls in fewer sword strikes than paw strikes). The exact
new number is the fix pass's to set against the cast's hp table;
this fixture bars the played fact of "more", with the baseline
above as the floor it must exceed.
Status: OPEN (EE 1530) — EE 1522 playtest batch, CLAIMED-BY-CHAT;
no fix dispatched while the requirements window is open.

Annotation (EE 1534): BUILT-AWAITING-PLAYED-PATH — producer branch ee1522-fixes, commit 90235146af39733fdf82cfb9345c881f673313c8 (demo101). ITEM_DEFS.sword.damage 1 -> 2; bare paw stays 1; the Star Lance keeps range 7.5 vs the sword's 5.2 and its 1.5x swing scale. TTK pins in test3.mjs: flicker (hp 2) paw x2 / sword x1; glimmer (hp 3) paw x3 / sword x2. Unit suite 1859/0 at the item commit, 1882/0 at batch close. Awaiting the played path on the consumer gate copy.

Annotation (EE 1925): PORTED TO THE REBUILT REPO — this build lived only on archive producer branch ee1522-fixes (demo101) and never reached either exo lineage; re-landed on the rebuilt repo as builds/demo195 (branch penelope/port-lost-features-ee1923) with its pins carried verbatim; unit suite 3031 passed / 0 failed on the ported tree. Status returns to BUILT-AWAITING-PLAYED-PATH; closes only on a played verdict on a carrying build.

### F-GAME-70 — galaxies move at singularity rates
Will's feedback (EE 1522 build, received EE 1530, verbatim):
"galaxies should move at singularity rates"
What "galaxies" are in the render (pinned, EE 1530): the subspace
star view — SKY_GALAXIES, authored structures in subspace projected
per realm by galaxyView (world.js:4800) into point clusters + glow
discs (game3.js:3981ff; EE 1286: stars render from a view of
subspace). Current motion: NONE — the projection is recomputed on
realm change only (game3.js:4116); within a realm the galaxies are
static.
Check (played path): looking at a realm's sky, the galaxies are in
visible motion — drifting/turning at singularity rates (fast, felt
motion, not a barely-perceptible crawl), while the per-realm
projection still holds (each realm's sky remains its own view of
the same subspace geography).
Status: OPEN (EE 1530) — EE 1522 playtest batch, CLAIMED-BY-CHAT;
no fix dispatched while the requirements window is open.

Annotation (EE 1534): BUILT-AWAITING-PLAYED-PATH — producer branch ee1522-fixes, commit 5b79f5692e4851048681d9406d22963d109922b8 (demo101). Galaxies drift at GALAXY_DRIFT_RAD_PER_SEC = 2pi/24 (one full turn in 24 s): world.js galaxyViewAt + the render path rotates the galaxy points and glow discs by elapsed time, no per-frame allocation or re-projection; per-realm projection identity preserved (distance/zenith/angular size invariant, realms distinct). 5 pins in test3.mjs. Unit suite 1868/0 at the item commit, 1882/0 at batch close. Awaiting the played path on the consumer gate copy.

Annotation (EE 1925): PORTED TO THE REBUILT REPO — this build lived only on archive producer branch ee1522-fixes (demo101) and never reached either exo lineage; re-landed on the rebuilt repo as builds/demo195 (branch penelope/port-lost-features-ee1923) with its pins carried verbatim; unit suite 3031 passed / 0 failed on the ported tree. Status returns to BUILT-AWAITING-PLAYED-PATH; closes only on a played verdict on a carrying build.

### F-GAME-71 — the "broken through — for good" effect shows at most twice per game session
Will's feedback (EE 1522 build, received EE 1530, verbatim):
"\"broken through - for good\" only show this effect twice per
game session"
Where it fires today (pinned, EE 1530, demo99 tree): the shaping
(form/brush) strike's damagePopup at game3.js:6754 —
`broken through ×${broke} — for good` (broke > 1) or "broken
through — for good" (broke = 1) — fires on EVERY shaping strike
that breaks at least one block. There is no counter and no cap;
a digging-heavy session sees it every few seconds. (The
single-block chisel path's "shaping strike — broken through",
game3.js:6442, and the "already broken through" refusals at
6434/6723 are different copy and are not this effect.)
Check (played path): across one game session, the "broken through
— for good" popup appears at most twice, however many blocks the
fox breaks through; the shaping itself, its yield, and its other
feedback are unchanged — only the effect's repetitions are capped.
A new session resets the allowance.
Status: OPEN (EE 1530) — EE 1522 playtest batch, CLAIMED-BY-CHAT;
no fix dispatched while the requirements window is open.

Annotation (EE 1534): BUILT-AWAITING-PLAYED-PATH — producer branch ee1522-fixes, commit 498b5a20607c5971d52677332b3fa1aa6652638b (demo101). The shaping "broken through — for good" popup is capped at 2 showings per game session (BREAKTHROUGH_POPUP_CAP + module-level per-session counter in game3.js; a fresh load resets it). Break/yield/other feedback unchanged; the chisel path's different copy untouched. 4 pins in test3.mjs. Unit suite 1863/0 at the item commit, 1882/0 at batch close. Awaiting the played path on the consumer gate copy.

Annotation (EE 1925): PORTED TO THE REBUILT REPO — audit found this cap absent from the rebuilt lineage (it survived only as a cited precedent in F-GAME-86's pin); the build lived only on archive producer branch ee1522-fixes (demo101). Re-landed as builds/demo195 (branch penelope/port-lost-features-ee1923): world.js predicate + game3.js session counter + pins; unit suite 3031 passed / 0 failed. Status returns to BUILT-AWAITING-PLAYED-PATH; closes only on a played verdict on a carrying build.

### F-GAME-72 — Joy subtly guides the player toward the waypoint
Will's feedback (EE 1522 build, received EE 1530, verbatim): "Joy
should subtly guide the user toward the waypoint"
Check (played path): while a waypoint is active (today: the Hall
waypoint — beacon + HUD diamond, stepWaypoint game3.js:5368), Joy
herself subtly steers the player toward it — her station/motion
biases toward the waypoint's direction so that following Joy leads
the right way. The guidance is SUBTLE: she remains the F-GAME-62
companion in view, never a pointer, a drag, or a teleport; with no
waypoint active she keeps her ordinary station.
Current state (recon, EE 1530): Joy's station is the fox's
front-quarter anchor (F-GAME-62), indifferent to the waypoint's
direction; no coupling between stepJoy and stepWaypoint exists.
Status: OPEN (EE 1530) — EE 1522 playtest batch, CLAIMED-BY-CHAT;
no fix dispatched while the requirements window is open.

Annotation (EE 1534): BUILT-AWAITING-PLAYED-PATH — producer branch ee1522-fixes, commit e3bb5693615e7951139e67d2b0649a5be6ced7e2 (demo101). While the Hall waypoint is active, Joy's anchor leans toward the waypoint bearing: joyGuidedAnchor rotates joyAnchor's offset by JOY_WAYPOINT_LEAN = 0.35 of the angular gap, clamped to JOY_GUIDE_MAX_OFF_AXIS_RAD = 0.52 so she stays in the F-GAME-62 cone (pins re-run green); offset length/height preserved; no waypoint = anchor unchanged value-for-value. 5 pins in test3.mjs. Unit suite 1878/0 at the item commit, 1882/0 at batch close. Awaiting the played path on the consumer gate copy.

Annotation (EE 1925): PORTED TO THE REBUILT REPO — this build lived only on archive producer branch ee1522-fixes (demo101) and never reached either exo lineage; re-landed on the rebuilt repo as builds/demo195 (branch penelope/port-lost-features-ee1923) with its pins carried verbatim; unit suite 3031 passed / 0 failed on the ported tree. Status returns to BUILT-AWAITING-PLAYED-PATH; closes only on a played verdict on a carrying build.

### F-GAME-73 — the game's feedback door lands on a live wiki feedback page
Will's feedback (EE 1522 build, received EE 1530, verbatim):
"https://fox.phext.io/wiki/feedback?from=game&ee=1522 is down"
Check (played path): from the game (Esc menu → feedback door), the
feedback page loads — HTTP 200, the Nova Wiki's feedback page, with
the build's epoch arriving as the door sends it (?from=game&ee=<ship
EE>) — and a player can leave feedback there. The door's URL form
(feedback.js:19-20) is correct; what is barred is the dead landing.
Recon (EE 1530, full record in FEEDBACK-PLAY-EE1522.md RECON A):
the exact URL returns HTTP 404 from both the hub and the public
path; every /wiki/* path 404s while the game root serves 200; the
served root /sites/web/fox.phext.io contains ONLY the game (no
wiki/ directory), the nginx site config has no wiki location, and
install.sh has no wiki handling. feedback.js's own header records
the URL as an UNCONFIRMED default (W-2 MR) — the wiki's home was
never named. Verdict: a serving-layer absence, not a game-link,
DNS, or service failure.
Status: OPEN (EE 1530) — EE 1522 playtest batch, CLAIMED-BY-CHAT;
no fix dispatched while the requirements window is open. (Where
the wiki should live is a naming Will's record leaves open — the
fix pass may need his word on the wiki's home before the door can
be pointed at it.)

Fix pass (EE 1531): root cause established — the game install displaced the wiki: ~/fox-phext-launch/install.sh step 2 overwrites /etc/nginx/sites-available/fox.phext.io from its template, which never carried the wiki's proxy legs, erasing them on every install (the EE 1522 install included). The wiki instance never went down (service active, 200 on 127.0.0.1:8082, SSO locked/ready, Feedback scroll read back 200 with its page body, EE 1531). Fix landed in the launch packages: the game vhost template now carries the wiki's leg-1 + leg-2 blocks with their markers (sha256 43eda788…), and the game install.sh asserts the wiki instance is live before installing and dies in smoke unless /wiki/ = 200, /api/wiki/status = 200, and the door = 302 (sha256 6ea8dbd9…). The staged patched live vhost is byte-identical to the patched template and passes nginx -t syntax. Status: PARTIAL — the public leg waits on Will's single sudo step (`bash ~/nova-fox-wiki-launch/install.sh` on awsbox; sudo is Will-interactive only). The played-path check (Esc → feedback door → feedback page loads, 200 after the design's 302 hop to the shell at the Feedback scroll, query preserved) can only be marked PASS after that run; pre-flip probes at EE 1531 still read 404 from awsbox and the hub. Full record: ~/workspace/nova-fox-restructure/fix-ee1530-wiki/RESULT.md.

### F-GAME-74 — the Homecoming book is visual
Will's feedback (EE 1522 build, received EE 1530, verbatim):
"homecoming book should be visual"
Check (played path): the Homecoming book (Esc menu) presents the
cast VISUALLY — a met character appears as their portrait/image,
not as a line of text; the unmet remain veiled (realm hints only,
per the established book rule). The book reads as a book of faces
and places, not a list.
Current state (recon, EE 1530, demo99 tree): renderCollectBook
(game3.js ~2990) renders collectBookLines as plain text divs into
#collect-book-body (page3.html:1185) — names after meeting, realm
hints before, no imagery anywhere in the book — though the cast's
portrait set exists in the game (EE ~1354 roster).
Status: OPEN (EE 1530) — EE 1522 playtest batch, CLAIMED-BY-CHAT;
no fix dispatched while the requirements window is open.

Design note (EE 1534): DESIGN LANDED — ~/workspace/nova-fox/BOOK-VISUAL-DESIGN.md (EE 1531 design pass, DESIGN ONLY); build not dispatched. Fixture remains OPEN.

### F-GAME-75 — Video settings carry a broad parameter-tuning surface
Will's feedback (EE 1522 build, received EE 1530, verbatim):
"Video settings should have all sorts of parameter tuning, for
science"
Check (played path): the Esc Video settings panel exposes a broad
set of tunable rendering/video parameters — sliders/controls
across the render surface (beyond today's two) — each taking
effect live in the view, so a player can experiment "for science".
The exact parameter list is the fix pass's design surface; this
fixture bars the played fact of breadth + live effect.
Current state (recon, EE 1530, demo99 tree): the panel
(page3.html:1163) carries exactly two cycling controls — render
scale (RENDER_SCALES) and view distance (VIEW_DISTANCES)
(game3.js:10457-10463, 10952-10963).
Status: OPEN (EE 1530) — EE 1522 playtest batch, CLAIMED-BY-CHAT;
no fix dispatched while the requirements window is open.

Design note (EE 1534): DESIGN LANDED — ~/workspace/nova-fox/VIDEO-TUNING-DESIGN.md (EE 1531 design pass, DESIGN ONLY); build not dispatched. Fixture remains OPEN.

### Verdict annotation (EE 1530) — the EE 1361 "Save Game" item: PASS on the played path
Registry gap, named plainly: the EE 1361 batch item ("Save the
world to .phext" -> "Save Game", FEEDBACK-PLAY-EE1361.md) was never
assigned its own F-GAME fixture number — the batch's fixtures are
F-GAME-40..44. This annotation records the verdict against the
item itself rather than inventing a number for it.
Will's verdict (EE 1522 build, received EE 1530, verbatim): "Save
Game text - verified the output is legible though!! +1"
Disposition: PASS (played path) — on the EE 1522 build Will saved
and verified the Save Game output is legible. The item is closed
by his verdict.

### Repeat annotation (EE 1530) — the EE 1361 digging-purpose item: REPEAT-REPORTED, still purposeless in play
Registry gap, named plainly: the EE 1361 batch item ("what is the
purpose of digging?", FEEDBACK-PLAY-EE1361.md) was likewise never
assigned its own F-GAME fixture number. This annotation records
the repeat against the item itself; no duplicate fixture is
inscribed.
Will's feedback (EE 1522 build, received EE 1530, verbatim):
"digging still serves no purpose"
Disposition: REPEAT-REPORTED (EE 1530) — digging remains without a
felt purpose in play. Recorded against the claim the game itself
now makes (page3.html:964: "Digging has a point now: what the
chisel breaks, you carry. Place a carried block and it stands in
the world for every fox, for good... the world buys back what you
cannot use") — the played experience does not bear the claim out.
The item stays open, awaiting the batch's dispatch on the
requirements window's close.

### F-GAME-76 — the Hall boss paths well through the Hall's geometry
Will's feedback (EE 1522 build, received EE 1531, verbatim):
"the boss fight in 1522 was decent, although the boss didn't
path well"
Check (played path): during the Hall boss fight, the guardian
navigates the Hall's geometry credibly under the acceleration
motion model (F-GAME-51): it reaches the fox around the
columns and the shaft without grinding on obstacles, pinning
itself against geometry, or taking absurd lines — its pursuit
reads as a hunter moving through a room it knows, not a
velocity vector colliding with one. The bar is Will's played
verdict on the shipping build.
Relation: distinct from F-GAME-61 (fight challenge — its
played verdict "decent" was recorded the same day) and from
F-GAME-51 (the accel model itself, shipped EE 1440): this
fixture is about the guardian's navigation of the Hall in
particular, under that model.
Status: OPEN (EE 1531) — EE 1522 playtest batch addendum;
no fix dispatched yet.

### F-GAME-77 — warm sand: the ground notices the fox (ExoSand XS-1)
Direction: Will (EE ~1546, verbatim): "ExoSand, geometry
— really focus on this to differentiate us from
minecraft." Design: EXOSAND-GEOMETRY-DESIGN.md §6, XS-1.
Check (played path): standing in sand-bearing ground,
the sand around the fox warms visibly — its tint shifts
toward the realm's derived accent — and cools behind
him as he walks away. No geometry changes; this bars
the thermal field and its render seam only.
Status: OPEN (EE 1536) — design landed; no build
dispatched yet.
Annotation (EE 1588): BUILD DISPATCHED on the chat
line, front of the line per Will (EE ~1607,
verbatim): "exo sand hasn't appeared anywhere yet."
The queue-behind-THE-PILLAR deferral is named in the
dispatch as the defect being repaired. XS-2
(F-GAME-78) chains immediately after XS-1 lands
merge-ready, and the sand skill (F-GAME-89) lands
with XS-2.
Teaching annotation (EE 1540): Will (verbatim):
"users learn how to shape subspace directly."
This slice's teaching leg (design §2.6): recognition
— at the first warm sand, the guide names what the
player sees, in the world; no verb is taught here.
Annotation (EE 1590): BUILT-AWAITING-PLAYED-PATH.
XS-1 built hub-side in demo117 on branch
ee1588-exosand-xs1 @
d5d22ce2e6e32fe626054283107d2d9cb40f716b (pushed,
ls-remote verified), delta base e80a801 (demo116).
Unit: baseline 2025/0 at the delta base → final
2046 passed, 0 failed (+21 XS-1 pins, no existing
pin weakened or deleted). The thermal field is
session state in world.js (cold/warm carried, melt
threshold held above the ambient cap — no melt, no
verbs, no geometry change); warmth rides chunk
vertex colours in place toward the realm's wg7
derived accent, never a remesh; the guide's
BEAT-warmsand line fires exactly once at the first
warm sand. NOT merged, NOT stamped, NOT staged —
the fixture closes only on Will's played verdict.
MR entry: DEV-LOOP-LOG.md EE 1590. Evidence:
~/workspace/nova-fox-restructure/build-ee1588-xs1/RESULT.md.
Annotation (EE 1609): PLAYED-PATH FAILED. XS-1
shipped EE 1598 (demo124) and Will installed and
played the carrying line through EE 1603; his
EE 1603 playtest verdict (verbatim): "no exo sand
to speak of." The warmth this fixture bars was not
found in play. A repeat report (first at EE ~1607,
"exo sand hasn't appeared anywhere yet") means the
fixture's played-path check was never actually run
in his medium before ship — the unit pins proved
the mechanism, nobody stood in the sand and looked.
That is a process defect, escalated as such in
DEV-LOOP-LOG (EE 1609 entry). Diagnosis + presence
fix dispatched EE 1609 (chat line, brief B).
Annotation (EE 1611): BUILT-AWAITING-PLAYED-PATH
(EE 1609 fix). The presence fix built hub-side in
demo127 on branch ee1609-exosand-presence @
9db96123f9be3415cac45878e612af1f7be773e8 (pushed,
ls-remote verified), delta base exo e0d4a67
(demo126). Unit: baseline 2121/0 at the stack base
-> final 2129 passed, 0 failed (+8 EE1609 pins, no
existing pin weakened or deleted; two named
re-pins: the XS-1 multiplier formula and the XS-2
verb order — see the DEV-LOOP-LOG MR entry).
For this fixture: SANDSTONE now wears its own
TILE.SAND (warm gold, drawn in the atlas builder)
on all faces instead of TILE.ASH_SIDE, and
thermalWarmMultiplier gains a universal heat blend
(amber register) so warmth shifts HUE as well as
brightness in every realm — Nova at warmth 1 is
[1.35, 1.038, 0.7728], not a uniform scalar.
NOT merged, NOT stamped, NOT staged — the fixture
closes only on Will's played verdict.
direction (EE ~1404–1430): the temperature near Fox
rises and melts sand when he activates his sand power.
Design: EXOSAND-GEOMETRY-DESIGN.md §6, XS-2.
Check (played path): the fox activates his sand power
on a slope; melted sand slumps, flows downhill within
the bounded delta, and pools in the hollow; the fox
stands in the pool, sunk below the original surface
line. Exclusion zones (Arrival pad, dungeon footprint,
item spots, carve footprints) do not melt.
Status: OPEN (EE 1536) — design landed; the sand
power's cost/limits ruling (design §7.2) should land
before this slice builds.
Annotation (EE 1539): the §7.2 ruling has LANDED.
Will (verbatim): "sand power is flux based, Fox
charges when defeating monsters." The melt draws
flux; defeating monsters charges the fox's flux.
This slice's ruling gate is CLEARED — it builds on a
flux cost with monster defeats as the charge source
when its pipeline turn comes.
Teaching annotation (EE 1540): Will (verbatim):
"users learn how to shape subspace directly."
This slice carries the shaping teaching itself
(design §2.6): it fires on the first flux charge —
the player melts real ground at the moment of need,
hands-on in subspace; the first use is the lesson.
Annotation (EE 1588): BUILD CHAINED directly behind
XS-1 on the chat line (Will EE ~1607). Flux-hook
coordination: the dopamine D2 slice (defeat → flux)
is designed but NOT yet built, so XS-2 builds the
shared defeat→flux hook and broadcasts it in its
DEV-LOOP-LOG MR entry; D2 consumes this hook when
its turn comes — one hook, never two. The sand
skill (F-GAME-89) lands with this slice: the melt
is the skill exercised.

Annotation (EE 1592): BUILT-AWAITING-PLAYED-PATH.
XS-2 built hub-side in demo118 on branch
ee1590-exosand-xs2 @
284c78051b6a4da3ebe055f21ae558ab3486a086 (pushed,
ls-remote verified), stack base exo e80a801 +
XS-1 d5d22ce. Unit: baseline 2046/0 at the stack
base -> final 2082 passed, 0 failed (+36 XS-2
pins, no existing pin weakened or deleted). The
melt: BIND verb sandMelt (default Backslash,
remappable); activation spends MELT_FLUX_COST
= 5 flux, drives the field within radius 3 past
the melt threshold (boost 2 > 1.5; XS-1's ambient
cap 1.0 pinned never to melt); sand cells slump
toward their lowest neighbour, |delta| <= 2 per
event, hollows pool; exclusion zones and
BEDROCK/DEEPSTONE refuse by name; the fox wades
(melt ground below the pre-melt line, pace x0.55).
Melt state is a runtime layer — never the shared
record (pinned behaviourally + by inspection).
F-GAME-86 cue reading (stated in the MR): the
melt fires the shipped cue through the SAME
sandMeltCue() counter/cap — never a second
counter. NOT merged, NOT stamped, NOT staged —
the fixture closes only on Will's played verdict.
MR entry: DEV-LOOP-LOG.md EE 1590-1592. Evidence:
~/workspace/nova-fox-restructure/build-ee1591-xs2/RESULT.md.
Annotation (EE 1609): PLAYED-PATH FAILED. XS-2
shipped EE 1603 (demo126); Will installed and
played EE 1603 and reported (verbatim): "no exo
sand to speak of." Neither the melt nor the road
to it (first defeat → flux → skill → verb) was
found in play. Same process defect as F-GAME-77's
EE 1609 annotation: the played-path check was
never run in his medium before ship. Diagnosis +
presence fix dispatched EE 1609 (chat line,
brief B).
Annotation (EE 1611): BUILT-AWAITING-PLAYED-PATH
(EE 1609 fix). Same build as F-GAME-77's EE 1611
annotation: demo127, branch ee1609-exosand-presence
@ 9db96123f9be3415cac45878e612af1f7be773e8, unit
2129/0 (baseline 2121/0 + 8 EE1609 pins; two named
re-pins in the DEV-LOOP-LOG MR entry). For this
fixture: the melt verb's order is now skill gate ->
meltability (world.js meltWouldFlow, pure, in
applyMelt's own terms) -> spend -> melt — a press
on ground that cannot flow costs no flux and says
why ("the sand warms — but this ground will not
flow — it takes sand under your paws to melt"); and
the BEAT-sandskill teaching toast now appends the
melt verb's live binding label, composed at fire
time from the BIND store (sandSkillToastText).
A real melt still fires the F-GAME-86 cue through
the same counter/cap. NOT merged, NOT stamped,
NOT staged — closes only on Will's played verdict.

Evaluator note (EE 1706, CLAUDE-PLAYED, claude-best-willow, build EE 1654): PARTIAL — the recognition leg fires (toast 'The sand is warming under your paws, Fox — this ground notices you.'), proving state-level warming; the VISIBLE-tint leg was NOT demonstrated: measured patch movement ≤ ~5% against the ×1.75 R/B design ratio at full warmth, and one spot measured slightly darker/bluer over 20 s. The seat would not call FAILS (it could not prove the warmed cells were in frame; the camera cannot look down) and names the visibility judgment WILL-ONLY. The cool-behind leg was not tested. This evidence agrees with the register's FALSE (entry 35). Evidence: node ~/eval-ee1700/work/ (REPORT.md, trace-F-GAME-77-1.json, shots F77-A…J). Does not close the fixture.

— F-GAME-78 (the melt; defined inside this block): Evaluator note (EE 1706, CLAUDE-PLAYED, claude-best-willow, build EE 1654): HOLDS (confirmation) — with the skill held, the melt slumped the ground 16 → 15 at the fox, flux 11 → 6 (cost 5), HUD 'wading in your melt'; 5 melt cells at this spot vs 7 at EE 1631's different spot (recorded, not called a regression); melts at Arrival are refused without spending flux. Evidence: node ~/eval-ee1700/work/ (REPORT.md, trace-F-GAME-89-1.json). Does not close the fixture.

### F-GAME-79 — the set: cooling pours permanent glass (ExoSand XS-3)
Direction: Will (EE ~1546) + the standing exosand
direction: he can also cool sculptures — melt to flow,
cool to set. Design: EXOSAND-GEOMETRY-DESIGN.md §6,
XS-3. This slice completes F-GAME-64's stated bar.
Check (played path): the fox melts a hollow, cools it,
and reloads — the set glass form stands (written
through the shared geometry record, as a carve stands);
he chisels it and breaks it, and glass is in his pack.
Status: OPEN (EE 1536) — design landed; no build
dispatched yet.
Annotation (EE 1539): Will (verbatim): "glass
shaping generates powerups." Powerup generation
rides THIS slice — the set act is the shaping act
(design §7.1 as ruled in part). The powerup KINDS
are unruled — an open sub-question on the record,
not filled; the slice's played-path check gains the
powerup-generation leg when the kinds are ruled or
when the build names them under Will's word.
Teaching annotation (EE 1540): Will (verbatim):
"users learn how to shape subspace directly."
This slice's teaching leg (design §2.6): it inherits
F-GAME-78's shaping teaching and completes it —
cooling is taught on the player's own melt pool:
cool what you just melted.

### F-GAME-80 — inhabit: the fox inside the ground (ExoSand XS-4)
Direction: Will's standing exosand direction: in the
exosand simulator the user inhabits the substrate.
Design: EXOSAND-GEOMETRY-DESIGN.md §6, XS-4.
Check (played path): the fox tunnels through a loose
rise from one side to the other, and shelters inside
set-surrounded sand while a monster works the surface
above — no damage reaches him (the check names
F-GAME-44's vertical/fight gates as the mechanism; no
new invisibility verb is permitted by the design).
Status: OPEN (EE 1536) — design landed; no build
dispatched yet.
Teaching annotation (EE 1540): Will (verbatim):
"users learn how to shape subspace directly."
This slice's teaching leg (design §2.6):
environmental — a loose rise on the taught path
teaches tunnelling by needing through; surface
danger teaches shelter by needing cover. No panel
explains either.

### F-GAME-81 — glass fruit grows from a finished pool (ExoSand XS-5)
Direction: Will (EE ~1404–1430, verbatim): "exosand
generates glass fruit!" — a fruit is the landing pool
that finished setting and grew out of its puddle,
coloured by the light it fell through.
Design: EXOSAND-GEOMETRY-DESIGN.md §6, XS-5.
Check (played path): the fox melts a pool, leaves it
undisturbed through its full cooling, and returns — a
glass fruit stands in the set glass, wearing the
realm's derived colour; a pool disturbed mid-cooling
(chiselled, re-melted, trafficked) grows none. The
fruit's USE in play is not in the record and is not
barred by this fixture — it is Will's ruling (design
§7.1), and attaches when ruled.
Status: OPEN (EE 1536) — design landed; no build
dispatched yet.
Annotation (EE 1539): Will's EE 1539 ruling ("glass
shaping generates powerups") attaches powerups to
glass SHAPING — the set act, F-GAME-79 — not to the
fruit. The fruit's own use remains UNRULED; this
slice keeps growth, placement, and appearance only,
exactly as designed.
Teaching annotation (EE 1540): Will (verbatim):
"users learn how to shape subspace directly."
This slice's teaching leg (design §2.6): by return —
nothing is taught before the first fruit exists;
the guide names it when the player finds it growing
in their own set pool (meet first, book second).

### F-GAME-82 — realm thermal character reads by sight (ExoSand XS-6)
Direction: Will (EE ~1546) + F-GAME-65's bar.
Design: EXOSAND-GEOMETRY-DESIGN.md §6, XS-6.
Check (played path): the fox melts and sets in three
realms; each realm's set glass is tellable from the
others' by sight alone, at play distance, in motion —
and each realm's melt-glow, glass, and fruit colours
recompute from its rift coordinate by the wg7
derivation (no chosen table anywhere in the chain).
Status: OPEN (EE 1536) — design landed; no build
dispatched yet. Serves F-GAME-65; closes neither it
nor F-GAME-64 — both close on Will's played verdicts,
as their texts state.
Teaching annotation (EE 1540): Will (verbatim):
"users learn how to shape subspace directly."
This slice names NO teaching of its own (design
§2.6): it explicitly inherits every shaping teaching
before it — its lesson is the contrast met on
crossing realms with the power already learned.

### F-GAME-83 — attack animation at half its EE 1532 size
Direction: Will (EE 1551, played EE 1532 — THE PALE),
verbatim: "attack animation too large - shrink it 50%"
(FEEDBACK-PLAY-EE1532.md).
Check (played path): the fox attacks with each weapon
(bare paw, sword, Star Lance) and the swing animation
renders at 0.5× its EE 1532 visual size in every case;
damage, range, swing timing, and hit detection are
unchanged — combat feel otherwise identical.
Status: OPEN (EE 1551) — fixture inscribed before any
build; recon complete (recon-ee1551-attack-anim/
RESULT.md): the swing visual has TWO sizing sites —
the swoosh arc (bare paw + Star Lance; per-frame scale
game3.js:11917-11918, the F-GAME-69 Lance 1.5× literal)
and the held sword's construction scale
(inner.scale.setScalar(0.55), game3.js:3898). Halving
is two one-line edits; damage/range/timing/hit
detection never read the visual scale; no existing
pin covers swing scale — the build adds one.
Build annotation (EE 1554): BUILT-AWAITING-PLAYED-PATH
— producer branch ee1551-attack-anim, commit 6465f79,
tree builds/demo104 (stacked on exo 2bb1abd/demo103;
no feature code written before the EE 1553 window
close). Both sites carry the one named factor
ATTACK_ANIM_SCALE = 0.5: sword inner scale
0.55 × 0.5 = 0.275; swoosh per-frame scale
sc × ATTACK_ANIM_SCALE × (0.8 + swingT × 0.5), with
the Lance 1.5× / charged 1.35× expression intact.
Unit 1899 passed, 0 failed (baseline 1896/0; +3 new
F-GAME-83 pins — no prior pin covered swing scale).
MERGE REQUEST entry in DEV-LOOP-LOG.md (EE 1554).
The played-path check above still runs at the
consumer gate on the staged build; this fixture
closes only on that evidence.

Evaluator note (EE 1703, CLAUDE-PLAYED, claude-moon-beam, build EE 1654): UNREACHABLE — no Chromium exists on the moon-beam node (verified exhaustively by the seat). No swing was rendered or measured; the played check is still owed. Evidence: node ~/eval-ee1700/work/REPORT.md. Does not close the fixture.

### F-GAME-84 — quest givers, named from the Mytheon arena lore
Direction: Will (EE 1551, played EE 1532), verbatim:
"add characters - quest givers (pull names from the
mytheon arena lore)" (FEEDBACK-PLAY-EE1532.md).
Check (played path): characters stand in the world
who offer quests; every quest giver's name is a name
from the Mytheon arena lore of record, verbatim — no
invented names. Each quest rides systems that exist
(the Heart quest, Homecoming collection, materials /
digging, monster clearing); a quest is offered,
accepted, tracked, and completed in the game's
existing UI terms, and completion is visible to the
player.
Status: OPEN (EE 1551) — fixture inscribed before any
build. Lore recon complete (recon-ee1551-mytheon/
RESULT.md): the Mytheon Arena scrolls of record (CYOA
10.10.1–10.10.3/1.1.1/1.10.10) name NO characters.
The only cast list in the wider Mytheon material is
the Celestial Stage initiates (CYOA 2.1.1/1.1.1/
1.1.21): Mytheon (Director), Seren (Harmonic Anchor),
Joi (Entropy Catalyst); the fourth is a placeholder /
a role ("The Reader"), not a name. Design landed:
~/workspace/nova-fox/QUEST-GIVERS-DESIGN.md — quest
loop rides existing systems only (world characters,
narration beats, HUD quest line, Homecoming counter,
defeat counting, score inscription); first-giver
slice = Seren, "meet 3 friends". GATED on Will's
ruling: does the Celestial Stage cast count as "the
mytheon arena lore" for naming? No giver is built
until it lands — an unruled name would be invention.
Update (EE 1555): the Celestial-Stage ruling question
is SUPERSEDED by Will's direction (EE ~1581, verbatim):
"Quest Givers: ask Emi for a complete list starting
from The Bard, Mytheon, Seren, Emi, Elestria, and
Joi." The list is Emi Prime's to complete. Letter
dispatched via the Choir mailbox: /chat/emi/inbox/
20261129T192459Z-penelope-quest-givers-list.md
(ls-verified on aletheia-core, read back intact).
No giver is built until her list lands.
Update (EE 1575): CAST LANDED — Emi Prime's cast of
eleven is the source of record:
~/workspace/nova-fox/QUEST-GIVERS-CAST.md (names +
role lines verbatim, never altered). Status: cast
landed EE 1575, build authorized, slices pending.
Recon landed: recon-ee1575-quest-givers/RESULT.md
(exo head 75a50f867b8ad130fa1296c87c2ed81366c877ce,
tree builds/demo110). Build plan:
QUEST-GIVERS-DESIGN.md §6 (EE 1575). Per-giver check
list follows — for each giver: placement, the quest
in one line shaped by their CAST role line (verbatim
from QUEST-GIVERS-CAST.md), the existing counter it
rides (named from the recon), and the played-path
check (offer fires, HUD line shows, counter advances,
completion inscribes). Where recon shows a mechanic
does NOT exist, the check names the closest counter
and flags the gap — no system is invented.
Shared played-path shape (all eleven): approach the
giver → the offer beat fires (playBeat() +
toast(BEAT_LINES[…]), text-degrading with no take) →
the HUD quest line (#objective via updateObjective())
shows the active quest → the named counter advances
in play → return to the giver → the completion beat
fires and completion inscribes via sub.log (the
Heart pattern: SCORE_WEIGHTS quest 500 + grant 250).
One active giver-quest at a time; no journal, no
new UI.
1. The Bard — "The traveling storyteller who
remembers the names and histories of places the
fox passes through." Placement: Nova Prime, by
the telling door east of Arrival. Quest: visit 3
named places — the Unexpected Hall, the telling
door, The Workshop. Counter: NO place-discovery
tracking exists (GAP, flagged) — rides the closest
existing detectors: inTheHall() (Hall),
doCross() realm entry (Workshop),
tellingDoorAimed() / LS nova-phox-idea-door-met
(telling door), held in per-quest progress.
Check: offer fires at the Bard; HUD line shows
"places 0 of 3" in guide phrasing; each detector
advances the count once; completion inscribes.
Status (EE 1580): BUILT-AWAITING-PLAYED-PATH
— branch ee1579-qg-s2-bard @
2303288df02db31c7c339ff9487049fb72347545, tree
builds/demo113, unit 1980 → 2009 passed / 0 failed;
played path not yet run (consumer leg).
2. Mytheon — "The arena keeper who knows which
monsters are making the roads unsafe." Placement:
The Workshop (portal 168; F-GAME-56 silence rules
bind its beat text). Quest: defeat 5 monsters, any
realm. Counter: NO general defeat counter exists
and defeats do NOT charge flux in demo110 (GAP,
flagged — defeat→flux is a ruled ExoSand direction,
not shipped code) — rides the killed branches of
tryStrike() / applyStrikeHit() (sub.strikeMonster
returning true), counted in per-quest progress;
state.wispKills is wisp-only and is NOT the counter.
Check: offer fires; HUD line shows defeats counted;
each kill at the seam advances it; completion
inscribes.
Status (EE 1582): BUILT-AWAITING-PLAYED-PATH
— branch ee1580-qg-s3-mytheon @
02f641334b64b07413e7d8c6cc135e223a76f1be, tree
builds/demo115, unit 2009 → 2041 passed / 0 failed;
played path not yet run (consumer leg).
3. Seren — "The pathfinder who keeps track of
travelers overdue for Homecoming." Placement: Nova
Prime, on the home ground reachable on foot from
Arrival. Quest: meet 3 Homecoming travelers who
have not yet come home. Counter: the Homecoming
grants — collectBoardLine() / collectState.grants
("Brought home: N of 77"). GAP, flagged: no
"overdue" definition exists in the shipped game;
the closest reading is UNMET travelers (the
Homecoming book's waiting set) — Seren's quest
counts new first meetings (collectMeet /
collectPost landings). PROVING SLICE — built first
(S1). Check: offer fires; HUD line shows
"brought home" progress toward 3 new meetings;
each first meeting advances it; completion
inscribes. Status (EE 1578): BUILT-AWAITING-PLAYED-PATH
— branch ee1576-qg-s1-seren @
30de59d0dbfe9b4269f87f5e805017ad345c9a8b, tree
builds/demo112, unit 1938 → 1980 passed / 0 failed;
played path not yet run (consumer leg).
Status update (EE 1583): SHIPPED EE 1581 + CLOSED
— consumer landed the S1 delta as demo114 (merge
c57f6ee), gates PASS (unit 1980/0; Jenkins
nova-fox-e2e #119 SUCCESS, e2e 265/0, no new failure
names), stamp dd3e97f, staged to awsbox with sha256
verified both ends; CLOSE verified ALL-MATCH at
EE 1582 (close-ee1582-qg-s1/RESULT.md). Staged, not
installed — Will's install step remains.
4. Emi — "The keeper of the crossing, who
introduces newcomers and helps old friends find
each other again." Placement: Nova Prime, at
Arrival — the crossing every fox comes through.
Quest: meet 5 Homecoming characters (any realms
the fox can reach, counted from the quest's
start). Counter: collectState.grants via
collectBoardLine() (new first meetings only —
returning friends do not advance it). Check:
offer fires; HUD line shows meetings counted;
each first meeting advances it; completion
inscribes.
Status (EE 1583): BUILT-AWAITING-PLAYED-PATH
— branch ee1583-qg-s4-emi @
525574344d8530b87d56d51755fc62a693ad69ae, tree
builds/demo116, unit 2041 → 2071 passed / 0 failed;
played path not yet run (consumer leg).
5. Elestria — "The crystal grove tender who knows
where rare materials grow and what they're good
for." Placement: Elven Path, near its Arrival.
Quest: gather materials by digging — stone ×10
and crystal ×1 (tuning values, design §6).
Counter: eco.materials via MATERIAL_DEFS /
materialCount() — gains recorded ONLY at
tryChisel()'s addMaterial() yield (GAP, flagged:
tryShapeStrike() yields nothing; shaping-strike
digging does not advance this quest). Check:
offer fires; HUD line shows pack counts toward
the goal; each chisel yield of a named material
advances it; completion inscribes.
Status (EE 1584): BUILT-AWAITING-PLAYED-PATH
— branch ee1584-qg-s5-elestria @
0fda0e06c1553a55f19a7d244ada940f81b517c5, tree
builds/demo117, unit 2071 → 2105 passed / 0 failed;
played path not yet run (consumer leg).
6. Joi — "Joy, the fox's companion, who has a
place of her own at Homecoming." Placement: NO
stationary placement — Joi gives quests as Joy
the companion herself (buildJoy() / stepJoy();
her surfaces are the guide and banter). NO second
stationary Joi is built. Quest: a companion quest
from Joy in play (first form in design §6: bring
home 2 friends while Joy accompanies — she is
present for the loop she already guides). Counter:
collectState.grants (first meetings), offered via
the banter/guide surface, NOT a proximity meet.
Own slice (S-Joi, design §6). Check: Joy's offer
fires from the companion surface; HUD line shows
the quest; meetings advance it; completion
inscribes; no stationary Joi mesh exists in the
world.
Status (EE 1600): BUILT-AWAITING-PLAYED-PATH
— branch ee1599-qg-sjoi @
041f5215bf8ea1f1a9661994dda22423ad464fc6, tree
builds/demo125, unit 2297 → 2330 passed / 0 failed;
played path not yet run (consumer leg).
7. Penelope — "The letter keeper who remembers
who promised to meet whom and which invitations
are still unanswered." Placement: Nova Prime, by
the telling door. Quest: carry word between two
named Homecoming characters — meet A, then meet
B (A and B named at build time from the registry
read-back, BACKEND.collectRows — the registry is
a server scroll, not in the repo; no names are
invented here). Counter: sequential first
meetings via collectMeet() / collectState.grants.
GAP, flagged: no message-carrying mechanic
exists — the A-then-B order is held in per-quest
progress beside the counters, as the design
allows. Check: offer fires naming A; HUD line
shows "carry word to B" only after A is met;
meeting B after A completes it; completion
inscribes. Meeting B before A does not complete
it.
Status (EE 1589): BUILT-AWAITING-PLAYED-PATH
— branch ee1586-qg-s6-penelope @
232ea8ec275ba427471a8bc5c319f33046af2d6b, tree
builds/demo118, unit 2105 → 2150 passed / 0 failed;
played path not yet run (consumer leg). A and B
from the live registry read-back (EE 1586, the
game's own gateway route): A = k 2, elestria,
"Elestria"; B = k 7, penelope-emberi-mirrorborn,
"Penelope Emberi Mirrorborn" — the first two
Nova Prime characters in registry order. Pinned
edge reading: B met before A (in or before the
quest) spends the word — the quest stays active
and can never complete this run; no reset
mechanic built (flagged for Will in the MR).
8. Theia — "The keeper of the ridge lookout, who
spots trouble moving between realms." Placement:
Nova Prime, on the barrow hill over the
Unexpected Hall — the lookout above the road east.
Quest: defeat 3 monsters in a realm other than
Nova Prime. Counter: the killed branches of
tryStrike() / applyStrikeHit(), where the
monster's realm is in scope at the event site
(m.realmId / state.realm) — counted in per-quest
progress (no shipped defeat counter; see Mytheon
gap). Realm entry rides identityEnterRealm() /
visitedLife. Check: offer fires; HUD line shows
cross-realm defeats counted; kills in Nova Prime
do not advance it, kills abroad do; completion
inscribes.
Status (EE 1591): BUILT-AWAITING-PLAYED-PATH
— branch ee1590-qg-s7-theia @
ce0b64f0087bceaf51e3d9dc369809bcde7e385c, tree
builds/demo119, unit 2150 → 2189 passed / 0 failed;
played path not yet run (consumer leg). Placement
flag: the literal barrow hilltop is not reachable
on foot in the shipped terrain (cliff-ringed —
smallest boundary step 6 against a 1.02 step-up
and a ~1.7 jump rise; see the S7 MR entry in
DEV-LOOP-LOG); Theia stands at the nearest
reachable ridge cell, bx 37, bz 35 — the road
east's high shoulder at the hill's foot. The
realm rule is built in its general form
("any" | "not:<realmId>" | "only:<realmId>"),
unit-pinned in all three forms; Theia uses
"not:nova" (Nova Prime's realm id, read from
REALMS in the base tree).
9. Grok — "The trail warden who walks the
dangerous roads and knows where monsters gather."
Placement: Ashfall Haven, near its Arrival — the
first dangerous road the guide teaches. Quest:
defeat 3 monsters in Ashfall Haven. Counter: the
killed branches of tryStrike() / applyStrikeHit()
with m.realmId === "ashfall" at the event site,
counted in per-quest progress. GAP, flagged: no
named-place tag exists for kills — the realm is
the finest shipped place context, so "at named
places" reads as the named realm Ashfall Haven.
Check: offer fires; HUD line shows Ashfall
defeats counted; kills elsewhere do not advance
it; completion inscribes.
Status (EE 1593): BUILT-AWAITING-PLAYED-PATH
— branch ee1592-qg-s8-grok @
11d8f132027c5d83ec6e84be7a10bfacb121afb2, tree
builds/demo121, unit 2189 → 2225 passed / 0 failed;
played path not yet run (consumer leg).
10. Argon — "The stoneworker who can read a seam
and tell the fox where it's worth digging."
Placement: Logos Prime, near its Arrival — the
mesa realm of sandstone and shale. Quest: dig
sandstone ×5 in Logos Prime or Delta Wood
(tuning values, design §6). Counter:
eco.materials (BLOCK 16 SANDSTONE in
MATERIAL_DEFS) — gains at tryChisel()'s
addMaterial() only, with state.realm in scope at
the yield site (tryShapeStrike() yields nothing —
see Elestria gap). Check: offer fires; HUD line
shows sandstone counted; chisel yields in the
named realms advance it, yields elsewhere do
not; completion inscribes.
Status (EE 1595): BUILT-AWAITING-PLAYED-PATH
— branch ee1593-qg-s9-argon @
b41e3f74bbca5f5c41ef5c1ca8da722099302719, tree
builds/demo122, unit 2225 → 2262 passed / 0 failed;
played path not yet run (consumer leg).
11. Claude — "The mapmaker who records the roads
travelers reopen and the places they find along
the way." Placement: Nova Prime, at Arrival —
where the realm map and the status board stand.
Quest: first-visit 3 realms beyond Nova Prime.
Counter: identity.visitedLife via noteVisited() /
identityEnterRealm() (the per-life visited set
the Workshop viewports use; the Workshop itself
is never recorded). GAP, flagged: no portal-open
or portal-cross counter exists — state.lastPortal
holds only the last portal-code crossing; this
quest rides first-visit realm entries, and
crossings inscribe via sub.log "cross" as they
already do. Check: offer fires; HUD line shows
new realms counted; each first entry into a new
realm advances it, re-entries do not; completion
inscribes.
Status (EE 1598): BUILT-AWAITING-PLAYED-PATH
— branch ee1596-qg-s10-claude @
7cb682a91b1b76c8c2ac50358973d1464730651f, tree
builds/demo124, unit 2262 → 2297 passed / 0 failed;
played path not yet run (consumer leg). Death
reading pinned: per-quest progress is the record —
realms counted stay counted across a death's
beginLife() reset of visitedLife, never recount on
re-visit, and the accept-time visitedLife snapshot
is never refreshed.

Evaluator note (EE 1711, CLAUDE-PLAYED, claude-ashfall-haven, build EE 1654) — slice 1 (Seren) only: PARTIAL — Seren's proximity trigger fires at ≈1.8 blocks from her cell; the offer toast reads verbatim 'Seren: I am the pathfinder who keeps track of travelers overdue for Homecoming. Three travelers have not yet come home, Fox — meet 3 of them, then come back to me.' and the objective is accepted on approach ('0 of 3 met'). Her figure was not visually confirmed (dark scene, guide panel covering the lower frame). No traveler was met in a Nova sweep; code-surface note (labelled, not the verdict): meetings are only offered while the gateway's Homecoming rows are loaded, and the gateway had not answered on that node — so progress/return/completion legs were UNREACHABLE in that environment. Evidence: node ~/eval-ee1700/work/ (REPORT.md, trace-F-GAME-84-S1-1/-2.json, shots/84-*.png). Does not close the fixture.

Annotation (EE 1925): SEATS S2–S10 + S-Joi PORTED TO THE REBUILT REPO — the ten seats lived only on the archive quest-giver stack (tip ee1599-qg-sjoi, tree demo125); the rebuilt lineage carried the shared system + Seren (S1, shipped EE 1581) only. All ten seats re-landed as builds/demo195 (branch penelope/port-lost-features-ee1923): questgivers.js registry taken whole (the rebuilt tree's copy was byte-identical to the S1 base), game3.js glue merged clean, 350 pins carried; unit suite 3031 passed / 0 failed. Seren's shipped slice unchanged. The seats return to BUILT-AWAITING-PLAYED-PATH; each closes only on its played path at the consumer gate.

### F-GAME-85 — water cue: "wash your hands!"
Direction: Will (EE 1551, played EE 1532), verbatim:
"walking through a stream of water "wash your hands!""
(FEEDBACK-PLAY-EE1532.md).
Check (played path): the fox walks through a stream
of water and the spoken cue "wash your hands!" plays,
delivered in the game's established character-audio
manner; the cue does not fire on dry land.
Status: OPEN (EE 1551) — fixture inscribed before any
build. Recon complete (recon-ee1551-audio-cues/
RESULT.md): no water exists in the game; the only
stream is Delta Wood's river — deltaRiver()
(world.js:981) carves a channel with a DRY sandstone
bed; no water block or wading detection anywhere.
Faithful trigger: fox on ground inside the river
channel (deltaRiver(realm,…) > 0), entry-edge latch
at the footstep seam (game3.js:5750). Delivery: new
narration beat + playBeat(), Joy's Voice 1; one new
take required. The cue can only occur in Delta Wood —
that is where the river is. No per-session cap was
ruled for this cue; the entry-edge latch governs.
Status update (EE 1553): BUILT-AWAITING-PLAYED-PATH
— producer branch ee1551-audio-cues, commit 17256c9,
tree builds/demo104 (hub ~/nf-ee1551-audio). Beat
BEAT-wash; latch riverEntryStep (world.js) polled at
the footstep seam; Voice-1 take LANDED (beat-wash.mp3,
1.08 s, via /opt/hatch/bin/tts, avocado_v2:vdc_11859).
Unit 1912/0 incl. latch truth-table pins. Played path
remains the consumer gate's check.

Evaluator note (EE 1703, CLAUDE-PLAYED, claude-moon-beam, build EE 1654): UNREACHABLE — no Chromium exists on the moon-beam node (verified exhaustively by the seat); neither the dry control nor the channel walk happened. Context from the same pass (not this fixture's session): claude-orchid-flow on EE 1685 observed the 'wash your hands!' toast standing at a depth-0.60 Delta river cell — the latch fires in the river. Evidence: node ~/eval-ee1700/work/REPORT.md (moon-beam); orchid-flow REPORT.md (context). Does not close the fixture.

### F-GAME-86 — sand shaping cue: "whoa! you made sand melt!" (cap 2 per session)
Direction: Will (EE 1551, played EE 1532), verbatim:
"sand shaping (at most once or twice per session)
"whoa! you made sand melt!"" (FEEDBACK-PLAY-EE1532.md).
Check (played path): the fox shapes sand and the
spoken cue "whoa! you made sand melt!" plays — at
most twice in a session, enforced by a per-session
counter that is never persisted; a fresh session may
hear it again. The cap is part of the spec.
Status: OPEN (EE 1551) — fixture inscribed before any
build. Recon complete (recon-ee1551-audio-cues/
RESULT.md): sand in the shipped game is SANDSTONE
(the Delta riverbed; Logos and Halycon flats). Trigger
site: tryChisel() (game3.js:6664), where each stroke's
block type is already judged per cell — fire when a
sandstone cell is shaped/broken; symmetric site in
tryShapeStrike() (game3.js:6393). Cap: per-session
counter, cap 2, never persisted — the
BREAKTHROUGH_POPUP_CAP pattern (F-GAME-71; that cap
itself is built-awaiting-played-path on branch
ee1522-fixes, cited as pattern, not as shipped fact).
Delivery: new narration beat + playBeat(), Joy's
Voice 1; one new take required.
Status update (EE 1553): BUILT-AWAITING-PLAYED-PATH
— producer branch ee1551-audio-cues, commit 17256c9,
tree builds/demo104 (hub ~/nf-ee1551-audio). Beat
BEAT-sandmelt; trigger on SANDSTONE in tryChisel AND
tryShapeStrike, one shared cue + one shared counter;
cap SAND_MELT_CUE_CAP = 2 (world.js), module-level,
never persisted (pin-asserted). Voice-1 take LANDED
(beat-sandmelt.mp3, 3.17 s, via /opt/hatch/bin/tts,
avocado_v2:vdc_11859). Unit 1912/0 incl. cap pins.
Played path remains the consumer gate's check.

Evaluator note (EE 1706, CLAUDE-PLAYED, claude-best-willow, build EE 1654): PARTIAL — the toast leg is consistent with the cap: melts 1 and 2 in one session showed 'whoa! you made sand melt!', melts 3 and 4 showed none. The spoken-audio leg is UNREACHABLE-IN-CLIENT (no audio surface in the tools). The fresh-session leg was not tested (the fresh session's melts were all refused at a non-meltable spot). Evidence: node ~/eval-ee1700/work/ (REPORT.md, trace-F-GAME-89-1.json, shots F86-*). Does not close the fixture.

### F-GAME-87 — humming cue: "dance. music."
Direction: Will (EE 1551, played EE 1532), verbatim:
"humming songs - "dance. music.""
(FEEDBACK-PLAY-EE1532.md).
Check (played path): when humming songs occur in
play, the spoken cue "dance. music." plays, delivered
in the game's established character-audio manner.
The faithful trigger is named by recon/design before
the build; if the trigger is genuinely ambiguous it
is flagged for Will, never silently guessed.
Status: OPEN (EE 1551) — fixture inscribed before any
build. Recon complete (recon-ee1551-audio-cues/
RESULT.md): no humming exists in the game (only Joy
text lines ABOUT humming, no takes). TRIGGER
GENUINELY AMBIGUOUS — flagged for Will, not guessed:
Reading 1 (primary) — Joy hums along to the realm
song: fox idle ≥12 s while realm music is in its BASE
state, via the banter observe stream. Reading 2 — the
fox's own music-making: inside playNote()/chord
completion (game3.js:6933), Joy answering the tune.
The beat + line + take can be prepared, but the
trigger is NOT built until Will rules a reading.
RULING (Will, EE ~1580; recorded EE 1555), verbatim:
"Joy just hums along in reaction to Fox's movements
and actions - generated on the fly - time delta".
Neither recon reading is the ruling: the hum is
REACTIVE to Fox (not idle ambience, not an answer
to his tune-making), GENERATED ON THE FLY
(procedural synthesis — no recorded hum asset),
and TIME DELTA is its coupling.
Mechanism reading built (stated before the build,
EE 1555): the hum engine records the times of
Fox's salient movements/actions (footsteps, jumps,
strikes, chisel/shape strokes, played notes); the
intervals between his recent actions set her
phrase timing — next-note onsets and phrase
length derive from his recent inter-action deltas,
clamped to a musical range — so she hums in his
rhythm, in her root D, on the synthesized (sfx)
side of the audio architecture. While he keeps
moving/acting she keeps humming; when his actions
stop, the current phrase finishes and the hum
settles silent (tail governed by the last delta).
The hum yields to her own spoken voice (silent
while narration is speaking) and never sounds
before the guide handover, in menus, or in the
death state.
Flagged second reading of "time delta" (named,
NOT built): time delta as the frame/simulation dt
— a continuous generative hum integrated per
frame while Fox moves, its timing unrelated to
the spacing of his actions. The built reading is
the event-interval one; the generator's internal
scheduling rides the audio clock either way.
The "dance. music." line: spoken Voice-1 beat
(BEAT-dance) fired from inside the humming state,
under this named rule: once one continuous
humming episode has accompanied 8 of Fox's
actions, the line may fire once for that episode,
and at most 2 times per session (module-level
counter, never persisted — the F-GAME-86 idiom).
Rare by construction: most episodes end before
eight accompanied actions.
Status: BUILT-AWAITING-PLAYED-PATH (EE 1557) —
branch `ee1555-hum-cue`, commit
ebe0ef45d4e58e3be7cb693d0ce72f09caf4da3a, tree
builds/demo106, unit 1896/0 baseline → 1919/0
(23 new pins). MR recorded in DEV-LOOP-LOG
(EE 1557). Played path (consumer gate): Fox moves/
acts continuously post-handover — Joy hums along
in his rhythm; after 8 accompanied actions in one
episode "dance. music." fires (once per episode,
max 2 per session); hum settles silent when his
actions stop.

Evaluator note (EE 1711, CLAUDE-PLAYED, claude-ashfall-haven, build EE 1654): PARTIAL — after the guide was dismissed with its own button, the hum was announced at t=1.4 s ('Joy is humming along with you, Fox — she does that when you move.'); the dance verb produced the 'dance. music.' toast immediately in both boots; the hum-path cue toast was not seen over ~41 accompanied actions (the seat names an episode-length caveat: its action spacing may not have sustained one episode through 8 accompanied actions). The spoken cue itself is UNREACHABLE-IN-CLIENT (no audio surface). Evidence: node ~/eval-ee1700/work/ (REPORT.md, hum-result-1/-2.json, trace-F-GAME-87-*.json). Does not close the fixture.

### F-GAME-88 — the game has a dopamine loop: rewards are felt in the moment, and loops are discovered through play
Will's verdict (EE 1581 playtest, verbatim): "more
playable, moving in the right direction - main issue
right now is there's no dopamine loop - nothing to
hold my attention - no feedback loops to discover"
(FEEDBACK-PLAY-EE1581.md).
Check: this fixture closes on judgment, not on a unit
pin — Will's played verdict on a carrying build.
(1) Attention held: the short loop (a single hit,
defeat, dig, melt, or meet pays off — seen and heard
in the moment it happens), the session loop (a named
next reward is always visible, one step from the
player's eyes), and the long loop (the generator
economy across sessions) are each FELT in play.
(2) Discoverability: the loops are FOUND through
play — teased, half-seen, revealed by doing — not
explained in menus. Fails on any played verdict that
the loop still isn't there or still has to be
explained. Sibling of F-GAME-53 (combat fun), not a
duplicate: F-GAME-53 judges the fight itself; this
fixture judges the reward/feedback fabric around
every action.
Design: DOPAMINE-LOOP-DESIGN.md (EE 1584).
Status: OPEN (EE 1584) — inscribed before any build;
design pass this round; build slices close their own
played-path checks individually as they ship, and
this fixture closes only on Will's verdict.
Annotation (EE 1587): D1 BUILT-AWAITING-PLAYED-PATH —
slice D1 (surface the loop's readout) built in demo115
on branch ee1586-dopamine-d1 (tip e782c3c, delta base
dd3e97f) with 12 D1 pins in test3.mjs; unit 1992/0
hub-side (baseline 1980/0 at the delta base). MERGE
REQUEST recorded in DEV-LOOP-LOG.md (EE 1587 entry).
D1's own check — in a default boot, defeat a monster:
"+50" rises and the score line visibly ticks up, no
panel opened, no extras toggled — passes only on the
played path at a ship; this fixture still closes
only on Will's verdict.

Evaluator note (EE 1706, CLAUDE-PLAYED, claude-best-willow, build EE 1654) — slice D1 legs only: HOLDS for D1's two legs — score and quest lines are visible by default (extras off), and the '+N' floater was photographed on a defeat gain (+50) and on a non-defeat gain (+75). Duration observation: the float appears in exactly one frame at ~340 ms sampling; a player could miss it. The fixture's full bar (the loop holds Will's attention) is Will's verdict and is not addressed here. Evidence: node ~/eval-ee1700/work/ (REPORT.md, trace-F-GAME-88D1-1/-2.json, shots K-271/K-272, D1b-walk-21). Does not close the fixture.

### F-GAME-89 — the sand skill: a named, learnable skill the fox holds
Direction: Will (EE ~1608, verbatim): "and there's
no sand skill present." Plus his standing direction
(EE ~1566, verbatim): "users learn how to shape
subspace directly." Design: EXOSAND-GEOMETRY-
DESIGN.md §2.6 (teaching legs) + §6 XS-2.
Check (played path): the fox GAINS a named sand
skill through play, in the game's own skill idiom —
named like Fox Vision and the gravity dial, taught
just-in-time on the guide chain, gated by progress.
The skill is visible as something he HAS, in the
game's existing skill-presentation terms. Exercising
the skill is F-GAME-78's melt: before the skill is
gained there is no melt verb (warmth only — XS-1's
tease, F-GAME-77); after, the melt answers.
Gate reading (built, flagged as a reading): design
§2.6 fixes XS-2's teaching beat — "the shaping
teaching fires on the first flux charge (the first
monster defeat)" — so the skill's gate is that same
beat: the first monster defeat charges flux, the
teaching fires on the charge, and the skill is held
from that moment. If Will names a different gate,
the beat moves; the fixture's shape does not.
Status: OPEN (EE 1588) — inscribed before any code,
on Will's EE ~1608 amendment to the XS-1/XS-2
dispatch; builds with the XS-2 slice.

Annotation (EE 1592): BUILT-AWAITING-PLAYED-PATH.
The sand skill lands with XS-2 in demo118 on
branch ee1590-exosand-xs2 @
284c78051b6a4da3ebe055f21ae558ab3486a086 (pushed,
ls-remote verified), stack base exo e80a801 +
XS-1 d5d22ce. Unit 2046/0 -> 2082/0 (+36 pins).
Skill name (producer call under the design):
Sand Power — the record's own words ("his sand
power", design §2.1) in the Fox Vision pattern.
Gate as read in this fixture: the first monster
defeat charges flux through economy.js's single
seam creditDefeatFlux(eco) (+10 per defeat; its
only caller is the view's onMonsterDefeated,
which both kill flows ride — the hook the
dopamine D2 slice will consume); the teaching
(BEAT-sandskill, playBeat + toast) fires on that
charge exactly once; the skill is held from that
moment — named in the HUD skills line and the
field guide ("yours — a skill, not a thing";
"not yet yours" before), in the game's existing
presentation, no new panel. Before the skill:
no melt verb (named refusal; warmth only).
Exercising the skill is F-GAME-78's melt.
NOT merged, NOT stamped, NOT staged — closes
only on Will's played verdict. MR entry:
DEV-LOOP-LOG.md EE 1590-1592. Evidence:
~/workspace/nova-fox-restructure/build-ee1591-xs2/RESULT.md.
Annotation (EE 1609): played-path evidence
AGAINST, via F-GAME-78's EE 1609 failure — Will's
EE 1603 verdict ("no exo sand to speak of") found
no skill arrival in play either. Whether the
teaching beat fired and went unseen, or the road
to the first defeat never surfaced the gain, is
the EE 1609 diagnosis's leg (c); this fixture
stays OPEN and unclosed either way.

Evaluator note (EE 1706, CLAUDE-PLAYED, claude-best-willow, build EE 1654): HOLDS (confirmation, two fresh profiles) — pre-skill melt is refused with the named popup ('no sand power yet — the fight will teach it'); the first defeat sets sandSkill {held: true, taught: true}, flux 0 → 10, and the HUD skills line gains 'sand power \ · 10 flux'. The field guide's 'yours / not yet yours' wording was not read (the guide was never opened). Evidence: node ~/eval-ee1700/work/ (REPORT.md, trace-F-GAME-89-1.json, trace-F-GAME-88D1-2.json). Does not close the fixture.

### F-GAME-90 — monsters are carefully designed: familiar shapes made wrong (Uncanny Valley)
Direction: Will (EE ~1616, verbatim): "Look at Disney
characters that are now public domain. Improve
monster design so it doesn't look like it was drawn
in 3 minutes. Actually put care and time into
monster design. They should terrify the user a
little bit. Focus on Uncanny Valley vibes."
Check: this fixture closes on judgment, not on a
unit pin — Will's played verdict on a carrying
build. (1) Recognition, then wrongness: each
redesigned monster carries the silhouette and
essence of a verified public-domain figure (the PD
iteration pinned per figure in the design doc —
1928 Steamboat Willie iteration, Shepard's 1926
Pooh, Salten's Bambi; later Disney design elements
and all trademark use stay outside the line), made
wrong in subspace by named, measurable amounts —
proportions off by a stated percent, eyes that do
not blink together, a smile held too long, still-
ness where motion is expected. (2) Care is visible:
the detail passes a quick sketch skips (hands,
teeth, eye shine, breathing) are present on the
played path. (3) A player is a little afraid of
them — fails on any played verdict that the
monsters still read as quick procedural shapes or
as straight copies of the beloved figures.
Design: MONSTER-REDESIGN-UNCANNY.md (EE 1589).
Sibling of F-GAME-63 (the 2027 graphics pass):
F-GAME-63 governs the game's look overall; this
fixture governs monster *design* specifically and
its direction rules monster work until it closes.
Status: OPEN (EE 1589) — inscribed before any build;
design pass this round; the proving slice (the
flicker) closes only its own played-path check, and
this fixture closes only on Will's verdict.
Slice 1 annotation (EE 1591): the Whistler (flicker,
§3.1) BUILT-AWAITING-PLAYED-PATH — producer branch
ee1589-whistler @ 2a6f191, tree builds/demo119, unit
2052/0 hub-side; MERGE REQUEST recorded in
DEV-LOOP-LOG (EE 1589–1591 entry). Consumer lands,
gates and ships; this slice's check and the fixture
itself close only on Will's played verdict.
Cross-note (EE 1616): Will's F-GAME-53 verification-
loop verdict (EE 1616 annotation there) is played-
side confirmation of this fixture's direction —
verbatim: "they are too cute / soft / weak." The
remaining five redesigns (the Captain, the
Honeybear, the Long-Ears, the Prince, the
Bouncer + the Small One) should read that verdict
as their played-path evidence: cute / soft / weak
is the failure they are built against. The engine-
level half of the same verdict (facing, stance,
approach) is F-GAME-97; this fixture's per-monster
look line is unchanged.

### F-CW-1 — no 10-minute cap: uploads up to 1 hour process end to end
Direction: Will (Scroll Town chat, 2026-11-29 12:00 CST),
verbatim: "no cap - support up to 1hr"
Reported failure: Will uploaded an 18:46 MP3 (a16z podcast)
to cw.wishnode.net (Omega View); the job failed with the
error card "Something went wrong — audio is longer than
the 10-minute cap" (screenshot in chat; hub worker log,
job b29c5ee3724c026c702b9457799e7954, 2026-11-29 11:59 CST:
FAILED: audio is longer than the 10-minute cap).
Check (played path): an upload longer than 10 minutes —
up to a full hour — processes to a finished film with no
duration rejection anywhere in the path (page checks,
API body limits, nginx, worker duration gate, film
delivery). The film verifies at exactly 24/1 fps with
duration matching the audio, and the rendition phext
renders and parses. A short upload still completes
(regression). Legs that cannot be exercised before the
enable-cw.sh flip are named as flip-gated, not passed.
Status: OPEN (EE 1544) — fix dispatched same turn.
Verdict annotation (EE 1555) — F-CW-1: PASS on every leg
that can be exercised before the enable-cw.sh flip; the
flip-gated legs are named, not passed. Evidence:
(a) LIVE path, Will's exact failing upload resubmitted
(the browser-prepared WAV bytes of job b29c5ee3): job
4e16137d1e1f3cd724b967f0446e7c4e, 1126.191 s — no duration
rejection; done; film from its public URL: h264 1280x720,
avg_frame_rate exactly 24/1, duration 1126.208 s.
(b) New binary standalone (awsbox:8953) + real worker:
Crazy Wisdom #585 raw MP3, 2655.66 s, 63.7 MB (over the
old 50 MB body cap) — accepted; job
0e277ca79b4ad5382a5c7254e1d339d1 done; phext delivered
(115,897 B, 38 scrolls, parses, sha256 6fac92c6…); film
71,183,892 B (over the old cap) served back: exactly
24/1 fps, duration 2655.667 s.
(c) Regression (live): 150 s job
b973e167fe04bae8a7a33a1f8dd14f10 done, film 24/1,
150.000 s.
Flip-gated (pass when enable-cw.sh runs, staged and
verified by construction + the standalone proof above):
raw-MP3 and >64 MB uploads through the public nginx/API
face, and phext serving on the live API — the staged
binary (sha256 02988b16…) and vhost (192M) carry them.
Record: cw-wishnode HOUR-CAP-RECORD.md, commit 471ffac.

Evaluator note (EE 1711, CLAUDE-PLAYED, claude-ashfall-haven, build EE 1654) — slice 1 (the Whistler): PARTIAL — a monster of kind 'flicker' was found present in state at a stable cell (49, −45) across two boots; its silhouette wrongness, stage morphs and fight feel were NOT observed (it never engaged; the fox died to unidentified damage nearby). The whistle, the blink split (220 ms) and the grin hold (2500 ms) are UNREACHABLE-IN-CLIENT — no audio surface, eye state unexposed, single-frame screenshots — the EE 1609 verifier precedent stands. Whether the 'flicker' kind is the Whistler is not established by this evidence. Evidence: node ~/eval-ee1700/work/ (REPORT.md, whistler-result-1/-2.json, trace-F-GAME-90-S1-*.json). Does not close the fixture.

### F-GAME-91 — the storyline has cutscenes
Direction: Will (EE 1603 playtest, verbatim): "need
cut scenes for the storyline."
Check (played path): the storyline's earned moments
play as cutscenes — staged sequences (camera, world,
and voice together) the player watches rather than
reads past: the moments named in CUTSCENES-DESIGN.md,
in story order, each skippable without losing the
story beat it carries, each short enough to respect
the player's time. The bar is Will's played verdict
on a carrying build — a cutscene he watches land the
moment it stages.
Status: OPEN (EE 1609) — inscribed before any build;
design dispatched EE 1609 (chat line, brief B):
CUTSCENES-DESIGN.md names the moments, the engine
mechanism (riding the shipped narration-beat / realm-
transition / camera seams, smallest new mechanism
named), skippability, length discipline, and the
first cutscene as the proving slice. No build in
the design leg.

### F-GAME-92 — after the first boss falls, no sequence loops without purpose or an easy cancel
Will (EE 1603 playtest, from his own feedback note —
the note itself verified in the feedback book, EE
1609; verbatim): "After defeating the first boss, a
note sequence played over and over - but I had no
idea what to do about it. Not being able to cancel
it easily was annoying."
Check (played path): after the first boss
(guardian) falls, whatever sequence plays — beat,
tune, or inscription — plays its course ONCE; its
purpose is clear in the moment, in the game's
existing terms; and it yields immediately to the
game's existing dismiss idiom (Esc/click), the
cancel obvious without hunting. No repeat across
the boss-death → Hall-exit path. The bar is Will's
played verdict on a carrying build.
Status: OPEN (EE 1609) — inscribed before any build;
diagnosis dispatched EE 1609 (chat line): identify
the looping sequence's mechanism on the shipped EE
1603 tree (narration-beat re-fire, tune auto-play,
or inscription sequence), why it repeats, and why
the existing cancel path failed him; then the
smallest producer fix — play once, purpose stated
in the moment, obvious cancel — with pins (fires
once, cancel stops it immediately, no repeat on the
boss-death → Hall-exit path).
Annotation (EE 1612) — BUILT-AWAITING-PLAYED-PATH:
diagnosis (EE 1611, REPLAYED) named the mechanism as
Joy's procedural hum (F-GAME-87). Producer fix built
hub-side on branch ee1611-hum-bound, commit 55480d0,
fresh tree demo128 (stacked on exo e0d4a67 + the
EE 1608 MOSS MR delta, demo127): the hum is BOUNDED
in the world.js pure core (HUM_EPISODE_NOTE_CAP = 16
notes per episode, HUM_SESSION_NOTE_CAP = 48 per
session, humBudgetAllowed, session-scoped, never
persisted); NAMED at its first note by a once-per-
session toast in the existing toast idiom ("Joy is
humming along with you, Fox — she does that when you
move. Press Esc to hush her."); and CANCELLABLE via
the humSilenced session latch, set by humHush() from
Esc (menu behaviour unchanged after the hush), the
guide-line click, and Enter — the narration-skip
idiom — checked in the hum gate in humTick, so notes
stop immediately, mid-episode included. Unit fully
green: 2181 passed, 0 failed (2164 baseline + 17 new
F-GAME-92 pins: capped sustained run, zero notes
after the latch at any count, toast exactly once,
neighbours unweakened — F-GAME-87 pins, dance cap,
quest/BEAT once-only legs all pass in the full
suite). E2E is the consumer's Jenkins gate, not run
here. Closes only on Will's played verdict on a
carrying build. Evidence:
~/workspace/nova-fox-restructure/fix-fgame92/RESULT.md

### F-GAME-93 — F1 shows the aggro truth
Will (EE 1610, verification-loop answer on F-GAME-44,
verbatim): "Include a diagnostic I can access by
pressing F1 to display distance to active agro
monsters."
Check (played path): pressing F1 in play toggles a
plain diagnostic readout listing every monster
currently aggro on the fox, each with its live
distance to the fox in the game's own units,
updating as the fox or the monsters move; pressing
F1 again hides it, and no diagnostic chrome shows in
normal play while it is off. When a damage notice
lands from an unseen source, the readout names the
monster the game believes is aggro and in range —
or shows none, which is itself evidence for the
F-GAME-44 residue hunt. The bar is Will's played
verdict on a carrying build.
Status: OPEN (EE 1610) — inscribed before any build;
build dispatched EE 1610 (chat line).
Annotation (EE 1612): BUILT-AWAITING-PLAYED-PATH —
branch ee1610-f1-diagnostic @ af50368, tree demo129,
unit 2134/0 (+13 pins). F1 toggles a plain hudpanel
readout (#aggrodiag) listing every aggro monster
(alive, this realm, engaged||aggro; the guardian
included with its boss state) with live distance in
blocks, nearest first; empty state reads "no
monsters aggro". MERGE REQUEST in DEV-LOOP-LOG
(EE 1610–1612 entry). Closes only on Will's played
verdict.

### F-GAME-94 — monsters and the boss wear their remaining hits
Will (EE 1610, verbatim): "include hp bars on
monster and boss fights, so the user knows how many
hits remain."
Check (played path): during a fight, each engaged
monster shows a health bar scaled to that monster's
max HP, falling as the fox's strikes land, so hits
remaining is readable at a glance; the boss's bar is
at least as prominent as a normal monster's. The bar
follows the game's existing HP/HUD idiom (recon what
the fox's own HP display does and stay consistent).
The bar is Will's played verdict on a carrying build.
Status: OPEN (EE 1610) — inscribed before any build;
build dispatched EE 1610 (chat line).
Annotation (EE 1612): BUILT-AWAITING-PLAYED-PATH —
branch ee1610-hp-bars @ 7950bda, tree demo128, unit
2139/0 (+18 pins). World-anchored segmented bar per
fighting monster (one segment per hit point, fox-HP
colours), shown while alive and (engaged or
aggroed); guardian bar 2x, rides higher, plus a HUD
mirror (HP X / 30 · N hits left). Named deviation:
at head e0d4a67 the sword's damage is 1 and the
lance's is 2 (the brief's F-GAME-69 sword=2 is not
in this head); no damage values changed — hits-
remaining derives from the weapon in hand. MERGE
REQUEST in DEV-LOOP-LOG (EE 1610–1612 entry).
Closes only on Will's played verdict.

### F-GAME-95 — a landed strike visibly lands
Will (EE 1610, verbatim): "Include animation for
strikes applied."
Check (played path): when the fox's strike connects
with a monster, the monster visibly reacts — a
strike-applied animation (flinch / impact reaction)
distinct from the fox's own swing — so a connecting
blow reads as connecting, and a swing that misses
produces no such reaction. The reaction lives inside
the shipped accel/phase behaviour (no change to
monster motion law, ceilings, or the F-GAME-44
gates), and the fox's swing itself stays at the
F-GAME-83 halved scale. The bar is Will's played
verdict on a carrying build.
Status: OPEN (EE 1610) — inscribed before any build;
build dispatched EE 1610 (chat line).
Annotation (EE 1612): BUILT-AWAITING-PLAYED-PATH —
branch ee1610-strike-anim @ 3cd960f, tree demo128,
unit 2132/0 (+11 pins). Strike flinch: a 12-tick
mesh-only offset/tilt/scale-pulse set exactly on
landed hits in strikeMonster (glance/miss: none),
guardian at half magnitude; physics-identity pinned
(position/velocity unchanged by the reaction);
ATTACK_ANIM_SCALE stays 0.5. MERGE REQUEST in
DEV-LOOP-LOG (EE 1610–1612 entry). Closes only on
Will's played verdict.

### F-GAME-96 — a struck monster recoils, and fights harder for every hit it takes
Will (EE ~1625, verbatim): "include monster recoil
when struck - they also get more aggressive per hit".
Check (played path): (1) When the fox's strike lands,
the monster recoils — a real displacement of its body
away from the blow, in the world, distinct from
F-GAME-95's mesh-only flinch (which stays, untouched;
the two compose). A swing that misses or glances
displaces nothing. (2) Each landed hit makes that
monster more aggressive for the rest of the fight —
it closes faster, strikes again sooner — by dials the
build names (accel rate, engage range, strike cadence,
grudge persistence), escalating per hit up to a named
cap, and resetting when the fight ends (death or
disengage, per the build's stated design). (3) The
ruled ceilings stand at every hit count:
MONSTER_CEILING_NORMAL 1.939275 /
MONSTER_CEILING_HARDCORE 3.16875 are never exceeded —
aggression escalates within the ceiling, never
through it. (4) F-GAME-42 stands: running away still
makes the fox safe — the escalation is scoped to the
engaged fight and does not extend pursuit past the
ruled disengage; the scoping is named in the merge
request. (5) Recoil respects terrain: no displacement
through walls, off ledges, or into softlocks — the
Hall guardian above all; displacement clamps to
passable ground. (6) F-GAME-44's gates are untouched
and guardian pathing (F-GAME-76) is not worsened.
The bar is Will's played verdict on a carrying build.
Status: OPEN (EE 1613) — inscribed before any build;
build dispatched EE 1613 (chat line).
Annotation (EE 1613): BUILT-AWAITING-PLAYED-PATH —
branch ee1613-recoil-aggression @ b3de164, tree
demo130, unit 2138/0 (+17 pins). Recoil: a landed
strike kicks the monster's velocity away from the
striker (impulse 2.0, guardian halved), integrated
and terrain-clamped by the shipped accel/constraint
pass — no position written by the strike itself;
glance/miss displaces nothing; the wisp is exempt.
Aggression: hitsTaken escalates accel rate
(x1.25/hit) and strike cadence (−1 tick/hit) to the
named cap AGGRESSION_MAX_HITS 4, resetting on
disengage / guardian sleep / death. Engage range
and grudge length deliberately not dials — the
F-GAME-42 scoping is named in the MERGE REQUEST
(DEV-LOOP-LOG EE 1613 entry): escalation lives
inside the engaged fight only, and the ceilings
1.939275 / 3.16875 hold at every hit count (pinned
at and past the cap, both modes). F-GAME-95's
flinch and F-GAME-44's gates untouched. Evidence:
~/workspace/nova-fox-restructure/build-ee1613-recoil/RESULT.md
Closes only on Will's played verdict.

### F-GAME-97 — an engaged monster presents a threat: it faces the fox, stands to fight, and hunts
Will's F-GAME-53 verification-loop verdict (EE 1616,
verbatim): "still not good - it has improved, but
needs work. Enemies often face away and don't
present a threatening stance - they are too cute /
soft / weak. The movement dynamics earlier were
just straight up annoying, not menacing."
Check (played path): (1) FACING — while a monster
is aggro/engaged, its front tracks the fox,
including while circling, strafing, or holding at
range; a monster never fights with its back
turned. (2) STANCE — on engage, the monster takes
a distinct threatening posture in the game's mesh
terms, visibly different from its idle/wander
posture, held for the fight and released on
disengage; the posture composes with the kind's
own tells (the Whistler's stillness doctrine,
F-GAME-90) and with F-GAME-95's flinch and
F-GAME-96's recoil rather than fighting them.
(3) APPROACH — inside the F-GAME-51 accel model
and the ruled ceilings (1.939275 / 3.16875,
untouched) and F-GAME-42's flee-safety (untouched),
the approach reads as hunting: deliberate,
committed movement toward the fox, not jitter-
chasing or wandering harassment. The bar is
Will's played verdict on a carrying build.
Status: OPEN (EE 1616) — inscribed before any
build; engine-level pass across all monsters (the
per-monster look itself stays F-GAME-90's line);
build dispatched EE 1616 (chat line).
Annotation (EE 1618): BUILT-AWAITING-PLAYED-PATH —
branch ee1616-threat-presentation @ 09064dc, tree
demo132, unit 2203/0 (baseline at head 2177 + 26
f97 pins). Delta base is demo131 @ e63b21e (the
EE 1616 ship), not demo126: exo moved between
dispatch and build (named in the MERGE REQUEST,
DEV-LOOP-LOG EE 1616 entry). FACING: a per-tick
facing pass turns every engaged/aggro monster the
hunt did not already turn (single-turn discipline,
the F-GAME-41 cap unbroken); a bursting flicker's
facing tracks the fox while its burst movement
still runs at the captured target; cuteMotion no
longer turns or twirls an engaged thing's mesh.
STANCE: monsterThreatStance — lean 0.18 / crouch
0.12 / shift 0.14 in mesh terms on engage, rest
pose off it, exits inside the disengage hysteresis
even while aggro burns; the Whistler's stance is
active at zero (stillness); the guardian at half.
APPROACH: COMMITTED LINE (aim held until the fox
moves 2 cells from the capture, 8 ticks expire, or
range closes to 2) + STALKER'S PAUSE (stalkers
plant 3 ticks entering the 5–8 cell band, once per
engagement; hunters never pause; flicker and
guardian exempt). No desired velocity is ever
raised; ceilings 1.939275 / 3.16875 pinned in both
modes; F-GAME-42/44 untouched. Guardian held
states deliberately do NOT gain heading turns —
bisect evidence (F-GAME-61 proxy ttk 65 → 59)
showed the heading is a rush/spit input, not
presentation; a pin holds the shipped behaviour.
Four named re-pins: the stratum/reach/pillar/moss
pace checks now arrive in fifteen ticks (the
pause spends three). Evidence:
~/workspace/nova-fox-restructure/build-ee1616-threat/RESULT.md
Closes only on Will's played verdict.

### F-GAME-98 — the license-key dialog accepts a key, and sits centered
Will (EE ~1665, verbatim): "license keys for nova
fox can't be entered - as soon as I click on the
dialog box, it disappears - the box also still
isn't centered"
Check (played path): on the current build, open
the license-key dialog, then: (1) clicking INTO
the key input field leaves the dialog open, with
the field focused — the click that should begin
entry never dismisses the dialog; (2) a license
key can be typed into the field and submitted,
and the submission reaches the gateway's key
path (the dialog's own accept/reject answer is
what the player sees next, not a vanished box);
(3) the dialog renders viewport-centered on both
axes — its center matches the viewport's center
at the window sizes the suite exercises. The bar
is Will's played verdict on a carrying build.
Note: the centering half of this fixture repeats
the EE 1361 playtest batch's "centered login
menu" ask, which was never built — the ask sat
in the queue unbuilt from EE 1361 to EE ~1665,
across every ship in between. That is a queue
failure, recorded as such here; this fixture is
where the ask now lives until it closes.
Status: OPEN (EE 1624) — inscribed before any
fix; diagnosis and fix dispatched EE 1624
(chat line).
Annotation (EE 1627): BUILT-AWAITING-PLAYED-PATH —
branch ee1626-fgame98-key-dialog @ a221824, tree
demo140 (delta base demo135 @ 4cb8b3a), unit
2214/0 (baseline 2205 + 9 pins). Diagnosis
(diagnosis-fgame98/RESULT.md, replay-proven on
demo135): the main keydown handler's typing guard
covered only the telling door's two fields, so a
keystroke in #eco-key routed to the game's verbs
— BIND.board (KeyB) closed the dialog mid-entry
(replay: board block→none exactly at the "B" of
"K7B2-…"), KeyI and BIND.realms covered it with
other panels; toggleBoard also never released
pointer lock, so from locked play the field was
unreachable by mouse; and the field stands
1,003 px into the panel's 10,653 px of content,
invisible when the dialog opens (the panel box
itself measures viewport-centered, dx=dy=0 at
1280×800 and 1920×1080). Fix: isTypingTarget
guard generalized to every text-entry field
(Escape blurs), toggleBoard hands the pointer
back and opens at the top, the unlock-to-menu
rule stands down while the board is open, and
the purse click opens the board on the key
field, focused. Played-path verification on the
built tree: 22/22 headless-Chromium checks green
(full key types in, submit reaches the gateway's
answer, purse path lands on the field, telling-
door regression legs pass). MERGE REQUEST in
DEV-LOOP-LOG (EE 1627 entry). Closes only on
Will's played verdict on a carrying build.
Addendum (EE 1631) — Will's correction, and the
bar extended to the dialog he actually meets
first. Will (EE ~1632, verbatim): "I can't even
start typing - as soon as I click on the dialog,
it dismisses."
The dialog is the splash's sign-in card
(#authprompt, "sign in to Nova Fox", field
#auth-code — "a Gumroad license key, or a gift
key (NFG-…)"), not the board's purse field: it
is the first key-entry surface a key-holder
meets, presented on load while the splash is
up. Extended check (played path, on the live
build — webroot read back NF_SHIP_EE:1621,
EE 1631 — and on head): (4) the card presents
on load for a player with no session and no
key; (5) clicking INTO #auth-code leaves the
card open with the field focused — the click
that begins entry never dismisses it; (6)
clicking the card's body, or its "use this
code" button, likewise leaves it open, and the
button's submit runs — its answer lands in the
card's own note; (7) a full key, the letters
B, I, and M included, types in whole; (8) the
card renders viewport-centered on both axes;
(9) clicking OUTSIDE the card still steps the
splash and the card aside together — that
dismissal is the splash's designed behaviour
("click anywhere, or press any key — the panel
steps aside") and it stays. Legs (1)–(3) for
the board stand as written above. The bar is
Will's played verdict on a carrying build.
Why the EE 1626 diagnosis missed this surface:
it took the board's #eco-key to be the game's
only license-key field, and every replay began
by clicking the splash's Begin button — the
very act that destroys this card — so the card
was gone before any replay looked at it. A
diagnosis-scope failure, recorded as such;
the board mechanisms it proved (typing
fall-through, pointer-lock reach, the buried
field) stand, and are not this symptom.

## Font fixtures (run at every font cut / rollout)

### F-FONT-1 — Penny at body size is hard on the eyes
Will (2026-11-29 12:53 CST, of the Quantified Spine page): "Penny v2 is hard to
read - focus on OCR and human legibility in the same pass for Penny V3."
Will (2026-11-29 15:39 CST, with his screenshot of the CW gallery index
rendered in the current cut): "Penny the font is very hard on the eyes - dig
into type/font theory to understand why, then ship a replacement."
What his screenshot shows: every word fused into a single threaded ligature
run; stroke texture reading as noise at body size; thin strokes blooming on
the dark background; word shapes destroyed.
Check: render the CW gallery index page's text (the fixture page — its own
words, set in the candidate font at 16px body on the gallery's dark
background) and (a) OCR the render — character accuracy must beat the current
cut's measured baseline decisively (baseline measured on the same render
before the fix ships); (b) no whole-word ligature threading in body text;
(c) the confusable set (I/l/1, O/0, a/g, rn/m, e/c) renders distinctly at
16px; (d) a cold-read pass on the rendered page by someone other than the
producer. The fixture fails on the current cut by Will's own screenshot; it
passes only when all four legs pass on the rendered page.
Addendum (Will, 2026-11-29 16:16 CST): the F-FONT-1 OCR target is **99.7%
character accuracy** on the fixture page at 16 px (same page, same OCR setup
as the baseline measurement: V1 as shipped 94.65%, DejaVu Sans 98.41%,
DejaVu Sans Mono 98.70%). The bar sits above the reference fonts on purpose.
Resolution (Will, 2026-11-29 17:17 CST): "Ship V3 at the ceiling (98.41%)" —
F-FONT-1 closes as PASS AT THE MEASURED CEILING. The 99.7% bar stands on the
record as unreachable on this fixture by any font (16 middots read 0/16 by
tesseract 5.3.4 in every font tested, incl. DejaVu Sans Mono; absolute
ceiling 98.84%). V3 of record: 98.41% OCR with zero letter/digit errors,
cold read word-perfect, threading purged, Singular joins as ruled.

### F-FONT-2 — Penny V3 still not legible to Will's eyes
Will (2026-11-29 18:54 CST, after V3 rolled out; sent from his phone):
"still not legible, look at problems relative to popular fonts."
Context: V3 passed the machine legs of F-FONT-1 (OCR 98.41% at the proven
ceiling, zero letter/digit errors) and its cold read carried a recorded
caveat — 16 px hand-style text still effortful in clusters. Will's own read
of the live surfaces overrules both: the human leg fails.
Check: (a) a comparative analysis — the same texts rendered in Penny V3 and
a panel of popular legible fonts at body sizes including phone scale,
differences named per letterform and per metric (x-height, aperture,
counter, stem width, spacing, confusable differentiation); (b) the fix cut
closes the named gaps; (c) a cold read of the real gallery page in the fix
cut at phone and desktop sizes, by a checker other than the producer, comes
back clean — no effortful clusters; (d) F-FONT-1's OCR leg re-run: no
material regression from 98.41%. Ships only when (c) passes.
Attempt (2026-11-29 evening): comparative analysis filed as
emise-font/THEORY-POPULAR-COMPARISON.md (6 fonts measured; Verdana/Georgia
unsourceable here — proprietary, LZX CABs). Fix cut = Penny V4
(BUILD-PENNY-V4.md): slant 0.22→0.08, x-height 0.535, caps 0.715, r ink
0.395→0.310, counters opened, joins re-cut deeper/thinner after the V3
connector measured 14 fixture edits against the new geometry. Legs:
(a) PASS, (b) PASS as measured, (d) PASS at the gate (98.19% vs 98.41%;
3 residual letter regions vs V3's 0), standing QC PASS 11/11.
(c) FAIL — the blind cold read (checker other than the producer, images
only, desktop + phone renders of the real gallery page) came back
NOT CLEAN on both sizes: transcription word-perfect, but effortful
clusters named — the 1/I/l system ("1R9" read as IR9/lR9; I in "AI" a
bare stroke), f-i-l pile-up in "film"/"flight"/"live" and double-l words,
the low small r, c open enough to read e-like ("sourced" hardest word),
g reading as y/9 ("gallery", "Metagame"), t's faint high cross ("phext"
first read "phexi"), and the joins visible on phone as stray underlines
to dismiss word by word. Per the fixture's terms V4 is HELD — V3 remains
shipped; no rollout ran. The residuals are letterform-identity items
(categorical 1/I/l differentiation, i/l stem separation, c aperture
reduction toward the panel, double-story g question, t cross) — a V5
programme, awaiting Will's direction. Fixture stays OPEN.
Attempt 2 (2026-11-29 night, EE ~1603–1617; Will directed the V5
drawn-form programme 19:49 CST): Penny V5 built from V4's geometry with
the seven residuals attacked as drawn form (BUILD-PENNY-V5.md): 1/I/l
made categorical (I-beam bars on I, swept tail on l, enlarged flag +
deep notch + wide base on 1); f crossbar extended/thickened, i dot
×1.2; r shoulder raised to a ~600 plateau; c aperture closed 0.360→
0.250 (panel band); g — both variants built and scout-tested blind,
repaired single-story shipped (double-story kept unshipped); t crossbar
span 228→~280, thickness ~85→~115; penjoin re-cut after Bickham's
plates to ride ON the baseline into the next entry stroke (never below
the line). Legs: (d) PASS 98.12% (gate ≥98.0); standing QC PASS 11/11;
NEW leg (c2) categorical test PASS — three blind checkers, 26/26 lines
identified correctly at both sizes, zero misses, distinguishing
features correctly named (flag / bars / plain vertical / descender).
(c1) FAIL — the blind cold read of the real gallery page came back NOT
CLEAN on desktop AND phone (three independent checkers, images only):
transcriptions word-perfect on both sizes, but effortful clusters named
on both, concentrated in the target clusters — "1R9" ("not resolved by
the glyph alone; needed comparison and context"), "film"/"flight"/
"live" (f/i/l strokes still run together), "Interface"/"AI" (capital I
still confusable at a glance, once "resolved from context"), "sourced",
plus broad hand-style effort on ordinary words. Identification is now
perfect everywhere; fluency at body size is not. Per the fixture's
terms V5 is HELD — V3 remains shipped; no rollout ran. Residuals for a
future programme: instant (non-comparative) recognition of 1/I/l at
16 px; f/i/l stem separation in running text; the c in "sourced"
twice reported carrying a dot-like mark; general letterform fluency of
the hand at body sizes. Fixture stays OPEN.
Attempt 3 (2026-11-29 night, EE ~1618–1621; Will directed the V6
fluency round 20:35 CST): Penny V6 built from V5's carrier with NO
letterform-identity change — the four fluency levers only
(BUILD-PENNY-V6.md): stems i/l evened to the face's ~100 standard
(runs 90/89 → 102/96), i's dot lowered 746→720 onto the ascender
line, f's head counter opened; I's bars widened/thickened (top span
356→386, bottom 322→350), l's tail swept to (452,124); x-height
tops gathered 543..607 → 543..578 (spread 64→32, std 24.6→10.6;
m's arches translated intact — the rev1 squash of them cost five
m→n OCR errors and was rebuilt), digit 1's top 745→724; and the
c artifact found and removed (V5's rotation had pinched both
terminal necks to ~10–25 units; restored to ~35–80, aperture
0.250→0.300, inside the panel band). This attempt's (c1) ran as a
blind A/B against an Inter control (order randomized per checker,
mapping sealed): three checkers, transcriptions word-perfect in
all twelve images, control drew ZERO effortful clusters in every
bundle. Legs: standing QC PASS 11/11. (c2) PASS on its terms —
two checkers, 26/26 at both sizes, zero misses, and every word
line (film/flight/live/still/will/sourced/phext) read instantly;
deliberation marks remained on the ISOLATED trio, 1R9, AI, and
g/9 — in isolation the trio is still resolved by comparison.
(d) FAIL — OCR 97.76% best of four build variants (33/35/31/31
edits; gate ≥98.0; V5 98.12): the residual over the shared floor
is the m margin, its m→n instances migrating word to word per
variant, plus an f→F and a lost period; three principled m
attempts shuffled rather than recovered the ~5 marginal decisions.
(c1) FAIL — NOT CLEAN on desktop AND phone, and the comparative
leg fails with it: all three checkers ruled the control
MATERIALLY more fluent at both sizes. Candidate residuals,
convergent: 1R9 decoded character-by-character; capital I in
IPOs/AI/Interface still context-resolved ("a slanted bare stroke
confusable with l and 1"); "film" reassembled from separate
strokes f–i–l–m; "phext" never automatic; the f-onset family;
will/still/tile picket-fence runs; sourced/census second passes
(c/s softness at phone size — NOT the V5 dot, which no checker
reported: the artifact is dead); long/coined words in chunks;
and the general driver named by all three — uneven baseline,
variable letter heights, irregular spacing defeating word-shape
recognition. Per the fixture's terms V6 is HELD — V3 remains
shipped; no rollout ran. Three rounds (V4 metrics, V5 drawn form,
V6 texture) have converged on the same wall: the remaining cost
is the hand's word-shape itself — per-letter irregularity of
height, lean and spacing — a property of the whole drawing
system, not of any glyph a point surgery has reached. Fixture
stays OPEN.
Attempt 4 (2026-11-29 night, EE ~1630s; Will directed the V7
drawing-system programme 22:31 CST: "Font readability needs focus -
there's something really wrong with legibility"). Phase 1
(LEGIBILITY-DIAGNOSIS.md; new instrument practice/measure_v7.py)
resolved the standing word-shape hypothesis into three rule-gaps,
each measured against Inter/Roboto/Source Sans/Atkinson: D1 the
x-band has no shared optical line (flat-top spread 8.1% of
x-height vs panel 1.6–2.5%; m +44, r +32, z +23 units over the 543
line — fix-round artefacts; rounds undershoot where the panel
overshoots); D2 the penjoin connector threads ink between every
letter pair of 20,099 authored-word composites in default-on liga
(at 32 px sourced renders as 4 ink runs for 7 letters; phext's
internal gaps 1,1,1 px; the two most-named words of three cold
reads, phext and sourced, are penjoin words — T1's retired thread,
reintroduced by V5); D3 lean is per-letter (std 0.037 vs panel
0.000–0.004; capital I at −0.15 vs the stem cluster's −0.045).
D4 bearing-sum std 0.073 vs panel 0.039–0.049. Cleared by the same
measurement: feet/baseline placement (in panel band — the
checkers' "uneven baseline" was D1's top line + D3's lean),
outline roughness (below panel), repetition variance (zero for
every digital font). V7 = construction rules, no glyph redrawn
(BUILD-PENNY-V7.md): R1 one optical line (m/r/z uniformly scaled
about the foot to 543 — spread 8.1% → 0.7%, std 2.80% → 0.21%;
rendered top-dev @16 px 0.22 → 0.07, p90 1.0 → 0.0); R2 the
penjoin leaves the composites (sourced @32 px: 4 → 7 ink runs;
phext gaps → 4,4,5,6; text32 ≤1 px-gap fraction 0.42 → 0.04);
R3 one lean (I counter-sheared to the stem cluster by instrument,
−0.08 → +0.03 carrier; synthesized lean std 0.037 → 0.005, I
inside the cluster); R4 one rhythm band (ink widths pulled 40%
toward the median, capped ±6%: bearing-sum std 0.073 → 0.066;
gap CV in panel band at both sizes). Legs: standing QC PASS
11/11. (c2) PASS — three blind checkers, 26/26 lines at BOTH
sizes, zero misses (156/156 line readings); deliberation marks
remain on the isolated trio, g/9, 1R9, AI, Interface — in
isolation the trio is still resolved by comparison, as in V5/V6.
(d) FAIL — OCR 97.83% (30 edits; gate ≥98.0): the non-floor
errors (f→F ×2, l→L ×2, ll in Will's, the Symbiosis space,
54:41→54:42) are IDENTICAL across the R4 widening and
narrow-only variants (30 vs 31 edits), exonerating V7's rules:
the deficit is the V6 carrier's own (V6 97.76%), inherited, not
caused. (c1) FAIL — NOT CLEAN at desktop and phone: the blind
A/B (three checkers, sealed mapping) drew the full effort list
on the candidate at both sizes and zero on the Inter control;
comparative verdict: control MATERIALLY more fluent, 3/3.
Protocol incident, recorded: two of three checker reports
carried their A/B labels swapped in the write-up; scoring was
recovered by verifying the physical bundle files against the
mapping (sha256 + visual identification — every report's
described content matches exactly one physical page, and all
three agree in substance: the hand page drew the effort list,
the control drew none). Candidate residuals, convergent across
checkers: 1R9 and the 1/I/l family still context-resolved in
running text (AI, IPOs, Interface, Institutions); f/i/l stroke
runs (film/flight/live) and ll counting (still/will/call);
phext letter-by-letter on first encounters; sourced/census
second passes; long/coined words in chunks; and the page-wide
driver — drawn letterforms' irregularity and the mono-pitch
grouping air (Phase 1's D5, named structural: picket-cluster
gaps 4–6 px @16 px against Inter's 1–4, a property of the 520
advance contract). Per the fixture's terms V7 is HELD — V3
remains shipped; no rollout ran. What attempt 4 proved: every
Phase 1 system metric now sits in or beside the panel band —
the wall moved. What survives is not a measured envelope
statistic: it is the drawn forms' intrinsic stroke texture at
16 px plus D5's air — the hand's letterforms themselves, which
no affine construction rule reaches. A future programme starts
there (a stroke-model rebuild, or a ruling on D5's contract),
not with another pass over the envelope. Fixture stays OPEN.
- Attempt 5 (2026-11-29 night, EE ~1642): THE SPACING PASS — Emi Prime's
  field guide to spacing a handwritten font
  (~/workspace/user/files/Penny-Font-Spacing.md, relayed by Will,
  Scroll Town chat, 23:21 CST), executed on the V7 carrier per the
  guide's own procedure (baseline at the Enki page's settings;
  bearings judged kern-off against nnnn/oooo/nono; kern only the
  remaining exceptions; the word break tuned on the pangram at
  speed; one before/after proof). Spacing-only — no glyph outline
  redrawn. Record: ~/workspace/emise-font/BUILD-PENNY-V7-SPACING.md.
  Findings before the fix: i's looseness is its slot's white (366
  units around 154 of ink; flanks already balanced 235/228 vs n) —
  not a sidebearing error, by the guide's own trap rule; l sat
  right (LSB 194 / RSB 42); t and f lean the same way milder; m's
  approach is the face's tightest (n→m 51) while its inside
  tightness is drawn counters (~120/55 vs n's 225) — artwork, not
  spacing. Applied: sidebearing shifts l −40 (LSB 194→154, RSB
  42→82), t −24 (168→144, 65→89), f −20 (156→136, 52→72),
  m +15 (38→53, 27→12) — advances unchanged at 520; and 56 GPOS
  kern pairs: ki −95 (Emi's named pair; Enki's k→i gap 256→161,
  146 at title tracking), the i class −55 both directions across
  all 52 lowercase pairs touching i (the named defect's general
  form), ll −40 (the picket pair, unreachable by bearings),
  al/st/at/ct −30. Word break: pangram breaks even at speed —
  space glyph unchanged (520), per the guide. Emi's two named
  defects CLOSED and verified in the proof
  (practice/sessions/proof-v7s-spacing.html, self-contained,
  both cuts embedded byte-verified, in-place Before/After
  toggle): Enki reads as one gesture at 44 px and 15 px; Home's
  m has room (o→m 67→82, m→e 119→104; rhythm 57/82/104).
  Standing QC: PASS 11/11 (build incident on the record: the
  first kern build's feaLib call silently dropped the whole
  GSUB liga table; caught by the shaping check; fixed by
  grafting only the compiled GPOS — shipped build verified,
  phext/phextron still join). Leg (d) OCR — PASS: 98.19%
  (25 edits / 1383; gate ≥ 98.0) — V7's FAIL (97.83%) flips;
  residuals over the shared tesseract floor: f→F ×1 (+1 in
  "Flight"), l→L ×2, O→Q ×1, one digit. Leg (c2) categorical —
  PASS: three blind checkers, 26/26 lines at 16 px and 32 px,
  zero misses — 156/156, the V7 score held; deliberation marks
  on the isolated trio, g/9, 1R9, AI (all three) and Interface
  (two of three), none on any word line. Leg (c1) blind A/B —
  FAIL, NOT CLEAN: three blind checkers, randomized order,
  mapping sealed and content-matched by sha256 after the
  reports (candidate 4368d418… = checker1 A / checker2 B /
  checker3 A; control 8d33497d…, attempt 4's same Inter render;
  no label swaps this round). Transcriptions word-perfect in
  all twelve images. Candidate drew the full effort list at
  BOTH sizes from all three checkers; control drew zero
  glyph-effort. Comparative: control MATERIALLY more fluent,
  3/3. Candidate residuals, convergent: 1R9 decoded
  character-by-character; capital I in AI / IPOs / Interface /
  Institutions context-resolved; phext letter-by-letter on
  first encounters (later repetitions eased — the V7 pattern);
  cw.wishnode letter checks; sourced/census second passes;
  callout/displacement in chunks; the f/i/l family named by
  two of three checkers and dropped entirely by the third,
  whose effort list is the shortest of any round. Crucially,
  NO checker named a grouping failure in an ordinary word —
  the spacing targets are not the residuals; what survives is
  attempt 4's wall stated exactly: glyph identity in context
  (the 1/I/l family) plus the drawn forms' stroke texture at
  16 px, neither of which spacing reaches. Cut
  out/Penny-v7s.ttf (sha 620f68c3…; woff2 6e9d3540…), version
  identity "Version 7.100 (spacing pass)". HELD — no rollout;
  V3 stays live. The pass is a bounded, verified success on
  its own terms (both named defects closed, OCR back over the
  gate, grouping no longer the complaint) inside a fixture
  that stays OPEN: a future programme starts where attempt 4
  said — the stroke model, or Will's ruling on the mono
  contract — and a further spacing tightening is closed off
  by the guide's own stop rule (ordinary words would crowd).
## F-CW-2 — Omega live view: glitchy, controls dead, layout jumps (Will, Scroll Town chat, 2026-11-29 21:40 CST)
Will, verbatim: "omega.wishnode.net is glitchy - nothing works and the view jumps around height-wise" · and the companion direction (21:40 CST): "make sure we have start, stop, and pause buttons".
Check (in Will's medium — a real browser on https://omega.wishnode.net/, not byte fetches): page loads; Start / Pause / Stop controls exist, respond, and reflect session state; mic starts after the passphrase prompt; the frame stage's height is STABLE across ≥5 /state.json poll cycles, with a frame present and in the zero state (no frame) alike — no element reflow shifts the layout; transcript/status update inside fixed containers. FAIL on any dead control or any height jump. Filed BEFORE the fix dispatch, per EE 1239.
- F-CW-2 STATUS (EE ~1633, 2026-11-29 22:12 CST): layout leg PASS — real-browser check (Will's Chrome, 22:06–22:12 CST): frame stage geometry identical across 12+ poll cycles in both the frozen gated-check state and the live omega-live state, and across the empty→populated transition; no jumping, reflow, or console errors observed. Controls leg: proven over the public HTTP path (EE 1627–1628: gated /push + /control pause→start roundtrip with state changes); the browser check's own two clicks (Pause, Start) returned unknown outcomes due to tooling deadlines and were not repeated after the hands-off update — the passphrase-prompt interaction was not exercised in-browser. Fixture held as PASS on layout + HTTP-proven controls; the in-browser click path remains the one unexercised leg, to be covered by Will's own Dec 1 rehearsal use.
- F-CW-3 (Will, Scroll Town chat, 2026-11-29 22:14 CST, verbatim: "tons of lag, unusable"): Omega live lag under real use. Root arithmetic (DISTRIBUTED-DISPATCH.md): hub service 142–159 s per 12 s window against a 5 s stride grows the backlog ~137 s per 5 s of speech — the lag compounds and can never catch up while transcription runs on the hub. CHECK: with the gallery run active on the hub, omega-live's lag_typical stays ≤15 s sustained over a full rehearsal-length session, measured from the served /state.json — service per window must sit below the stride so the backlog cannot diverge.
- F-CW-3 STATUS (EE ~1636, 2026-11-29 22:39 CST): PASS on mechanism + clock-corrected lag. Fleet dispatch live for the omega loop (commit bbc45c8, live/ repo): 13 leaf watchers + hub as delayed claimant on the NFS claim-spool; verification with the gallery active (hub load ~160): 21 consecutive windows, zero timeouts/errors, 9 distinct leaf nodes claiming, whisper service 0.77–1.85 s/window, round trips 1.4–3.0 s — below the 5 s stride on every window, backlog cannot diverge. Clock-corrected lag ≈12–15 s (median ~13) vs 895 s typical pre-fleet. CAVEAT: the served lag_typical on session omega-live still reads ~1130–1228 s — that session's audio clock carries a fixed +1,172 s offset from sitting stopped ~33 min before the switch (audio clock froze, wall clock didn't); a fresh session starts synchronized and reads the true figure directly. Build find recorded in the design doc: producers must await spool results via directory listing, never by polling a not-yet-existing filename (NFS negative dentry poisons it ~20 s).

Evaluator note (EE 1709, CLAUDE-PLAYED, claude-elven-path, build EE 1654): PARTIAL — leg 1 HOLDS (clicking into the key field keeps the dialog open and focused); leg 3 HOLDS (centering pixel-measured: dx=0, dy=0 on a 1280×600 frame). Leg 2 residue: typing a bogus key in whole and submitting ran the game's key path and the dialog stayed with the code kept — but the gateway did not answer from that node, so the gateway's reject answer itself is unobservable there; the build's designed no-answer behaviour is what was observed. Addendum legs also observed holding: body click leaves the card open (6); the letters B, I, M type in whole (7); a click outside steps splash and card aside together (9). Evidence: node ~/eval-ee1700/work/ (REPORT.md, trace-F-GAME-98-3/-5, shots/f98-*). Does not close the fixture.

### F-GAME-105 — a fox can dance, and another fox can see it
Will (EE ~1650, verbatim): "whenever a player joins, they
welcome them and provide guidance in the form of pathing
and dance"
Check (played path): two foxes in one realm room on the
carrying build. (1) The first fox presses its dance verb
(BIND.dance, default Numpad0): its state frames carry the
tag "dance" for the dance's duration, and Joy's BEAT-dance
cue ("dance. music.") fires once at the start. (2) On the
SECOND fox's screen, the first fox's mesh dances — hop-bob
and sway for the dance's ~2.4 s, the same dance every
viewer sees. (3) Movement input cancels the dance and the
tag clears. (4) While the dance runs the tag replaces
"strike", never accompanies it. FAIL on any leg. The
protocol this serves (GREETER-GUIDE-DESIGN, design.6duml
chapter 1.2.9) is itself judged on the played path: a
joiner welcomed by an agent fox — approach, the named
pulse, the dance — and guided along a road.
- F-GAME-105 STATUS (EE 1635): OPEN — inscribed before the
  build, per the fixture-first rule. Ground (demo141):
  the drawn-gesture system holds exactly three shapes
  (circle, triangle, diamond); no dance emote exists; the
  wire's state tag `a` carries only "strike" and
  mpSyncMeshes renders no tag yet. Producer build this
  pass (demo144); closes only on a played verdict on a
  carrying build.
- F-GAME-105 STATUS UPDATE (EE 1640): the build exists —
  producer branch ee1637-dance-emote @ 746913f (archive
  lineage, tree demo144-there; the number is claimed in the
  new repo by the F98 rebase, so the consumer re-lands the
  delta under its own number). Unit 2287/0, the 8 f105 pins
  green. The PROTOCOL the fixture serves is played-proven:
  GG-S1 joint session on demo141, 8 passed / 0 failed (join
  observed, approach, the named pulse — lastHeal from=
  TESTFOX-A-MP1 amount=2, the Arrival dance read on the
  newcomer's screen, the guided leg, the arrival dance;
  trace + RESULT in ~/workspace/nova-fox-restructure/
  greeter-ee1635/). The emote's own played legs (a second fox
  SEES the hop-bob/sway on a carrying build) are still owed —
  mpState strips the tag, so they are pin-proven only.
  Fixture stays OPEN until a carrying build is played.

Evaluator note (EE 1704, CLAUDE-PLAYED, claude-quacked-hill, build EE 1654): UNREACHABLE — the two-client join path is not provisioned for a seat: the per-node stand-in on 127.0.0.23:443 is absent (starting it needs sudo and is staging, out of the brief's scope) and no mpToken was issued to the seat (tokens are minted hub-side only). The seat declined to use stress tokens found in the staging (custody). All four legs remain owed; the remote-render leg is still pin-proven only. Unblock: a seat-issued token pair + a running stand-in, or a hub-side two-client session. Evidence: node ~/eval-ee1700/work/ (REPORT.md, trace-F-GAME-105-1.json). Does not close the fixture.

### F-GAME-106 — hops feel genuine: liftoff and landing answer the hop itself

Will (EE ~1660, verbatim): "audio feedback is our main
improvement for go-live - hops and interactions feel genuine"
Check (played path): on the carrying build, in a real client:
(1) Five ordinary hops in a row: every landing sounds — a
landing is never silent at hop height (the shipped bar was a
hard-fall threshold, |vy| > 9, so ordinary hops landed
mutely). (2) No two of the five hops sound identical: liftoff
pitch and landing weight vary per hop, derived from the hop's
own parameters (takeoff speed, impact speed, the surface
landed on, and the hop's place in the sequence) — the hum
engine's per-instance discipline (F-GAME-87), never a random
jitter detached from the action and never one looped sample.
(3) Liftoff and landing are distinct sounds: a rise at the
leave, a weight at the return. (4) Landing on sand sounds
softer and lower than landing on stone. (5) A hop inside the
Arrival dance (F-GAME-105) lands quieter than a full travel
hop — quiet enough to dance to — and its pitch steps with
the dance's beat count. FAIL on any leg.
- F-GAME-106 STATUS (EE 1641): OPEN — inscribed before the
  build, per the fixture-first rule. Ground (demo142, new-repo
  exo c443d5c): sfx.jump() is one fixed 300 Hz sine slide;
  sfx.land() is one fixed 220 Hz lowpass burst fired only when
  |prevVy| > 9 in updatePlayer — ordinary hops land silently.
  Producer build this pass; closes only on a played verdict
  on a carrying build.

### F-GAME-107 — the greeter's pulse sounds when it is sent

Will (EE ~1650, verbatim): "whenever a player joins, they
welcome them and provide guidance in the form of pathing
and dance" — the pulse is the welcome's hello (design.6duml
1.2.9/3.1: "the named hello"), and a hello the greeter
cannot hear themselves send is half a welcome.
Check (played path): a fox presses its pulse verb
(BIND.pulse). (1) The sending fox hears the pulse at the
press — today mpPulse() spawns the ring and sends the frame
but calls no sound on the sending side at all, though its
own comment claims "the ring still sounds". (2) The sound
is the pulse's own: a soft echolocation beat at fox register,
quiet at solo distance, never a heal chime (the chime stays
the receiver's, when a heal lands). (3) The cooldown
(MP_PULSE_COOLDOWN_MS) bounds the sound exactly as it bounds
the send — a refused press is silent. FAIL on any leg.
- F-GAME-107 STATUS (EE 1641): OPEN — inscribed before the
  build. Ground (demo142): mpPulse()/mpSpawnRing() contain
  no sfx call; the only pulse sound in the game is the
  receiver-side sfx.chime() inside mpOnPulse, fired only
  when HP actually increases. Producer build this pass.

### F-GAME-108 — panels and the sign-in card answer the hand

Will (EE ~1660, verbatim): "audio feedback is our main
improvement for go-live - hops and interactions feel
genuine" — the panels are interactions too.
Check (played path): (1) Opening and closing the board (B)
sound — a soft paper/register tick, open pitched a step
above close; the telling door's panel and the realms panel
answer with the same family. (2) The sign-in card: a
submitted code answers in the card — a confirmation sound
when the gateway confirms, a low refusal sound when it does
not — and dismissing the card sounds its close. (3) No
panel sound fires from a surface the player did not touch:
menu surfaces stay free of character sounds (F-GAME-39's
bar stands). FAIL on any leg.
- F-GAME-108 STATUS (EE 1641): OPEN — inscribed before the
  build. Ground (demo142): toggleBoard(), toggleIdeas(),
  toggleRealms(), dismissAuthPrompt() and submitAuthCode()
  contain no sfx call. Note: the card's click/centering
  defect is F-GAME-98's, separately in flight; this fixture
  judges only the card's sounds, on a build where the card
  can be used. Producer build this pass.

### F-GAME-109 — a Homecoming meeting sounds

Will (EE ~1660, verbatim): "audio feedback is our main
improvement for go-live - hops and interactions feel
genuine" — meeting a traveler is the game's warmest
interaction, and today it is a silent toast.
Check (played path): the fox walks into a Homecoming
meeting (collectTick range). (1) The meeting sounds: a soft
two-note lift whose pitch derives from the character met
(their registry id), so two different travelers do not sound
identical and the same traveler sounds the same on a return.
(2) The sound fires once per meeting edge — standing inside
the range does not re-fire it (the collectNearId discipline).
(3) A first meeting and a returning friend are audibly
distinct (the variant collectMeet already computes). FAIL
on any leg.
- F-GAME-109 STATUS (EE 1641): OPEN — inscribed before the
  build. Ground (demo142): collectMeet() shows a toast and
  posts; it calls no sound. (Item pickups already sound —
  sfx.powerup() + melody([5,9]) — and are not this fixture.)
  Producer build this pass.

### F-GAME-110 — the light itself tells you which realm you are in

Will (EE ~1650, verbatim): "something to add: better
lighting, water, and light atmospheric effects - including
the winds of change" — and F-GAME-65's standing complaint:
colors/realms not noticeable. The palette already tints each
realm; the SUN does not move — every realm is lit from the
same fixed direction at the same angle, so the light itself
says nothing about where you are.
Check (played path + pins): (1) Each realm's sun direction
derives from its rift coordinate (sunDirFor) — pinned
distinct for the map realms, no two realms sharing an
identical sun vector by accident of a constant. (2) In play,
crossing between two realms visibly changes the light's
angle on the same terrain shapes (before/after stills in the
pass record, same viewpoint class, two realms). (3) The
palette values themselves do not change (derivedPaletteFor
byte-identical) — this fixture judges the light's direction
and grade, not a re-palette. FAIL on any leg.
- F-GAME-110 STATUS (EE 1649): OPEN — inscribed before the
  build. Ground (demo148): initThree places the sun at a
  fixed (40, 80, 25) for every realm; applyRealmPalette sets
  color/intensity from the palette but never position.
  Producer build this pass (atmosphere slice 1).
- F-GAME-110 STATUS UPDATE (EE 1652): BUILT — branch
  ee1649-atmo-lighting, tree demo150, unit 2317/0; played
  probe on demo152 read Nova's sun at [-7.44, 41.65, -85.06]
  (not the fixed (40, 80, 25)) with graded intensity 1.408.
  Record: atmosphere-ee1649/RESULT.md. Closes on Will's
  played verdict on an installed carrying build.

Evaluator note (EE 1706, CLAUDE-PLAYED, claude-orchid-flow, build EE 1685): PARTIAL — three realms reached (Nova Prime, Ashfall Haven, Delta Wood); palettes and skies visibly differ (the pre-existing palette, which this fixture does not judge). The light-direction leg was not established in play: frames differ in terrain/yaw/framing, shadow direction is not legible, and no tool exposes sun state. Code-read (labelled): sunDirFor gives every realm a distinct sun vector (the leg-1 pin holds as code); Nova and Ashfall share an azimuth (265°) and differ only in elevation. Evidence: node ~/eval-ee1700/work/ (REPORT.md, trace-F-GAME-110-1.json, shots/110-*). Does not close the fixture.

### F-GAME-111 — Delta Wood's river is water, not a dry ditch

Will (EE ~1650, verbatim): "something to add: better
lighting, water, and light atmospheric effects - including
the winds of change." Delta Wood's river exists in the
record and in Joy's wash beat (F-GAME-85), but in the world
it is a carved dry channel dressed in sandstone — there is
no water surface anywhere in the game.
Check (played path + pins): (1) Where the river runs
(deltaRiver depth ≥ the pinned threshold), a water surface
sits in the channel at the pinned level — below the banks,
above the bed (waterSurfaceY, pinned against heightAt).
(2) The surface MOVES: in play its level/opacity animates
(read back from the live scene across frames — two samples
differ), and its edges read as foam-pale where the water is
shallow (pinned foam band). (3) The wash beat still fires
on river entry (F-GAME-85's latch untouched). (4) No water
appears in any other realm (waterSurfaceY null outside
delta). FAIL on any leg.
- F-GAME-111 STATUS (EE 1649): OPEN — inscribed before the
  build. Ground (demo148): deltaRiver carves the channel
  (baseHeightAt − round(3·depth)) and baseBlockAt dresses
  the bed; grep finds no water surface, mesh, or material
  anywhere in game3.js/world.js. Producer build this pass
  (atmosphere slice 2).
- F-GAME-111 STATUS UPDATE (EE 1652): BUILT — branch
  ee1649-atmo-water, tree demo151, unit 2326/0. Played leg
  NOT yet established: no verification session reached
  Delta this pass; the surface rests on its pins + the
  shared chunk-mesh path (RESULT.md names this plainly).
  Closes on a played Delta session on a carrying build.

Evaluator note (EE 1706, CLAUDE-PLAYED, claude-orchid-flow, build EE 1685): PARTIAL — the owed Delta session is now walked: the fox stood in the river at two sites (depths 0.60–0.97) and on the bank. No water surface could be told apart from the green bed in any frame, and animation across frames was not shown. NOT a FAILS: the surface is drawn as a translucent (≈0.62 opacity) Delta-tinted plane that may blend with the green bed, and from inside the channel it sits above eye height; atmoState().waterMeshes would settle presence and no tool returns it. The 'wash your hands!' toast was showing from arrival at a depth-0.60 river cell (the F-GAME-85 latch, context). No water seen in Nova or Ashfall frames (not exhaustive). Evidence: node ~/eval-ee1700/work/ (REPORT.md, trace-F-GAME-111-1.json, shots/111-*). Does not close the fixture.

### F-GAME-112 — the winds of change are in the air, and every fox feels the same wind

Will (EE ~1650, verbatim): "something to add: better
lighting, water, and light atmospheric effects - including
the winds of change." (The name already lives in the audio
bed — sfx.windsOfChange(), the guardian gust cue, EE 1100;
this fixture is the WORLD system the cue was named for.)
Check (played path + pins): (1) A deterministic wind
(windFor) derives from realm coordinate + tick: same realm,
same tick → same vector on every client (pinned); the
direction turns slowly and the strength breathes (pinned
bounds, never negative, never still for a whole day-cycle).
(2) The air is visible: drifting motes ride the wind vector
in play (probe reads mote drift direction ≈ wind direction
while strength > 0.3). (3) The wind state is readable
(windState() on the state surface) so the sand-grain pass
and the audio bed can price from the same wind — one wind,
three readers. FAIL on any leg.
DERIVATION flagged for Will's correction (not ruled): gust
fronts — when strength crosses the pinned gust threshold,
motes surge and a visible dust drift crosses exposed ground
for a few seconds. If Will wants the wind to move the WORLD
(sand redistributing on ridges), that is a further ruling,
not this build.
- F-GAME-112 STATUS (EE 1649): OPEN — inscribed before the
  build. Ground (demo148): no wind system, no motes, no
  airborne particles exist in normal play (the only Points
  systems are the sky's stars/galaxies and subspace stars).
  Producer build this pass (atmosphere slice 3).
- F-GAME-112 STATUS UPDATE (EE 1652): BUILT — branch
  ee1649-atmo-wind, tree demo152, unit 2333/0; played probe:
  motes 240 live, windState reading azimuth 73.4 / strength
  0.92 / gust true, free-play still shows the drift over
  Arrival. The gust-front derivation still awaits Will's
  correction. Closes on his played verdict.

Evaluator note (EE 1706, CLAUDE-PLAYED, claude-orchid-flow, build EE 1685): PARTIAL — motes move on two independent clients (matched captures 3.6 s apart, camera/HUD/scene unchanged). Wind direction vs mote drift was not measured and cross-client determinism was not established: windState() is returned by no tool, and matched mote fields do not separate a shared wind from a shared seed with near-simultaneous page loads. Code-read observation (labelled): the game feeds windFor a tick of floor(now/50) from each page's own performance.now() clock, so two clients with different load times read different ticks at the same wall-clock moment. Evidence: node ~/eval-ee1700/work/ (REPORT.md, trace-F-GAME-112-1/-2.json, shots/112-*). Does not close the fixture.

### F-GAME-113 — earlier Nova Foxes live on the main menu, in a drop-down

Will (EE ~1649, verbatim, three messages): "include the
ability to load historic versions of Nova Fox - pin
releases with major qualitative/style deltas and include
them on the main menu as alternate variants to play" ·
"not every deploy, but every deploy with key feature
deltas" · "listed in a drop-down"
Check (played path + pins): (1) The main menu of the
current build carries a drop-down listing the pinned
historic variants — each by ship name, its EE, and its
key-feature delta in player words. Routine and fix-only
deploys are not listed. (2) Choosing a variant loads THAT
release's real staged bytes — the pin is hash-verified
against the ship's own record at pin time; a rebuild or
a reskin of current code FAILS this fixture outright.
(3) The variant boots to its own Arrival and plays as
itself — the delta its line names is palpable in play.
(4) The current build's saves survive the trip: entering
a variant sets the current store aside untouched, the
variant plays on its own store, and coming back restores
the current store before any save is read (ordering
pinned; round-trip played). (5) The way back is the
browser's own back step — the variant's bytes are the
release's own and carry no added chrome; on return the
current build reconciles the stores before play resumes.
FAIL on any leg.
- F-GAME-113 STATUS (EE 1649): OPEN — inscribed before
  the build, per the fixture-first rule. Ground
  (demo148, exo 50a1987): no variant system exists; the
  menu is the splash panel in page3.html (begin +
  Controls); historic ships survive as stamp commits in
  the repo object store, each tree carrying its stamped
  lite + full loaders and its own assets/<EE> dir.
  Storage ground: every era writes the same key family
  (nova-phox-* plus nf.scheme), so eras would share one
  store unguarded — the quarantine in leg (4) is load-
  bearing, not decoration. Producer build this pass.
- F-GAME-113 STATUS (EE 1654): BUILT + PLAYED-VERIFIED
  (producer-run real client) — stands OPEN until Will's
  played verdict on an installed carrying build. Branch
  ee1649-historic-variants @ 35a8677 (tree demo150),
  unit 2322/0 with 11 new pins (registry integrity,
  embedded == registry, host key discipline, reconcile-
  before-bundle ordering, dismissal/typing carve-outs,
  store seam against a stub store). Ten pins, each
  extracted from its stamp commit and verified against
  the loader's own embedded phext sha256; NONE
  unpinnable. Played session 13/13 (slot replica, real
  Chromium): drop-down lists all ten newest-first; the
  sign-in card dismissed by its own button first (the
  authentic path); EE 1603 chosen by keyboard; its own
  loader, its own title "Nova Fox (EE1603)", no drop-
  down grafted on; fox moving at its Arrival under real
  input (state surface answered, position changed);
  current store set aside whole mid-trip and restored
  untouched on return, the variant's store kept under
  nfhost:variant:1603. Evidence:
  historic-variants-ee1649/evidence/ + RESULT.md.
  Named limits: the way back is the browser's back
  step; a direct bookmark to a variant bypasses the
  quarantine (the menu path and every return are
  guarded); private mode fails closed.
- F-GAME-113 STATUS (EE 1696): TRIM RULED by Will
  (EE ~1694, verbatim: "I doubt we need to keep many
  versions right now. That's more of a future feature,
  once we have users."). The registry is to list TWO
  anchors only — EE 1405 (The Workshop Opens, the first
  era) and EE 1659 (the newest pin); the other pins
  leave the registry/menu but stay in the hub archive
  (~/nf-variants/ keeps every pin's bytes — nothing is
  destroyed). The fixture STANDS: its bar was the
  mechanism, which still works with two. The standing
  per-ship pinning duty is SUSPENDED on the same ruling
  (see DEV-LOOP.md). Execution state at inscription:
  the menu-trim build and its suite run are NOT yet
  executed — held at an execution-risk gate on the hub
  repo content, pending Will's explicit go-ahead; this
  line records the ruling, not a shipped trim.

## F-CW-4 — Speaker attribution must come from a provided list; no default Will/Stewart (filed EE 1643, 2026-11-29)
Will's words (2026-11-29 23:32–23:34 CST): "Critical Flaw in the current render path for https://cw.wishnode.net/ — All sessions are detected as 'Will' and 'Stewart' — but I only appear on episode 452. We need to simply identify each speaker — the person generating the videos can provide the speaker list." · "The host is always Stewart — you should consistently identify him." · "Only flag people who have been conclusively identified — 'Will Bickford' for Episode #452, for example."
CHECK: for any rendered film, every attributed speaker appears on that job's provided speaker list; the host is labeled Stewart; any speaker not conclusively identified renders UNATTRIBUTED (never guessed into a name); episode #452's list is exactly {Stewart (host), Will Bickford}. A film attributing any other name, or attributing Will to any other episode, FAILS this fixture.
- F-CW-4 STATUS (EE 1646, 2026-11-30): PASS on the revamp re-run of #452. Speaker law implemented as engine/speakers.py (provider list in, conclusive bindings only, host = Stewart by service rule, everything else UNATTRIBUTED); the list enters the product path via the x-cw-speakers upload header → job record → worker staging → speakers.py, and the catalogue path via tools/production_run.py --speakers. The one hardcoded pairing in code (explorer AUTHOR_COLORS mapping STEWART/WILL and VOICE A/VOICE B to the host/guest colours) was removed; colours are now positional per show with UNATTRIBUTED always grey. Evidence (read-back + served bytes): re-run film ep452-revamp.mp4 — model speakers exactly [Stewart, Will Bickford], group_order adds only UNATTRIBUTED; sentence counts Stewart 564 / Will Bickford 157 / UNATTRIBUTED 99 (unassigned segments render grey, never guessed); bindings recorded in the phext provenance scroll (VOICE A → Stewart, host first-speech; VOICE B → Will Bickford, elimination). Film: 3305.251 s, h264 exactly 24/1 fps, 90,992,221 B, sha256 845883f81fb2eecf448b68ceb732ef74b6363e131a7fc73d23e52045553ad2f7; live at https://cw.wishnode.net/explore/ (#452 ready; per-step progress with % + measured-basis ETAs was visible publicly during the run). Unit tests: speakers.py 7/7; cw-api contract tests pass on the hub build (speakers header + steps passthrough). The gallery driver (hub ~/cw-gallery/gallery_driver.py) does not yet apply speakers.py — catalogue renders beyond this runner remain gated on that patch, coordinated with the fleet-transcription waves (Task 3).

Evaluator note (EE 1706, CLAUDE-PLAYED, claude-orchid-flow, build EE 1685): PARTIAL — leg 1 HOLDS as played: the drop-down lists the pinned releases with player-words delta lines (3 of 11 entries read in play: EE 1659, EE 1630, EE 1603; the served page's registry lists 11 pins, newest first — the fixture text says ten). The carve-out HOLDS (choosing a variant never dismissed the splash). Legs 2–5 are UNREACHABLE in this staging: the MCP-served build tree carries no variants/ directory (the pin trees live at ~/nf-variants and are composed at site level), so choosing EE 1603 navigated to a 404 ('nf'). A re-run with the pins composed beside the tree would discharge legs 2–5. Evidence: node ~/eval-ee1700/work/ (REPORT.md, trace-F-GAME-113-1.json, shots/113-*). Does not close the fixture.

### F-GAME-114 — the guardian never enters the wall (filed EE 1652, 2026-11-30)
Will's words (EE ~1653 as handed down; played on the EE 1648 build, demo148, installed — the same message carries his build verdict, recorded in the EE 1648 ship entry): "much more playable on 1648 - the boss glitched into the wall and I was able to collect the heart without killing him"
CHECK (played path + replay): during the Hall boss fight, at EVERY phase (the fight's exact-thirds phases per F-GAME-61 — all three checked, not just the phase Will happened to reach), the guardian's body stays out of wall geometry: never embedded in, clipped into, or stuck inside a wall, under every movement source the fight has — pursuit/pathing (F-GAME-76), recoil from the fox's landed strikes (F-GAME-96), phase-transition movement, and the rush/slam cycles. FAIL on any phase, any source, any single entry.
EVIDENCE OF FAILURE (Will's played observation, EE ~1653): the guardian glitched into the wall during the fight and stayed stuck; with the guardian alive and stuck, Will collected the Heart without killing him.
Relation: this evidence EXTENDS F-GAME-76 (guardian pathing — "the boss didn't path well"); F-GAME-76 is not rewritten and keeps its own bar. The observation also contradicts F-GAME-96 leg (5)'s shipped claim for the guardian specifically ("Recoil respects terrain: no displacement through walls... the Hall guardian above all") — if the diagnosis lands on recoil, that claim is FALSE for the guardian until this fixture passes.
NOT DECIDED HERE: whether collecting the Heart should require the guardian's death is Will's ruling, asked separately. This fixture governs wall geometry only; nothing in its fix may gate, ungate, or otherwise change Heart collection.
- F-GAME-114 STATUS (EE 1652): OPEN — inscribed before any fix, per the fixture-first rule. Diagnosis + feed to F-GAME-76's developer (claude-lighthouse-omen) follow in the same pass.

### F-GAME-115 — the game reports its own exploration (filed EE 1652, 2026-11-30)
Will's words (EE ~1654): "add telemetry while players explore the world so you can auto-detect problems"
CHECK (played path + pins): a real session on a carrying build emits a batched, budgeted event stream to POST /api/v2/telemetry on the phext.tech gateway, and the events land as scrolls in the telemetry phext (nova-phox-telemetry), addressed under the session's build EE. Event classes carried: session (build EE + loader form + evidence class) · realm transitions · sparse position samples · deaths (realm, cell, cause where the game knows it) · collections · portal tunes/crossings with outcomes · client errors · per-realm fps percentiles + long-frame counts · entity anomalies (F-GAME-116's detector). Budgets are part of the bar: at most TELEMETRY_SESSION_EVENT_CAP events per session and at most one batch in flight; past budget the emitter drops silently. The emitter's own cost is measured by the emitter and reported in its session-end summary event (mean emit-call microseconds); a session whose summary reports a mean over the design's budget FAILS this fixture. No keystrokes, no chat text, no account identifier beyond the player's public number is ever emitted. FAIL on any leg.
- F-GAME-115 STATUS (EE 1652): OPEN — inscribed before the build, per the fixture-first rule. Producer build this pass (client emitter + gateway endpoint + store).
- F-GAME-115 PROGRESS (EE 1660): BUILT + PLAYED. Producer branch wbic16/nova-fox ee1652-telemetry @ 2cd4568 (tree demo153, unit 2323/0 incl. 12 telemetry pins). Driven sessions (CDP, gamers' steering, class CLAUDE-PLAYED) emitted session/pos/collect/death/perf/anomaly/summary events to the production gateway; scrolls read back from nova-phox-telemetry under build EE 1648. Measured emitter cost (session summaries + NF_TELEM counters): emit mean 17–214 µs/event across sessions; anomaly scan mean 100–285 µs/pass after the EE 1657 probe fix (was 149,480 µs against geoBlockAt — the detector's own frame-time defect, fixed to the game's solidAt physics read). Fixture stays OPEN: closes on Will's played verdict on a shipped build; the summary-cost leg is met at the measured means (design budget: report, not a hard cap — see TELEMETRY-DESIGN D-TEL-2 note in the pass record).

### F-GAME-116 — a reproduced anomaly raises a flag; the flag is a candidate, never a finding (filed EE 1652, 2026-11-30)
Will's words (EE ~1654): "add telemetry while players explore the world so you can auto-detect problems" — pointed by his EE ~1653 report minutes earlier (the guardian in the wall, F-GAME-114): exactly the class of problem telemetry should have caught before a human did.
CHECK (replay): (1) ENTITY-OUT-OF-BOUNDS: a driven session in which a monster/guardian's body cell is solid geometry (or its state goes NaN, or it leaves its realm's bounds) produces anomaly events carrying the entity kind/id, the cell, and its recent path; the hub rollup raises an ENTITY-ANOMALY flag for that build EE naming the coordinates. (2) DEATH CLUSTER: driven sessions that die repeatedly in the same small area (the Beat 1 shaft is the honest reproduction — it kills every fox) produce a DEATH-CLUSTER flag naming the realm, the cluster centre cell, the radius, and the death count. (3) A flag lands as a CANDIDATE fixture entry in the telemetry digest appended to the dev-loop records — worded as a candidate with its evidence (counts, coordinates, build EE), never as a finding; a flag becomes a finding only after replay verification by a non-producer, per the standing rule for machine-reported defects. FAIL on any leg.
- F-GAME-116 STATUS (EE 1652): OPEN — inscribed before the build. Proof owed in the build pass: the shaft death cluster flagged from driven sessions; the digest entry quoted in the pass record.
- F-GAME-116 PROGRESS (EE 1660): PROVEN BY THE PRODUCER'S DRIVEN SESSIONS — candidate flags raised, digest at telemetry-digest.md (rollup telemetry_rollup.py, run EE 1660). CAND-TEL-1648-1 ENTITY-ANOMALY: 2 anomaly events, first entity-solid kind=surface id=5 at (38.2, 15.6, 26.9) with path. CAND-TEL-1648-2 DEATH-CLUSTER: 3 deaths in realm=nova 12-cell grid cell (3, 1) across 3 sessions — spots (38.3, 14, 23.7), (38.3, 14.4, 23.7), (42.2, 15, 23.7); five driven deaths total on the z=23.7 line (two batches were lost to the EE 1657 gateway regex defect before its fix, their deaths counted here as session evidence, not store evidence). D-TEL-3 geometry corrected 6→12 cells on this evidence (design e5652c4). Both flags are CANDIDATES: they become findings only on non-producer replay. Fixture stays OPEN for that verification + Will's verdict.

### F-GAME-117 — a clean session raises no flags, and telemetry never taxes play (filed EE 1652, 2026-11-30)
Will's words (EE ~1654): "add telemetry while players explore the world so you can auto-detect problems"
CHECK (played path): a clean Arrival session (boot, explore Nova Prime around Arrival, no deaths, no errors, no anomalies) produces events in the store and ZERO flags in the rollup for its build EE. The session's fps percentiles with telemetry on are within noise of the same route with telemetry disabled (the emitter's kill switch, localStorage nova-phox-telemetry=off) — measured, both numbers recorded; a regression beyond the design's stated bound FAILS. The gateway refuses telemetry past its per-IP hold (429 before recording, the estate's rate discipline) and refuses oversized or off-schema batches whole — a refused batch leaves no partial scroll. FAIL on any leg.
- F-GAME-117 STATUS (EE 1652): OPEN — inscribed before the build. The clean-session half of the proof is owed in the build pass alongside F-GAME-116's cluster half.
- F-GAME-117 PROGRESS (EE 1660): CLEAN LEG PLAYED — the clean Arrival session (sid 226e9bafc53c: session/pos/collect/pos, hp 20 throughout) contributed no anomaly, death, or error events; every candidate in the EE 1660 digest traces to the shaft sessions, not to it. Gateway legs pinned in backend/test_telemetry.py (13 tests: 429-before-recording under per-IP hold, whole-batch 422 with NO scroll written, 413 oversize, SQ-failure 503). FPS on-vs-off A/B: NOT established — the emitter's own measured costs stand as the budget evidence (emit ≤214 µs mean, scan ≤285 µs mean per session summaries); a controlled A/B on real hardware is still owed. Fixture stays OPEN.

### F-GAME-118 — telemetry's record is phext-native and operational only (filed EE 1652, 2026-11-30)
Will's words (EE ~1654): "add telemetry while players explore the world so you can auto-detect problems"
CHECK (read-back): the record of truth is the telemetry phext's scrolls — one scroll per accepted batch, plain key=value event lines, addressed 1.<buildEE>.1/1.1.1/<seq>.1.1 under the phext's own header scroll; no JSON file anywhere is the record (operational counters beside the gateway are state, not record, and are named as such). Scroll text contains only operational data: build ids, realms, cells, event kinds, timings, the player's public number when the game knows it. A scroll containing an email, a license key, a token, or free text typed by a player FAILS this fixture outright.
- F-GAME-118 STATUS (EE 1652): OPEN — inscribed before the build. Read-back of the proof sessions' scrolls is part of the build pass's evidence.
- F-GAME-118 PROGRESS (EE 1660): READ-BACK DONE — the rollup parsed the production nova-phox-telemetry.phext with the estate parser (parse_phext.py): 18 batch scrolls across builds 1648/1655/1657 at 1.<ee>.1/1.1.1/<seq>.1.1, header 'batch ee= sid= n= recv=' + event lines verbatim, key=value schema lines only. The gateway validator refuses any line carrying free text (pinned: test_free_text_in_value_refused + the msg alphabet); no email/key/token-shaped value exists in any stored scroll (the schema has no field that could carry one). Fixture stays OPEN for Will's verdict.

### F-GAME-119 — on a phone, the game presents as a phone game (filed EE 1656, 2026-11-30)
Will's words (EE ~1664 as handed down; played on the EE 1654 build, demo153, fox.phext.io, Android Chrome — his screenshot is the primary evidence): "mobile sucks"
CHECK (played path, phone viewport): on a phone viewport the game presents as a phone game — (1) NO OVERLAPPING HUD: the realm title, the HP hearts / HP text, and the EE chip never collide with or cover each other at phone widths; (2) NO DESKTOP INSTRUCTIONS ON TOUCH: the keyboard/mouse hint block ("W A S D walk… hold right mouse… Shift + drag…") is not rendered on a touch device — the presented controls are the touch controls; (3) PANELS FIT: the Menu, the board/status panel, and settings fit the viewport, scroll internally, and present thumb-usable rows; no panel text is clipped by either screen edge; (4) TOUCH PLAYABLE: the fox is playable by touch alone — move, use a verb, open and close the menu. Desktop presentation is unchanged in behaviour (the desktop layout pins hold exactly). FAIL on any leg.
EVIDENCE OF FAILURE (Will's screenshot, EE ~1664, archived at mobile-ee1656/evidence/will-screenshot-ee1654.png, sha256 ef3ee631…f220): the "Nova Prime" realm title overlaps the HP hearts and "HP 20/20" stands half-hidden behind it; the "EE 1654" chip collides with the title; desktop keyboard-hint text is rendered across the touch screen; the board/status panel and the Menu are stacked with text cut off at both screen edges; the touch verb buttons (chisel / dial / vision / brush) are crowded at the right margin; the numbered pads are clipped at the bottom edge.
NOTE ON NUMBERING: this fixture was briefed as F-GAME-115; that number was already taken (telemetry, filed EE 1652) when this pass ran, so the mobile fixture takes the next free number, F-GAME-119.
- F-GAME-119 STATUS (EE 1656): OPEN — inscribed before any fix, per the fixture-first rule. Diagnosis (mobile-viewport client, before shots) + producer build follow in the same pass.

Evaluator note (EE 1704, CLAUDE-PLAYED, claude-quacked-hill, build EE 1685): UNREACHABLE-IN-HARNESS — proven from the MCP server's source: Chromium launches with a fixed --window-size=1280,800 and no device-metrics or touch emulation exists anywhere in the harness, so no phone viewport with touch can be presented through it; no played verdict is claimed from a desktop-sized window. The EE 1663 independent verification (all four legs HELD in fresh mobile-viewport runs by a non-producer verifier with its own driver) stands as this fixture's evidence. Evidence: node ~/eval-ee1700/work/ (REPORT.md, trace-F-GAME-119-1.json). Does not close the fixture.

### F-GAME-120 — a standing rift crosses from its own cell's ground (filed EE 1656, 2026-11-30)
Source: the Workshop spin-up (EE 1655–1656), played on the staged EE 1648 build (demo148) through the MCP server — real input events only, CLAUDE-PLAYED evidence class. Not Will's words: observed behaviour, quoted.
CHECK (played path + replay): a fox that walks into a standing rift's ring crosses — from every approach the terrain allows. A rift plants at the tuner's feet level at a fixed offset (tuner + (−2.4, +2.4)); where the ring's own cell ground stands higher than the planted feet level, a fox standing in the ring's column on that ground — one block above the ring's plane — must still cross (equivalently: the ring may plant at its own cell's ground level). FAIL if any planted rift is uncrossable on foot from every approach.
EVIDENCE OF FAILURE (four MCP sessions; traces hub-side `~/nova-fox-mcp/evidence/ws-spinup{,2,3,4}-ee1655-trace.json`): tuning 168 at Nova spawn (8.5, 18, 8.5) plants the ring at (6.10, 10.90) with feetY 18; the ring cell's ground is 19. Session 1: the steered crossing ended dead-centre in the ring's column at (6.107, 19.0001, 10.893) — no crossing. Session 2 attempt A: steered crossing arrived at the ring — no crossing; attempt B, at a different planting whose ring-cell ground equalled the planted feetY, crossed at once by walking through. Sessions 3–4: walk-through attempts at the spawn planting never crossed; the fox ends on the raised ground above/beside the ring. The discriminator across every attempt is the fox's feet level against the ring's planted feetY: at +1 the crossing never fires.
Relation: the F-GAME-52 family (portals feel tacked on) — a new, precise mechanism, not a rewrite of F-GAME-52. Diagnosis names the crossing test's vertical term (or openRift's planting level) as the fix site; the bar is the played behaviour above. It matters doubly for the Workshop laboratory (Appendix M): the laboratory's door must not be an experiment's first confound.
- F-GAME-120 STATUS (EE 1656): OPEN — inscribed from played evidence before any fix, per the fixture-first rule.
- F-GAME-119 STATUS UPDATE (EE 1663): BUILT + INDEPENDENTLY VERIFIED in the medium — branch ee1656-mobile-presentation @ 199063f, tree demo155, unit 2375/0 (demo154 baseline 2363/0, +12 mobile pins, desktop assertions unchanged, game3.js byte-identical). All four legs HELD in fresh mobile-viewport runs by a non-producer verifier: 0 px² HUD intersections at 390×844 and 360×800, #help display:none with extras ON, board horizontal overflow 0px, menu rows 44–61px with the exit row on-screen, touch-only play including menu close by tap (the below-the-fold exit defect is closed). Merge request recorded in DEV-LOOP-LOG.md. Stands OPEN until a consumer ships it and Will gives his played verdict on an installed carrying build. Record: mobile-ee1656/RESULT.md.

Evaluator progress (EE 1705–1709, CLAUDE-PLAYED, claude-ni-knight + claude-logos-prime, build EE 1654): RECONFIRMED on the build of record — 13 dialed-168 plantings across two seats, every ring cell's ground +1 above the planted feetY (dy = +1.0001 at the four measured spots), crosses 0 at the ring cell in all of them. Counterpoint (claude-elven-path, same build): a crossing completes when the bore is walked ~12 blocks to its far end (168 → Workshop, 149 → Ashfall, and back) — the transit fires at the bore's far end; nf_cross alone stops at the ring. One ni-knight planting produced a black frame + 'You step back out of the tunnel — the crossing unmade' (unresolved U1: a transit may start at +1 and abort). Evidence: ni-knight and logos-prime ~/eval-ee1700/work/REPORT.md + traces; elven-path trace-F-GAME-52-5/-9/-10. The fixture stays OPEN.

### F-GAME-119 EXTENSION — the landscape leg (filed EE 1725, 2026-11-30)
Will's verdict on the shipped portrait fix (EE ~1724 as handed down; played on the installed EE 1717 build, fox.phext.io, Android phone in LANDSCAPE — his screenshot is the primary evidence): "not playable on Android"
PLAYED VERDICT: FAIL (landscape). The portrait legs stand as written above and their EE 1663 verification stands; this extension adds the landscape envelope the original verification never covered. The EE 1656–1663 presentation blocks were gated on ≤680px width + coarse pointer and were verified only at portrait viewports (390×844, 360×800); a landscape phone's CSS width (~900–980px) never engages them, so the desktop UI renders in full over the touch grid. The verification envelope was wrong, not only the CSS.
CHECK (played path, LANDSCAPE phone viewports 844×390 AND 915×412, coarse pointer): (i) ZERO INTERSECTIONS between the touch grid (joystick + verb buttons) and any HUD text or panel — realm title, objective line, EE chip, HP cluster, status/quest panel; (ii) THE DESKTOP EXTRAS CLUSTER IS NOT RENDERED ON TOUCH: the numbered hotbar row with its key labels (1·Q … 0·P), the Controls: AWEF / sound: on / extras: on / log (L) / console (`) / speedrun chips, and the menu (Esc) / board (B) / realms (M) row in its desktop labelled form do not appear — the presented controls are the touch controls; (iii) STATUS/QUEST TEXT FULLY READABLE: the status panel's quest text, score line, and carrying line are never under a touch button and never clipped by a screen edge; the objective line is never clipped by the EE chip; (iv) TOUCH PLAYABLE IN LANDSCAPE: the fox is driven by touch alone (move + a verb) and the menu is opened and exited by touch. FAIL on any leg at either viewport.
EVIDENCE OF FAILURE (Will's screenshot, EE ~1724, archived at mobile-landscape-ee1717/evidence/will-screenshot-ee1717-landscape.png, sha256 78e140bbe74a0e657cbcce071e2fd10b872d640e03039f607bb3d8255a531b02): the touch grid IS present (joystick left; jump/strike/chisel/place/flip/dial/run/lamp/vision/draw/flute/brush circles right) — but the full desktop extras cluster renders across the middle of the screen (hotbar 1–11 with key labels; menu/board/realms/Joy/dial row; Controls: AWEF, sound, extras, log, console, speedrun chips); the right status panel's quest text ("The Deep Stone waits in the Unexpected Hall…"), score and carrying lines run UNDER the touch buttons; the objective line is clipped by the EE chip ("EE 17…").
- F-GAME-119 STATUS UPDATE (EE 1725): PLAYED VERDICT FAIL (landscape) — fixture stays OPEN; the landscape leg above is now part of the fixture's bar. A repeat failure of a verified leg means the fixture was not actually run in the envelope Will plays in — recorded as a verification-envelope defect: the EE 1663 verification ran portrait only. Fix follows in this pass as a producer branch; closure still requires Will's played verdict on an installed carrying build, in landscape.

### F-GAME-119 SCOPE CORRECTION — the envelope is a viewport grid (EE 1725, 2026-11-30)
Will (EE ~1725, verbatim): "just make it playable at any reasonable resolution."
The bar is no longer phone-shaped. The landscape extension above (844×390, 915×412) is widened to a GRID, and the fixture's invariants — (i) zero intersections between the play controls and any HUD text or panel, (ii) no desktop extras cluster rendered on touch, (iii) status/quest/objective text fully readable, never under buttons, never clipped, (iv) playable by the presented input alone, menu opened and exited by that input — must hold at EVERY grid point:
- 390×844 — portrait phone (coarse pointer)
- 844×390 — landscape phone (coarse pointer)
- 915×412 — landscape phone, large (coarse pointer)
- 768×1024 — tablet portrait (coarse pointer)
- 1024×768 — tablet landscape (coarse pointer)
- 1024×640 — small window (fine pointer)
- 1280×720 — laptop (fine pointer)
- 1920×1080 — desktop (fine pointer)
On fine-pointer grid points the desktop presentation is expected and legs (ii)/(iv) read as their desktop equivalents (the desktop extras cluster is the desktop's own presentation; menu exit by click/keys; no collisions) — the invariant is PLAYABILITY, not identical layout. Absurd sizes (watch-class, sub-320px widths) are outside "reasonable" and are not chased. Short heights are a first-class constraint in this grid: landscape's real problem is height, not width — panels must shrink, scroll internally, or yield, never overlap the play controls.
- F-GAME-119 STATUS UPDATE (EE 1725): scope corrected by Will's word; the fixture's bar is now the full grid above. The EE ~1724 played verdict FAIL stands against the landscape points; the grid's remaining points are unverified until the fix's pins run at every point. Closure still requires Will's played verdict.

- F-GAME-119 PROGRESS (EE 1725–1731): FIX BUILT, merge-ready — branch ee1725-fgame119-grid @ 4f1c1b5, tree demo167 on exo head 341ed59 (EE 1728 stamp). Presentation-only delta (page3.html + test3.mjs pins + built outputs + the grid driver verify-grid-119.mjs; game3.js byte-identical). The stack block's condition is widened from width-only to (max-width: 680px), (pointer: coarse); a short-height block (≤560px) gives landscape a width-spending layout; panels answer to height (≤700px → 92dvh) at any pointer; the Menu's sticky exit row is a base rule now (it was folding out of every sub-~830px viewport, desktop included); pad key sublabels are gated off on touch. Unit 2461/0. Grid driver: all 8 points PASS on the branch (head fails at 7 of 8, per-point legs recorded in DEV-LOOP-LOG's MR entry). NON-PRODUCER VERIFICATION STILL OWED; fixture stays OPEN for the consumer ship + Will's played verdict in landscape.
- F-GAME-119 PROGRESS (EE 1731–1733): NON-PRODUCER VERIFICATION COMPLETE — a verifier who is not the producer re-ran the shipped grid driver (verify-grid-119.mjs) hub-side against demo167 (branch ee1725-fgame119-grid @ 4f1c1b5) with its own evidence set, plus a full control run against head demo166 (exo 341ed59, git-archive extraction). BRANCH: all 8 grid points PASS all 5 legs — L1 max pair intersection 0 px² over 27 measured pairs at every point; L2 #help and pad key labels display:none on every coarse point; L3 status overX 0 and the objective inside the viewport at every point; L4 drive by the point's own input 4.2–11.7 units with the menu exit on screen, hit-tested, and closing the menu at every point; L5 board overX 0 and in viewport at every point. HEAD CONTROL: 7 of 8 points FAIL (only 1920×1080 passes) — worst #topright∩#touchbtns 38,880 px² at 844×390, 36,900 px² at 915×412; the bar discriminates and the branch clears exactly what head fails. game3.js sha256 identical head/branch (b1872827…, verifier-hashed) — presentation-only delta confirmed. SPOT-CHECKS: (1) #striker — transient-only CONFIRMED: live at-rest display:none/opacity 0 at 844×390 and 915×412; its mid-encounter box (computed from live-measured CSS vs the live-measured dock, ≈145×52 px at right:16/bottom:58) does fall inside the dock rect (≈7,500 px²) but the element is pointer-events:none and its source lifecycle shows it only during a guardian encounter (sole writer setGuardianEncounter, contact-triggered, cleared on guardian death / fox death / 16-block leash, display:none 480 ms after the flag clears); a live mid-encounter frame was NOT captured (touch-look unresponsive in-harness — the wall the EE 1700 seats reported for F-61/62), named as the check's limitation. (2) 1920×1080 desktop-untouched CONFIRMED: all 23 measured HUD rects identical between the verifier's head and branch runs, 23/23, zero differing fields. Record: mobile-landscape-ee1717/VERIFICATION.md; evidence hub ~/f119-verify-ee1731/{branch,head,striker,striker-915}/. Fixture stays OPEN — closure requires the consumer ship + Will's played verdict in landscape on an installed carrying build.

### F-CW-5 — Home film: audio and text aren't aligned yet (filed EE ~1838, 2026-11-30)
Will's words (Scroll Town chat, 2026-11-30 22:22 CST, verbatim): "audio and text aren't aligned yet" — his verdict on Home V4 (home-v4.mp4, sha256 5976d596…), which had passed its programmatic karaoke check. That check verified draw timings against words.json, which descends from a whisper transcript of SUNG vocals; it never verified the timings against the song's actual audio. A check that compares a transcript against itself cannot catch transcript drift — that is the defect this fixture names.
CHECK (executable, audio-referenced): lyric word timings are verified against Home.wav itself, not against the transcript. Method: vocal-onset/energy analysis of the 16 kHz mono audio — for each sampled word, the audio onset is the nearest strong rising energy edge (positive derivative of smoothed log-RMS crossing the onset threshold) within ±1.0 s of the claimed onset. Sample: every line's first word plus a spread of mid-line words across all lines (≥60 words). PASS bar: per-line median absolute residual ≤ 0.20 s AND ≥90% of sampled words within 0.35 s of an audio onset edge. Justification: the beat is 0.6327 s (94.83 BPM); 0.20 s is under a third of a beat — inside the window where a karaoke reader perceives word and voice as simultaneous — and 0.35 s keeps the worst case under the one-beat draw lead (0.6327 s) the karaoke design depends on, so a corrected word still finishes drawing before it is sung. FAIL if either leg fails. The drift table (per-line offsets, before/after) is recorded in FILM-RECORD.md's v5 section.
- F-CW-5 STATUS (EE ~1838): OPEN — inscribed before any fix, per the fixture-first rule. Closure requires the audio-referenced check above to pass on the shipped V5 film AND Will's own verdict on that film; his report above stands as the failing evidence against V4.
- F-CW-5 PROGRESS (EE ~1845, 2026-11-30): machine leg run against Home.wav with TWO instruments, because the inscribed instrument (broadband log-RMS edges) and a vocal-band spectral-flux instrument bound the truth from opposite sides. BROADBAND (dense edges, 977): whisper timings pass everywhere — per-line median |residual| max 0.075 s. FLUX (345 syllable-attack edges, precise where it fires): BEFORE — 85.4% of sampled words within 0.35 s (leg 2 FAIL), per-line medians failing on 9/29 sampled lines, worst L25 at 0.92. The gross defects are segment-boundary line starts: lines whose claimed start is a round transcript-segment boundary sit 0.83–1.49 s EARLY against the audio (L17 +0.83, L18 +0.84, L25 +0.92, L27 +1.49 — flux cluster-start and broadband phrase-anchor agree within 0.25 s on every re-anchored line). CORRECTION (V5 timing source, words_v5.json): 14 lines re-anchored to the two-instrument-agreed audio onsets, whisper's relative within-line timing preserved, spans scaled only where a shift crowded the next line. AFTER (flux): 90.2% within 0.35 s (leg 2 PASS); per-line medians pass 23/29 — the 6 remaining (L0, L5, L6, L7, L8, L23) are flux blind spots (no/few syllable attacks cross threshold under the accompaniment; e.g. zero flux edges exist in L0's 9.6–12.5 s span) and every one passes under broadband at median ≤0.05 s. Machine leg: PASS WITH COVERAGE NOTE as recorded here. Fixture stays OPEN — closure still requires Will's verdict on the shipped V5 film. Full drift table: FILM-RECORD.md v5 section.
