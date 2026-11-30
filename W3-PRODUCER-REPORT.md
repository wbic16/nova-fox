# W-3 Producer Report — License Key Path End to End (Build 42)

Producer session, EE ~1149–1177, Fri 2026-11-27. Task: the global
server validates the license key ON CONNECT (Will's approved
addition #3, build-42 scope). Deliverables: game-side MR +
gateway change verified hub-side. Nothing deployed to the
production gateway on awsbox; the game was never staged or stamped.

## Verdict

**Landed and gated, with one named Jenkins item open.**
Game side: builds/demo64, commit **3533a98** on exo
(ls-remote verified 3533a9817b9a2f9953311440691f1f67b9f9f8df).
Gateway side: implemented + unit-tested + verified hub-side;
source of record is the workspace file (see below); production
deploy rides the ship leg. MR appended to
~/workspace/nova-fox-restructure/DEV-LOOP-LOG.md (BUILD-42 W-3).

## What was built

### Gateway — POST /api/v2/license-session

Source of record: **~/workspace/nova-fox/backend/gateway.py**
(sha256 cf21b531eedfff77110980251dc1a82b502843f527c392b1f478d3389599a8e0).
Plainly: the gateway's code is **not in the GitHub repo** (the exo
tree has no backend/); it is maintained as this workspace file and
the production copy runs on awsbox (127.0.0.1:18942 behind
phext.tech nginx). Pristine pre-W-3 copy preserved at
gateway.py.pre-w3 beside it.

- Body JSON `{key, name}`; optional Bearer game token. **Read-only**
  (writes nothing) and **never gates entry**: every well-formed
  check answers HTTP 200 with `{ok, checked_at, paid, source,
  reason, message}`; malformed body → 400; per-IP limit 60/min.
  No key = a full free session; validation only confers paid state.
- Reasons mirror the game's vocabulary: `none`, `rejected`,
  `refunded`, `unknown`, `spent`, `offline`.
- **Gumroad keys:** POST https://api.gumroad.com/v2/licenses/verify
  with product_permalink=nova-fox, increment_uses_count=false
  (S-2's established semantics; product id
  FyZ3PzThou8_Xgfzqpz_gw==). Refunded/chargebacked/disputed →
  `refunded`; Gumroad's own failure message is carried verbatim.
  Answers cached by sha256(key): 900 s for a yes, 60 s for a no;
  `offline` never cached. Keys are never logged (sha prefix only).
- **Gift keys** (`^NFG-([A-Z2-7]{4}-){3}[A-Z2-7]{4}$`): judged
  against the economy ledger scroll **1.1.1/1.1.4/1.1.1** read via
  SQ, parsed like economy.js (`gift-issued|hash|giver|ts`,
  `gift-redeemed|hash|name|ts`): not issued → `unknown`; redeemed
  by a different fox → `spent`; issued-unredeemed or redeemed by
  the presenting fox → paid/gift. Python `fnv1a64hex` mirrors the
  game's `giftKeyHash`; parity vector from the game's own
  economy.js: giftKeyHash("NFG-TEST-TEST-TEST-TEST") =
  `b57a9306865978c2`.
- Design correction made during producer review: the ledger's
  gift lines carry FOX names, so the body's presenting-fox name
  wins for ownership; the token's account name is only a fallback
  when the body names nobody.

### Game side — builds/demo64 (delta vs demo57/787bf4d)

- **economy.js:** `flightUnlocked(eco, dragonKilled, sessionPaid)`
  (optional third input); pure helpers `parseLicenseAnswer`,
  `applyLicenseSession`, `LICENSE_REASONS` — a paid answer only
  ever RAISES a free standing to paid, never downgrades a locally
  verified entitlement (the D2 cached-in-save discipline); gift
  keys stored upper-cased; a validated answer clears
  `pendingGiftKey`.
- **game3.js:** `BACKEND.sessionPaid / sessionSource /
  licenseAnswer`; `presentLicenseKey()` POSTs the stored key
  (`eco.entitlement.key || eco.pendingGiftKey`) to
  `${BACKEND.base}/api/v2/license-session` with the login token as
  Bearer and `{key, name: playerName}`; called in the boot chain
  and the 20 s refresh, after `backendFlush()`; once per distinct
  key per boot. Exactly-once: when the presented key was a pending
  gift, success queues `giftRedeemedLine(giftKeyHash(key),
  playerName, Date.now())`. Gates consume the server's word: both
  `flightUnlocked` call sites pass `BACKEND.sessionPaid`;
  `dialIsUnlocked` + the other two `dialRangeUnlocked` call sites
  use `isGenerator(eco) || BACKEND.sessionPaid`. Purse panel
  standing line appends " The global server confirms your key for
  this session." when sessionPaid. NF3 hooks `licenseSession()`
  and `presentLicenseKey()` added.
