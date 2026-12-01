# Email Rate Limits — Nova Phox Gateway (awsbox)

Executed EE 1619 (2026-11-29, CST) — all EE stamps computed as
EE = floor((unix − 1795327200)/420)+1 and cross-checked against the
gateway's own log stamps (its logs also read EE 1619 this session).

## The rule (Will's words)

> "ensure that all email generation is rate-limited and checks for
> DDoS attempts - any requests flowing from the same IP are held for
> a period of time to avoid spam/abuse"

(Will, EE ~1648 per the brief's record; the rule text is verbatim.)

## Leg 1 — Audit: every email-generating path on awsbox

Scope verified on-box at EE 1619: the nova-phox gateway
(`~/nova-phox/gateway.py`, service `nova-phox-api.service`), the
phext.tech SSO session service, and wikibox
(`nova-fox-wiki.service`, fox.phext.io/wiki).

`send_mail` has exactly **two** call sites in the gateway. That is
the whole mail surface.

| # | Path | Trigger | Who can trigger | Identity keyed on (before) | Limits (before) | Flood story |
|---|------|---------|-----------------|---------------------------|-----------------|-------------|
| 1 | Approval email to Will | `POST /api/v2/giveaway` (public claim, email + optional name) | Anyone, unauthenticated | Claimant **email** only for dedup (already-waiting / already-yours); per-IP limiter keyed on the direct TCP peer — which is nginx loopback, so it collapsed to one shared bucket | 10 claims/min per (peer) IP, in-memory; duplicate-email dedup; 1,000 pending cap; 100 approved cap | Each claim with a **fresh email address** sends Will one approval email. Rotating emails = unbounded inbox flood at line rate (the 10/min peer bucket was the only brake, and it was shared by all visitors). No grant consumed, but Will's attention is the target. |
| 2 | Key email to claimant | `GET /api/v2/giveaway/approve?t=<signed token>` | Only the holder of Will's signed, claim+action-bound token (Will, from the approval email) | HMAC token (claim id + action); state machine settles once — re-clicks send nothing | Cap 100 approved; one key per claim, ever | Not publicly triggerable. A leaked token can mint at most the one claim it binds. |
| 3 | Denial note to claimant | `GET /api/v2/giveaway/deny?t=<signed token>` | Same signed-token holder only | Same as #2 | One note per claim, ever (state settles once) | Not publicly triggerable. |
| 4 | "Resend" | — | — | — | — | **No resend endpoint exists in the deployed gateway** (verified: only the two `send_mail` call sites; decide is idempotent). The brief's resend path is Will manually re-sending outside the gateway, or a re-click that by design sends nothing. Nothing to gate. |
| 5 | phext.tech SSO | Login/session (`NP_SESSION_URL` → 127.0.0.1:8080) | — | — | — | **Sends no mail — VERIFIED, not assumed:** the session service is the `phext-edit` binary (same binary family as wikibox); its strings contain no SMTP client (no EHLO/MAIL FROM; the only "smtp" hits are embedded page-content words). It validates sessions; it generates no email. |
| 6 | Wikibox (fox.phext.io/wiki) | Wiki reads/writes, signed-out feedback lane | — | — | — | **Generates no email — VERIFIED:** same `phext-edit` binary, no SMTP client strings; feedback is written to `feedback.phext` on-box, never mailed. (Its existing 5-per-10-min / 60-overall shaping precedent informed magnitudes only.) |

Also checked: `mp_relay.py`, `collect_probe.py`, `xf_anytime_live.py`
in `~/nova-phox/` — no mail code. Other awsbox services were out of
the brief's scope (gateway + SSO + wikibox) and were not audited.

**Key audit finding beyond the brief:** nginx sets `X-Real-IP` /
`X-Forwarded-For` on the gateway proxy locations, but the gateway
ignored them — every limiter keyed on `self.client_address[0]`,
which is always 127.0.0.1 behind nginx. Per-IP limiting was
therefore structurally impossible before this change.

## Leg 2 — Enforcement (deployed EE 1619)

Implemented in the gateway's existing idiom (same shape as
`giveaway_save`: JSON state file, atomic replace, mode 0600;
log lines in the existing style), DKIM signing path untouched
(`NP_DKIM_ENABLED=1` verified still set after deploy).

### Chosen numbers

| Knob | Value | Config | Rationale |
|------|-------|--------|-----------|
| Claims per source IP per hour | **3** | `NP_MAIL_CLAIM_PER_IP_HOUR=3` | Brief's starting number; a human needs 1 (dedup makes repeats free of mail anyway). 3 absorbs a typo/retry without opening a flood lane. |
| Hold length | **1 hour** (3600 s) | `NP_MAIL_HOLD_SECONDS=3600` | Brief's starting number; matches the window, so a held IP's window has fully drained when the hold lifts. |
| Global generated-mail ceiling | **60 / hour** across all IPs | `NP_MAIL_GLOBAL_PER_HOUR=60` | Brief's starting number; equals the wiki feedback lane's overall-limit precedent (60). At the 100-grant cap, 60/hr is far above any legitimate approval+key+denial mix. |

All three are now written explicitly in `gateway.env` (appended at
deploy; no existing line changed).

### Mechanics

- **Source IP, done right:** new `Handler.source_ip()` — trusts
  `X-Real-IP` only when the direct peer is loopback (our own nginx;
  a direct caller cannot spoof it), else the TCP peer. All
  rate-limiter call sites (claim, insert, license) now use it.
  Live proof: the live-verify claim recorded the real egress IP in
  `mail-rate.json`, not 127.0.0.1.
