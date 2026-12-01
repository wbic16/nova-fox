# Nova Fox wiki — public-forum recon (pre-build map of the CURRENT post-fix source)

- **EE stamp: EE 1616** (recon executed EE 1616; EE = floor((unix − 1795327200)/420)+1).
- Read-only throughout: nothing built, nothing changed on hub or awsbox. Live books were
  scp-pulled hub-side to `~/recon-ee1615/` on the hub and copied to this task's local
  `scratch/` for inspection.
- App source: hub `~/wiki-repair-app` (phext-lattice clone), branch
  **`emise/wiki-repair-ee1537`**, working tree **clean**, HEAD **`d81a7c3`** — i.e. exactly
  the EE 1543 fix state, no later commits:
  - `d81a7c3` router fix (reader_fragment_url), `b0afa6c` pending lane, then
    `c938332` (EE 1539), `e255fbb` (EE 1538), `4135e5d` (EE 1537).
  - Remote: `git@github.com:wbic16/phext-lattice.git`.
  - Main file: `src/bin/phext_edit.rs`, **17,753 lines**, 816,727 B.
  - All line references below are to that file at `d81a7c3` unless named otherwise.
- Content repo: hub `~/wikibox-repo`, branch **`exo`**, clean, HEAD **`e5d77b5`**
  (EE 1543 content commit).
- Prior-fix record read locally: `~/workspace/nova-fox-restructure/wiki-feedback-fix-ee1543/RESULT.md`
  and its deploy scripts (see §8).

---

## 1. `submit_feedback` as it exists NOW

`fn submit_feedback` — **phext_edit.rs:2321–2393** (doc comment 2300–2320).
Signature: `(stream: &mut TcpStream, reader: &mut BufReader<TcpStream>,
headers: &HashMap<String,String>, state: &Arc<Mutex<AppState>>, gate: &Gate)`.
It does **not** receive the book name or path segments — everything is hardwired to
`"wiki"` / `"feedback"` (see redirect targets below).

Order of operations, exactly:

1. **Policy gate (2328–2339).** Under one state lock:
   `(st.is_private_name("feedback"), st.hosted_phext("feedback"))`.
   - Not private → `403 text/plain` body
     `the feedback book is not under the private-book write policy on this server`, return.
   - Private but no hosted file → `404 text/plain` body `no feedback book is hosted here`, return.
   These two are the only raw-error answers; everything after redirects.
2. **Body + form (2340–2341).** `read_body(reader, headers)` then
   `parse_form_body(&body)` (2183–2193: urlencoded, `+`=space, `%XX` decode).
3. **Trap field FIRST (2344–2347)** — before validation, before the session check,
   before the limiter: if `form["website"]` exists and `!trim().is_empty()` →
   `send_redirect(stream, "/wiki/feedback?sent=1", headers)` and return.
   Nothing written, no limiter slot consumed, either lane.
4. **Fields (2348–2350).** `name = trim(form["fox_name"])`, `note = trim(form["note"])`
   (missing → `""`). `fields_ok = !(name.is_empty() || name.chars().count() > 80
   || name.contains('\n') || note.is_empty() || note.chars().count() > 4000)`.
   (No newline check on `note`; name maxlength also enforced client-side, §2.)
5. **Lane split on `gate.session(headers)` (2351).**

### Signed-in lane (`Some(session)`, 2352–2372)
- Any valid session suffices — editor status is **not** required (doc comment
  2307–2314, EE 1198 private-book write policy applied by book name).
- CSRF (2353–2363): skipped only if `gate.is_local()`. Token taken from form field
  `phext_csrf`, else request header `x-csrf-token`; checked with
  `gate.oauth().csrf_matches(&session, token)`. Mismatch → `403 text/plain` body
  `that request did not match this sign-in`, return (raw error page — the one
  signed-in exception to the friendly-landing rule; CSRF is checked **before**
  `fields_ok`).
- `!fields_ok` → redirect `/wiki/feedback?notice=empty` (2365).
- `append_feedback_note(&target, &name, &note, false)` (2368):
  Ok → `/wiki/feedback?sent=1`; Err → `/wiki/feedback?notice=error`.

