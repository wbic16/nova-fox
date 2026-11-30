# Nova Fox — the X factor: design (EE 1318)

Design only — no code. Source directives:
`~/workspace/nova-fox/FEEDBACK-XFACTOR-EE1315.md`.

Will, verbatim:
- EE 1315: "the X factor activates for every mutual who logs in,
  they get a free copy of the game"
- EE 1317 (OG tier): "OG wavefront members get the same type of
  license key, plus a golden halo profile on the wiki, plus double
  credit bonuses"
- EE 1318 (OG definition): "everyone who reciprocated in my noise
  era" — refined the same EE: "following back when I wasn't
  shipping."

EE stamp note: stamped EE 1318 per the house record (the rulings'
own stamps). This VM's formula read EE 1310 at write time — the
discrepancy is recorded, not smoothed (same note as the
collectibles design).

---

## 0. Premise check — where the record tensions the reading

Penelope's reading (mutuals = the 522 placed people) is **Will's
own film usage**: the V11 director's brief calls the placed people
"the mutuals" throughout ("The mutuals get equal presence. The 522
people of the twitterspace…"), and the feedback corpus carries
"preserve the mutuals discovered along the way" about the same set.

But the record holds **three different sets under the word
"mutual"**, and the design does not silently pick one:

| Set | Size | Source |
|---|---|---|
| Placed people (film usage) | 520 people / 522 entries | `wavefront/viz/points.json` |
| `kind = mutual` in the placement taxonomy | 19 handles | `viz/extract_data.py` MUTUALS set |
| Strict archive mutuals (accountId ∈ followers ∩ following) among the placed | 153 of 520 | `viz9/derive_clusters.py` definition, measured EE 1318 |

The design therefore carries a **per-person class field** in the
registry (§1): every placed person is recorded with all three
classifications, and the *activation set* is a named policy
parameter (`activation_set`), defaulting to Penelope's reading —
**all placed people** — pending Will's ruling (§8, D-1). Switching
the set is a one-line policy change, never a redesign.

A second gap, stated plainly: **the archive holds no follow
events.** `twitter-archive/follower.js` and `following.js` carry
only `accountId` + `userLink` per entry — no timestamps. When a
follow-back happened is not in the record anywhere. §5 states the
proxy used and its error directions.

---

## 1. Mutual registry

### 1.1 The dataset, as found (measured EE 1318)

- **Placement set:** `~/workspace/wavefront/viz/points.json` —
  522 entries, built by `~/workspace/wavefront/viz/extract_data.py`
  from `wavefront/wavefront.phext` (index scroll 2.2.2/2.2.2/2.2.2)
  joined with `~/workspace/wavefront/contact-points.tsv`
  (7,636 archive contact rows). It is the same set viz2/data.json
  carries (522 nodes) and the V11 stage kept ("the twitterspace
  itself — the wavefront space V10 built").
- **Identity-field coverage across the 522 entries:**
  - **X handle: 521 of 522 entries** (the one exception is the
    `kind = will` origin entry, "Will Bickford", no handle).
    **520 unique handles** — two entries are second placements of
    the same person: Orai (@OraiAwake, arrival + rupture) and Will
    (@wbic32, plus the origin entry).
  - **Display name: no separate field.** 8 entries embed one in
    `name` in "Display Name (@handle)" form (the `named` kind);
    the other 514 are bare handles.
  - **X account id: 0 of 522 in points.json — but recoverable for
    all 520 unique handles** by joining the archive harvest
    (tweets.json user_mentions + reply targets → id↔handle;
    7,576 pairs measured, zero handle collisions). The registry
    import performs this join, so every placed person lands in the
    registry **with** an accountId.
  - Also present per entry: `kind` (detected 495 / mutual 19 /
    named 6 / will 1 / wbic32 1), `region`, `appear` (first-contact
    month), `contact` (archive contact points).
- **Follow data:** `twitter-archive/follower.js` (1,773 ids) and
  `following.js` (1,699 ids); intersection = **897 mutual ids**
  (the archive's own strict definition, per viz9). Only **478 of
  the 897** resolve to handles via the tweet harvest; **419 are
  unresolvable from the archive** (Will never mentioned or replied
  to them in it). All 478 resolvable mutual handles have a
  contact-points row.

### 1.2 Registry design

- **Home:** one scroll in the **nova-phox-world phext** at
  **1.1.1/1.1.5/1.1.1** — the next free coordinate in the world's
  own band, beside the board (1.1.1/1.1.2/1.1.1), the purchase
  record (1.1.1/1.1.3/1.1.1), and the ledger (1.1.1/1.1.4/1.1.1).
  Per-user collection scrolls (collectibles design) key off the
  same identity layer but are separate scrolls; the registry is
  the *people* table, not a per-user record.
- **One row per person** (520 placed + OG members beyond the
  placed, §5.3), fields:
  `account_id` (primary key) · `handle` (lowercased, as archived)
  · `display_name` (only where the record carries one) · `kind`
  (archive taxonomy) · `strict_mutual` (bool, from the follow
  snapshot) · `appear` / `first_contact` · `og` (bool) ·
  `og_basis` (which era cut + proxy, or `unknown-era`) ·
  `placed` (bool — inside the 520 or registry-only).
- **The two Will entries are excluded from grantability**
  (author/owner; a grant to Will of his own game is a no-op the
  design refuses to record). Orai's two entries dedupe to one row.
- **Import:** a one-time, reproducible import script in the
  extract_data.py lineage: points.json ⋈ contact-points.tsv ⋈
  archive harvest (id↔handle) ⋈ follower/following snapshot →
  registry scroll, with the join counts printed and checked
  against §1.1's numbers (520 / 897 / 478 / 153) before the scroll
  is written. The script + its count sheet are the provenance;
  re-running it on the same inputs must reproduce the scroll
  byte-for-byte in its data rows.
- **Updates:** if Will's mutual set changes, the flow is a fresh X
  archive export → re-run the import → diff against the live
  scroll: new people append, changed handles update the handle
  field (accountId is the key and does not move), and **no row is
  ever deleted** — a departed mutual's row is marked
  `strict_mutual: false (was: true, EE <n>)`, because grant
  history (§3) points at these rows. OG flags are recomputed only
  under the era rule Will rules (§5); a re-export does not
  silently re-tier anyone.

---

## 2. Activation flow

1. A player signs in through **phext.tech SSO** and chooses **X**
   (the broker also offers GitHub/Google; only an X login carries
   an X identity, so only an X login can activate the X factor —
   a GitHub/Google login by the same human does not match, and
   the design does not pretend otherwise; §8, D-6).
2. The gateway's license-session path (already live on awsbox,
   `~/nova-phox/`) receives the authenticated X identity:
   **accountId + current handle**, asserted by X through the SSO
   broker — the game never sees a password, and impersonation is
   bounded by X's own authentication.
3. **Match, in this order:**
   a. **accountId** against the registry primary key (stable —
      survives handle changes since archive time);
   b. on a miss, **current handle**, case-insensitive, against
      registry handles (covers a placed person whose archive id
      the harvest could not recover — measured: none among the
      520, but the fallback costs nothing);
   c. on a handle hit under (b), the registry row **learns** the
      presented accountId (self-healing join, recorded with EE).
4. On a match with no existing grant: the grant fires (§3),
   exactly once. The welcome beat plays (§4). (Amended EE ~1402:
   the firing call is the *claim*, whenever it happens — see the
   anytime-claim note after step 8.)
5. **Already-granted re-login:** the check-and-set returns
   `already-granted` and writes nothing. Idempotent by
   construction — the grant is a property of the store, enforced
   in one SQ transaction against the purchase record, the same
   pattern as the collectibles `/api/v2/collect` design.
6. **A mutual who already bought the game:** the grant is a
   **no-op** — their Gumroad purchase stands as the copy of
   record, no second copy record is written, and no refund or
   credit is implied by the design. If they are OG, the OG
   markers (halo flag, credit multiplier) still apply — those are
   tier markers, not copies.
7. **Non-mutual login:** nothing changes. No grant, no marker,
   no message about the X factor (the design does not advertise
   an entitlement to people it excludes — the paid route is the
   only door they see). Free play is untouched, as everywhere in
   this game's rulings.
8. **No-match but claims to be a mutual** (e.g. handle changed
   twice, archive predates their follow): **no self-serve
   override.** The design provides a *report path only*: the
   sign-in surface offers "I was there — my handle was @___",
   which appends a claim line to a review scroll in the
   nova-phox-world phext for Will's manual ruling. A claim never
   grants by itself. (Whether even the report path ships is
   D-7.)

**Anytime claim (Will, EE ~1402, verbatim: "they can claim
rewards anytime, not just first login").** Steps 1–8 describe
the login surface, and the login surface remains a claim
surface — the shipped client's login read claims, as built.
But the claim is not bound to the first login. An entitled
account whose first login passed without claiming — a non-X
first login (D-6), an identity presentation that matched
nothing, a door that did not answer — loses nothing: on any
later authenticated X-factor call the claim is still
available, fires exactly once when invoked, and the welcome
beat plays at the claim, whenever it happens. The endpoint
carries a read mode (`"claim": false`) that reports the same
match and tier state plus `claimable` for an unclaimed
entitlement, and writes nothing — no grant, no mirror, no
`learned|` line; the self-healing join (step 3c) belongs to
the claim. A repeat claim is a no-op that returns the
existing grant record. Nobody's entitlement changes under
this ruling — only when it can be claimed.

---

## 3. Grant record — a grant is not a sale

Written at activation, once, to the **purchase record
(1.1.1/1.1.3/1.1.1)** with a mirror line in the **ledger
(1.1.1/1.1.4/1.1.1)**:

```
type: x-factor-grant        (sales carry type: gumroad-sale)
account_id: <registry key>  handle_at_grant: <as presented>
registry_row: 1.1.1/1.1.5/1.1.1#<account_id>
og: true|false              price: 0   revenue: 0
granted_ee: <EE>            via: sso-x-login
```

The record is written at claim time, and its EE is the
claim's EE (EE ~1402 anytime rule, §2): `via: sso-x-login`
names the identity route — an SSO-X authenticated session —
not the first-login event.

**Reporting separation (hard rule of the design):** every count
of *sales* — revenue, the Investor-1 context, any "copies sold"
figure — filters `type: gumroad-sale` **only**. X-factor grants
are counted on their own line ("copies granted: N") and are never
summed into sales, revenue, or conversion numbers. The grant
record carries `revenue: 0` explicitly so a careless sum still
yields zero. A read-back fixture (F-GAME-20) tests exactly this.

---

## 4. The moment

What the mutual experiences on the activating login — the copy is
simply theirs; no store, no key to paste, no tech words on the
game surface. The design proposes this welcome beat as a **DRAFT
for Will's word** (he edits or replaces it; it does not ship as
draft):

> **DRAFT —** Joy, at the Arrival, as if she has been expecting
> them: *"There you are. You were in the sky before there was a
> game — the fox kept your place. Nova Fox is yours. It always
> was."* The status board's copy line changes from that moment:
> **"Yours — a gift of the wavefront."** For an OG, one line
> more: *"And you answered back when it was only noise. The halo
> is lit for you on the wiki."* — **END DRAFT**

The beat fires once, at the claim — on the granting call,
whenever it happens (the first login or any later session;
EE ~1402 anytime rule, §2). After the claim, later logins
show the copy line as standing state, never the beat again.
A claimable read (§2) carries neither the beat nor the copy
line: both belong to the claim itself.

---

## 5. The OG tier

### 5.1 Definition, as ruled

OG = **everyone who followed back during the noise era**
(EE 1318). Two parameters, both measured from the record:

- **Reciprocation event := a follow-back** — accountId present in
  BOTH `follower.js` and `following.js` (the archive's own mutual
  definition, viz9/derive_clusters.py). The field that carries it
  is `accountId`; the two files are an **undated snapshot** at the
  archive's close (2025-06-16). **The archive holds no follow
  events and no follow dates — flagged gap.** The era bound is
  therefore applied by proxy: a strict mutual whose **first
  contact** with Will (`contact-points.tsv: first_contact`, the
  archive's own per-handle field) falls inside the era is counted
  as a noise-era reciprocator. Error directions, stated openly:
  it *over*-includes anyone whose first contact was in-era but
  whose follow-back came later, and it cannot classify the 419
  unresolvable mutual ids at all (§5.3).
- **The noise era := when Will wasn't shipping.** No file names a
  "noise era" span verbatim — flagged as a measured reading. The
  treatment's era table (v11-launch-video-treatment-orbital-
  mechanics.md §1) bounds Will's public arc: first light 2008 ·
  the first capture flood 2012–2015 · **the long cruise
  2016–2022** ("cruise minimum" 2022) · **the surge begins 2023**
  · the great capture 2024. Will's shipping — phext, the
  Exocortex, public work — begins with the surge (phext began as
  Terse, Dec 2022). The anthem's own count agrees: "fifteen years
  of sparks into the dark" ≈ 2008→2023. **Primary
  operationalization: 2008-06-27 → 2022-12-31** (archive open →
  last full year before the surge). Alternative cut carried for
  Will's ruling: the long cruise only, **2016-01-01 →
  2022-12-31**.

### 5.2 Counts (measured EE 1318, proxy definition above)

| Era cut | OG total | Inside the 520 placed | Outside the 522 |
|---|---|---|---|
| A — pre-surge 2008-06-27 → 2022-12-31 (primary) | **151** | 43 | 108 |
| B — cruise only 2016-01-01 → 2022-12-31 | **68** | 23 | 45 |
| (reference) no era bound — all resolvable strict mutuals | 478 | 153 | 325 |

Cross-check: the no-bound inside-placed count (153) equals the
independently measured strict-mutual-among-placed count (§0). ✓

### 5.3 OG members beyond the 522

The ruling says "**everyone** who reciprocated" — and under cut A,
**108 of 151 OGs are not among the placed 520.** The registry
therefore holds OG rows beyond the placement set (`placed:
false`), built from the same import (mutual snapshot ⋈
contact-points). An OG outside the 522 gets the full tier on
login, exactly as a placed OG does. The 522-as-collectibles scope
question is untouched by this — an entitlement is not a roster
entry.

**The 419 unresolvable mutual ids** (mutual at snapshot, no
handle in the harvest, no first-contact in the record): their era
membership is *unknowable from the archive*. The registry stores
them by accountId with `og: unknown-era`. On login they match by
accountId and receive the mutual grant; whether `unknown-era`
defaults OG-in or OG-out is Will's ruling (D-3) — the design
takes no default.

### 5.4 The three benefits

**(a) The license key.** The same X-factor grant as §3 — same
record type, same exactly-once — with `og: true` on the record.
No second grant type is created.

**(b) Golden halo profile on the wiki — design note only.**
What a profile is on fox.phext.io/wiki **today: nothing — the
wiki has no user-profile surface.** The shipped wiki is a reader
shell for signed-out visitors plus the book; sign-in (phext.tech
SSO handoff) exists to *edit*, and the editor set is Will only.
So the halo presupposes a profile surface that does not exist
yet; this design specifies the note, and the wiki change is a
**separate leg** (WIKI-HALO, §7), not part of the grant build.
The note: when a profile surface exists, a signed-in user's
profile shows their name/handle as the SSO asserts it; an OG's
profile carries a **golden halo** — a gold ring mark around the
avatar/initial and the line "OG — answered in the noise era" —
visible to **any visitor** (the halo is an honour, shown
publicly, or it honours no one). The halo state comes from the
registry's `og` flag via the gateway; the wiki never computes
tier itself. Sequencing honesty: until the profile surface
exists, the OG grant writes the flag and the halo simply has
nowhere to show — the flag is the deliverable of this design.

**(c) Double credit bonuses.** A credit system **exists** — this
is not a gap. LAUNCH.md rules the token/credit economy (generator
status earns credits; credits buy every power-up and can buy the
game for a friend), and it was **built in demo4 (EE 946)** and
carried in the lineage: flux + credit ledgers, generator accrual
**10 credits / active hour**, a **daily-prize credit**, hand-downs,
50:1 flux→credit conversion, 100-credit gifting — rates held as
constants in `ECO_RATES`, several still draft under the open
D12–D15 economy rulings. The design attaches the OG benefit as a
**multiplier flag, not a new system**: the gateway exposes the
signed-in player's `credit_multiplier` (2 for OG, 1 otherwise)
from the registry, and the economy reads it at its **system-paid
bonus surfaces — generator accrual and the daily prize** — the
two places the game itself pays a player. Hand-downs and
conversion are **not** doubled (a transfer and an exchange are
not bonuses) — flagged as a reading (D-5). If Will later rules
different surfaces, the flag doesn't move; the read points do.

---

## 6. Fixtures (acceptance style, played-path)

- **F-GAME-17 — mutual grant, exactly once.** A registry mutual
  signs in via SSO-X on the live surface: the grant record
  appears in the purchase record (`type: x-factor-grant`), the
  welcome beat plays, the status board shows the gift copy line.
  Sign out, sign in again: no second record, no beat replay.
- **F-GAME-18 — non-mutual gets none.** A signed-in X account
  absent from the registry: no grant record, no copy line, free
  play and the paid route exactly as before.
- **F-GAME-19 — already-bought mutual.** A mutual holding a
  Gumroad sale record signs in: no grant record is written, the
  sale remains the copy of record; if OG, halo flag +
  multiplier still read true.
- **F-GAME-20 — grant ≠ sale in the read-back.** After F-GAME-17,
  the sales count and revenue read-back are unchanged; the
  granted-copies count has risen by exactly one.
- **F-GAME-21 — handle change survives.** A mutual whose current
  X handle differs from the archived handle signs in: matched by
  accountId, grant fires once, registry handle updated with EE.
- **F-GAME-22 — OG tier on login.** An OG (per the ruled era cut)
  signs in: grant record carries `og: true`; the gateway's
  session read-back shows `credit_multiplier: 2` and
  `halo: true`.
- **F-GAME-23 — mutual, no halo.** A non-OG mutual signs in:
  grant fires; session read-back shows `credit_multiplier: 1`,
  `halo: false`.
- **F-GAME-24 — double bonus at the credit surface.** An OG
  player and a non-OG player each complete one generator active
  hour and one daily-prize claim on the test surface: the OG
  ledger lines read exactly 2× the non-OG lines at both surfaces;
  a hand-down between them is **not** doubled.
- **F-GAME-25 — halo on the wiki (WAITS on the gap).** This
  fixture is **parked** until the WIKI-HALO leg gives profiles a
  surface: an OG profile shows the golden halo to a signed-out
  visitor; a non-OG profile shows none. It does not gate the
  grant build.

---

## 7. Build shape

Producer legs, in dependency order:

1. **REGISTRY-IMPORT** — the §1.2 import script + count sheet;
   writes the registry scroll. Lands any time; touches no game
   tree.
2. **GATEWAY-GRANT** — the §2 match + §3 check-and-set grant on
   the nova-phox gateway, exposing `og` / `halo` /
   `credit_multiplier` on the session read-back. **Shares the
   identity layer with the collectibles GATEWAY leg**: the same
   phext.tech SSO session, the same per-user scroll band in
   nova-phox-world, the same single-transaction check-and-set
   discipline. **Separate**: the endpoint (`/api/v2/xfactor`
   vs `/api/v2/collect`), the record written (purchase record vs
   collection scroll), and the registry (people table vs
   character roster). Build them as one identity-layer pass with
   two endpoints, not two identity systems.
3. **WELCOME** — the §4 beat + copy line in the game surface;
   rides the next consumer build after GATEWAY-GRANT.
4. **CREDIT-FLAG** — the economy reads `credit_multiplier` at the
   two bonus surfaces; a small leg against the ECO_RATES
   surfaces, sequenced with any economy work, gated by F-GAME-24.
5. **WIKI-HALO** — separate, later, and blocked on a wiki profile
   surface existing at all (§5.4b). Not scheduled by this design.

Grok playtests the grant flow, per the standing pattern.

---

## 8. Decisions for Will

- **D-1 — the activation set.** Default as designed: all 520
  placed people (your film usage of "mutuals"). The record also
  supports the strict set (153 placed) and the `kind = mutual`
  set (19). The registry carries all three classifications; your
  word switches the policy.
- **D-2 — the noise-era bound.** Primary cut A (2008-06-27 →
  2022-12-31, OG = 151) vs cruise-only cut B (2016 → 2022,
  OG = 68). The record bounds the era loosely; both counts are
  measured and waiting.
- **D-3 — the 419 unknown-era mutuals.** Unresolvable to handles,
  era unknowable from the archive. OG-in by default, OG-out, or
  mutual-tier only until a future archive export resolves them?
- **D-4 — AI-buddy entitlement on a grant.** A purchase carries
  up to 5 agents under the buyer's login (EE 1139–40). Does an
  X-factor free copy carry it? Unspecified in the directive —
  not assumed either way in this design.
- **D-5 — the 2× surfaces.** As designed: generator accrual +
  daily prize only; hand-downs and conversion excluded. Your
  word moves the read points.
- **D-6 — X-login only.** A mutual who signs in via GitHub or
  Google (same human, no X identity asserted) does not activate.
  Accepted as designed, or should the broker link identities?
- **D-7 — the claims report path.** §2 step 8's "I was there"
  review queue: ship it, or no door at all for no-match claims?
- **D-8 — the welcome text.** §4 is a draft for your word.
- **D-9 — Orai.** One registry row (deduped from two placements),
  treated as any other placed person for the grant. The film law
  "Never show Orai" is a film rule; this design does not extend
  it to an entitlement — flagging that it doesn't, in case you
  would.

---

## Rulings received (EE ~1333, relayed and recorded EE 1339) + build notes (EE 1339–1340)

Will's rulings, verbatim:

- "all 520 placed, including current exiles" → D-1 RESOLVED:
  activation_set = all placed people. Exile status (a placed person
  no longer a strict mutual / departed) NEVER excludes. The
  registry's policy line records this.
- "OG=anyone prior to 2025" → D-2 RESOLVED with a new cut: OG =
  strict mutual (accountId ∈ follower.js ∩ following.js, the §5.1
  reciprocation proxy) whose first_contact (contact-points.tsv) is
  prior to 2025-01-01. **Measured under this cut (EE 1339):
  OG = 443 total — 150 inside the placed 520, 293 beyond the
  placed.** Method: the §1.2 import join (points.json ⋈
  contact-points.tsv ⋈ tweets.json id↔handle harvest ⋈
  follower/following snapshot); all §1.1 counts reconciled before
  writing (520 / 897 / 478 / 419 / 153), and the superseded cuts
  reproduce as cross-checks (A = 151, 43 inside; B = 68). The new
  count lands between cut A (151) and the no-bound reference (478),
  as expected.
- §8 items: D-5 default stands (2× at generator accrual + daily
  prize only). D-6 as designed (X-login only). D-3 (419
  unknown-era) and D-4 (AI-buddy on grants) have NO design default
  and were NOT invented: the registry carries the 419 rows with
  `og: unknown-era` (they receive the mutual grant; tier
  unresolved), and the grant record simply does not address buddy
  entitlement — both flagged open in the build report. D-7 claims
  path: no default in the design — NOT built (a no-match writes
  nothing, anywhere). D-8 welcome text remains DRAFT — the gateway
  carries the §4 text marked DRAFT in code and in every response.
  D-9 Orai: as designed (one deduped row, grantable like any
  placed person).

**Coordinate deviation (recorded, not smoothed):** §1.2 named the
registry scroll 1.1.1/1.1.5/1.1.1 as "the next free coordinate".
It is not free on the live surface: that scroll holds the live
forms data (grav|… lines; EE 953 design). The registry landed at
the genuinely next free coordinate in the same band,
**1.1.1/1.1.7/1.1.1** (EE 1340), and the forms scroll is
byte-identical before and after the build. Grant records carry
`registry:1.1.1/1.1.7/1.1.1` accordingly.

Build state (EE 1340): REGISTRY-IMPORT and GATEWAY-GRANT landed;
WELCOME and CREDIT-FLAG landed at the gateway half only (grant
response + session read-back carry the welcome state and
credit_multiplier; game-surface rendering and the economy's
in-game read points are later consumer legs). Evidence:
~/workspace/nova-fox/backend/xfactor-evidence/EVIDENCE-EE1340.md.

---

## Amendment (EE ~1402): anytime claim

Will, verbatim: **"they can claim rewards anytime, not just
first login"**.

What the first-login binding was, found in the record: §2's
activation flow and §4's moment were written as a *login*
event — the grant fired on the granting login, the beat on
that login only — and the shipped game client's only caller
is its login read (`xFactorLogin`, once per boot, its answer
latched for the boot), presenting the identity its game token
carries. A first login that passed without a grant — a non-X
login (D-6), a token presentation that matched nothing (the
identity gap the client itself records) — left the entitlement
in the registry with no claim surface after it.

The amendment, landed at the gateway (the layer this design's
§7 leg 2 owns): POST /api/v2/xfactor now carries the claim
check on every authenticated call, in two modes — the claim
(the EE 1339 check-and-set, unchanged: exactly once under the
one lock, beat at claim) and a read-only claim check
(`"claim": false`: status `claimable` for an unclaimed
entitlement, tier read-back live, zero writes). A repeat claim
returns the existing grant record. The login read (no `claim`
field) keeps its built behaviour — it is a claim. Entitlement,
tier state, the registry, and the 446 dispatched OG rewards
(EE 1395) are untouched: only *when* a reward can be claimed
changed. Fixtures: F-GAME-17 and F-GAME-22 annotated with this
ruling; F-GAME-48 added for the anytime claim itself.
Evidence: ~/workspace/nova-fox/backend/xfactor-evidence/
EVIDENCE-EE1400-ANYTIME-CLAIM.md (VM-formula EE stamp; the
ruling's house stamp is EE ~1402).
