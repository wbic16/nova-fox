# Nova Wiki audit — Will's five charges

**Audited EE 1535** (2026-11-29, ~11:01–11:07 CST; clock formula
EE = floor((unix − 1795327200)/420)+1 governs — the charges were
relayed to this pass stamped EE ~1543). Read-only audit + repair
plan; **no fixes this pass, no wiki content or config edited.**
Evidence class: live probes — public path and awsbox loopback,
run from aletheia-core (hub), session-less curl, plus the record
(fix-ee1530-wiki/RESULT.md, DEV-LOOP-LOG EE 1198/1531 entries,
storyline-ee1531/STORYLINE-EVIDENCE.md). A concurrent coordinator
is removing/replacing one front-page image in the wiki source;
this audit did not touch the book.

## The charges (Will, verbatim)

- "every page needs a friendly URL"
- "sign in is broken"
- "feedback is broken"
- "no actual wiki functionality"
- "no way to learn about the game yet"

## Cross-cutting state (EE 1535, verified live)

- **The public legs are LIVE.** The EE 1531 sudo flip has landed:
  from the hub, `GET https://fox.phext.io/wiki/` → **200**,
  `/api/wiki/status` → **200**, the door
  `GET /wiki/feedback?from=game&ee=1522` → **302** to
  `/wiki/?from=game&ee=1522#1.1.1/1.1.3/1.1.1` → **200**. (At
  EE 1531 all three were 404.) **No repair item below is blocked
  on Will's sudo step.** The plan deliberately keeps every item
  at the app/content layer so none reintroduces one.
- The instance is healthy: `nova-fox-wiki.service` active on
  awsbox; loopback 127.0.0.1:8082 answers identically to the
  public surface. `/api/wiki/status`: 16 scrolls, 871,894 B,
  `wiki.phext`. `/api/session` (signed out):
  `locked:true, ready:true, signed_in:false, sso:
  "https://phext.tech/api/auth/sso/novafoxwiki"`.
- Two books: `wiki.phext` (public read; editors = Will only) and
  `feedback.phext` (private: reading requires sign-in; any
  signed-in account may write it — the EE 1198 private-books
  engine, replica-gate proven 22/22). Signed-out
  `/api/scroll?name=feedback…` → **401**, `/api/phexts` lists
  `wiki.phext` only — the privacy fix is intact.
- The served surface is a purpose-built **reader shell**:
  server-rendered HTML, no client JS (0 `fetch(` in the page),
  header nav listing every page, a sign-in link in the header.

## Charge 1 — "every page needs a friendly URL" — **CONFIRMED**

Every page's URL is a raw phext coordinate, in two forms:

- Header nav: `https://fox.phext.io/wiki/?c=1.1.1/1.1.2/1.1.1`
- In-page links: `https://fox.phext.io/wiki/#1.1.1/1.1.3/1.1.1`
- Media likewise: `/api/wiki/media/9.9.9/9.9.9/1.1.2`

Slug routes do not exist: `GET /wiki/whats-new` → **404**,
`GET /wiki/Feedback` → **404** ("Phext Edit: page not found").
The one friendly URL in the system is the feedback *door*
(`/wiki/feedback` → 302), an nginx-level redirect, not a page
route. A player can follow links inside the wiki, but no page
has a readable, guessable, or meaningfully shareable address.
The full page set (12 content scrolls, volume 1 of the book;
4 further scrolls are media):

| Coordinate | Page | Bytes |
|---|---|---|
| 1.1.1/1.1.1/1.1.1 | Nova Fox Wiki (front) | 1,938 |
| 1.1.1/1.1.2/1.1.1 | What's New | 1,287 |
| 1.1.1/1.1.3/1.1.1 | Feedback | 788 |
| 1.1.1/1.1.4/1.1.1 | Bring Your Agent | 966 |
| 1.1.1/1.1.5/1.1.1 | ChatGPT — "not open yet" stub | 695 |
| 1.1.1/1.1.6/1.1.1 | Grok — stub | 782 |
| 1.1.1/1.1.7/1.1.1 | Claude — stub | 693 |
| 1.1.1/1.1.8/1.1.1 | Gemini — stub | 693 |
| 1.1.1/1.1.9/1.1.1 | Muse — stub | 689 |
| 1.1.1/1.1.10/1.1.1 | Local AI | 955 |
| 1.1.1/1.1.11/1.1.1 | Novakor (the store) | 1,020 |
| 1.1.1/1.1.12/1.1.1 | Raiding — "not in the game yet" | 1,060 |

## Charge 2 — "sign in is broken" — **CONFIRMED**