### Signed-out lane (`None`, 2373–2392)
- `!fields_ok` → redirect `/wiki/feedback?notice=empty` (2375) — limiter **not** consumed.
- Sender key: `pending_feedback_key(headers, stream)` (2378; fn at 2253–2268:
  `x-real-ip` header, else first `x-forwarded-for` hop, else peer IP, else `"unknown"`).
- Limiter admit under a fresh state lock (2379–2382): `st.feedback_pending.admit(&key)`.
  Not admitted → redirect `/wiki/feedback?notice=busy` (2384). Note: the admit slot
  **is** consumed before the append, so a failed append still costs the sender a slot.
- `append_feedback_note(&target, &name, &note, true)` (2387):
  Ok → `/wiki/feedback?sent=1`; Err → `/wiki/feedback?notice=error`.

### Redirect targets — exact, and how the landing composes
All redirects are **literal hardcoded strings** (book name is NOT interpolated):
`/wiki/feedback?sent=1`, `/wiki/feedback?notice=empty`, `/wiki/feedback?notice=busy`,
`/wiki/feedback?notice=error`. Sent via `send_redirect` (7880–7895): `302 Found`,
`Location: …`, `Cache-Control: no-store`, body `Redirecting to {location}\n`.

Public-path composition (the chain a real browser walks, per RESULT.md EE 1543–1545
plus current source):
1. App 302s to `/wiki/feedback?sent=1` (slug address).
2. The public vhost's exact-match door (`location = /wiki/feedback`) 302s that to the
   shell form `/wiki/?…#1.1.1/1.1.3/1.1.1` (door behaviour is vhost-side, not in this repo).
3. The in-page fragment router fires: `reader_fragment_url` (1506–1513) maps the
   Feedback page **only** to its coordinate address `/{book}/?c={coord}` —
   here `/wiki/?c=1.1.1/1.1.3/1.1.1` — and the router JS (reader_fragment_router,
   1545–1563) joins the existing query with `&` because the target already carries
   a `?`: final `/wiki/?c=1.1.1/1.1.3/1.1.1&sent=1`.
4. That coordinate address is dual-served by `handle_request` (see §3): signed-out,
   no `?edit` → `reader_view(gate, &headers, sent==…, feedback_notice(&path))` at
   **3158**, then `reader_page(&catalog, &link.name, coord, &view)` at 3159 → the
   Feedback page with the thank-you / notice banner.
Direct/loopback path: `GET /wiki/feedback?sent=1` is answered by
`handle_reader_routes`, which parses the same two params at **2445** (see §3).

### `append_feedback_note` — **2277–2298**, both lanes' only write path
- `MappedLattice::open(path)` (the hosted feedback.phext path from §1 step 1).
- First-free-scroll scan: starts at `default_coordinate()` (1.1.1/1.1.1/1.1.1),
  while the scroll is non-empty increments **`coord.x.scroll`** (observed effect:
  successive notes land at `…/1.1.2`, `…/1.1.3`, … — cf. live book §6); guard
  100,000 → Err `the feedback book has no free scroll`.
- Scroll text, byte-for-byte (2288–2292):
  - signed-in (`pending=false`): `format!("{name}\n\n{note}\n")`
  - pending (`pending=true`):
    `format!("PENDING — sent without a sign-in, waiting for a read\n{name}\n\n{note}\n")`
    — first line is exactly `PENDING — sent without a sign-in, waiting for a read`
    (em dash U+2014), then name, blank line, note, trailing `\n`.
- `lattice.write_scroll(coord, text)` (false → Err `the feedback book refused the note`),
  `lattice.save()`, returns `Ok(coord)`. The returned coordinate is **discarded by
  both callers** in submit_feedback — nothing today records which scroll a note got.
  (Relevant to a forum/pull design: an upvote target coordinate would have to be
  threaded out of here or re-derived.)

## 2. `feedback_form_html` as it exists NOW

`fn feedback_form_html(book: &str, view: &ReaderView) -> String` — **1780–1813**
(doc comment 1764–1779). Parameters are **only** `book` and `view` — it sees no
catalog, no state, no headers, no book contents. Rendered structure, in order:

