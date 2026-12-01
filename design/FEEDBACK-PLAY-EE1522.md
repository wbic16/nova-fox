# EE 1522 playtest feedback — Will, 2026-11-29 10:24 CST (received EE 1530)

Played on the EE 1522 ship (THE REACH, demo98, stamp bd6e447), installed by
Will into the webroot during the EE 1528–1529 consumer window (DEV-LOOP-LOG,
EE 1528–1529 entry: webroot read the EE 1522 staged hashes by 10:20 CST).
Recorded EE 1530. Requirements window OPEN on receipt — items are recorded
and fixtured this pass; no fix is dispatched while the window is open.

Verbatim items, with per-item context and fixture mapping:

1. "Joy should pulse when she talks - an emergent property of the voice stream"
   → F-GAME-67. Joy's voice is the recorded narration (game3.js narration,
   NARRATION_AUDIO beats, Voice 1); the narration state already exposes
   speakingId/queue (the music duck keys off it, game3.js:903-905). No pulse
   coupling exists on Joy's mesh today — stepJoy stations her (F-GAME-62's
   front-quarter anchor) and her core ring rotates (game3.js:5415), nothing
   is driven by the voice stream.

2. "use the Penny v1 font"
   → F-GAME-68. Current state (demo99 tree): no custom font is embedded —
   body text is ui-sans-serif/system-ui (page3.html:19) and display text is
   Georgia serif (page3.html, passim).

