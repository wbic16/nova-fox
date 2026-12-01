# X Factor backend (Part A) — evidence sheet (EE 1339–1340)

Producer leg: REGISTRY-IMPORT + GATEWAY-GRANT + WELCOME (gateway half)
+ CREDIT-FLAG (gateway half), per X-FACTOR-DESIGN.md §7 legs 1–4 and
Will's EE ~1333 rulings (relayed EE 1339). Raw on-box outputs:
`onbox-outputs.txt` beside this file (awsbox
~/nova-phox/xfactor-import/{run1,run2,verify,live-test,pre-state}.txt).

## Registry import — count sheet (measured, verified before write)

Join: points.json ⋈ contact-points.tsv ⋈ tweets.json harvest ⋈
follower.js/following.js. All design §1.1 numbers reconcile —
522 entries / 520 unique placed people / 1,773 followers / 1,699
following / 897 mutual ids / 7,576 harvest pairs (0 collisions) /
478 resolvable / 419 unknown-era / 153 strict-among-placed.
Cross-checks of the superseded cuts also reproduce: cut A
(pre-2023) = 151 (43 inside placed), cut B (cruise 2016–2022) = 68.

**OG under Will's D-2 cut (strict mutual ∧ first_contact <
2025-01-01): 443 total — 150 inside the placed 520, 293 beyond.**
Registry rows written: 1,232 (520 placed + 293 OG-beyond-placed +
419 unknown-era). The two Will entries dedupe to one row,
grantable: false; Orai dedupes to one row (D-9).

## Registry manifest

- Scroll: nova-phox-world **1.1.1/1.1.7/1.1.1** — DEVIATION from the
  design's named 1.1.1/1.1.5/1.1.1, which holds live forms data
  (sha256 edf6e76d… before AND after this build — untouched).
- Run 1 (EE 1340): written. Run 2: unchanged, 0 written.
  Verify-only: live data rows == generated data rows.
- Manifest SHA-256 (whole scroll, header ee1340):
  `cb88bf4119ffe9cf7275d5189e0f0152cce11c9d35765e0b5d5f1edf35623686`
  (125,825 bytes, 1,232 person rows; data rows carry no EE, so they
  reproduce byte-for-byte on any re-run; the header EE is reused
  when rows are identical, per the collectibles discipline).
- Public read-back via https://phext.tech/api/v2/select confirms
  header `mutual-registry|1232|ee1340` + policy line + 1,232 rows.

## Gateway

- `gateway.py` sha256 `4f9552428c00f3a36589eeec92587fafc1e093d059797171c28d870c38743b6e`
  — byte-identical local / hub stage / awsbox ~/nova-phox/gateway.py.
  Prior file backed up on-box: `gateway.py.bak-ee1339-xfactor`.
  `nova-phox-api.service` (user unit) restarted; health ok locally
  and via the public route; public POST /api/v2/xfactor without a
  token returns 401.
- Unit tests: test_xfactor.py 10/10 (also on-box 10/10);
  test_collect.py 12/12; test_gateway.py 14/14 — 36/36 local.

## Live synthetic exercise (awsbox, deployed gateway + real SQ)

Synthetic identities only (accountIds 999000000001–3, handles
xfactorsynthetic*); three synthetic registry rows + one synthetic
gumroad-sale line seeded, then removed by full-scroll restore.

- F17/F22 OG grant (og true, halo true, multiplier 2, beat, DRAFT) PASS
- F20 read-back (sales incl. seeded sale unchanged, granted +1) PASS
- F17 repeat → already-granted, purchase scroll byte-unchanged, no beat PASS
- F23 non-OG mutual grant (mult 1, halo false) PASS
- F19 already-bought (no grant line written, OG markers apply) PASS
- F18 no-match (writes nothing) PASS
- no token → 401 PASS
- F21 handle change (already-granted; row handle updated in scroll;
  learned| line carries EE) PASS

## Cleanup proof

Registry / purchase / ledger scrolls restored byte-for-byte:
sha256 after == pre-state (cb88bf41… / cf5562d4… / b98fa544…);
no `xfactorsynthetic` / `99900000000` string remains in any of the
three scrolls; service restarted and healthy after restore.
Untouched-neighbour proof: forms scroll 1.1.1/1.1.5/1.1.1 and
collectibles index 1.1.1/1.1.6/1.1.1 hashes identical pre/post.
No real grants were made to any real person.