1. If `view.sent`: `<p class="thanks"><strong>Thank you!</strong> Your note is in the
   feedback book — we read every one.</p>\n` (1782–1784).
2. `view.notice` match (1785–1796), each a `<p class="thanks">…</p>\n`:
   - `"empty"` → `<strong>Almost!</strong> Your note needs a fox name and a few words —
     nothing was sent. Please write both, then send again.`
   - `"busy"` → `<strong>Thank you!</strong> Lots of notes are arriving at once, so yours
     was not sent. Please wait a little while, then send it again.`
   - `"error"` → `<strong>Sorry!</strong> Something went wrong on our side, and your note
     was not saved. Please try again in a little while.`
   - anything else → nothing.
3. Always: `<p>Leave a note for the fox team — no sign-in needed. Your note goes to
   the team only; it is never posted on the wiki.</p>\n` (1797). ⚠️ This sentence is
   the copy a public forum contradicts — it lives here in code, not in the book.
4. CSRF hidden input only when `view.csrf` non-empty (1798–1802):
   `<input type="hidden" name="phext_csrf" value="{csrf}">\n` (html-escaped).
5. The form (1803–1811), verbatim shape:
   ```html
   <form class="feedback" action="/{book}/feedback/submit" method="post">
   <label>Your fox name<br><input name="fox_name" maxlength="80" required></label>
   <label>Your note<br><textarea name="note" rows="6" required></textarea></label>
   <p style="display:none" aria-hidden="true"><label>Leave this field empty<br><input name="website" tabindex="-1" autocomplete="off"></label></p>
   {csrf}<p><button type="submit">Send feedback</button></p>
   </form>
   ```
   Trap field = `name="website"` input inside the `display:none` paragraph (1807).

### ReaderView + where `sent`/`notice` are parsed
`struct ReaderView` — **1561–1567** (derive Default):
`{ signed_in: bool, can_edit: bool, csrf: String, sent: bool, notice: Option<&'static str> }`.
Built by `reader_view(gate, headers, sent, notice)` (2168–2179): with a session →
`{signed_in:true, can_edit: gate.is_editor(&session), csrf: session.csrf.clone(), sent, notice}`;
without → `{sent, notice, ..Default::default()}`.
Parsers: `sent` = `query_param(path, "sent").as_deref() == Some("1")`;
`notice` = `feedback_notice(path)` (2158–2165): query `notice` ∈ {`empty`,`busy`,`error`}
→ `Some(that static str)`, anything else → `None`.
Both call sites pass them identically: `handle_reader_routes` **2445** and the
`handle_request` dual-serve branch **3158**.

### Where a public post list could be appended — data reachability trace
- Sole caller of `feedback_form_html`: `reader_page` at **1699–1703** —
  `feedback_html = if current page's slug == Some("feedback") { feedback_form_html(book, view) } else { "" }`,
  spliced into the page template at **1757** as `{edit_html}{body}{feedback_html}</main>`
  (i.e. the form HTML lands **after** the Feedback scroll's rendered body, inside
  `<main>` — appending a list to `feedback_form_html`'s return, or concatenating a
  second string at 1699–1703, puts it directly under the form with no template change).
- `reader_page(catalog: &DemoCatalog, book: &str, coord, view: &ReaderView)` —
  **1638**. What it has: the **wiki** catalog (`catalog.lattice` — wiki.phext only),
  `pages = reader_pages(catalog)`, the current scroll text. It does **not** have
  `AppState`, headers, or any path to the feedback book.
- Callers of `reader_page`:
  - `handle_reader_routes` 2456 — has `state: &Arc<Mutex<AppState>>` in scope; it
    already locks state at 2438–2441 to clone `st.example_wiki`. **This is the
    nearest point where `st.hosted_phext("feedback")` is reachable** on the slug route.
  - `handle_request` dual-serve branch ~3159 — locks state at ~3140–3147 for
    `st.example_wiki.clone()`; same reachability.
  - `reader_generated_page` (2038) / index / search pages do **not** call
    feedback_form_html; only `reader_page` renders the form.
