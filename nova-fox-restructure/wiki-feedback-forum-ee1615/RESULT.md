# Nova Fox wiki feedback forum — EE 1616–1618 (fixture F-WIKI-8)

Built, deployed, and verified live per DESIGN.md (EE 1616).
Status: **BUILT + DEPLOYED** (EE 1618). F-WIKI-8 closes only on
Will's played verdict on the live page — not marked PASS here.

## What shipped

Moderation choice (a) from the design: posts appear immediately.
Both submit lanes write the forum format (`PUBLIC` / `votes: 0` /
fox name / blank / note). The Feedback page projects ONLY
first-line-`PUBLIC` scrolls from the feedback book at render
time, newest first, each with note text, "— <fox name>", "▲ N",
and an Upvote button or "You voted for this one".
`POST /wiki/feedback/upvote` counts one vote per visitor per
post via the `nf_votes` cookie (`Path=/wiki; Max-Age=31536000;
SameSite=Lax`), rewriting only the scroll's `votes:` line;
repeat / non-PUBLIC / missing targets write nothing and set no
cookie. The pull path is the operator flipping a scroll's first
line `PUBLIC` → `PULLED`. All rendered name/note text passes
through `html_escape`.

## Commits (both pushed)

- App: phext-lattice, branch `emise/wiki-repair-ee1537`,
  `4a8ac81757931233de2f06b2c5ab561f7c38927d` on top of `d81a7c3`
  (1 file, `src/bin/phext_edit.rs`, +391/−30).
- Content: wikibox `exo`, `44f6032bceb3879d5119ada963bc56bb637d7470`
  on top of `e5d77b5` (`nova-fox/build-wiki.py`: FEEDBACK_PAGE
  forum copy; FEEDBACK_BOOK_HOME operator flag explanation).

## Tests

`cargo test --bin phext-edit` on the hub: **137 passed / 0
failed** (baseline 136/0; +1 new test,
`feedback_forum_projection_upvote_and_pull`, covering
projection exclusions for PENDING / PULLED / plain / home
scrolls, newest-first order, upvote-once + cookie + voted
state, no-op votes for PENDING and PULLED coordinates, and the
pull flip removing/restoring a post with its bytes otherwise
standing).

Changed pre-existing assertions — all in
`reader_slug_pages_index_search_and_feedback_form`, none
weakened silently:

- **T1 (page copy):** the assertion that the Feedback page says
  "never posted on the wiki" is replaced by the forum copy
  ("Notes are posted here for everyone to see"), an assertion
  that the old sentence is absent, and new assertions that the
  "What players are saying" list heading and the empty-list
  line render.
- **T2 (signed-out submit):** the assertion that the note lands
  as a `PENDING — sent without a sign-in` scroll is replaced by
  the exact PUBLIC scroll bytes (`PUBLIC\nvotes: 0\nSpeedy
  Fox\n\nLoved the gravity dial`), an assertion that no
  `PENDING` text is in the book, and a new rendered-list check
  (post visible at ▲ 0 with the upvote form). Trap, empty-note,
  and per-sender-limit legs unchanged.
- **T3 (signed-in submit):** the assertion "PENDING count stays
  exactly 6" is replaced by: exactly 7 `PUBLIC\nvotes: 0` posts
  in the book (both lanes write the forum format) and a
  `PENDING` count of 0. CSRF legs unchanged (no-CSRF still 403,
  book byte-identical).

One compile fix during the build, recorded in
`hub-fix-readerview.sh`: `reader_view`'s signed-in initializer
gained `..ReaderView::default()` for the two new view fields.

## Deploy (established EE 1543 route, hash-pinned, EE 1616)

- Backups on awsbox before the swap: `bin/phext-edit.bak-ee1616`,
  `data/wiki.phext.bak-ee1616`, `data/feedback.phext.bak-ee1616`
  (plus `data/feedback.phext.bak-ee1616-tests`, the pre-cleanup
  book kept by the step-5 surgery).
- Content merge hub-side (`hub-merge-ee1616.py`): replaced ONLY
  the wiki Feedback page scroll (`1.1.1/1.1.3/1.1.1`) and the
  feedback book home scroll (`1.1.1/1.1.1/1.1.1`); every other
  scroll asserted byte-identical, explode/implode round-trips
  asserted.