3. "small sword should damage monsters more"
   → F-GAME-69. Baseline pinned from the code: the Small Sword deals
   1 damage per landed strike — applyStrikeHit (game3.js:6478) applies
   strikeMonster `landed` times and strikeMonster does m.hp-- per
   application (world.js:2442ff); the sword's landed count is 1, identical
   to the bare paw (world.js:2372 comment: the flicker's hp 2 is
   "sword/paw x2, Star Lance dmg x1" — the Star Lance's landed count is 2).

4. "galaxies should move at singularity rates"
   → F-GAME-70. What "galaxies" are in the render: the subspace star view —
   SKY_GALAXIES, authored structures in subspace, projected per realm by
   galaxyView (world.js:4800) into point clusters + glow discs (game3.js:
   3981ff; EE 1286: stars render from a view of subspace). Current motion:
   none — the projection is recomputed on realm change only (game3.js:
   4116); within a realm the galaxies are static.

5. "\"broken through - for good\" only show this effect twice per game session"
   → F-GAME-71. The effect today: the shaping (form/brush) strike's
   damagePopup at game3.js:6754 — `broken through ×${broke} — for good`
   (broke > 1) or "broken through — for good" (broke = 1) — fires on EVERY
   shaping strike that breaks at least one block (broke >= 1). There is no
   counter and no cap anywhere; in a digging-heavy session it fires every
   few seconds. (The single-block chisel path at game3.js:6442 shows the
   different text "shaping strike — broken through"; the "already broken
   through" refusals at 6434/6723 are separate copy.)

6. "Joy should subtly guide the user toward the waypoint"
   → F-GAME-72. Today the waypoint is the Hall beacon + HUD diamond
   (stepWaypoint, game3.js:5368; beacon over the Hall shaft while the quest
   is unfinished). Joy has no waypoint coupling — her station is the fox's
   front quarter (F-GAME-62), indifferent to where the waypoint lies.

7. "https://fox.phext.io/wiki/feedback?from=game&ee=1522 is down"
   → F-GAME-73. RECON A below: the page 404s from both the hub and the
   public path; the whole /wiki/ tree is absent from the served root.

8. "homecoming book should be visual"
   → F-GAME-74. Current state: renderCollectBook (game3.js ~2990) renders
   the book as TEXT lines (collectBookLines — a name once met, a realm hint
   before) appended as plain divs into #collect-book-body (page3.html:
   1185). No portraits, no images — though the portrait set for the cast
   exists in the game (EE ~1354 roster).

9. "Save Game text - verified the output is legible though!! +1"
   → PLAYED-PATH PASS verdict on the EE 1361 batch item
   ("Save the world to .phext" -> "Save Game"). Recorded as a verdict, not
   a defect: on the EE 1522 build Will saved and verified the Save Game
   output is legible. Registry note: that EE 1361 item was never assigned
   its own F-GAME fixture number (the batch's fixtures are F-GAME-40..44);
   the PASS is annotated against the item in ACCEPTANCE-FIXTURES.md under
   this batch — the gap is named there, not smoothed.

10. "Video settings should have all sorts of parameter tuning, for science"
    → F-GAME-75. Current surface: the Esc Video settings panel
    (page3.html:1163) carries exactly two cycling controls — render scale
    (RENDER_SCALES) and view distance (VIEW_DISTANCES) (game3.js:
    10457-10463, 10952-10963).

11. "digging still serves no purpose"
    → REPEAT of the EE 1361 batch item ("what is the purpose of digging?").
    Still purposeless in play at EE 1522. The in-game shelf text already
    claims a purpose (page3.html:964: "Digging has a point now: what the
    chisel breaks, you carry. Place a carried block and it stands in the
    world for every fox, for good... the world buys back what you cannot
    use") — the played experience does not bear the claim out. Annotated
    against the EE 1361 item in ACCEPTANCE-FIXTURES.md (the item was never
    assigned its own fixture number; not duplicated here).

12. "SSO login didn't do anything"
    → RECON B below. The game's SSO path is intact up to the handoff; the
    handoff's far end bounces to the Phext Edit shell and no token ever
    returns.

## RECON A — the feedback page (EE 1530, read-only)

The game's side is correct in form: the Esc menu's feedback door
(game3.js:11009, menu-feedback at 11053) opens
window.open(feedbackUrl(SHIP_EE), "_blank") where feedbackUrl
(feedback.js:19-20) builds WIKI_FEEDBACK_URL + "?from=game&ee=" + shipEe,
WIKI_FEEDBACK_URL = "https://fox.phext.io/wiki/feedback" (feedback.js:14).
feedback.js's own header names the risk: the wiki's home "is Will's call
and not yet named: the URL below is a working default... UNCONFIRMED
default (W-2 MR)".

Live evidence (EE 1530):
- From the hub (aletheia-core, curl): the exact URL returns HTTP 404 with
  nginx's stock 404 body (146 bytes). /wiki/, /wiki, /wiki/index.html,
  /wiki/feedback, /wiki/feedback/, /wiki/feedback.html, /wiki/book/feedback
  and /feedback ALL return 404. The game root https://fox.phext.io/
  returns 200.
- From the public path (this VM's page fetch): the same URL returns
  HTTP 404.
- On awsbox (read-only, via the hub route): the served root for
  fox.phext.io is /sites/web/fox.phext.io (per ~/fox-phext-launch/nginx/
  fox.phext.io.site) and it contains ONLY the game — assets/, index.html,
  nova-fox-full.html. There is no wiki/ directory. The nginx site config
  contains no wiki location at all, and install.sh has no wiki handling.
- Timing: DEV-LOOP-LOG (EE 1528–1529) records the webroot's contents
  changing during Will's install of the EE 1522 build (10:13–10:20 CST)
  to exactly the staged game slot's hashes — the install installs the
  game slot only.

Verdict: the failure is at the serving layer — the wiki tree is absent
from the fox.phext.io served root and no route serves it. It is not the
game's link (the door fires with the right URL form), not DNS, and not
the service being down (nginx answers; the game serves 200). Whether the
wiki files were displaced by the EE 1522 install or never restored into
this root after an earlier move is NOT established by this recon — what
is established is that nothing under /wiki/ is served today, so the
door's unconfirmed default URL lands on a 404.

## RECON B — SSO login "didn't do anything" (EE 1530, read-only)

The surfaces: three buttons drive the same loginUrl() — the load-time
auth prompt's "sign in with phext.tech (SSO)" (btn-auth-sso,
page3.html:756; handler game3.js:11515), "log in to save your game"
(btn-login-save, game3.js:11517-11520), and the idea door's sign-in
(btn-idea-login, game3.js:9687-9690). The auth prompt is the surface a
player meets first (maybeShowAuthPrompt, game3.js:12038 — shown at
splash state only, when no token and no key stand). All three do exactly
one thing: location.href = loginUrl().

The path: loginUrl() (game3.js:2245-2246) returns ssoLoginUrl(BACKEND.base)
= "https://phext.tech/api/game-login?back=" +
encodeURIComponent("https://fox.phext.io/") (economy.js:889-892). The
design (game3.js:2224ff): the gateway there asks phext-edit's
/api/session who is signed in and, if somebody is, returns to the game
with a signed token in the URL fragment (#np_token=...), which
takeLoginToken (game3.js:2233) stores.

Live evidence (EE 1530, from the hub): GET
https://phext.tech/api/game-login?back=https%3A%2F%2Ffox.phext.io%2F
answers 302 to https://phext.tech/?next=%2Fapi%2Fgame-login%3Fback%3D...
— with no live phext.tech session, the player is bounced to the
phext.tech root, which serves the Phext Edit app shell (fetched body:
the "Phext Edit" editor page). No sign-in prompt naming the game, no
return to the game, no token fragment. A player who then returns to the
game by hand finds nothing changed — no token stored, no state moved.
That is the no-op as played: the click DID navigate, and the far end of
the handoff swallowed it.

The game's side of the path (button → URL construction → token intake)
is intact in the current tree, and no recent ship changed it: the URL
construction is the long-standing one (economy.js's comment: "exactly as
game3.js loginUrl() has always built it"), and the EE 1522 lineage's
deltas (demo98 REACH, demo99 PALE footprints in DEV-LOOP-LOG) touch none
of it.

What remains unverified, stated precisely: (1) the signed-in leg —
whether a player WITH an active phext.tech/Phext Edit session receives
the token return as designed — cannot be exercised without Will's own
session; (2) which of the three buttons Will clicked (all three share
the one path, so the verdict is the same either way).

## Disposition

All twelve items recorded verbatim above; fixtures F-GAME-67..75
inscribed in ACCEPTANCE-FIXTURES.md; the Save Game PASS and the digging
repeat annotated against their EE 1361 items in the same registry
section. CLAIMED-BY-CHAT in DEV-LOOP-LOG. No fix dispatched — the
requirements window is open.

---

## Addendum (EE 1531) — boss verdict and the storyline question

Will, playing the EE 1522 build (received EE 1531), verbatim:

- "the boss fight in 1522 was decent, although the boss didn't path well"

And his questions, verbatim:

- "give me a run-down of the storyline for nova fox"
- "once I collect the first piece of nova heart, what am I supposed to do next?"

Disposition: the boss verdict is annotated against F-GAME-61
(first played evidence on the tuned guardian — "decent"; the
fixture's full bar stays Will's call). The pathing complaint is
inscribed as a new fixture, F-GAME-76 (guardian pathing under
the accel model). The storyline run-down and the post-first-piece
trace are compiled from the record and the shipped tree in
~/workspace/nova-fox-restructure/storyline-ee1531/.