- Consequence for the build: a render-time post list needs new data plumbed into
  `reader_page`/`feedback_form_html` (e.g. a pre-rendered `posts_html: &str` or the
  parsed posts) from one of the two call sites above, both of which can lock
  AppState and resolve `hosted_phext("feedback")` exactly as submit_feedback does
  at 2330. There is no existing render-time reader of the feedback book to reuse (§4).

## 3. Routing — `handle_reader_routes` NOW

`fn handle_reader_routes(stream, reader, method, path, headers, state, gate) -> bool`
— **2405–2465**. Called from `handle_request` at **3103**, before the phext-link
route (comment 3096–3102). Flow:

1. `route = path_route(path)` (query stripped; fn 2788–2790);
   `segments = route.split('/').filter(non-empty)`.
2. **Submit match first (2421–2428)** — before the two-segment page routes:
   `segments.first() == Some(EXAMPLE_WIKI_NAME)` (`EXAMPLE_WIKI_NAME: &str = "wiki"`,
   line **957**) `&& method == "POST" && (segments == ["wiki","feedback","submit"]
   || segments == ["wiki","feedback"])` → `submit_feedback(...)`, return `true`.
   The 2-segment legacy spelling is POST-only here.
   → **A `POST /wiki/feedback/upvote` route slots in exactly here**: a third
   segment branch beside `submit` (e.g. `segments == ["wiki","feedback","upvote"]`),
   ahead of the destructuring at 2429 which otherwise rejects 3-segment paths
   (`segments.get(2)` must be `None` or the fn returns `false`).
3. Page routes (2429–2464): exactly-2-segment, `book == "wiki"`, GET/HEAD only
   (else fall through `false`). Catalog cloned from state (2438–2444; `None` →
   `false`). `view` built at 2445. `tail=="all"` → `reader_index_page`;
   `tail=="search"` → `reader_search_page` (q param); else slug lookup in
   `reader_pages` → `reader_page`. Served via
   `send_response(stream, 200, HTML, …, CacheClass::Shell, headers, method=="HEAD")`.

### Responses / redirects / cookies — what machinery exists
- `send_response` (2752–2764) → `response_bytes`/`response_bytes_full`
  (2686–2750): status line, Content-Type/Length, Cache-Control by CacheClass,
  ETag+Vary: Cookie for Shell/Static, **`extra_headers: &[(&str,&str)]` support
  exists** in `response_bytes_full` and via `send_response_extra` (2767–2780) —
  currently used for the one CORS font exception; it is the ready-made channel
  for a `Set-Cookie` on a reader-route response. Plain `send_response` has no
  extra-header parameter.
- `send_redirect` (7880–7895): bare 302, **no header extensibility** — a redirect
  that must also set a cookie cannot use it as-is (cf. `send_redirect_csp`
  4868–4884, the CSP variant, same shape).
- **Set-Cookie machinery exists, but only in the OAuth/Gate layer** (`src/oauth.rs`),
  not in phext_edit's reader code:
  - `Reply::cookie(mut self, value: String)` (oauth.rs:1359–1361) pushes a
    `("Set-Cookie", value)` header onto the Gate Reply; `Reply::write_to`
    serialises Reply headers. Session cookies are sealed by
    `Oauth::issue_session` (oauth.rs:794–812); cookie strings are built by
    `cookie_header(...)` (used e.g. oauth.rs:2196 for clearing PENDING_COOKIE).
  - Cookie **names in use**: `phext_session` (SESSION_COOKIE) and `phext_oauth`
    (PENDING_COOKIE).
  - Cookie request-header parsing: request headers arrive as a
    `HashMap<String,String>` with lower-cased names; `cookies(headers)` helper
    (oauth.rs:2208–2210) = `headers.get("cookie").cloned().unwrap_or_default()`;
    `Oauth::read_session(cookie_header)` (oauth.rs:813) extracts a named cookie
    via `cookie_value(cookie_header, SESSION_COOKIE)` and unseals it.
    `Gate::session(headers)` (oauth.rs:1610–1624) is what reader code calls.
    In phext_edit.rs itself, direct `headers.get("cookie")` appears at **2564**
    (an MCP/oauth-adjacent path) plus test code.
  - **No generic "read an arbitrary named cookie" helper is exposed to
    phext_edit's reader functions** — `cookie_value` is oauth.rs-internal.
    A pull-flag / voted-already cookie for the forum would need either a small
    local parser over `headers["cookie"]` in phext_edit.rs or a new oauth.rs
    helper; setting it would go through `send_response_extra` (200 path) or a
    new redirect variant (302 path).