- After-hashes on awsbox: binary
  `89b8b71b502e3e4ca7bc16a643d3519ba75152deefdd9d030573d01e82ee4000`,
  wiki.phext `e573c396c30ca94632ceba9f56df55da217fb09883fbbae9d0a80a4211d3c9c2`
  (1,608,095 B), feedback.phext
  `bb3346a4b098fa70704f9b7d2fb32474de25b519c8f4ae5fc2086de027c621f8`
  (1,224 B). `nova-fox-wiki.service` active after the swap and
  after every verification surgery restart.

## Live verification (from the hub, https://fox.phext.io, cookie jar)

Evidence class: **live HTTP on the public path + book read-back**
(the EE 1545 class).

1. **GET Feedback page — PASS.** List section ("What players are
   saying") present; empty-list line present (no public posts
   yet); updated copy present in both the page scroll ("posted
   under the form for everyone to see", "vote for the notes they
   like best") and the form's code line ("Notes are posted here
   for everyone to see. Please keep them kind and about the
   game."); "never posted on the wiki" absent; Will's PENDING
   note text absent (the note's text was extracted hub-side from
   the book solely as a grep pattern and never printed).
   Steps 1–3 totalled 18/18 checks PASS (`hub-verify-ee1616.sh`).
2. **Signed-out test post — PASS.** POST
   `/wiki/feedback/submit` (name "Forum Test Fox", note clearly
   marked "EE1616 forum verification post — a test, please
   ignore; it will be removed.") → 302 to
   `/wiki/feedback?sent=1`; landing shows the reworded banner
   ("Your note is posted below"); GET shows the post in the list
   at ▲ 0 with an Upvote button; book read-back: a `PUBLIC` /
   `votes: 0` scroll at `1.1.1/1.1.1/1.1.3`.
3. **Upvote — PASS.** POST `/wiki/feedback/upvote` without a
   cookie → `Set-Cookie: nf_votes=…` on the landing; GET with
   the cookie jar shows ▲ 1 and "You voted for this one"; a
   repeat POST with the cookie leaves the count at ▲ 1 (not 2).
4. **Pull proof — PASS.** Test scroll's first line flipped to
   `PULLED` (book surgery, service restarted) → post absent from
   the list; flipped back to `PUBLIC` → post present again, vote
   count (1) intact; the flip round-trip returned the book to
   the identical sha256 (`360ec634…` at 1,335 B).
5. **Cleanup — PASS.** Surgery removed exactly the one test
   scroll (`1.1.1/1.1.1/1.1.3`); explode/implode round-trip
   asserted; no test content remains on the page or in the book
   (grep 0). Final feedback.phext: **1,224 B, sha256
   `bb3346a4b098fa70704f9b7d2fb32474de25b519c8f4ae5fc2086de027c621f8`**
   — byte-identical to the deployed merged book.

   Note on the design's step-5 figure: DESIGN.md names 1,089 B /
   `b5a73264…` as the return target, but that is the
   *pre-deploy* book. This deploy itself replaced the book's
   home scroll (the operator flag copy), so the pre-*test*
   bytes — the correct cleanup target once the forum is live —
   are the merged book above. Reverting to `b5a73264…` would
   have undone the deployed home-scroll copy, so only the test
   scroll was removed. No genuine player post landed during
   verification; Will's PENDING scroll (`1.1.1/1.1.1/1.1.2`,
   218 chars) and the EE 1140 TEST scroll (`1.1.1/1.1.2/1.1.1`)
   are byte-identical to their pre-deploy state and were never
   altered, published, or deleted.

Files: this directory (`patch-app-forum.py`,
`patch-tests-forum.py`, `patch-content-forum.py`,
`hub-build-test.sh`, `hub-fix-readerview.sh`,
`hub-commit-push.sh`, `hub-build-merge.sh`,
`hub-merge-ee1616.py`, `hub-stage-deploy.sh`,
`awsbox-deploy-ee1616.sh`, `hub-verify-ee1616.sh`,
`hub-pull-flip.py`, `hub-verify-pull.sh`,
`hub-cleanup-ee1616.py`, `hub-cleanup.sh`).
