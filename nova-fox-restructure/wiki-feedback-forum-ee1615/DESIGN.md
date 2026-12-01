# Wiki feedback forum — design (EE 1616)

Fixture: **F-WIKI-8** (inscribed EE 1615, before this design).
Will's direction, verbatim: "the feedback form re-displays data
entry - which is fine - but it doesn't show the user what they
added — use a forum model where their feedback is posted for the
community to upvote."

Base: the EE 1543–1545 feedback fix (phext-lattice branch
`emise/wiki-repair-ee1537`, HEAD `d81a7c3`; live binary sha256
`86b98d29…`). Recon: `recon.md` in this directory (EE 1616) —
all line refs below are `src/bin/phext_edit.rs` at that HEAD.

## The moderation call — decided here, named, reversible

**Choice (a): posts appear immediately.** A new post is public
the moment it lands. The existing abuse shaping stays exactly
as built: the hidden trap field (a filled trap gets the
thank-you landing and writes nothing), the per-sender rate
limit (5 per 10 min, 60 overall) on the signed-out lane, name
≤80 chars / note ≤4000 chars, both lanes unchanged in who may
write (signed-in = any session + CSRF; signed-out = shaped
lane). On top of that, a **pull-path**: the operator changes a
post scroll's first line from `PUBLIC` to `PULLED`; the post
vanishes from the public list at the next page load, and the
record — name, note, vote count — stays in the book untouched.

Why not (b) appear-after-the-read: Will's complaint is that the
poster cannot see what they added. Holding every post for a
read recreates that invisibility for everyone, indefinitely.
The shaping already bounds the blast radius (a burst is at most
a handful of posts, all pullable in one edit each), and nothing
here is irreversible: a pulled post is hidden, not deleted, so
a mistaken pull restores by flipping the flag back. Will can
reverse this choice with a word; the flag machinery supports
either policy (under (b), new posts would land as PENDING and
the read would flip them to PUBLIC — no other change).

**What never leaks:** the public list is a projection that
shows a scroll **only if its first line is exactly `PUBLIC`**.
Everything else in the book is invisible to the page by
construction, not by filtering at render of known-bad kinds:
- Pre-forum PENDING scrolls (including Will's real EE ~1603
  note at `1.1.1/1.1.1/1.1.2`) stay private. They were sent
  while the page promised "notes go to the team only, never
  posted" — that promise stands for them. They join the forum
  only if Will says so, per scroll, by flipping the flag.
- The book's home scroll and any plain/unflagged scroll (e.g.
  the old EE 1140 TEST scroll) never render as posts.
- Signed-in-lane posts from before the forum carry no flag and
  likewise stay out.

## The post scroll format

One scroll per post in feedback.phext, appended exactly where
`append_feedback_note` (2277–2298) appends today (first free
address from the book's start):

```
PUBLIC
votes: 0
<fox name>

<note text>
```

- Line 1 `PUBLIC` is the public flag. `PULLED` in its place is
  the pull flag. No other first line ever projects.
- Line 2 `votes: N` is written only by the server (submit
  writes 0; the upvote handler rewrites this line alone).
- Line 3 is the fox name as given; then a blank line; then the
  note as given. Rendering escapes everything (the existing
  `html_escape`) and shows the note as plain text.
- The returned coordinate of the append is the post's identity
  (today both callers discard it; the forum keeps it for the
  upvote form and the cookie).

Both lanes write this format from the forum build on. The
PENDING write retires for new posts (it remains the format of
record for the pre-forum held scrolls, which the code must
still never project).

## The page

The Feedback page keeps its shape — scroll body, then the
feedback section (`reader_page` splices it at 1757) — and the
section becomes:

1. The sent banner, reworded: on `?sent=1`, "Thank you! Your
   note is posted below — everyone can see it, and players can
   vote for the notes they like best." Notices (`empty`,
   `busy`, `error`) unchanged in behaviour, friendly as now.
2. One plain line replacing the current code line at 1797
   ("…never posted on the wiki" — now false, must go): "Notes
   are posted here for everyone to see. Please keep them kind
   and about the game."
3. The form, unchanged (fox name, note, trap field, CSRF when
   signed in).
4. **The list**, headed "What players are saying". Newest
   first (append order is coordinate order; sort PUBLIC posts
   by coordinate, descending). Each post shows: the note text,
   "— <fox name>", its count as "▲ N", and either an **Upvote**
   button or, if this visitor already voted for it, the plain
   words "You voted for this one". An empty list shows one
   friendly line: "No notes yet — yours could be the first."

Plumbing: `feedback_form_html` today sees only `(book,
&ReaderView)`. The two `reader_page` call sites (slug route
2445, dual-serve 3158) can both lock AppState and reach
`hosted_phext("feedback")`; the build threads the post list
and this visitor's voted set into the render (ReaderView
fields or a sibling struct — builder's choice). Reading the
book at render time is new (today it is write-only from the
reader side); the book is tiny and pages are served per
request, so an open-read-filter per Feedback-page render is
proportionate. Only the Feedback page pays it.

