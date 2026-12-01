# F-GAME-98 diagnosis — the license-key dialog (EE 1626)

Will (EE ~1665, verbatim): "license keys for nova fox can't be entered -
as soon as I click on the dialog box, it disappears - the box also still
isn't centered"

Fixture: F-GAME-98 (ACCEPTANCE-FIXTURES.md, inscribed EE 1624, before
this diagnosis). Surface diagnosed: the Board (B) — its "Your purse"
section holds the game's only license-key field, `#eco-key`
(page3.html:930, builds/demo135), submitted by `#btn-redeem` through
`redeemKeyFromField()` (game3.js:10064) to the gift-key ledger path or
Gumroad's license verify (economy.js). Build diagnosed: demo135,
NF_SHIP_EE:1621, the current exo head (4cb8b3a). Method: source read of
the dialog's full code path + three headless-Chromium CDP replays of
the built page (hub, ~/diag-fgame98/diag.mjs, diag2.mjs, diag3.mjs;
screenshots v3-*.png in this folder). The older engine/integration
tree (stamp EE 1046) was replayed first and does NOT carry the bug in
this form — the live source is the demo tree line, demo135.

## Mechanism 1 — the disappearance: the game's verb keys fire while typing in the field (REPLAY-PROVEN)

game3.js's main keydown handler (demo135 line 12104) opens with a
typing guard that covers exactly two fields:

    // Typing in the telling door's fields is typing: no game verb
    // fires from inside them …
    if (e.target && (e.target.id === "idea-title" || e.target.id === "idea-body")) { … return; }

`#eco-key` — and every other text field in the game (`#hand-name`,
`#hand-amt`, `#form-text`, `#sr-url`, the console input) — is NOT
covered. The handler routes the keystroke onward to the game's verbs,
including:

- `if (e.code === BIND.board) { toggleBoard(); return; }` — the board
  binding (KeyB by default) CLOSES the dialog mid-entry. The fallback
  switch below it has `case "KeyB": toggleBoard();` as well.
- `if (e.code === "KeyI") { toggleIdeas(); return; }` — the telling
  door's panel opens over the board.
- `if (e.code === BIND.realms) { toggleRealms(); return; }` (and
  `case "KeyM": toggleRealms();`) — the realms panel opens over it.
- Further verbs fire silently alongside the typing: BIND.strike
  (KeyF), chisel (KeyC/KeyX), lamp (KeyV), flight, dash, notes on
  every letter key. The Space/arrow/Tab preventDefault at the
  handler's head also lands before any field check.

Replay (diag3.mjs, demo135, 1280×800): board open, field scrolled
into view and clicked, then a realistic Gumroad-shaped key typed one
real key event at a time, state sampled after every character:

    typing "K7B2-M4IP-9QXZ" char by char:
      after 'K': board=block … value=""
      after '7': board=block … value=""
      after 'B': board=none …
      ^^ BOARD GONE at char 'B'

A Gumroad license key is random alphanumeric; over a full key the
chance of meeting no B, I, or M is negligible — the dialog dies a few
characters into almost any real key. A gift key (NFG-…) survives
typing (its letters only fire harmless verbs — F strikes, G sounds a
note), and the redeem click then answers through the real gateway
door: the same replay's submit returned eco-note "Gumroad doesn't
know that key for Nova Fox — check it for typos, straight from your
receipt." for a fall-through key, i.e. the submit path itself is
sound; entry is what is broken. This is the EE 1361 batch's click-
handling family (menu/door clicks vs combat clicks) in its keyboard
form: the game cannot tell typing from playing.

## Mechanism 2 — from pointer-locked play, the mouse cannot reach the field at all (REPLAY-PROVEN)

`toggleBoard` (game3.js:10218) only flips the panel's display. Its
sibling `toggleIdeas` (game3.js, demo135 ~line 10282) also calls
`document.exitPointerLock()` when showing — the board never got that
line. So the played path is: pointer locked → B → the board opens
under the lock → the player's click is retargeted by the browser to
the locked canvas, where the document mousedown handler
(game3.js:11911) reads it as a world click (strike/chisel) → the
player presses Esc to free the cursor → the pointerlockchange
handler (game3.js:11862, the EE 995 rule) opens the Esc menu
(z-index 11) OVER the board (z-index 9) → the menu's back-to-the-
world row calls lockPointer() again. Replay diag2.mjs path C
confirms each step: board open under lock, click at the field's
coordinates lands on CANVAS, unlock raises menu=block over the
still-open board. The only mouse route to the field is opening the
board while already unlocked (the HUD "board (B)" button or the
purse, before the first canvas click locks the pointer).