- **Per-IP claim gate with HOLD** (`claim_allowed`, durable):
  claims 1–3 in a trailing hour proceed; the 4th sets
  `hold_until = now + 3600` and is refused; every further request
  from that IP inside the hold is refused. Refusal is the existing
  idiom: HTTP 429 `{"ok": false, "error": "slow down"}`.
- **Aggregate ceiling in `send_mail` itself** (`mail_global_allowed`):
  every generated mail — approval, key, denial — spends one of the
  60 hourly slots, so no present or future mail path can bypass it.
- **Durable state:** `~/nova-phox/mail-rate.json` (mode 0600,
  atomic-replace writes under a lock) holds per-IP hits/holds and
  the global window. A service restart does **not** reset holds —
  proven in the burst test by a fresh process (below).

### Per-path held behaviour

| Path | When held / over ceiling |
|------|--------------------------|
| Claim (public) | **Refused 429 before anything is recorded.** No claim row is written, no pending slot is consumed, no grant is touched, **no email is generated**. A legitimate claim from a held IP is simply not taken — the claimant can retry after the hold (1 h); nothing of theirs is silently swallowed into the book. |
| Approve → key mail (Will's signed link) | **Never per-IP gated** — Will cannot be rate-limited out of his own approvals; the decision always settles and the grant always mints. Only the aggregate ceiling can defer the *mail*: if 60 mails already went out this hour, the key email is spooled to `giveaway-mail/` instead of sent, and the key itself remains in the claims book (state is authoritative, mail is notification — the codebase's existing doctrine), so nothing is lost. |
| Deny → denial note (Will's signed link) | Same as approve: decision always settles; only the note's *sending* can be deferred to the spool by the global ceiling. |
| SSO / wikibox | No mail exists to hold. Unchanged. |

## Leg 3 — Verification evidence

- **Backend suites: 47/47 green** with the patched gateway —
  `test_giveaway` 8, `test_gateway` 14, `test_collect` 12,
  `test_xfactor` 13 (`python3 -m unittest`, OK in 2.1 s).
  Two deliberate test changes, both in `test_giveaway.py` only:
  `setUp` now also calls `gateway.mail_rate_reset()` (the new
  limiter's reset seam), and the cap test resets the limiter before
  its 4th claim — that test exercises the 100-cap, and 4 claims
  from one IP in one test now correctly trip the 3/hour hold.
  No production-behaviour expectation in any test was weakened.
- **Scratch burst (never live):** the patched gateway on an
  ephemeral loopback port, file-mode mail, fake SQ at the module
  seam, claims sent with `X-Real-IP` set per simulated source:
  - 8 claims from one IP → statuses `[200, 200, 200, 429, 429, 429, 429, 429]`
  - exactly **3 claims recorded**, exactly **3 approval mails** —
    held claims recorded nothing and mailed nothing
  - log line: `mail rate: source 203.0.113.77 HELD for 3600s at EE 1619 (3 claims in the hour)`
    (203.0.113.77 is a TEST-NET-3 documentation address)
  - a claim from a **second IP succeeded** during the first IP's hold
  - **normal flow end-to-end:** claim → Will's signed approve link →
    claim approved, key minted, key mail generated (5 mails total:
    4 approvals + 1 key)
  - **hold durability:** a fresh Python process with the same
    `mail-rate.json` reported the held IP still refused and a fresh
    IP allowed (`False True`)
- **Deploy:** on-box backup `gateway.py.bak-ee1619-ratelimit`;
  gateway.py sha256 **before** `fd4d9c06f54525215862eaadeb66c22d77a643960eeb4b8a102abfb61e2f8207`
  → **after** `a054bc1bb46b89b7c2f58bc4380c20ff822b24a98e6fc83bc4f72c6d6f22081b`;
  `nova-phox-api.service` restarted and active; the workspace mirror
  `~/workspace/nova-fox/backend/gateway.py` (byte-identical to the
  deployed file before the change) was updated to the same bytes.
- **Live verify:** `GET /api/v2/health` → `{"ok": true, ..., "sq": true}`;
  one real claim through `https://phext.tech/api/v2/giveaway` in
  Will's test pattern → `{"ok": true, "status": "pending"}`, claim
  **`gw-6a52d90a`** recorded pending at EE 1619, **left PENDING for
  Will to deny** (nothing approved, no grant minted; counts still
  1 of 100 granted). The approval email was generated and accepted
  by MX delivery (no spool file, no failure in the service log),
  the global counter in `mail-rate.json` incremented to 1, and the
  recorded source IP was the real egress IP — per-IP keying works
  live, not just in the scratch test.

## Could NOT verify / plainly stated

- **Inbox placement** of the live approval email (Will's mailbox,
  spam folder or otherwise) cannot be checked from here — only
  that MX transport accepted it with no spool fallback.
- **No resend path exists** to gate (see audit row 4) — if Will
  resends keys by hand outside the gateway, that path is outside
  this rule's enforcement surface.
- Other awsbox services beyond the brief's scope (gateway, SSO,
  wikibox) were **not** audited for mail generation.
- The pre-existing insert/license limiters now key on the real
  source IP too (via `source_ip()`); their magnitudes (120/min,
  60/min) were not changed — they generate no mail and were out of
  the rule's scope.