The wiki side is healthy; the break is at the far end of the
handoff, on phext.tech. The header sign-in link on every page
points to `https://phext.tech/api/auth/sso/novafoxwiki?return=/wiki/`,
and `/api/session` advertises the same endpoint with
`locked:true, ready:true`. Walking it session-less from the hub:

1. `GET phext.tech/api/auth/sso/novafoxwiki?return=/feedback/`
   → **302** to `https://edit.phext.io/?next=%2Fapi%2Fauth%2Fsso%2Fnovafoxwiki%3Freturn%3D%252Ffeedback%252F`
   — a bounce toward the Phext Edit app, the return value
   double-encoded inside `next`.
2. Following the chain ends at `https://phext.tech/?next=…`
   → **403 Forbidden** (nginx).

No provider sign-in (GitHub / Google / X) is presented at any
hop; no session is minted; there is no return to the wiki. This
is the same defect class the EE 1522 recon found in the game's
login (bounce toward the Edit shell, no return), here with a
harder terminus. Caveats, stated precisely: probed with curl,
session-less, from the hub — the redirects are server-issued,
so a browser hits the same chain; whether a visitor who
*already* holds a phext.tech session passes is unexercised,
because no real sign-in has ever completed to test with (the
EE 1198 record already flagged "Will's first real sign-in" as
the unproven leg; it still is). Until the far end works, nobody
— player or editor, including Will — can sign in to the wiki.

## Charge 3 — "feedback is broken" — **PARTIAL**

Split verdict, because half of it was fixed this morning:

- **The door and the landing now work.** The in-game door URL
  answers 302 → 200 and lands on the wiki's Feedback page
  (public probes, EE 1535). The EE 1530/1531 serving fix plus
  Will's sudo flip closed the "page is down" half.
- **Leaving feedback is still impossible.** The Feedback page's
  own instructions: (1) sign in, (2) open
  `/feedback/#1.1.1/1.1.1/1.1.1` (the private feedback book),
  (3) add your note. Step 1 dead-ends per Charge 2, and the
  private book's shell signed-out 302s into the same handoff.
  The submission store tells the same story: `feedback.phext`
  on awsbox is **720 B, last modified Nov 28 04:45** — the seed
  book. No player note has ever landed in it.

The engine underneath is not the obstacle: the private-book
write policy (any signed-in account may write the feedback
book) was replica-proven end-to-end at EE 1198. Feedback is
broken at exactly one joint — sign-in — plus a usability leg:
even once sign-in works, the path asks a player to open a
separate book and edit a scroll, which is a maintainer's
motion, not a player's.

## Charge 4 — "no actual wiki functionality" — **PARTIAL**

What a visitor can actually do today (verified on the live
surface): **read** every page signed-out; **follow links**
between pages; use the **header nav**, which lists all 12
pages (a hand-rolled index — the one real finding aid). That
is the whole list.

What is absent from the surface: **search** (no search box, no
search endpoint referenced anywhere in the shell), **editing**
(the reader shell carries no edit affordance at all; editing
lives in the phext-edit editor behind SSO sign-in — broken per
Charge 2 — and for the wiki book is restricted to listed
editors besides), **history** (no revision surface in shell or
API; the book's history is its wikibox git repo and `.bak`
files on the box, invisible to readers), **page creation**,
**comments/discussion**. The engine underneath (phext-edit)
supports full editing, a TOC API, per-book write policies, and
private books — the reader surface exposes none of it.

So the charge is refuted in the narrow sense — linked,
readable pages with a complete nav do exist — and confirmed
from the player's seat: every function that makes a wiki a
wiki (contribute, search, revise, discuss) is either not
built into the surface or locked behind the broken door.

## Charge 5 — "no way to learn about the game yet" — **CONFIRMED**

Total content: ~11.5 KB of text across 12 pages. Judged
against the storyline record (STORYBOARD/DESIGN canon as
compiled in storyline-ee1531):

- **The premise** is carried by the front page alone, in three
  short paragraphs: a world broken, its heart in pieces, you
  are the fox; the Shadow in the Unexpected Hall, its weak
  point the Heart; ten realms, rifts, Joy. As a headline it is
  good. It is also the *only* teaching in the wiki.
- **Nothing teaches how to play:** no page on moving/looking/
  jumping, the inky and tunes ("a tune is a place"), fighting
  and the Star Lance, the chisel and marks that stay, flipping
  gravity, gestures, saving. A newcomer who reads every word
  of this wiki still does not know a single control.
- **Nothing teaches the world:** the ten realms are named
  nowhere individually; no page on the Heart quest (halls,
  pieces home to Home Base, Bundles — one front-page sentence
  carries all of it), Joy and the Homecoming (the 77, the
  book), the Workshop and the portal tunes (1-4-9, 168, 666,
  867/539), monsters, death and Joy's rescue, or Hardcore.