## The centering half — measured

The panel box itself is viewport-centered in the current build, and
has been since before EE 1603: CSS (page3.html:449-462, identical in
demo126/demo131/demo135) — `left: 50%; top: 50%; transform:
translate(-50%, -50%)`, sized by the A2-LOAD block at 72vw × 76vh.
Replay measurement of the rendered box: offset dx=0, dy=0 at
1280×800 (box 921.6×608) and dx=0, dy=0 at 1920×1080
(1382.4×820.8). No CSS rule moves it off center.

What is NOT centered — or visible — is the license entry inside it.
The board's content is 10,653 px tall in a 606 px panel
(scrollHeight vs clientHeight, 1280×800); the panel opens at its
top (the leaderboard), and `#eco-key` stands 1,003 px below the
panel's top edge — the player must scroll ~1,000 px inside the
panel to reach the purse section at all (six full wheel scrolls
overshoot it). The dialog a player meets is a tall leaderboard with
the key field nowhere on it: the EE 1361 "centered login menu" ask
was answered for the menu family's box geometry, but the license
dialog's working part was never placed where the dialog opens.
That is the honest content of "the box also still isn't centered"
against the measurements: box centered, purpose buried.

## Ruled out, with evidence

- Backdrop / click-outside dismiss: none exists for the board — no
  listener hides it on any click (full listener sweep of game3.js;
  replay clicks on the panel body leave it open).
- A blur/close handler on the dialog container: none — the only
  writers of the board's display are toggleBoard's call sites
  (BIND.board keydown, the fallback KeyB case, #btn-board, #purse).
- The document mousedown handler dismissing on the input's own
  click: it acts only when `e.target === renderer.domElement`.
- The submit path: works end to end once a key is in the field
  (gateway answer replayed, above).

## Fix shape (Step 3, producer branch)

1. Generalize the keydown typing guard: a keystroke whose target is
  a text-entry field (INPUT of a text-like type, TEXTAREA, SELECT,
  contentEditable) is typing, full stop — Escape blurs, everything
  else returns before any verb routes. The idea-fields special case
  is subsumed.
2. toggleBoard releases pointer lock when it shows the board (the
  toggleIdeas precedent), so the mouse can work the panel from play.
3. The purse — whose own title is "click for the board" and whose
  section holds the key field — opens the board scrolled to the key
  field, with the field focused. Board opens otherwise stay at the
  top, deterministically (scrollTop reset on show).

## Fix + verification addendum (EE 1627, appended after the build)

Built as producer branch `ee1626-fgame98-key-dialog`, tree
**demo140** (copied from demo135; first committed as demo136 and
renamed — the dev loop's F-GAME-93 rebase producer claimed demo136
concurrently; rename commit only, delta unchanged, unit re-run in
demo140). Commits: bffccef (fix) + a221824 (rename), pushed, never
forced. exo untouched; no stamp (NF_SHIP_EE:1621 inherited exactly
1×); no staging.

The fix, exactly the shape above: (1) `isTypingTarget(t)` helper +
the main keydown handler's guard generalized — the keystroke check
now precedes the Space/arrow preventDefault and every verb route,
Escape blurs; the idea-fields special case is subsumed (its fields
are text inputs, covered by the general rule). (2) `toggleBoard`
resets scrollTop and calls `document.exitPointerLock()` on show.
(3) The pointerlockchange unlock-to-menu rule gains one term — it
stands down while the board is open, so the board's own unlock is
not answered with the Esc menu. (4) The purse click calls
`toggleBoard(true)`, then scrolls `#eco-key` into view (block:
"center") and focuses it.

Unit: demo135 baseline re-run hub-side 2205/0; demo140 **2214
passed, 0 failed** (2205 + 9 new F-GAME-98 source pins; one pin's
slice anchor was corrected mid-run — it had ended the toggleBoard
slice at an earlier same-named comment header; the fix's code was
never the failing term).

Played-path verification (headless Chromium, CDP, on the built
demo140/index.html; hub scripts ~/diag-fgame98/verify.mjs +
verify-ideas.mjs; screenshots verify-key-typed.png and
verify-purse-path.png in this folder): **22/22 checks green** —
pointer locked in play → B opens the board → the board itself
freed the pointer → no Esc menu answered → box center == viewport
center at 1280×800 and 1920×1080 (|dx|,|dy| < 1 px) → click INTO
the field leaves the dialog open and focused → the full string
"K7B2-M4IP-9QXZ" types in, sampled per character, dialog never
dies, field holds the whole key → redeem click answers through the
gateway ("Gumroad doesn't know that key for Nova Fox — check it
for typos, straight from your receipt." — the real verify door,
reached end to end) → purse click opens the board with the field
in view and focused, B/I/M type in safely → regressions: typing
"i" inside the key field types it (no door), Escape in a field
blurs without opening the menu, I from play still opens the
telling door, the idea title takes "bib" whole.

Sibling observation (named, NOT fixed — outside this fixture):
`toggleIdeas` also exits pointer lock on show, and the
pointerlockchange rule's new stand-down term covers only the
board; opening the telling door from pointer-locked play can
still draw the Esc menu over it. Same one-term shape when a
fixture calls for it.

Interplay flags for the consumer (also in the DEV-LOOP-LOG MR):
this delta is demo135-based, NOT stacked on the F-GAME-93/94/96
rebase stack (demo136/137/139). game3.js hunks sit in input/panel
code, disjoint from F-GAME-93 (aggro readout), F-GAME-94 (HP-bar
rendering), F-GAME-96 (no game3 delta), the pending F-GAME-97
rebase (mesh/stance region), portal Slice 1 (arrival lines), and
Coordinator B's music.js extraction (game3.js:619–664 + build3.py,
both untouched here). test3.mjs: the F-GAME-98 pin block inserts at
the same EOF summary anchor the stack's PRESENCE/F93/F94 blocks
use — expect the consumer's three-way merge to meet there; the
block is self-contained and order-independent. Coordinator C's
dual-loader surface (build3.py --lite) is untouched; the tree was
built with --lite and its outputs regenerate at the window.