## 4. AppState, limiter, hosted/private, DemoCatalog

- `struct AppState` — **263–300**; field `feedback_pending: PendingFeedbackLimiter`
  (299), initialised in `AppState::new` (319) as `PendingFeedbackLimiter::new()`.
  Doc (296–298): in-memory only, restart resets it.
- `struct PendingFeedbackLimiter` — **2202–2208**:
  `{ window: Duration, per_key_max: usize, global_max: usize,
     by_key: HashMap<String, Vec<Instant>>, all: Vec<Instant> }`.
  `new()` (2211–2219): window **600 s**, per_key_max **5**, global_max **60**.
  `admit`/`admit_at` (2221–2246): if `by_key.len() > 10_000` clear the map; prune
  entries older than the window; refuse if `all.len() >= 60` or the key's hits
  `>= 5`; else record and return true. **Only use site**: submit_feedback's
  signed-out lane (2381). No other consumer.
- `hosted_phext(&self, name)` — **441–443**: delegates to
  `hosted_phext_file(self.phext_dir.as_deref(), &self.file_path, name)` —
  free fn **7760–7793**: name must pass `phext_name_ok` + not reserved; resolves
  `<name>.phext` inside the hosting dir with canonicalisation (symlink escaping
  the dir is rejected); with no `--dir`, only matches if it is the currently
  open file itself.
- `is_private_name(&self, name)` — **459–461**: `is_private_file(&format!("{name}.phext"))`;
  `is_private_file` (446–448) = membership in `private_books: Vec<String>`, populated
  at startup from `--private` args / `PHEXT_PRIVATE_BOOKS` env
  (`private_books_from`, used at 9712–9713; test at 8344–8348).
  ⚠️ The wikibox service unit in the repo (`~/wikibox-repo/nova-fox/nova-fox-wiki.service`)
  passes **no** `--private` flag; it loads `EnvironmentFile=-…/oauth.env` (not in the
  repo), so the live `feedback` private listing presumably arrives via
  `PHEXT_PRIVATE_BOOKS` in that env file — not verifiable from the repos alone.
- `DemoCatalog` — **964–971**: `{ lattice: MappedLattice, scrolls: usize,
  bytes: usize, file_name: &'static str, media_base: &'static str }`.
  - `DemoCatalog::load()` (973–991): the embedded demo book (`demo_bytes()`),
    file_name `demo.phext`, media_base `/api/demo/media`, plus one injected
    1×1-GIF media scroll pair.
  - `DemoCatalog::load_example_wiki(raw: Vec<u8>)` (996–1002): from hosted
    wiki.phext bytes, **nothing injected or rewritten**, file_name `wiki.phext`,
    media_base `/api/wiki/media`.
  - Startup wiring (9714–9735): if `wiki` is not private and
    `hosted_phext("wiki")` resolves, read its bytes once, build the catalog,
    store `app_state.example_wiki = Some(Arc::new(catalog))`. **Built once at
    startup — the reader serves the startup snapshot, not live wiki.phext bytes.**
