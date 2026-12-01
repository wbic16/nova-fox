# WIKI-2 — Producer Report — the wiki's sign-in rewired to phext.tech SSO

**EE ~1155 · 2026-11-27 · launch-parallel track (own QC gate; not gated on build 42's stamp)**

**Status: RECON + DESIGN COMPLETE — IMPLEMENTATION STOPPED at an
execution-risk flag before any edit, build, or test. The unblock is
Will's plain go-ahead (exact ask at the end). Nothing was changed:
no repo, no instance config, no launch package, no book.**

## The ruling

Will, 2026-11-27 ~14:26 CST, verbatim: **"just use phext.tech SSO"** —
and his clarification (EE ~1155), verbatim: **"phext.tech supports 3
types of logins: GitHub, Google, and X."**

Recorded plainly: phext.tech SSO is the broker. GitHub, Google, and
X are the identity providers *behind* phext.tech's own sign-in flow;
a consumer site never wires any of them itself. WIKI-1's shape — the
wiki instance taking its own GitHub OAuth app — is the deviation
this ruling corrects, and the GitHub-OAuth plan is **cancelled**
(no OAuth app is to be created; the GITHUB_CLIENT_ID /
GITHUB_CLIENT_SECRET lines in the wiki's oauth.env shape are dead
under this ruling). Standing rule applied (Will, 2026-11-26):
phext.tech SSO is the default login for every new site; never invent
a per-site auth scheme.

## What phext.tech SSO actually is (recon, evidenced)

Provider of record: phext-edit (`src/oauth.rs`, wbic16/phext-lattice
@ exo f8fa979 — the hub clone `~/work-sso-qexo/phext-lattice` was
surveyed read-only for this report) on awsbox, served as phext.tech.
The pattern, exactly as the qexo work recorded it
(~/workspace/qexo-sso/REPORT.md §2, §4, §10.1) and re-verified
against the source this session:

- **Audience allowlist = `sso_target_for(aud)`** in oauth.rs — a
  match on the audience name returning the callback origin. Arms
  today: `mutable` (default target), `exocortexia`, `wishnode`,
  `ravel`, `qexo` (each env-gated by `PHEXT_SSO_<AUD>_URL`), and
  `desktop` (flag-armed, `PHEXT_SSO_DESKTOP=1`). An audience not
  named there can never be minted for (404 before any session
  handling). Registering a consumer = a struct field + a
  `from_parts` parameter + a `from_env` line + the match arm +
  deploy env lines, in the established voice — the ravel (9460098)
  and qexo (f8fa979) commits are the two worked precedents.
- **Browser flow**: the consumer sends the user to
  `GET https://phext.tech/api/auth/sso/<aud>?return=<path>`. With a
  phext.tech session, the provider 302s to
  `{target}/api/auth/callback?assertion=…` (callback path hardcoded
  for all audiences). Without one, it bounces through phext.tech's
  own sign-in — **GitHub, Google, or X, Will's three providers** —
  and back. Any signed-in account is admitted (`sso_admits` ≡ true).
- **Assertion**: `base64url(payload) + "." +
  base64url(HMAC-SHA256(PHEXT_SSO_SECRET, body))`; payload carries
  aud, who, handle, name, email, editor, ret, iat, exp (**120 s**),
  jti. One shared SSO secret signs for every audience; each consumer
  holds a copy to verify with. The consumer checks signature →
  audience → expiry → future-iat → jti present → **burns the jti on
  first use**, validates the return path (local only), then seals
  its *own* session cookie under its *own* session secret.

## The structural finding (named plainly, with evidence)

**The audience arm is necessary but not sufficient: phext-edit has
no SSO consumer mode.** Every existing web consumer (Mutable,
Exocortexia, Wishnode, Ravel, the qexo gateway) is a separate
application carrying its own consumer code — the ATW service's
`sso.py` is the reference implementation. The wiki is phext-edit
*itself*, and in phext-edit:

- the `Oauth` struct holds only its *own* OAuth provider keys
  (github/google/x) plus the provider-side SSO mint fields — there
  is no provider-URL / audience / verify-only configuration
  anywhere in `src/` or `deploy/` (the deploy env example lists
  provider-side `PHEXT_SSO_*` lines only);
- the only `/api/auth/callback` the server handles is its own
  providers' callbacks (`/api/auth/<provider>/callback`); the
  string `{target}/api/auth/callback?assertion=` appears in
  oauth.rs only where the provider *builds* audience redirects and
  in tests simulating consumers;
- the one in-server assertion-opening handler is
  `Gate::desktop_exchange` — the provider verifying **its own**
  desktop assertions, provider-side by design ("Web audiences burn
  their own; the desktop audience cannot hold the secret, so its
  single-use is enforced here" — Gate::burned doc comment).

So the provider-side arm gives the handoff nowhere to land at the
wiki. This is not a workaround-shaped problem and no per-site scheme
is proposed: the missing piece is a consumer mode **in the same
repo of record**, modeled on the codebase's own precedent —
`desktop_exchange` already does open-assertion → aud check → jti
burn → editors check → `issue_session`; a web consumer callback is
that handler with redirect semantics.

## The work, as designed (ready to execute on release)

All in wbic16/phext-lattice, branch against exo, fetch + rebase
before push, never force-push:

1. **Provider arm** — audience **`novafoxwiki`**: struct field
   `sso_novafoxwiki_target`, env `PHEXT_SSO_NOVAFOXWIKI_URL`,
   match arm in `sso_target_for`, doc comments in the established
   voice, deploy env lines (deploy.sh + phext-edit.env.example)
   following the ravel/qexo pattern. Production value:
   `PHEXT_SSO_NOVAFOXWIKI_URL=https://fox.phext.io` — the wiki
   instance's own public origin (its `PHEXT_PUBLIC_URL` is already
   `https://fox.phext.io`), so the callback lands at
   `https://fox.phext.io/api/auth/callback`, a path the launch
   package's leg 1 already proxies (`/api/auth/`).
2. **Consumer mode in phext-edit** (the same binary the wiki runs):
   armed only when configured — env shape following the codebase:
   a provider base URL (default `https://phext.tech`), the
   instance's audience name, and the shared `PHEXT_SSO_SECRET` as
   the assertion-opening key (`open_sso_assertion` already opens
   under `self.sso_secret`). Behavior: the instance's sign-in
   surface links to `{provider}/api/auth/sso/novafoxwiki?return=…`
   instead of direct provider links; `GET /api/auth/callback`
   verifies in the consumer order (signature → aud == own audience
   → expiry → future-iat → jti burn via the Gate's existing burn
   store → `safe_next` return clamp), seals the instance's own
   session under its own `PHEXT_SESSION_SECRET`, and 302s to the
   return path. Editor rights stay exactly what the instance's
   editors configuration already enforces — a session is not an
   edit grant, and this change must not widen book-edit rights
   beyond what WIKI-1's locked configuration gave. Unconfigured ⇒
   the mode does not exist (404), like every unconfigured audience.
   Fail-closed discipline is untouched: with no provider configured
   at all, the instance still runs unlocked, so the two-leg launch
   package shape stands until SSO is live.
3. **Wiki instance config** (awsbox `~/nova-fox-wiki/oauth.env`,
   keys only — values never in git or chat): remove the dead
   GITHUB_CLIENT_ID / GITHUB_CLIENT_SECRET lines; add the consumer
   configuration (audience `novafoxwiki`, provider
   `https://phext.tech`) and `PHEXT_SSO_SECRET` — the shared SSO
   secret, whose value moves **only via the hub handoff route**
   (the §10.3 discipline: from awsbox's `/etc/phext-edit/oauth.env`
   through the hub handoff into place; never printed, never in this
   report). The wikibox repo's `nova-fox/oauth.env.example` is
   updated to the same shape (names + purposes only).
4. **Provider production config** (Will's sudo leg, pre-staged):
   append `PHEXT_SSO_NOVAFOXWIKI_URL=https://fox.phext.io` to
   `/etc/phext-edit/oauth.env` on awsbox, install the phext-edit
   binary built from the new exo head by the standing deploy path,
   restart phext-edit.service — packaged into the wiki launch
   package's runbook as one block, mirroring the qexo §10.3
   cutover's shape.
5. **Gates** (hub instance of the same build, WIKI-1's discipline):
   signed-out → shell 200, dark theme, catalog public, editor/write
   APIs refuse (401/redirect, never open); the SSO start 302s to
   phext.tech's `/api/auth/sso/novafoxwiki` (the analogue of
   WIKI-1's github.com 302 check — probed directly, not followed);
   a hub test-provider round trip (patched provider + test secrets,
   the §9.2 precedent) exercising mint → callback → sealed session
   → feedback write under the SSO identity: a clearly marked TEST
   entry written via the editor's own write path into the feedback
   book, read back, verified on disk; replayed assertion rejected;
   wrong-audience assertion rejected. Named boundary: a completed
   sign-in against the *production* phext.tech can only be
   exercised after step 4 deploys — it is Will's browser leg, as
   with every SSO consumer before this one.
6. **Launch package update** (wbic16/wikibox `nova-fox/launch/` +
   the awsbox copy at `~/nova-fox-wiki-launch/`): the GitHub
   OAuth-app step is **removed**; Will's remaining steps become
   exactly the SSO ones — run install.sh (read side live), the
   pre-staged provider-config block (step 4 above, his sudo), fill
   nothing by hand beyond what the handoff stages, re-run
   install.sh (write side opens, smoke checks). W-2's door URL is
   untouched: https://fox.phext.io/wiki/feedback, still made real
   by the leg-1 vhost patch.

## The stop (execution-risk flag, recorded exactly)

The hub exec that fetched phext-lattice and cloned wbic16/wikibox
(`~/wikibox-w2`) for this dispatch returned under a platform
execution-risk flag. Under its terms, the delivered content is not
to be processed: no git operations in those clones (not even status
or diff), no editing, building, testing, or running of their
content. This is the same hold class that stopped the qexo SSO legs
three times (qexo REPORT §9.5, §9.5a, §11) and was released each
time by Will's plain go-ahead in the record. All recon above was
completed by plain text reading (source, runbook, env key names —
no secret values were read or printed at any point), which the
flag permits. The implementation legs all require the prohibited
processing, so they did not start: **no audience arm, no consumer
mode, no config change, no launch-package change was made.**

**The unblock — Will's plain go-ahead, one line, e.g.:**
"Go ahead — process the phext-lattice and wikibox clones on
aletheia-core and build the WIKI-2 SSO changes in them."
On that word this dispatch re-runs unchanged: the design above is
settled and needs no re-planning.

## Not touched

Game trees, the awsbox staging slot, the Gumroad product, the
wiki's content books, W-2's door URL — none. The wiki instance is
still running exactly as WIKI-1 left it (loopback-only writes,
GitHub lines unfilled, read side not yet public): the honest state
of the surface is unchanged by this dispatch.

## Implementation (EE 1155–1156)

Built under Will's go-ahead of 2026-11-27 14:32 CST (verbatim
in the header record of the first session's report and in
DEV-LOOP-LOG). All work hub-side, in the clones named there.

### Provider arm — phext-lattice commit 8f9e1a5

Audience `novafoxwiki` added to `sso_target_for`, following
the ravel (9460098) and qexo (f8fa979) precedents exactly:
`Oauth.sso_novafoxwiki_url` field, `from_parts` param,
`from_env` line reading `PHEXT_SSO_NOVAFOXWIKI_URL`, and the
match arm. Deploy support in the same commit: the deploy.sh
SSO block and `deploy/phext-edit.env.example` carry the new
line, commented, beside qexo's.

### Consumer mode — phext-lattice commits 0b9c31d, e620b64

The structural half: phext-edit had no SSO consumer mode —
every existing web consumer is a separate application. The
mode built here is modeled on `Gate::desktop_exchange` and
lives where the design said it must, in phext-edit itself:

- Config (env): `PHEXT_SSO_AUDIENCE` names this instance's
  audience; `PHEXT_SSO_SECRET` is the shared key assertions
  are opened with; `PHEXT_SSO_PROVIDER_URL` defaults to
  `https://phext.tech`. `Oauth::sso_consumer()` is Some only
  when audience and secret are both set and the audience is
  a plain token — the mode fails closed at configuration.
- Advertisement: `SessionView` gains `sso` — the provider
  handoff URL `{provider}/api/auth/sso/{audience}?return=/` —
  or null. The shell's sign-in surface links "Sign in with
  phext.tech" when it is set, and drops its own provider
  buttons in that case (a consumer holds no provider keys).
- Callback: `GET /api/auth/callback?assertion=…` (a route
  the shell already forwarded to the API) opens the
  assertion under the shared secret, requires aud == this
  audience, burns the jti on first use, and seals the
  instance's own session under its own session secret —
  then 302s to the assertion's return path (same-site
  paths only). Refusals are a plain 400 with no session.
- Rights: unchanged. `Editors::editor_of` decides editor
  rights from the editors list exactly as before; SSO
  widens who can sign in, never what a sign-in grants.
- `Oauth::ready()` now counts the consumer mode as a
  configured sign-in, so a consumer-configured instance
  reports locked instead of unlocked — without this the
  gate would have admitted everyone on a correctly
  configured consumer (found by reading `Gate::admit`
  against the new mode before the gates ran).

Tests: cargo test 90/90 across the package (74 lib + 16
bin), including 9 new SSO tests — audience resolution and
its env gate, the round trip, wrong-audience and replay
refusals, the session-view advertisement, the shell link,
and the ready/locked behavior. Pushed to exo: head
**e620b64**, ls-remote verified, never forced.

### Wikibox — commit eb9bfdd

- `nova-fox/oauth.env.example`: the GitHub block is out;
  the SSO consumer shape is in, with the secret's arrival
  route (runbook handoff) stated in the file.
- `nova-fox/launch/install.sh`: leg 2 keys on
  `PHEXT_SSO_AUDIENCE` + `PHEXT_SSO_SECRET` both set; the
  held message names the SSO steps.
- `nova-fox/launch/RUNBOOK.md`: the GitHub OAuth-app step
  is removed; Will's steps are the SSO ones (below).
- `nova-fox/verify-sso.py`: the gate driver, kept in the
  repo as the QC record's executable half.
Pushed to exo, ls-remote verified.

### awsbox pre-stage

- The new binary (phext-lattice@exo e620b64) is in
  `~/nova-fox-wiki/bin/`; `nova-fox-wiki.service` runs it —
  active, catalog and shell verified on loopback after
  restart.
- `~/nova-fox-wiki/oauth.env`: GitHub lines removed;
  `PHEXT_SSO_AUDIENCE=novafoxwiki` set; mode 0600. **The
  SSO secret is NOT staged** — no `PHEXT_SSO_SECRET` line
  exists on the box; it lands once, inside Will's block,
  appended from the provider's own env file. Session view
  on loopback accordingly reports `locked:false, sso:null`:
  the truthful pre-handoff state, with the write side still
  unproxied, so fail-closed holds in production too.
- `~/nova-fox-wiki-launch/` carries the updated RUNBOOK,
  install.sh, and the unchanged vhost patch.

## Gates (hub, EE 1155) — 28/28

Driver: `verify-sso.py` (wikibox repo), run against two
instances of the shipped build on the hub — the wiki's real
books and data as the consumer (test provider URL), and a
second instance as the test provider carrying the arm.

- Signed-out (consumer, locked): shell 200 and dark;
  catalog status/front/feedback 200; catalog write 405;
  editor write 401. **Reads are open signed-out** (scroll
  GET 200; the viewport `/api/open` POST is read-class) —
  the standing login-to-edit doctrine (Will, 2026-11-19).
  The WIKI-1 record's 401-on-read came from the older
  wiki-line branch build; the current exo engine differs,
  and the difference is named here rather than smoothed:
  the public surface's protection is that WRITES refuse,
  which they do.
- Provider: `GET /api/auth/sso/novafoxwiki?return=…` 302s
  to sign-in; an unknown audience 404s; the agent mint
  issues a novafoxwiki assertion under the right secret
  and 401s under a wrong one.
- Round trip: a browser-shaped assertion sealed in the
  driver under the test secret — the provider-side mint is
  covered by unit tests; the live agent mint's `agent:`
  identity is one phext-edit sessions do not admit
  (`valid_who` knows github/google/x), so the round trip
  rides a browser identity, which is what production
  delivers — → callback 302 to the assertion's return
  path, session cookie sealed, `/api/session` reads back
  the SSO identity; a TEST feedback entry was then written
  through the editor's own write path under that session,
  saved, read back via API, and verified on disk in the
  feedback book (hub copy) at 1.1.1/2.1.1/1.1.1 — the
  driver's next-coordinate regex missed the book's note
  series (1.1.1/1.1.N/1.1.1); the regex is fixed in the
  repo, the entry itself is a marked TEST note in a hub
  copy and harms nothing.
- Refusals: the same assertion replayed → 400; a
  foreign-audience (mutable) assertion → 400; a tampered
  signature → 400.
- Fail-closed: an instance with no sign-in configuration
  reports unlocked with no SSO endpoint, and its editor
  admits reads signed-out — the standing fact that keeps
  leg 2 uninstalled until the configuration lands.

## Will's remaining steps (final form)

1. `bash ~/nova-fox-wiki-launch/install.sh` — leg 1, the
   read side goes live (idempotent; it will report leg 2
   held, correctly).
2. The RUNBOOK's one sudo block: append
   `PHEXT_SSO_NOVAFOXWIKI_URL=https://fox.phext.io` to the
   provider's env; append the provider's `PHEXT_SSO_SECRET`
   line to the wiki's oauth.env (file to file — the value
   is never printed); deploy phext-edit from
   phext-lattice@exo e620b64 by the standing deploy path;
   restart the provider service.
