# Giveaway channel — design (EE ~1404 direction; EE ~1405 framing correction)

Fixture: F-GAME-49 (ACCEPTANCE-FIXTURES.md). Gateway leg; no game
tree is touched. Stamps: Will's rulings are cited at house EE;
build/deploy stamps in the DEV-LOOP-LOG entry are VM-formula EE
(the standing ~2-epoch offset between the two clocks).

**Mail status (EE 1651):** SPF/DKIM/DMARC are live and aligned
(the EE 1403 recon below predates them). The EIP/reverse-DNS route
to better placement was **DROPPED by Will's word** (EE 1651:
"drop any EIP bs for now - deal with it") — it is not a pending
step of anyone's. Placement is handled gateway-side: cleaner mail
shape + a plain spam-folder note in the claim flow and key mail.
Record: ~/workspace/nova-fox-restructure/mail-mitigation-ee1651/RESULT.md.

## Purpose (Will's words govern)

Will (EE ~1404): "Let's add a giveaway channel like gumroad
where it just goes to my email for approval. Allow up to 100
users to claim via that channel, then close it."

Framing correction (Will, EE ~1405, verbatim): "no, email flow
is just a way to bootstrap from free users and validate the
thesis".

So: **the channel is a bootstrap.** It seeds the player base
from free users, gated by Will's email approval, so the game's
thesis can be validated with real players. It is NOT primarily
a payment-flow validation harness, and nothing in the design
treats it as one:

- The claim path is optimized for **low friction for free
  users** — an email address is the whole ask; a name or
  handle is optional; no account, no login, no payment, no
  JavaScript required.
- The approval email is **Will's control point**, not a
  checkout simulation: one click on a signed link approves or
  denies. There is no dashboard and no other ceremony.
- The **uptake record is a first-class output** of the
  channel: claims, approvals, denials, keys issued,
  redemptions, and first sessions stand counted in one
  aggregate read (GET /api/v2/giveaway/uptake, counts only —
  no personal data). That funnel is what validates the
  thesis, so it is built as carefully as the claim path.
- The grant still travels the **standard entitlement path**
  (below) — for uniformity, not as the purpose: a giveaway
  copy is a real copy, indistinguishable downstream from any
  other licensed copy.

## Where the claim surface lives, and why