## Upvoting

- Route: `POST /wiki/feedback/upvote`, matched in
  `handle_reader_routes` beside the submit match (2421–2428),
  before the two-segment destructuring. It rides the `/wiki/`
  prefix proxy like submit — never the exact `/wiki/feedback`
  door. Form field: `post` = the post's coordinate string.
- One vote per visitor per post, no account: a cookie
  `nf_votes` holds the comma-joined coordinates this visitor
  has voted for (`Path=/wiki; Max-Age=31536000; SameSite=Lax`).
  No generic cookie reader exists in reader code (recon §3);
  the build adds a small one for this cookie from the `Cookie`
  header. Known limit, stated plainly: clearing cookies lets a
  visitor vote again. At this community's scale that is
  acceptable; the count is a friendly signal, not a ballot.
- Handler behaviour: parse the coordinate; if the cookie
  already holds it, or the scroll is missing or not `PUBLIC`,
  write nothing and set no cookie — just land back on the
  Feedback page (no raw error pages, per the wiki standard).
  Otherwise increment the scroll's `votes:` line in place
  (open book, rewrite that one scroll, save — the same
  MappedLattice pattern as append), and land back on the
  Feedback page **with** the updated `nf_votes` cookie.
  `send_redirect` (7880) has no header channel; the build
  extends it with an extra-headers variant mirroring
  `send_response_extra`/`response_bytes_full` (2697–2780).
- The redirect target is the same literal the submit uses
  (`/wiki/feedback`), so the door → fragment-router landing
  composes exactly as the EE 1543 fix established.

## Page copy (content, wikibox)

Via `build-wiki.py` constants + the EE 1543 hub-merge pattern
(replace only these scrolls in the live books; every other
scroll asserted byte-identical):

- `FEEDBACK_PAGE` (wiki `1.1.1/1.1.3/1.1.1`): the page now
  says, in plain player words, that notes are posted under the
  form for everyone to see, and that players can vote for the
  notes they like best. No sign-in talk, no tech talk.
- `FEEDBACK_BOOK_HOME` (feedback `1.1.1/1.1.1/1.1.1`): for the
  operator — a post is a scroll whose first line is `PUBLIC`,
  its second line is its vote count; change `PUBLIC` to
  `PULLED` to take a post off the page (the note stays in the
  book); scrolls marked PENDING or carrying no flag are
  private and never appear on the page.

## Tests

The phext-edit suite (baseline 136/0) must stay green, with
the feedback legs updated to the forum's behaviour — never
weakened silently; each changed assertion is named in the
build report:

- Signed-out submit lands a `PUBLIC` scroll with `votes: 0`
  (was: PENDING); trap still writes nothing; empty → notice;
  per-sender limit → busy, unchanged.
- Signed-in submit (CSRF) lands `PUBLIC` too; no-CSRF still
  403, book unchanged.
- The rendered Feedback page lists PUBLIC posts newest-first
  with name, text, and count; a PENDING scroll, a PULLED
  scroll, a plain scroll, and the book home never appear.
- Upvote: first vote increments and sets the cookie; a second
  vote carrying the cookie writes nothing; a vote for a
  PENDING or PULLED coordinate writes nothing; the rendered
  page shows "You voted for this one" for a cookied post.
- Pull: flipping a post's first line to `PULLED` removes it
  from the rendered list; the scroll's bytes otherwise stand.

## Deploy + live verification

Established route (EE 1543): build on the hub, cargo suite
green; content merge hub-side; hash-pinned swaps on awsbox
with `.bak-ee1616` backups; `nova-fox-wiki.service` restart;
then, on the REAL https://fox.phext.io Feedback page (from the
hub, cookie jar in hand):

1. GET the page: list section present, Will's PENDING note
   absent, form copy updated.
2. POST a signed-out test note → land back → GET: the test
   post is in the list with ▲ 0; read back in the book as a
   PUBLIC scroll.
3. POST an upvote for it (no cookie) → GET: ▲ 1, "You voted"
   state with the cookie; POST the same upvote again with the
   cookie → count still 1.
4. Pull-path proof: flip the test scroll to `PULLED` → GET:
   gone from the list; flip back → present again.
5. Cleanup: remove every test scroll by book surgery
   (explode/implode round-trip asserted, as EE 1543); the book
   returns to its pre-test bytes (1,089 B, sha256 `b5a73264…`)
   unless a real post has landed in the meantime — if one has,
   surgery removes only the test scrolls and the new hash is
   reported. No test content stays public, flagged or not.

Evidence class: live HTTP on the public path + book read-back,
the EE 1545 class. F-WIKI-8 closes only on Will's played
verdict on the live page.