---

## FOLLOW-UP (EE 1631–1632) — Will's correction: the click itself dismisses

Will (EE ~1632, verbatim): "I can't even start typing - as soon as
I click on the dialog, it dismisses." The EE 1626/1627 diagnosis
above proved real board defects and fixed them, but it did not
reproduce this symptom. Extended, not defended:

### His build

Read back from the awsbox webroot via the hub (EE 1631):
**NF_SHIP_EE:1621** — demo135, index.html (Lite loader, 10,878 B)
+ nova-fox-full.html (6,500,288 B), installed Nov 30 03:47 UTC =
21:47 CST, ten minutes before his correction. Not an old build —
but the **Lite-loader served form** (the loader fetches
assets/1621/nova-fox.phext.gz and assembles the page) is the entry
surface no earlier replay had exercised as his.

### The dialog on his path is a different dialog

The first dialog a player with a key meets is the splash's
sign-in card **#authprompt** ("sign in to Nova Fox", field
**#auth-code** — "a Gumroad license key, or a gift key (NFG-…)",
#btn-auth-code, #btn-auth-dismiss, #btn-auth-sso) — not the
board's #eco-key. The EE 1626 diagnosis missed it because it
asserted #eco-key was the game's only license-key field (wrong:
#auth-code is the load-time login-code field) and every replay
began by clicking Begin — the very act that destroys this card.
The board mechanisms proved earlier stand as real defects, fixed
on the branch in EE 1627; they are not this symptom.

### Mechanisms (replayed, headless Chromium, EE 1631; re-run EE 1632)

Identical results on LIVE https://fox.phext.io/ (his EE 1621
build, Lite form) and on the demo135 monolith — logs
replay-auth-LIVE.log / replay-auth-MONO135.log in this folder
(script replay-auth.mjs):

- **A — click INTO #auth-code**: elementFromPoint proves the
  field itself was hit; after the click, authprompt "none",
  splash "none", focus back on BODY, value empty. Mechanism: the
  document mousedown handler's splash branch calls
  dismissSplash() on ANY mousedown regardless of target, and
  dismissSplash() calls dismissAuthPrompt(). The dismissal fires
  on mousedown, before the click can focus the field.
- **B — click the card's body/title**: elementFromPoint = the
  splash (the card container is pointer-events:none, controls
  auto — the F-GAME-5-era through-click discipline) → the press
  lands on the splash → both dismiss.
- **C — field focused, one character typed**: both gone, value
  empty (the main keydown handler: `if (state.splash)
  dismissSplash();` — any key steps the splash aside).