- The remaining pages are not game teaching at all: What's New
  (updates), Feedback (instructions), Novakor (the store),
  Raiding (a not-yet-in-game design), and **five of twelve
  pages are AI-connection stubs** — ChatGPT, Grok, Claude,
  Gemini, Muse all "not open yet", plus Local AI.

Verdict: a visitor can learn what the game *is* in one
paragraph and what it *costs*; they cannot learn how to play
it or what is in it. Confirmed.

## Repair plan — ordered by player impact

1. **Fix the sign-in return path (phext.tech side).** The
   keystone: a session-less visitor following the wiki's
   sign-in link must be presented a provider sign-in and
   returned to the wiki with a session established — for both
   session states, never bounced to the Edit shell, never
   403. *Where:* the phext.tech provider's SSO endpoint (the
   requirement is already recorded for the phext.tech rebuild
   from the EE 1522 game-login recon; this audit extends it to
   the `novafoxwiki` audience). *Wiki side:* nothing to change
   — verified ready (`locked:true, ready:true`, correct SSO
   URL). *Size:* M, cross-surface. *Unblocks:* feedback
   submission, editor access, Will's first real sign-in proof.
2. **Give Feedback a form, not a book-editing errand.** On the
   Feedback page: fox name + note + one button, appending to
   the private feedback book through the existing write policy
   (any signed-in account may write it). *Where:* wiki app
   (form + append endpoint riding the EE 1198 policy).
   *Size:* M. Sequenced after item 1 (it needs sessions);
   note the interim truth — the current book path works the
   day sign-in lands, replica-proven, so this item is the
   usability leg, not the blocker leg.
3. **Friendly URLs for every page.** Slug routes
   (`/wiki/whats-new`, `/wiki/feedback`, `/wiki/realms`, …)
   resolving to the same scrolls; nav and in-page links switch
   to slugs; coordinate URLs keep working (the door and every
   existing link depend on them). *Where:* wiki app routing
   (a slug→coordinate table served by the app) — deliberately
   NOT nginx rewrites, which would put each change behind
   Will's sudo. *Size:* S–M.
4. **Write the learn-the-game pages.** Content only, in
   player words, under the standing wiki standards
   (age-appropriate for all audiences; super simple; no tech
   talk): **How to Play** (move, look, jump; tunes are places;
   fight; the chisel; gravity; gestures; saving), **The
   Realms** (eleven, a line each, Trust Fall's silence
   included), **The Heart Quest** (halls, the Shadow, Fox
   Vision, pieces home, Bundles), **Joy and the Homecoming**
   (meeting the scattered cast, the book), **Tunes and Doors**
   (1-4-9, the Workshop's 168, 666, 867/539 — the unspoken nod
   stays unspoken), **Death Is Not the End** (Joy's rescue,
   what carries over). Canon-checked against the storyline
   record — no invented piece count, no finale the record
   doesn't hold. *Where:* wikibox book build. *Size:* M (six
   short pages). Sequence after the concurrent front-page
   image pass settles, so the book isn't edited from two
   sides at once.
5. **Surface the wiki functions the engine already has.**
   (a) An **All Pages** index generated from the TOC, so new
   pages list themselves; (b) a **search** box over the book's
   scroll text (small API addition to the wiki app if no
   endpoint exists — none is referenced today); (c) for
   signed-in editors, an **Edit** link on each page opening
   that scroll in the existing editor. *Where:* wiki app /
   reader shell. *Size:* S–M for the trio. **History** is
   named honestly as the exception: the engine has no
   per-page revision history to expose — adding one is an
   engine project (L); recommend deferring it rather than
   faking it.
6. **Rebalance the nav / retire the stub crowd.** Five of
   twelve nav slots point at not-open AI services while zero
   teach the game. Fold the five stubs under the single
   Bring Your Agent page (or mark them plainly as coming
   soon) and give the item-4 pages the front seats. *Where:*
   content/nav. *Size:* S. Lands with item 4.

**Blocked on Will:** nothing. The EE 1531 sudo flip is
verified landed at EE 1535; every item above is app- or
content-layer work in wbic16-owned packages.

## Method note

All status codes and bodies above are from live probes at
EE 1535 (public path via the hub; loopback on awsbox via the
hub route) — no DNS was probed from this VM. No submission
was posted and no session was created: the audit is read-only,
and the one leg no probe can exercise — a completed real
sign-in — does not exist yet to exercise. That absence is
itself Charge 2's evidence.