The gateway serves the claim page itself:
**GET https://phext.tech/api/v2/giveaway** — one small page,
plain words, no tech talk, age-appropriate, UI super simple
(Will's standing standards for player-facing copy). It rides
the nginx `/api/v2/` proxy block that already fronts the
gateway, so the channel opens with the gateway deploy: no
webroot install (installing is Will's step), no nginx change
(also Will's), and no waiting on a consumer ship.

Why not a page in the game tree: the page must read live
channel state at serve time (open/closed, spots remaining)
and post to the gateway that owns that state; serving it from
the state owner keeps one surface, one deploy, no cross-tree
coupling. A link to this page from the game site or the wiki
is a one-line follow-up whenever Will wants it; the channel
does not depend on it.

## The flow

1. **Claim** — POST /api/v2/giveaway (form or JSON): email
   (required), name/handle (optional). Guards: one pending
   claim per email (a repeat is answered "already waiting");
   an email that already holds a giveaway grant is answered
   "you already have a copy"; a per-IP rate limit (10/min)
   and a pending-queue safety bound (1,000). The claim is
   recorded PENDING in the gateway's operational record, and
   the approval email goes to Will.
2. **Approval email** — to the approval address configured
   server-side (NP_GIVEAWAY_APPROVAL_EMAIL in the gateway's
   0600 env file on awsbox; the address itself appears in no
   document and no phext). Subject names the ask; the body
   carries who is asking (email + name/handle as given), the
   claim's EE, the running count (n of 100 granted), and two
   signed, single-purpose links: Approve / Deny. The
   signature is HMAC-SHA256 over the gateway's existing token
   secret; a link binds one claim + one action and expires
   in 30 days. Opening the Approve link IS the approval.
3. **Approve** — under the giveaway lock: the claim must
   still be pending (a decided claim's other link is dead —
   the confirmation page says what already happened), and
   the approved count must be under the cap (an approval
   that would exceed it is refused — the 101st approval is
   impossible in fact, not just by intake closure). The
   gateway mints a license key on the game's own gift-key
   lane (below), appends the issuance to the economy ledger,
   marks the claim approved (key + hash + EE), and emails
   the claimant their key with plain instructions.
4. **Deny** — the claim is marked denied; nothing is issued;
   the claimant receives a short, kind notice.
5. **Close** — when the approved count reaches the cap, the
   channel is CLOSED: the claim page stops accepting claims
   and says so plainly; the state and uptake reads report
   closed. Pending claims at close time stay pending in the
   record (they can no longer be approved — the cap refuses
   them — and Will can see them in the uptake counts).

## The grant vehicle: the gift-key lane of the one license door

A grant IS a license (Will, EE ~1396). The game has exactly
one license door (POST /api/v2/license-session) with two
lanes: Gumroad keys, judged at Gumroad's own verify door;
and gift keys (NFG-…), judged against the economy ledger.
A locally minted key can only travel the gift lane — a
Gumroad-format key invented here would fail Gumroad's door,
which is the one thing a design must never fake. So on
approval the gateway mints an NFG key exactly as the game
itself mints gift keys: 128-bit base32 in the NFG-XXXX-…
shape, its FNV-1a-64 hash (the game's own giftKeyHash
commitment) appended to the economy ledger (1.1.1/1.1.4/1.1.1)
as `gift-issued|<hash>|giveaway`. From that moment the
giveaway copy is indistinguishable from a gifted copy:
it validates at connect (source "gift"), and the in-game
redemption writes the same gift-redeemed line and purchase
claim, exactly once (S-2 semantics). Same entitlement, same
claim/redeem surfaces — differing only at intake, which is
Will's inbox instead of a cash register.

The key itself is stored only in the gateway's operational
record (0600, server-side) so a lost email can be re-sent by
hand; every phext carries the hash only — the grant-record
norm the purchase record and ledger already use.

## The cap

100, counting **approved grants** through this channel (the
reading stated in the dispatch brief; the record supports no
other — a claim is not a copy given, an approval is). The
count is derived from the operational record's approved
claims and cross-checkable against the ledger's
`gift-issued|…|giveaway` lines. Cap value is server config
(NP_GIVEAWAY_CAP), so the test exercise can run the identical
mechanism at cap 2 without touching the live count.

## The uptake record (first-class output)

Per claim, the operational record carries the lifecycle:
claimed (EE + time), decided (EE + approve/deny), key issued
(EE), first session (EE — stamped by the license-session
surface the first time a giveaway key is presented and
validates; gateway state only, no phext write). Redemption
is read back from the ledger itself: the uptake read
correlates `gift-redeemed` hashes against the giveaway-issued
hashes, so the redemption count is the game's own record,
not a gateway guess. GET /api/v2/giveaway/uptake returns the
aggregate funnel — claims, pending, approved, denied,
issued, redeemed, first sessions, spots remaining, open/
closed — counts only, no personal data, safe to leave
public: it is the thesis-validation instrument panel.

## Email transport — the facts of the box

Recon (EE 1403, on awsbox): the box has **no mail transport
today** — no MTA (no postfix/sendmail/msmtp), nothing on
localhost:25, and no SMTP configuration in any service's env.
Outbound TCP is open: Gmail's MX answers on port 25 and
submission hosts answer on 587. The gateway's mailer
therefore supports three transports, chosen by server config
(NP_GIVEAWAY_MAIL_MODE):

- **mx** (the live default): direct delivery to the
  recipient domain's MX, resolved by a small stdlib DNS
  lookup in the gateway (the gateway is stdlib-only by
  doctrine), From: giveaway@phext.tech
  (NP_GIVEAWAY_FROM). Named plainly: phext.tech currently
  publishes no SPF/DKIM, so Gmail may folder these messages
  as spam until Will adds DNS records — deliverability
  polish is a DNS step of Will's, not something code can
  conjure. The mechanism (the approval loop itself) does not
  depend on it.
- **smtp**: submission via a configured host/port with
  STARTTLS and an optional auth secret file — ready the day
  Will points it at a mailbox provider.
- **file**: each message written as an .eml file to a spool
  directory — the test transport, and the **failure
  fallback** for the other two: any send failure spools the
  message and logs it, so an approval request or a key is
  never silently lost; the claim/decision state is
  authoritative regardless of mail.

## Privacy

Claimant email addresses live only in the gateway's
operational record (giveaway-claims.json, mode 0600, in
~/nova-phox on awsbox) and in the mail spool when a send
falls back. No phext carries an email address; the ledger
carries key hashes only. The public state/uptake reads carry
counts only. The approval address is server config, named
in no document.

## Flagged for Will (not decided here)

**Friend login codes.** Will's EE ~1371 ruling gives the
first 1,000 *buyers* 5 login codes each to give to friends.
Whether giveaway recipients — who are not buyers — count
toward that 1,000, or themselves receive friend codes, is
unruled. This build implements the narrower reading:
**giveaway grants do not mint friend codes, and giveaway
recipients are not counted as buyers.** Their one key is
their copy. If Will rules otherwise, the change is a
registry/config step, not a rebuild.

## Atomicity, stated plainly

Same discipline as collect and xfactor: SQ's REST surface
has no multi-op transaction, so each claim decision runs
whole under a single-process lock (_giveaway_lock): state
read, cap check, ledger insert, state write (temp file +
rename). The state file is the authority for claims; the
ledger insert is the grant of record; if the ledger insert
fails, the claim stays pending and the approver sees a
"try again" page — no half-grants.