- **Does anything read feedback.phext at render time today? No.** Grep of all
  `hosted_phext("feedback")` / feedback-book opens: only submit_feedback (2330,
  resolving the path) and `append_feedback_note` (2278, `MappedLattice::open`
  per submission). Reader rendering reads only `state.example_wiki` (the wiki
  catalog). The feedback book's read surface elsewhere is the generic private-book
  editor/API path (session-gated), never the reader pages. A public post list is
  therefore a **new render-time read** of a book the code currently treats as
  write-only-from-the-reader's-side and private — the forum design must decide
  which scrolls are public (the book home + PENDING/plain notes are currently
  all private, and the book home text says "Nothing in this book is ever shown
  on the wiki", build-wiki.py:337).

## 5. Existing feedback tests (all in phext_edit.rs's inline test module)

Fixture: `serve_reader_fixture(editors)` — **15525–15568**: tempdir with
wiki.phext (front / What's New / Feedback at 1.1.1/1.1.1/1.1.1, …/1.1.2/…, …/1.1.3/…)
and feedback.phext (one scroll, `the feedback book\n`), `private_books =
["feedback.phext"]`, real `handle_request` server on a loopback port.

- **`reader_slug_pages_index_search_and_feedback_form`** — **15571–15734**. The
  two-lane test. Asserts, in order:
  - Slug page 200 + content; signed-in non-editor sees no Edit link; coordinate
    (`?c=`) address dual-serves; nav/All Pages/search chrome and behaviour.
  - Feedback page (signed out) 200: form class, `fox_name`/`note` fields,
    "Send feedback", "no sign-in needed", "never posted on the wiki",
    **trap field `name="website"` present**, form action is
    `/wiki/feedback/submit` and NOT `/wiki/feedback`.
  - Signed-out POST → 302 to `/wiki/feedback?sent=1`; book now contains a
    `PENDING — sent without a sign-in` scroll with the name and note.
  - Trap-filled POST → 302 `sent=1`, book **byte-identical**.
  - Empty-note POST → 302 `notice=empty`, book byte-identical.
  - Per-sender limit over HTTP: 5 POSTs from `X-Real-IP: 198.51.100.23` land
    (`sent=1`); the 6th → 302 `notice=busy`, book byte-identical.
  - Signed-in POST **without** CSRF → **403**, book byte-identical.
  - Signed-in POST with `phext_csrf={TEST_CSRF}` → 302 `sent=1`; note in book
    name-first; earlier scrolls survive; **PENDING count stays exactly 6**
    (1 + 5 unsigned) — i.e. the signed-in note carries no PENDING mark.
  - `GET /wiki/feedback?sent=1` (signed in) shows "Thank you!";
    `GET /wiki/?c=1.1.1/1.1.3/1.1.1&sent=1` (signed out) shows `<h1>Feedback</h1>`
    + "Thank you!"; same address without `sent=1` shows no thank-you.
- **`pending_feedback_limiter_bounds_per_sender_and_window`** — **15737–15749**:
  unit test of `admit_at`: 5 admits for sender-a, 6th refused, sender-b unaffected,
  sender-a admitted again at t0+601 s.
- **`reader_fragment_router_routes_coordinate_fragments_to_slugs`** —
  **15770–15834**: router map includes
  `"1.1.1/1.1.3/1.1.1":"/wiki/?c=1.1.1/1.1.3/1.1.1"`; emitted map equals
  `reader_pages` rendered through `reader_fragment_url`; loop guards present.
- Neighbouring: `reader_edit_link_only_for_a_signed_in_editor` (15752–15766),
  `example_wiki_routes_404_when_no_wiki_is_hosted` (15837–15859),
  `hosted_phext_file_does_not_follow_links_out_of_the_directory` (14977–…),
  `signed_out_example_wiki_is_public_and_other_files_are_readable_but_not_writable`
  (15292–…), private-books arg parsing test (8344–8348).
- **Suite count**: not re-run (per instructions). Baseline from the EE 1543 fix
  record (RESULT.md): `cargo test --bin phext-edit` = **136 passed / 0 failed**
  (was 135/0; the limiter unit test was the +1, and the reader test above was
  extended in place for the unsigned lane).

## 6. Live feedback.phext — current state (pulled EE 1616, read-only)

- Path on awsbox: `/home/wbic16/nova-fox-wiki/data/feedback.phext`
- **Size 1,089 B; sha256 `b5a732648e3b7ec816ddcbde4ab3118bb352da331de3594039d6eec0d72a31c2`**
- (Was 868 B / sha `a69e35c0…` at the EE 1543 deploy + cleanup; +221 B since —
  exactly one new note scroll.)
- **3 scrolls** (coordinate — approx. length in chars — first line only):

| Coordinate | Length | First line |
|---|---|---|
| `1.1.1/1.1.1/1.1.1` | 550 | `# Feedback` (the book home, FEEDBACK_BOOK_HOME from build-wiki.py) |
| `1.1.1/1.1.1/1.1.2` | 218 | `PENDING — sent without a sign-in, waiting for a read` — the only PENDING scroll; this is the post-EE1543 arrival (Will's real note, EE ~1603 per the brief) |
| `1.1.1/1.1.2/1.1.1` | 313 | `TEST · fox wiki-ee1140 · WIKI-1 verification entry` — a plain (signed-in-shaped, no PENDING line) pre-existing verification entry from the EE 1140 era |

- No other scrolls. No upvote/pull markers exist anywhere in the book today.
- For contrast, live wiki.phext: 1,608,061 B,
  sha256 `8bbd01230ea1172acc1db9e485fd2153db891b3d827829c0fe523e07e1dc9c7d`
  (**unchanged** since the EE 1543 deploy), 16 scrolls (12 text pages +
  front image media set at 9.9.9/…).

## 7. Live wiki.phext Feedback page scroll — full current text

Coordinate **`1.1.1/1.1.3/1.1.1`** in wiki.phext (587 chars as stored). Stored
bytes use literal `\u2014` escapes for em dashes (the builder wrote them that
way; `reader_unescape`, phext_edit.rs:1820, decodes them at render time — the
book bytes are never touched). Full text as stored:

```
# Feedback

Welcome \u2014 this is the place to leave a note about the game: what you loved, what went wrong, what you wish were here. Notes in your own words help most, especially when they say what you did, what happened, and what you expected instead.

Write your name and your note in the form on this page, and press Send \u2014 no sign-in needed. Your note goes to the fox team only: it is never posted on the wiki, and we read every one.

Notes become plans, plans become updates, and shipped updates land in What's New.

Thank you for playing, and for telling us what you found.
```

(Trailing newline after the last line, per the builder constant.)

## 8. build-wiki.py — how content changes are made + EE 1543 deploy route

### Content source
- `~/wikibox-repo/nova-fox/build-wiki.py` (367 lines, wikibox@exo `e5d77b5`).
  **There are no per-page source files** — every page's text is a Python string
  constant in this one file:
  - Feedback page (wiki book): **`FEEDBACK_PAGE`, lines 112–121**, mapped to
    `1.1.1/1.1.3/1.1.1` in the `wiki` dict at line 347.
  - Front page `FRONT` (56–96, the other EE 1543 copy change), `SHIPLOG` (98–110),
    plus AGENTS_INDEX / NOVAKOR / RAIDING / HOW_TO_PLAY / THE_REALMS /
    HEART_QUEST / JOY_HOMECOMING / TUNES_DOORS / DEATH; dict at 344–357.
  - Feedback **book home**: **`FEEDBACK_BOOK_HOME`, lines 333–342**, the sole
    scroll of the built feedback.phext: `feedback = {"1.1.1/1.1.1/1.1.1":
    FEEDBACK_BOOK_HOME}` (358). Its text still says "Nothing in this book is
    ever shown on the wiki." (337).
  - Em dashes are written in-source as `\\u2014` escapes (hence §7's stored form).
- Usage (lines 2–9): `build-wiki.py <EE> <outdir>` — writes a **complete fresh**
  wiki.phext (12 scrolls; note: no media scrolls — media exists only in the live
  book) and feedback.phext (1 scroll) to `<outdir>`, with an implode/explode
  round-trip assert per book (360–367). The EE argument is accepted but the
  built bytes do not embed it visibly in these constants.
- ⚠️ Because the build emits whole books, **live books are never replaced
  wholesale**: EE 1543 merged (next section). Any forum-era content change must
  follow the same merge discipline or it would destroy runtime feedback scrolls
  and the wiki's media scrolls.

### EE 1543 merge + deploy route (from local copies in
`~/workspace/nova-fox-restructure/wiki-feedback-fix-ee1543/`)
1. **Hub build/merge** (`hub-build-merge.sh`, runs on hub): scp live
   wiki.phext + feedback.phext from awsbox (`wbic16@100.78.221.38`,
   `/home/wbic16/nova-fox-wiki/data/`) → run
   `python3 ~/wikibox-repo/nova-fox/build-wiki.py 1543 ~/nova-fox-wiki-build-ee1543`
   → `hub-merge-ee1543.py`: explode live + built; replace **only**
   wiki `1.1.1/1.1.1/1.1.1` (front) + `1.1.1/1.1.3/1.1.1` (Feedback) and feedback
   `1.1.1/1.1.1/1.1.1` (home); assert every other scroll byte-identical
   (media included), assert implode∘explode round-trips, assert copy changes
   present/absent as expected; write merged books hub-side.
2. **Stage** (`hub-stage-deploy.sh`, hub): scp to awsbox as staged names —
   binary `~/wiki-repair-app/target/release/phext-edit` →
   `bin/phext-edit.new-ee1543`; merged books → `data/wiki.phext.new-ee1543`,
   `data/feedback.phext.new-ee1543`; build-wiki.py →
   `src/build-wiki.py.new-ee1543`; plus the deploy script itself.
3. **Swap on awsbox** (`awsbox-deploy-ee1543.sh`, runs on awsbox in
   `~/nova-fox-wiki`): sha256-assert all staged files against pinned hashes
   (bin `610b0452…`, wiki `8bbd0123…`, feedback `a69e35c0…`) →
   `systemctl --user stop nova-fox-wiki.service` → backups
   `bin/phext-edit.bak-ee1543`, `data/wiki.phext.bak-ee1543`,
   `data/feedback.phext.bak-ee1543` → `mv` staged files into place
   (bin `chmod 755`, books `chmod 600`) → `systemctl --user start
   nova-fox-wiki.service` → `is-active` check + after-hashes.
   **Service: `nova-fox-wiki.service`** (user unit; WorkingDirectory
   `/home/wbic16/nova-fox-wiki`; ExecStart `bin/phext-edit --dir
   …/data --home wiki.phext --home-coord 1.1.1/1.1.1/1.1.1 --host 127.0.0.1
   --port 8082` per the repo copy of the unit).
4. **Router-fix follow-up** (`awsbox-deploy-bin-ee1543.sh`): binary-only swap,
   same pattern, backup name `bin/phext-edit.bak-ee1543b`, pinned bin sha
   `86b98d29…` (the `d81a7c3` build — the binary live today, per HEAD).
5. Post-deploy cleanup of verification scrolls (`hub-cleanup.py` +
   RESULT.md): service stopped, explode/implode surgery on the hub copy,
   book restored to exactly the deployed 868 B / `a69e35c0…`, backup kept at
   `data/feedback.phext.bak-ee1543-notes` on awsbox.

---

## Build-relevant summary (one screen)

- Extend at: submit branch in `handle_reader_routes` (2421–2428) for
  `POST /wiki/feedback/upvote`; render list by plumbing data from the two
  `reader_page` call sites (2456 / ~3159) into `reader_page` (1638) →
  `feedback_form_html` (1780), spliced at 1757.
- The hosted feedback path is reachable wherever AppState can be locked:
  `st.hosted_phext("feedback")` + `st.is_private_name("feedback")` (2330 pattern).
- No render-time feedback-book reader, no upvote/pull state, no generic cookie
  read/write helper in reader code exists today; `send_response_extra` /
  `response_bytes_full` extra-headers (2697–2780) is the existing channel for
  adding a `Set-Cookie` to a 200, and `send_redirect` (7880) would need a
  variant to set one on a 302.
- Copy that contradicts a public forum lives in **code** (feedback_form_html
  line 1797: "it is never posted on the wiki") and in **content**
  (FEEDBACK_PAGE build-wiki.py:116 "never posted on the wiki";
  FEEDBACK_BOOK_HOME build-wiki.py:337 "Nothing in this book is ever shown
  on the wiki") — all three need revisiting in the forum build.
- Live book state to preserve: feedback.phext 1,089 B / `b5a73264…`, 3 scrolls
  (§6); the PENDING scroll at `1.1.1/1.1.1/1.1.2` is a real user note.