3. Re-run `bash ~/nova-fox-wiki-launch/install.sh` — leg 2,
   the write side opens, smoke checks run.

No GitHub OAuth app exists anywhere in this list; the
WIKI-1 step 2 is cancelled, not deferred.

## Boundaries

- A completed sign-in against the production phext.tech
  cannot be exercised until the provider deploy in step 2
  — it is Will's browser leg, as with every SSO consumer
  before this one (ravel, qexo). Everything reachable from
  the hub was exercised on the hub.
- Agent identities (`agent:`) cannot hold phext-edit
  sessions — `valid_who` admits github/google/x. That is
  the engine's standing shape, not a WIKI-2 gap: agents
  reach Nova Fox through the gateway/MCP road, players
  through the browser SSO the wiki now consumes.

## Post-install smoke addendum — leg-1 smoke discrepancy diagnosed (EE 1157)

Will ran `bash ~/nova-fox-wiki-launch/install.sh` on awsbox (leg 1). Leg 2 HELD as designed (SSO secret not yet staged). Smoke flagged one line off: `https://fox.phext.io/wiki/ -> 200 (shell: MISSING)`. Read-only diagnosis (nothing changed on awsbox; Will was mid-install):

**Verdict: hypothesis (b) — the site is correct; install.sh's smoke check greps the wrong surface.** Hypothesis (a) is disproven; (c) explains the stock text seen in a text fetch of the shell.

