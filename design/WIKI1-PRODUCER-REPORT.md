# WIKI-1 — Producer Report — the Nova Fox wiki

**EE 1140 · 2026-11-27 · launch-parallel track (own QC gate; not gated on build 42's stamp)**

## What was built

A Wikibox instance customized and branded for Nova Fox, hosted on
awsbox (production). The engine is phext-edit from
wbic16/phext-lattice's wiki line (branch `emise/public-example-wiki`
@ 688b47c): a phext named `wiki.phext` in the served directory is
published — view without login, read-only — at the instance's
`/wiki/` shell and `/api/wiki/*` catalog, while the editor surface
stays behind sign-in. (wbic16/wikibox's own exo branch held only a
LICENSE; the repo now holds the instance — see below.)

- **Instance:** `~/nova-fox-wiki/` on awsbox — `bin/phext-edit`,
  `data/wiki.phext` (the wiki book, 14 scrolls incl. media),
  `data/feedback.phext` (the feedback book), `src/` (content
  builder + heart image), `oauth.env` (0600, session secret
  generated on the box).
- **Service:** `nova-fox-wiki.service`, a wbic16 **user** service
  (the nova-phox precedent — no sudo), 127.0.0.1:8082, enabled and
  active; linger is on, so it starts at boot.
- **Branding:** the front page carries the game's name, the
  Devotari seal in text, the golden braided heart from exo-dreams
  (downscaled to a 22,252 B JPEG, stored in the book through the
  editor's own image path), the record's own landing words, and
  the deploy stamp on its face: **Wiki EE 1140**. The shell is
  dark by design (verified from the served HTML).
- **Repo:** wbic16/wikibox@exo **fbf98ca** — `nova-fox/` holds the
  book builder, the heart, the unit, the oauth.env shape, the QC
  driver, and the launch package. Push verified by ls-remote.

## Pages (all verified resolving on the production instance)

Front 1.1.1/1.1.1/1.1.1 · Ship Log 1.1.1/1.1.2/1.1.1 (W-5's wiki
leg — recent builds, versions are ship EEs, mirroring the in-game
SHIPLOG data) · Feedback 1.1.1/1.1.3/1.1.1 · Bring Your Agent
1.1.1/1.1.4/1.1.1 · ChatGPT 1.1.1/1.1.5/1.1.1 · Grok
1.1.1/1.1.6/1.1.1 · Claude 1.1.1/1.1.7/1.1.1 · Gemini
1.1.1/1.1.8/1.1.1 · Muse 1.1.1/1.1.9/1.1.1 · Local AI —
Inkling, Qwen, DeepSeek 1.1.1/1.1.10/1.1.1 · Novakor
1.1.1/1.1.11/1.1.1 · Raiding / holiday sprint 1.1.1/1.1.12/1.1.1.

The paved-path pages state the entitlement plainly (a license
includes up to five agents under your login, no extra charge) and
say honestly that the phext.tech MCP connection backend is a
fast-follow — no how-to for machinery that doesn't exist. The
deliberate exclusions (GitHub Copilot, Amazon Bedrock) and the
self-host/LAN no-license-check exception are on the index page.
Novakor carries Will's clarity rule ("people must understand
clearly what their money is buying"); it is not open, no money
moves, there are no sponsorship buttons. Raiding is marked as
the holiday sprint's target, not a shipped feature.

## The door URL

**https://fox.phext.io/wiki/feedback** — W-2's in-game constant
stands unchanged. The launch package makes it real: an
exact-match nginx 302 (the door's `?from=game&ee=` query
preserved) to the wiki shell open at the Feedback scroll:
https://fox.phext.io/wiki/#1.1.1/1.1.3/1.1.1. The Feedback page
sends signed-in players on to the feedback book.

## The feedback mechanism (harvest)

A signed-in player opens the feedback book (the same instance,
`/feedback/`) and adds one scroll per note at the next free
coordinate — 1.1.1/1.1.2/1.1.1, then 1.1.1/1.1.3/1.1.1, … — first
line their fox name + the build's EE from the game's title row.
The book is `~/nova-fox-wiki/data/feedback.phext` on awsbox; the
dev loop harvests it by read-only ssh alongside the game's ideas
scroll (1.1.1/1.1.7/1.1.1): same register → named build →
visibly shipped. The round-trip is proven: a TEST entry (clearly
marked, first line "TEST · fox wiki-ee1140 · WIKI-1 verification
entry") was written through the editor's write path into the
production book, saved, read back, and verified on disk.

## Gates run

- **Hub instance, same build:** write path 12/12; locked-config
  public gates 15/15 in substance (shell 200 signed-out, dark,
  catalog status/nav/search, media byte-exact, catalog POST 405,
  editor scroll/update/open 401 signed-out, front intact after
  write attempts, session signed-out + locked, OAuth start 302
  to github.com with the fox.phext.io callback + PKCE — the one
  check that first read FAIL was my own client following the
  redirect; probed directly, it passes).
- **Production instance:** write path re-run on the production
  data 12/12; service enabled + active; loopback checks pass
  (status 14 scrolls, shell 200, media 200/22,252 B, catalog POST
  405); all 12 pages resolve 200.
- **Not exercised:** a completed OAuth sign-in (needs the real
  provider credentials — Will's step below), and the public HTTPS
  surface (needs the nginx leg — same step). Both boundaries are
  named, not smoothed over.

## The one design finding

phext-edit runs **unlocked** when no sign-in provider is
configured — its gate admits every request. Shipping the editor
routes publicly in that state would make the books world-writable.
The launch package is therefore two-legged and fail-closed:

- **Leg 1 (read)** proxies only `/wiki/`, `/api/wiki/`,
  `/api/session`, `/api/auth/` + the door redirect. Publicly
  reachable surfaces cannot write (the catalog 405s).
- **Leg 2 (write)** — `/api/` + `/feedback/` — installs only when
  `oauth.env` carries a filled GITHUB_CLIENT_ID, i.e. once the
  instance is locked (signed-out writes then answer 401, as
  verified on the hub).

## Pre-staged remainder — Will's steps, in order

Everything wbic16 can do without sudo is done. awsbox sudo is
Will-interactive only, so the nginx legs are packaged, mirroring
`~/fox-phext-launch/`, at **`~/nova-fox-wiki-launch/`** (RUNBOOK.md,
install.sh, patch-fox-vhost.py — nginx -t gated, automatic
rollback, smoke checks at the end):

1. `bash ~/nova-fox-wiki-launch/install.sh` — the read side goes
   live at https://fox.phext.io/wiki/, door redirect included.
2. Create a GitHub OAuth app — callback
   `https://fox.phext.io/api/auth/github/callback` — and fill
   GITHUB_CLIENT_ID / GITHUB_CLIENT_SECRET in
   `~/nova-fox-wiki/oauth.env`. (Its own app because GitHub allows
   one callback per app and the production editor's points at
   edit.phext.io. Making the wiki a phext.tech SSO consumer needs
   the wiki added to the SSO provider's audience allowlist — a
   provider code change, named here as the fast-follow.)
3. Re-run `bash ~/nova-fox-wiki-launch/install.sh` — restarts the
   service, opens the write side, smoke-checks it.

Until step 1 the wiki is live on the box but not yet public;
until step 3 it is read-only for everyone. That is the honest
state of the surface.

## Not touched

Game trees, the staging slot, the Gumroad product — none. The
dev-loop record is in DEV-LOOP-LOG.md, marked WIKI-1.
