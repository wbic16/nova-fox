# Nova Wiki feedback fix — EE 1543–1545

Will's played-path verdict (EE 1543, verbatim): "nova wiki feedback is
glitchy and non-functional." Fixture F-WIKI-3 was annotated
PLAYED-PATH FAILED before any fix work; it now stands PASS (EE 1545).

## Diagnosis (live probes, public surface, from the hub)

1. The Feedback page's only offered path was sign-in; sign-in
   dead-ends at phext.tech (302 to the Edit shell, then 403 — the
   F-WIKI-2 keystone, another workstream's surface).
2. Submitting the form anyway: plain form POST → **401,
   `text/plain` body** ("sign in to leave feedback: reading never
   needs a sign-in, writing does"). The browser leaves the wiki for
   a bare error page; the typed note is lost.
3. **The fragment router looped.** The router mapped the Feedback
   coordinate to its slug `/wiki/feedback`; the public vhost's
   exact-match door (`location = /wiki/feedback`) 302s every
   request there back to the shell (`/wiki/?…#1.1.1/1.1.3/1.1.1`),
   whose router fires again. In a real browser, the game door and
   the post-submit landing bounced shell → door → shell forever.
   EE 1538/1539 verification was served-bytes only and could not
   see it; the played path could.

## Fix

App (phext-lattice, branch `emise/wiki-repair-ee1537`):
- `b0afa6c` — pending lane: `submit_feedback` runs two lanes.
  Signed-in: session + CSRF, EE 1198 policy, unchanged. Signed-out:
  the note lands in feedback.phext as a PENDING scroll (first line
  "PENDING — sent without a sign-in, waiting for a read"), shaped
  by a hidden trap field (`website`; a filled trap gets the
  thank-you landing and writes nothing) and `PendingFeedbackLimiter`
  in AppState (5 per sender per 10 min, 60 overall; sender key =
  X-Real-IP, else first X-Forwarded-For hop, else peer address).
  All form outcomes redirect back to the Feedback page:
  `?sent=1`, `?notice=empty`, `?notice=busy`, `?notice=error` —
  ReaderView gained a `notice` field; the form renders friendly
  not-sent text and no longer tells players to sign in.
- `d81a7c3` — router: new `reader_fragment_url` sends the Feedback
  page to `/{book}/?c=<coord>` (served directly, no door); the
  router's query join merges into targets already carrying a query.

Content (wikibox@exo `e5d77b5`): front page, Feedback page, and
feedback book home no longer send players to sign in; the book home
explains the PENDING mark. Merge into the live books replaced only
those scrolls (hub-merge-ee1543.py; every other scroll asserted
byte-identical, media included).

Deploys (awsbox, hash-asserted swaps, backups kept): binary
610b0452… + books (wiki 8bbd0123…, feedback a69e35c0…) at EE 1543,
then binary-only 86b98d29… for the router fix. Service
nova-fox-wiki.service active after each swap.

## Verification (evidence class: live HTTP + book read-back)

- `cargo test --bin phext-edit`: **136/0** (was 135/0; new limiter
  unit test; the reader test now proves the unsigned lane, trap,
  empty-note landing, and per-sender limit; signed-in CSRF legs
  unchanged).
- Public path, from the hub: Feedback page 200 with the new copy
  (×2: scroll + form), trap field present, "sign in first" gone.
- Three real unsigned submissions via https://fox.phext.io POST
  /wiki/feedback/submit → 302; read back in feedback.phext on
  awsbox as PENDING scrolls at 1.1.1/1.1.1/1.1.2–1.1.4.
- Full submit chain emulated hop by hop (POST 302 → door 302 →
  shell → router target `/wiki/?c=1.1.1/1.1.3/1.1.1` → +`&sent=1`):
  Feedback page, "Thank you!" showing. Door chain likewise lands
  on the Feedback page with the form. 10/10 checks (hub-verify2.sh).
- A public trap-field submission left feedback.phext
  byte-identical.
- Cleanup: the 3 verification scrolls were removed by surgery
  (service stopped; explode/implode round-trip asserted); the book
  returned to exactly its deployed bytes — 868 B, sha256
  a69e35c0daccc4017266bb261859541f054aaefdb00e49debb9c47a2f0d34fe4 —
  backup at data/feedback.phext.bak-ee1543-notes on awsbox.

Files: this directory (patch-app*.py, patch-content.py,
hub-merge-ee1543.py, deploy/verify/cleanup scripts, source reads).
Fixtures: F-WIKI-3 (PASS EE 1545) and the F-WIKI-4 correction note
in ~/workspace/nova-fox-restructure/ACCEPTANCE-FIXTURES.md.