- **D — click #btn-auth-code (submit)**: both gone, #auth-note
  empty — the submit never runs.
- **Centering**: the card measured at (14,14), 430×283, center
  offset **dx=−411, dy=−244** at 1280×800 — docked top-left by
  inline style (the A2-SKYSSO placement). "Still isn't centered"
  is literally true of this card. (The EE 1626 board-panel
  centering measurement stands; it is a different surface.)

### Fixture addendum

Appended to F-GAME-98 (ACCEPTANCE-FIXTURES.md, EE 1631,
append-only): Will's verbatim correction + legs (4)–(9) — the
card presents on load; a click into its field leaves it open and
focused; body and submit clicks leave it open and the submit's
answer lands in the card's note; a full key including B/I/M types
whole; the card renders viewport-centered on both axes; a click
OUTSIDE the card still dismisses splash and card together (the
splash's designed behaviour, kept). Board legs (1)–(3) stand.
The bar remains Will's played verdict on a carrying build.

### Fix (branch ee1626-fgame98-key-dialog, commit cb71d15, EE 1632)

demo140, atop a221824; footprint builds/demo140/{game3.js,
page3.html, test3.mjs} + regenerated outputs:

1. The mousedown splash branch returns without dismissing when
   the press target is inside #authprompt.
2. The keydown splash dismissal is guarded the same way (the
   field itself already returned at the EE 1627 typing guard;
   this covers the card's buttons and any card-focused element).
3. "#authprompt" added to TOUCH_UI (the touch path's exemption).
4. The card renders viewport-centered (left:50%, top:50%,
   transform:translate(-50%,-50%)) and is a real surface while up
   (container pointer-events:auto). While the card is up it is
   the splash's foreground (z-60); its own "play free — dismiss"
   button steps it aside and uncovers Begin — the A2-SKYSSO
   overlap concern is answered by that modal reading, and leg G
   below proves no deadlock. The card is display:none outside
   the splash, so in play it intercepts nothing.
5. Pins: two F-GAME-5 placement pins and the pointer-events pins
   re-pinned under F-GAME-98 by name; six new F-GAME-98 addendum
   pins; four further pins re-pinned to the guarded dismissal
   line's new shape (touch class string, A2 fall-through,
   F-GROK-11 ordering — intents preserved). Patch scripts:
   patch-auth.py, patch-auth2.py in this folder.

**Unit: 2220 passed / 0 failed** (demo140 baseline 2214 + 6).

### Fixed-tree replay of his path (Lite form, headless Chromium)

replay-auth-fixed.mjs → replay-auth-LITE140-fixed.log:

- Card presented at (425,227), 430×346 — **dx=0, dy=0**.
- A: click INTO the field → hit chain auth-code<…<authprompt;
  card and splash stay; active element = auth-code.
- E: "NFG-BIM-0000" typed char by char → value complete, card
  and splash stay, focus stays.
- F: submit click → card stays; the note answers ("the gateway
  didn't answer — the code is kept where the gift door keeps it,
  and the game is whole meanwhile. You can play free." — the
  game's own no-answer path from the loopback origin; the submit
  executed and its answer landed in the note).
- G: the card's own dismiss → card gone, splash remains; Begin
  click → splash gone. No deadlock from the centered overlap.
- H: fresh boot, click outside the card → splash hit; both
  dismiss (designed behaviour kept).

Board regression (verify.mjs): **19 passed / 0 failed**
(verify-demo140-after2.log). Two harness repairs are recorded
with it: (i) the script's tree path still named demo136, renamed
away — the first post-fix run crashed on the missing page, a
harness defect, not a product one; (ii) its telling-door leg
sent KeyI while #eco-key held focus, where "i" is text by this
fixture's own typing-guard rule — probe-door.mjs proves the
identical behaviour on the pristine branch tip (a221824) and the
fixed tree (probe-door-pristine.log / probe-door-fixed.log): the
player's path (Escape blurs the field, then I) opens the door on
both. The leg now walks that path.

### Ship state

No shipped build carries F-GAME-98: the EE 1630 consumer window
shipped F-GAME-93/94/96/97 + music.js only (DEV-LOOP-LOG EE
1628–1630). The fix (board EE 1627 + card EE 1632) exists only on
branch ee1626-fgame98-key-dialog, MR pending a consumer window.
Will's symptom on his installed EE 1621 build is fully
consistent with the fix never having shipped. The fixture
closes only on Will's played verdict on a carrying build.