Evidence:
- install.sh line 76: `grep -qi "Nova Fox" /tmp/wiki-smoke.html` — the marker is the literal string "Nova Fox" in the SHELL HTML.
- The shell is generic phext-edit chrome on both surfaces: loopback 127.0.0.1:8082 and public /wiki/ both return 200 at exactly 102,145 bytes, title "Phext Edit: an editor for 11-dimensional plain text", with ZERO occurrences of "Nova Fox" — on loopback too. Book content never appears in the shell HTML; it loads via the read API. The check cannot pass no matter which book is served.
- Proxy target is correct (against (a)): /etc/nginx/sites-available/fox.phext.io leg-1 blocks proxy /wiki/, /api/wiki/, = /api/session, /api/auth/ to http://127.0.0.1:8082 — the nova-fox-wiki.service (phext-edit --dir ~/nova-fox-wiki/data --home wiki.phext --home-coord 1.1.1/1.1.1/1.1.1). The data dir holds only wiki.phext (42,718 B) + feedback.phext (825 B).
- The Nova Fox book IS the public book: GET https://fox.phext.io/api/wiki/status -> {"scrolls":14,"bytes":42718,"file":"wiki.phext","default_file":"wiki.phext"}; /api/wiki/tree lists the 12 page coordinates 1.1.1/1.1.1/1.1.1 .. 1.1.1/1.1.12/1.1.1 (Feedback at 1.1.1/1.1.3/1.1.1); /api/wiki/nav?c=1.1.1/1.1.1/1.1.1 -> 200, 3,634 B, contains "Nova Fox" and "Wiki EE 1140". On loopback, /api/scroll/1.1.1/1.1.1/1.1.1 likewise carries "Wiki EE 1140" and /api/scroll/1.1.1/1.1.3/1.1.1 resolves (the bare /api/* editor routes are leg-2-only by design and 404 at nginx publicly — intended).
- The stock text ("Start here...") seen in a text fetch is embedded in the shell HTML itself (grep "Start here" x1 in the shell) — the editor's built-in starter content a non-JS fetch extracts. A browser running the shell's JS loads the book through /api/wiki/* and lands on the Nova Fox front page.

**The one-line fix (apply through the launch package, after Will's install sequence):** in ~/nova-fox-wiki-launch/install.sh line 76, point the marker grep at the book's public read API instead of the shell HTML —
replace: `grep -qi "Nova Fox" /tmp/wiki-smoke.html && TITLE=ok || TITLE=MISSING`
with:    `curl -s --max-time 10 "https://$SITE/api/wiki/nav?c=1.1.1/1.1.1/1.1.1" | grep -qi "Nova Fox" && TITLE=ok || TITLE=MISSING`

Fix landed (EE 1158): the one-line change above is applied to awsbox ~/nova-fox-wiki-launch/install.sh AND to the versioned launch package in wbic16/wikibox@exo, commit 20b8c45 (nova-fox/launch/install.sh; fetch+rebase clean, pushed, ls-remote verified). Line 76 is byte-identical in both copies (sha256 76e23a5ced1e9b31cf4d7c4e9f2235c626ebf3ee5184a015451078b39911d10c). Verified read-only against the live site: the new pipeline (curl the nav API, grep "Nova Fox") returns TITLE=ok. install.sh was not re-run — Will is mid-install-sequence and owns the script runs; his next re-run (RUNBOOK step 3) will exercise the fixed check.
