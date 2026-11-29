# Giveaway channel — evidence sheet (EE 1403)

Will's direction (house record EE ~1404, verbatim): "Let's add
a giveaway channel like gumroad where it just goes to my email
for approval. Allow up to 100 users to claim via that channel,
then close it." Framing correction (Will, house EE ~1405,
verbatim): "no, email flow is just a way to bootstrap from free
users and validate the thesis". Stamps in this sheet are
VM-formula EE (the standing VM-vs-house offset). Design:
~/workspace/nova-fox/GIVEAWAY-DESIGN.md. Fixture: F-GAME-49.

## What was built (gateway.py, deployed)

Five routes on the existing gateway, riding the nginx
`/api/v2/` proxy block — no nginx change, no webroot install,
no game tree touched:

- GET /api/v2/giveaway — the public claim page (served by the
  gateway, the state owner; plain copy, dark-mode aware, works
  without JavaScript). Open state shows spots remaining and a
  two-field form (email required; name/handle optional).
  Closed state refuses plainly.
- POST /api/v2/giveaway — claim intake (form or JSON). One
  pending claim per email; already-approved emails answered
  "already yours"; per-IP rate limit; pending-queue bound.
  The claim stands PENDING in the operational record and the
  approval email goes to Will.
- GET /api/v2/giveaway/approve|deny?t=<token> — Will's signed,
  single-purpose decision links (HMAC-SHA256 over the gateway's
  token secret; one claim + one action; 30-day expiry; the
  state machine settles each claim once — the second link is
  dead). Opening Approve IS the approval.
- GET /api/v2/giveaway/state — {open, cap, granted, remaining,
  pending}, counts only.
- GET /api/v2/giveaway/uptake — the thesis-validation funnel:
  claims, pending, approved, denied, keys_issued, redeemed
  (read back from the ledger's gift-redeemed lines correlated
  against giveaway-issued hashes), first_sessions (stamped by
  license-session on a giveaway key's first validated connect;
  gateway state only), remaining, open. Counts only.

On approval, under the giveaway lock: cap re-checked (the
101st approval is refused in fact), an NFG key is minted on
the game's own gift-key lane, and `gift-issued|<fnv hash>|
giveaway` is appended to the economy ledger (1.1.1/1.1.4/1.1.1)
— the same issuance record the game itself writes for gift
keys, so the copy validates (license-session, source "gift")
and redeems identically to any gifted copy. The key itself
lives only in the operational record; every phext carries the
hash only. Denial issues nothing and sends a short, kind note.

## Config (server-side only)

Appended to ~/nova-phox/gateway.env (mode 0600) on awsbox:
NP_GIVEAWAY_APPROVAL_EMAIL (Will's account email, sourced from
his own Gumroad account profile; the value appears in no
document and no phext), NP_GIVEAWAY_MAIL_MODE=mx,
NP_GIVEAWAY_CAP=100. State file defaults to
~/nova-phox/giveaway-claims.json (0600, created on first
claim; absent at deploy — no live claims).

## Mail transport — facts and the one caveat

Recon (on awsbox): no MTA exists on the box (no postfix /
sendmail / msmtp, nothing on localhost:25, no SMTP config in
any service env). Outbound TCP is open (Gmail MX answers on
25; submission hosts answer on 587; dig/host present, no
dnspython). The mailer implements three transports: mx
(direct delivery to the recipient domain's MX via a small
stdlib DNS lookup in the gateway — the live default), smtp
(submission, ready when pointed at a provider), and file
(.eml spool — the test transport and the failure fallback for
the other two: a failed send is spooled + logged, never lost;
claim/decision state is authoritative regardless of mail).
Caveat, named plainly: phext.tech publishes no SPF/DKIM
today, so Gmail may folder channel mail as spam until Will
adds DNS records. The approval loop's mechanism does not
depend on it; inbox placement is a DNS step of Will's.

## Deploy

- gateway.py sha256: before `130789cc2088c681cea93615d2776aaa469214f96a13435e1d6ae6fa2037d919`
  (the EE 1400 anytime-claim build, local == awsbox) → after
  `c1ca7d1f5141d0d67cb30077dcf37ced71aad0eba2715587a6e87ba8c1aa30fe`
  (local == awsbox `~/nova-phox/gateway.py`).
- On-box backup: `gateway.py.bak-ee1403-giveaway`.
- Pre-flight: the new build ran on a scratch port against the
  live env (health ok, state open/0/100) BEFORE the service
  restart. `nova-phox-api.service` (user unit) restarted;
  health ok on-box and public; unauthenticated POST
  /api/v2/xfactor → 401 on-box; claim page and state read 200
  via https://phext.tech.

## Unit tests (local, this VM)

test_giveaway.py 8/8 (claim→pending + approval email with both
links; approve→key on the gift lane + key validates + first
session stamps; deny issues nothing; decisions are single and
tokens are action-bound, forged tokens 403; duplicate-email
states; cap closure + refused extra approval at cap=2; uptake
funnel incl. redemption correlation; open page copy).
test_gateway.py 14/14; test_collect.py 12/12;
test_xfactor.py 13/13 — 47/47 total.

## Live synthetic exercise (awsbox, scratch instance)

How the test routing differed from live: a scratch gateway
instance on 127.0.0.1:18943 ran the deployed gateway.py with
NP_GIVEAWAY_MAIL_MODE=file (every message captured as an .eml
in a temp spool — Will received NO test mail),
NP_GIVEAWAY_APPROVAL_EMAIL=approver@gwtest.invalid (a test
sink, not Will's address), NP_GIVEAWAY_CAP=2 (the identical
cap mechanism at 2 instead of 100), a temp claims file, and
NP_PUBLIC_BASE=http://127.0.0.1:18943 so the captured links
ran against the scratch instance. The live service, its env,
and its (absent) claims file were never touched by the
exercise; the only live surface the exercise wrote was the
economy ledger, snapshotted first and restored byte-for-byte
behind a foreign-line guard. All 24 checks PASS:

- ledger pre-image is the EE 1401 state (sha256 b98fa544…)
- 4 synthetic claims stand pending; approval emails carry
  working approve/deny links
- approve → key minted, `gift-issued|<hash>|giveaway` in the
  ledger, the key itself NOT in the ledger, key emailed to
  the claimant, key validates at POST /api/v2/license-session
  (paid, source "gift"), first session stamped
- deny → nothing issued anywhere; kind note emailed
- second approval reaches the cap; a third approval is
  refused ("giveaway is full") and its claim stays pending;
  a new claim is refused with the closed copy and is not
  recorded
- uptake reads claims 4 / pending 1 / approved 2 / denied 1 /
  keys_issued 2 / first_sessions 1 / open false; after a
  synthetic gift-redeemed line, redeemed reads 1
- cleanup: no foreign lines; ledger restored byte-for-byte
  (sha256 b98fa544…); live giveaway state still open, 0
  granted, no live claims file

## Flagged for Will (implemented narrow, per the brief)

Friend login codes (EE ~1371: the first 1,000 buyers get 5
each): giveaway recipients are not buyers — giveaway grants
mint NO friend codes and recipients are not counted toward
the 1,000. Recorded in GIVEAWAY-DESIGN.md; a ruling changes
it as a config/registry step, not a rebuild.