- **test3.mjs:** 15 new W-3 pins; one pre-existing gdial pin
  amended to the new dial-inputs string (intent — dial judged with
  flight's paid inputs — preserved and extended).
- **probe-w3.mjs** (new): the end-to-end gate, contexts A/B/C.

Build ledger (build3.py --lite): Full index.html **7,343,892 B**
sha256 71a3950023082970eac502cefe2972619da047ed7db77c53a48277c2652229c1;
Lite loader 10,057 B (lite.html sha256
693fa3081c75fb6cbdc9e508a89efc277e201503b0987af6a02f828296c18dec);
phext.gz **407,691 B** sha256
12c24ee54fa9a86be5a69059364530046970b3a2ed108e9d2f5bba60048df829
(phext 1,833,895 B, ratio 0.222, 31 scrolls); NF_SHIP_EE:1081
exactly once per artifact (inherited; producers never stamp).

## Evidence

- **Gateway unit: 14/14** — ~/workspace/nova-fox/backend/test_gateway.py
  (stdlib unittest; SQ + Gumroad faked at module seams; real
  Handler on an ephemeral port; insert-without-token still 401).
- **Hub HTTP legs: 10/10** against a hub gateway instance
  (~/w3-gw/ on aletheia-core: real SQ `sq host 18951` serving
  nova-phox-world.phext, gateway on 127.0.0.1:18952) + the REAL
  Gumroad door: fake key TEST-INVALID-W3-0000 rejected with
  Gumroad's own "That license does not exist for the provided
  product."; TEST gift NFG-IM6W-OG6R-NZVB-5JAQ (hash
  d60a8afe108a2e32, made by the game's own makeGiftKey) issued →
  paid/gift; after a gift-redeemed line naming TESTBUYER-W3, a
  second fox was refused `spent` while the owner still validated;
  no-token insert → 401.
- **Game unit: 809 passed / 0 failed** — re-run on the landed
  demo64 tree (baseline demo57 was 794/0; +15 W-3 pins).
- **probe-w3: 22 passed / 0 failed** (producer-run, EE ~1176,
  fresh fixtures — gift hash a9066173707bde30 — real Chrome, CDP
  Fetch interception relaying https://phext.tech/api/v2/* verbatim
  to the hub gateway instance): A — waiting gift key validates on
  connect, session paid/source gift, standing rises to paid,
  flight opens via "paid", dial range unlocks, gift-redeemed line
  lands on 1.1.1/1.1.4/1.1.1 naming the fox, purchase claim lands
  on 1.1.1/1.1.3/1.1.1, zero page exceptions; B — no key: session
  free, flight shut, realm "nova", playable, zero exceptions;
  C — same gift, second fox: in-game verdict names the spend, the
  gateway refuses `spent` by name, session stays free.
- **Jenkins nova-fox-e2e-w3keys #1** on this tree: **Lite 16/0**;
  **full cdp_test3 80/7** — the 7 names (walking through the drawn
  rift crosses the realm; crossing through the standing door
  reaches Ashfall; the door still stands on the far side — the
  same link; one link, two crossings; portal regression: the veer
  leg's rift opens; portal regression: a ~20° veer through the
  disc crosses (defect 1); harness error: page exception) are all
  inside the standing baseline portal family — one baseline leg
  fewer than the 79/8 lineage set, **no new failure names**.

## The #1 probe failure — root cause (probe bug, not product)

Build #1 recorded W3_RC=1 because probe-w3 crashed/failed its A
and C legs. Two probe-side faults, both found and fixed:

1. **EACCES:** /tmp/w3-setup.json was written 0600 by wbic16; the
   job runs as user `jenkins`. Fixed in ~/w3-setup.py (0644 — the
   file holds TEST tokens for a hub-only test gateway).
2. **URL shadowing:** the probe named its page-URL constant `URL`,
   shadowing the global URL constructor, so the relay's
   `new URL(request.url)` threw "URL is not a constructor" on the
   first request and every relayed call failed — the game stood
   offline in the probe while the identical hand-driven harness
   (diag3) passed. Fixed (PAGE_URL); the relay now logs errors
   instead of swallowing them. The fixed probe is in demo64.

## Open item, named plainly

Re-running nova-fox-e2e-w3keys in Jenkins with the fixed probe
needs a builders-auth trigger. At EE 1153 the producer was
directed never to read /root/ldap-credentials.txt (the REST
token's home), Jenkins' SSH CLI is disabled (port 2222 refused),
anonymous REST is 403, and ~/nf-env/bin/nf-jenkins.sh drives only
the template job (a one-shot cdp_test3 run against ~/nf-repo
trees) — it cannot express this job. The job, its config
(~/w3-job-config.xml on the hub at /tmp/w3-job-config.xml), and
the fixtures prep (~/w3-job-prep.sh, run as wbic16 before the
trigger) are all in place; one triggered build closes the item.
Composition need not wait: unit 809/0, Lite 16/0, the full-set
no-new-names result, and the probe's 22/0 on the identical tree
are all on record.

## Caveats (stated, not smoothed)

- A **positive Gumroad-key leg cannot run pre-publish**: no real
  key exists yet. The Gumroad positive/cache/refunded legs stand
  on unit fakes + the real door's negative verdict. The first
  real-key test is Will's post-publish step.
- Session validation is **read-only** by design; the persistent
  exactly-once grant remains the in-game redemption + purchase
  claim (S-2's discipline), which the probe's context A exercises
  end to end.
- The production gateway on awsbox still runs pre-W-3 code. The
  deploy of gateway.py (this workspace file) to awsbox is a
  **ship-leg action** (Will's sudo class), alongside MP-1's
  gateway pair if it ships. Until then, production clients
  presenting keys get a 404 from /api/v2/license-session and the
  game treats it as an offline answer — free sessions play
  normally; no gate breaks.

## Jenkins re-run — EE 1178 (closer)

nova-fox-e2e-w3keys **#2: SUCCESS** — the open item above is
closed. Triggered via the sanctioned builders REST route after a
fresh w3-job-prep.sh fixtures run: probe-w3 **22/0 in Jenkins**,
lite_e2e **16/0**, full cdp_test3 **83 passed / 8 failed** with
the 8 names exactly the lineage baseline set (no new failure
names), W3_RC=0. Recorded as an addendum to the W-3 MR in
DEV-LOOP-LOG.md.
