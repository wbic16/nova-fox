# S-3 Producer Report — Copy Pass (build 42 sell-ready set)

Item S-3 (Will, EE 1099), scope corrected EE 1100 by the marker
audit of demo41/demo42. Producer under the producer/consumer
model: this report + the merge request in DEV-LOOP-LOG.md are
the deliverables. Not a ship: no NF_SHIP_EE stamp, nothing
staged, webroot/Gumroad untouched.

- Area: nf-env `s3copy` (CDP port 9421) on aletheia-core.
- Seed / base: exo `11d19cd173e9f2c0f7718a37778f955b0da9062b`
  (P-2's tree, builds/demo46). Stack position: last
  (P-1 → P-2 → P-3 → P-4 → P-5 → S-1 → S-2 → S-3).
- Landing: tree `builds/demo47`, commit
  `38235657e596c9f6f1d22f8067eb40b28bbdf086` on exo (pushed from
  the hub, fetch-first, never forced, ls-remote verified).
- **Outcome: documentation-only merge request.** Items 1–2 were
  verified already correct and closed on evidence; item 3 was
  verified not-a-placeholder and left as written; the item 4
  sweep found nothing. The sole change is the speedrun v1
  ratification record in PLAN.md. (Process note: an earlier
  draft of this item rewrote the item 1–3 strings inside the
  producer area; the EE 1100 correction superseded that scope,
  and the area files were restored from the repo blobs at the
  seed commit and hash-verified byte-identical before landing.
  Nothing rewritten was ever committed or pushed.)

## Item 1 — Chisel Degree shop text: VERIFIED CORRECT, closed

Audit finding confirmed against the code (economy.js
LADDER_RUNGS, demo46 tree):

- `chisel-first-degree` (economy.js:489): "Shape a block down
  one degree before it breaks — the first step of the chisel
  degrees."
- `chisel-second-degree` (economy.js:520): "Shape a block down
  a second, finer degree before it breaks."
- `chisel-fine-degree` (economy.js:534): "The finest chisel
  degree: shape a block down to its last degree before it
  breaks."

The copy is degree-based throughout. The phrase "three
strokes" / "three-stroke" exists in NO game file — grepped
across every hand-written source in the tree (economy.js,
game3.js, world.js, page3.html, banter.js, ideas.js, forms.js,
scheme.js, speedrun.js): zero hits. (The retired mechanic
survives only as narration inside code comments — e.g.
world.js's "the third stroke breaks it" — never in a
player-facing string.) The demo31 flag ("shop text describes
the old three-stroke degrees", FEEDBACK-1023-REPORT) was cured
by a later build without the flag being closed; it is closed
here, on this evidence. No rewrite made.

## Item 2 — Gravity refusal toast: VERIFIED CORRECT, closed

- The one live refusal (game3.js `flipGravityHere`, gated by
  `gravityShiftAllowed` — one shift per player, per realm, per
  day) shows finished copy at game3.js:5018:
  "This realm's gravity has already been shifted today — one
  shift per realm per day."
  It says plainly what happened and why. Not a placeholder;
  not rewritten.
- Second variant (would-break-playability): DOES NOT EXIST in
  the code — this is the variant the corrected brief asked me
  to write only if found as placeholder, and it was not found
  at all. world.js `flipGravity` always flips and returns the
  new direction; the once-a-day gate is the only refusal in
  the gravity path (grep for refusal branches across
  game3.js/world.js confirms no other). Inversion playability
  is held by construction (IP-1: standFeetY/surfaceStandY +
  vault generation), not by a refusal — so there is no
  placeholder variant to write, and none was planted.
- Noted for the record: the comment at game3.js:5014 still
  calls the toast "a placeholder line … flagged for Will's
  wording" — a stale flag in a code comment. The string itself
  is finished; the comment is not player-facing and was left
  untouched under the scope correction. A future code-comment
  pass can strike it.

## Item 3 — New Game confirm: NOT placeholder, left as written

page3.html, `#menu-confirm-text` (static; no JS override):

"Start a new game? This erases your record, your purse, and
every mark still waiting on this machine, and the world starts
over. Your sign-in, key bindings, and settings stay."

Checked against the code (game3.js `startNewGame` /
NEW_GAME_KEYS): the reset clears the save-model keys — guide,
name, standings, introduced realms, the outbox/mark queues,
the posted standing, the economy — and reloads; the sign-in,
control prefs, key bindings, and settings are exactly what
stays. The text is complete, specific, finished prose — not a
placeholder string — so under the correction's gate ("write it
only if placeholder") it was NOT rewritten.

Flagged for Will's word (not silently fixed): the sentence
"the world starts over" speaks only of this machine's run. It
does not say that what is already written to the shared chart
— carved geometry, gravity, tunnels; subspace is the record
of truth — persists for the returning player and everyone
else. If Will wants that stated, the brief's framing (local
run resets, shared world persists) is the copy to write; it
awaits his word because the string was not a placeholder.

## Item 4 — Placeholder sweep: clean

Swept the tree's hand-written sources (economy.js, game3.js,
world.js, page3.html, banter.js, ideas.js, forms.js, scheme.js,
speedrun.js) for lorem / FIXME / xxx / TBD / "coming soon" /
"not yet implemented" / "under construction" / TODO /
placeholder strings:

- No literal placeholder strings in player-facing text.
  (Grep hits on "lorem" were false positives inside the
  identifier `exploreMoved0` — the guide's exploration clock.)
- No TODO comments in hand-written sources.
- The six `placeholder="…"` attributes in page3.html are
  genuine input hints with finished copy (unlock key, hand-off
  name/amount, console, idea-door title/body) — reviewed, not
  placeholder copy.
- Vendored three.js TODO comments exist only inside the built
  artifacts (index.html / lite.html) — library internals,
  never player-facing, regenerated from assets at build.
  Not edited.

## Documentation act — speedrun v1 ratification (EE 1100)

Recorded in the tree's design doc, builds/demo47/PLAN.md (new
closing section, "Speedrun — v1 definition RATIFIED (EE 1100)"):

Penelope's judgement under Will's EE 1088 grant (reversible by
Will's word): the single run definition built in speedrun.js
(demo16) — which stood "stated for Will's ratification" in that
module's header — is ratified as the v1 definition:

- RUN_KIND "nova-fox-run", RUN_VERSION 1.
- Start: armed at Arrival in Nova Prime, clean state; clock
  starts on the player's first movement after arming
  (RUN_START_RULE).
- Finish: standing at the Deep Stone (the Nova Heart) in the
  barrow — the checkQuest near-box (RUN_FINISH_RULE);
  BEAT-quest is the finish beat when it fires.
- Splits: BEAT-cross-ashfall "Ashfall Haven" · BEAT-barrow
  "The Barrow Hall" · BEAT-guardian-kill "The Shadow Falls".
- Verification re-walks the recording and reproduces the
  finish time; it is not an anti-cheat proof.
- Any second category or rule change is a v2 definition, made
  deliberately — never by drift.

## Gates

- Unit: **606 passed / 0 failed** (stack baseline), nf-unit.sh
  s3copy builds/demo46, hub-side.
- Pins/probes: no test or probe pins any audited string (grep
  across test3.mjs, cdp_test3.mjs, probe-*.mjs, menu_e2e.mjs,
  lite_e2e.mjs), and no string changed — no pin updates, no
  spot probe required.
- Lite: 1,733,613 B — byte-identical to the seed (doc-only
  change), under the 1.9 MB cap.

## Delta footprint

- builds/demo47/PLAN.md — the only file differing from
  builds/demo46 (diff -rq verified). All built artifacts
  (index.html, lite.html, _built_module3.mjs) byte-identical
  to demo46.
