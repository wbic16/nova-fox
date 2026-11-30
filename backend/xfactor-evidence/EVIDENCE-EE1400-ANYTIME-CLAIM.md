# X Factor anytime claim — evidence sheet (EE 1400–1401)

Will's ruling (house record EE ~1402, verbatim): "they can claim
rewards anytime, not just first login". Stamps in this sheet are
VM-formula EE (the same VM-vs-house offset the design and the
EE 1395 manifest record): the amendment was written at EE 1400,
the live exercise ran at EE 1401.

## Where the first-login binding lived (found, not assumed)

1. **Design text** — X-FACTOR-DESIGN.md §2 wrote activation as a
   login flow ("on a match with no existing grant: the grant
   fires") and §4 bound the moment to it: "The beat fires once,
   on the granting login only."
2. **The shipped game client** — the only caller of the endpoint
   is `xFactorLogin()` (game3.js X-SURFACES block, EE 1350): it
   runs as part of the login sequence, latches its first parsed
   answer for the boot (`xfAnswered`), and presents the identity
   its game token carries (sub + name). Its own header records
   the gap: if the token's payload is not the X identity,
   matching fails safe and nothing renders. A first login via a
   non-X route (D-6), or with a presentation that matched
   nothing, left the registry entitlement with **no claim
   surface after it** — no read that could report an unclaimed
   reward, and no claim verb outside the login read.
3. **The gateway's framing** — `welcome_state`'s contract ("the
   beat fires on the granting login only") and the grant
   record's `via:sso-x-login` named the login as the event.
   Mechanically the EE 1339 check-and-set itself was already
   trigger-agnostic (any authenticated call, grant absent →
   grant + beat); what was missing was the contract: a read
   that reports claimability without side effects, and the
   claim named as an anytime act rather than a login event.

## The amendment (gateway.py, deployed)

POST /api/v2/xfactor now carries two modes on the same
authenticated surface:

- **Claim** (`"claim": true`, or the field absent — the shipped
  login read's shape, behaviour unchanged): the EE 1339
  check-and-set under the same single lock. Exactly once; a
  repeat claim is a no-op that now also **returns the existing
  grant line** (`grant` field). The welcome beat fires at the
  claim, whenever it happens.
- **Read** (`"claim": false`, JSON false only): the same match
  and tier read-back, plus status `claimable` for an entitled,
  unclaimed account (welcome state `claimable`, no beat, no
  copy line). A read writes NOTHING — no grant, no ledger
  mirror, no `learned|` line; the self-healing join belongs to
  the claim (the read branch returns before it).

Surfaces wired, and why: (1) the login read — the design's §2
surface, kept as a claim; (2) the explicit anytime claim —
any authenticated session, not only a login; (3) the
claimable read — so any later surface can learn a reward is
waiting without claiming it. NOT wired: GET /api/game-login
(the hand-off's session asserts the phext.tech identity, not
an X identity the gateway can judge — the recorded identity
gap, D-6) and POST /api/v2/license-session (a license-key
surface; it carries no X identity assertion). No tier state,
no registry row, and none of the 446 dispatched rewards
changed: only WHEN a reward can be claimed.

## Deploy

- gateway.py sha256: before `4f9552428c00f3a36589eeec92587fafc1e093d059797171c28d870c38743b6e`
  (byte-identical local / awsbox, the EE 1340 build) → after
  `130789cc2088c681cea93615d2776aaa469214f96a13435e1d6ae6fa2037d919`
  (local == awsbox `~/nova-phox/gateway.py` after deploy).
- Prior file backed up on-box: `gateway.py.bak-ee1400-anytime-claim`.
- `nova-phox-api.service` (user unit) restarted; health ok
  on-box and via the public route (https://phext.tech/api/v2/health);
  unauthenticated POST /api/v2/xfactor → 401 on-box and public.

## Unit tests (local, this VM)

test_xfactor.py 13/13 (10 EE 1339 tests + 3 new F-GAME-48:
anytime claim OG; non-entitled cannot claim in either mode;
mutual claim-anytime + read purity — a read leaves the
registry byte-identical even with a changed handle).
test_collect.py 12/12; test_gateway.py 14/14 — 39/39 total.

## Live synthetic exercise (awsbox, deployed gateway + real SQ)

Synthetic identities only (accountIds 999000000011/12, handles
xfanytimeog / xfanytimemutual); two synthetic registry rows
seeded, exercised, then removed by full-scroll restore behind
a foreign-line guard (any line the exercise did not write
would have aborted the restore). Driver on-box:
`~/nova-phox/xf_anytime_live.py`. Raw output:

```
pre|1.1.1/1.1.7/1.1.1|d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb|125946
pre|1.1.1/1.1.3/1.1.1|cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1|65
pre|1.1.1/1.1.4/1.1.1|b98fa544c8ee8290a4de443209725e3ca199becbe03067dd140fd55632e2b67f|362
seeded|2 synthetic registry rows; waiting out the 30s registry cache
live|F48 read OG claimable|PASS|status=claimable
live|F48 read wrote nothing|PASS
live|F48 late claim granted + beat|PASS|ee=1401
live|F48 exactly one grant line|PASS|x-factor-grant|999000000011|xfanytimeog|og:true|price:0|revenue:0|ee:1401|via:sso-x-login|registry:1.1.1/1.1.7/1.1.1
live|F48 ledger mirror|PASS
live|F48 re-claim already-granted + grant returned|PASS
live|F48 read after claim standing|PASS
live|F48 non-entitled cannot claim|PASS
live|F48 mutual claim anytime|PASS
live|F48 no token 401|PASS|http=401
cleanup|1.1.1/1.1.7/1.1.1|restored:True|sha:d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb|synthetic-absent:True
cleanup|1.1.1/1.1.3/1.1.1|restored:True|sha:cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1|synthetic-absent:True
cleanup|1.1.1/1.1.4/1.1.1|restored:True|sha:b98fa544c8ee8290a4de443209725e3ca199becbe03067dd140fd55632e2b67f|synthetic-absent:True
live|cleanup byte-for-byte|PASS
verdict|PASS
```

## Cleanup / no-real-grant proof

Post-exercise probe (on-box, after restore): registry
`d7892cd7…` (the EE 1395 dispatch state — the 446 stand),
purchase record `cf5562d4…`, ledger `b98fa544…`, forms
`edf6e76d…`, collectibles index `9e37fb45…` — all byte-identical
to pre-state; no synthetic string remains in any scroll; the
purchase record still holds zero real `x-factor-grant` lines.
No real OG's first claim was touched: every exercise identity
was synthetic, and the two seeded rows were the only writes.
