# X-factor rewards dispatch — manifest (EE 1395)

Will's direction (EE ~1399 house record; EE 1395 by this VM's
formula — the same VM-vs-house offset the design and deep-scan
stamps record): "Dispatch rewards for everyone we can accurately
identify."

Scope executed: the **446 accurately-identified OG accounts** —
the 443 OG of the registry import (strict mutual ∧ first contact
before 2025-01-01, handle + date on record) plus the 3 re-dated by
the deep scan (XFACTOR-DEEP-SCAN.md) from community-tweet.js.

## What "issued" means here — the two layers, stated plainly

The shipped system holds the reward in two places, and this
dispatch is complete at the layer that decides who gets it:

1. **Registry tier state (this dispatch).** The mutual registry
   (nova-phox-world, 1.1.1/1.1.7/1.1.1) is what the gateway reads
   to dispatch the reward. A row carrying `og: true` +
   `grantable: true` IS the issued OG reward state: on that
   person's first SSO-X login the gateway derives
   `credit_multiplier: 2` and `halo: true` from it and writes the
   grant. Before this dispatch, 443 rows carried that state and
   the 3 re-dated accounts sat as `og: unknown-era` with no handle
   and no date. **Now all 446 carry it.**
2. **The grant record (not pre-written — by design).** The
   purchase-record line `x-factor-grant|...|via:sso-x-login|...`
   is a login-time record: it carries the handle *as presented at
   login* and fires the welcome beat on the granting login
   (X-FACTOR-DESIGN.md sections 2-4; fixtures F-GAME-17/22 test
   exactly that flow). Pre-writing 446 of them would falsify
   `via: sso-x-login` for people who have not logged in and would
   permanently suppress every OG's welcome beat (the
   already-granted path plays none). None were written: the
   purchase record and ledger are byte-identical before and after
   this dispatch, and each of the 446 grants fires exactly once,
   at its owner's first login, as designed.

## The delta written (live registry, awsbox SQ REST — the import's own write path)

Exactly three person rows changed, in place, to the precise field
values `import_mutual_registry.py` writes for OG rows beyond the
placed (kind `registry-only`, og_basis
`strict-mutual+first_contact<2025-01-01`); the header EE advanced
1340 -> 1395 per the import discipline (header EE is reused only
when data rows are identical). No other byte of the scroll moved.
Written in two verified steps: one account end-to-end
(@getwreckedfiat: read-back matched, exactly 2 lines changed),
then the remaining two. Pre-state backups on awsbox:
`~/nova-phox/xfactor-rewards/pre-*.txt`.

| account_id | handle | first_contact | evidence |
|---|---|---|---|
| 3392532640 | @getwreckedfiat | 2024-03-12 | community-tweet (mention, 2024-03-12) |
| 1683868614670311424 | @bemiskonner | 2024-02-12 | community-tweet (mention, 2024-09-20) + DM conversation from 2024-02-12 — see note |
| 1809255843952840704 | @dansvision01 | 2024-09-08 | community-tweet (mention, 2024-09-08) |

Note on @bemiskonner: its registry first_contact is 2024-02-12,
the earliest dated contact in the record (a 1:1 DM conversation,
90 events, last 2025-03-26). Its OG status does NOT ride on
Will's unmade DM-first-contact ruling: the community-tweet
mention of 2024-09-20 independently establishes pre-2025 first
contact from a tweet source. The date recorded is the true
earliest contact; both evidence strands are named here so the
record does not hide which instrument produced the date.

## Counts — before / after (live registry, 1,232 rows throughout)

| tier | before | after |
|---|---|---|
| og: true (reward issued) | 443 | **446** |
| og: false | 370 | 370 |
| og: unknown-era | 419 | 416 |
| total person rows | 1,232 | 1,232 |

Registry sha256: before `cb88bf4119ffe9cf7275d5189e0f0152cce11c9d35765e0b5d5f1edf35623686`
(the EE 1340 import manifest hash — the scroll was byte-identical
to import state when this dispatch began) -> after
`d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb`.

Untouched neighbours, byte-identical before/after: purchase
record 1.1.1/1.1.3/1.1.1 `cf5562d4...`, ledger 1.1.1/1.1.4/1.1.1
`b98fa544...`, forms 1.1.1/1.1.5/1.1.1 `edf6e76d...`, collectibles
index 1.1.1/1.1.6/1.1.1 `9e37fb45...`.

## Read-back evidence

- On-box select after each write: body read back == body written;
  final counts {og true: 446, false: 370, unknown-era: 416,
  rows: 1232}.
- Public read-back (https://phext.tech/api/v2/select, the
  gateway's public route): sha256 `d7892cd7...` — matches the
  on-box write.
- The gateway's own parser (gateway.py `parse_mutual_registry`,
  run against the read-back scroll): 1,232 rows by accountId,
  446 OG; the 3 adopted rows parse og True / grantable True, so
  `tier_fields` yields halo: true, credit_multiplier: 2 for each.
- Sample rows read back: first OG in scroll order —
  1526573698227916800 @0x440x46, first_contact 2023-12-27; last
  OG — 1809255843952840704 @dansvision01, 2024-09-08 (one of the
  adopted three); the 3 adopted rows verified individually above.
- Gateway liveness: GET /api/v2/health ok (sq: true); POST
  /api/v2/xfactor without a token -> 401, as designed.

## Explicit exclusions (not dispatched — not accurately identified as OG)

- **The 35 DM-only accounts** (dated DM traces, no handle
  anywhere): their OG split (17 OG / 18 not-OG) holds only if
  Will rules DM first contact counts as first contact. That
  ruling is unmade; they keep `og: unknown-era` and receive the
  mutual grant on login, tier unresolved (D-3, as designed).
- **The 381 quiet mutuals**: no interaction trace in any archive
  file; era unknowable from the archive. Same standing as above.
- Together they are the 416 remaining `unknown-era` rows.

## Hazard recorded

`import_mutual_registry.py` rebuilds the registry from
tweets-only sources; a re-run in write mode would regenerate the
3 adopted rows as `unknown-era` (its harvest cannot see
community-tweet.js) and silently un-adopt them. The adoption
lives in the live scroll and in this manifest. Any future import
re-run must reconcile against this manifest first.

## The 446 — reward issued (registry order)

Evidence classes: `tweet` = first contact from the tweets.json
harvest (user_mentions + reply targets, via contact-points.tsv —
the import's instrument). `community-tweet` = resolved by the
deep scan from community-tweet.js, a file the import never read.
Every row: tier OG, credit_multiplier 2, halo true, grant state
issued (registry), EE 1395.

| # | account_id | handle | first_contact | evidence |
|---|---|---|---|---|
| 1 | 1526573698227916800 | @0x440x46 | 2023-12-27 | tweet |
| 2 | 1671875380536561664 | @0xrafaa | 2024-09-10 | tweet |
| 3 | 706446131157409792 | @1mortrix | 2024-09-21 | tweet |
| 4 | 1725378831849304064 | @1thousandfaces_ | 2024-08-18 | tweet |
| 5 | 1809586874929016832 | @4ster_light | 2024-09-17 | tweet |
| 6 | 1268618290584264706 | @7ohntitor | 2024-10-11 | tweet |
| 7 | 35671433 | @_hyp3ri0n | 2013-07-26 | tweet |
| 8 | 1407197813474172932 | @_ontologic | 2024-01-04 | tweet |
| 9 | 1455816331 | @_stevenfan | 2019-12-19 | tweet |
| 10 | 20536902 | @abednegojones | 2009-06-17 | tweet |
| 11 | 1583269870971633664 | @adonalternative | 2024-01-08 | tweet |
| 12 | 8935052 | @aelkus | 2015-01-23 | tweet |
| 13 | 4338481 | @alexisgallagher | 2020-02-08 | tweet |
| 14 | 915614943797551104 | @alexocheema | 2024-09-21 | tweet |
| 15 | 405806463 | @almostlikethat | 2024-01-13 | tweet |
| 16 | 69804239 | @amanda_machina | 2015-01-19 | tweet |
| 17 | 20006785 | @andyayrey | 2024-07-06 | tweet |
| 18 | 1560002256195428352 | @api_assasin | 2024-09-15 | tweet |
| 19 | 1694821310776397824 | @arpingarre66002 | 2024-09-19 | tweet |
| 20 | 14752694 | @arthexis | 2024-01-04 | tweet |
| 21 | 1357066602 | @b9376 | 2024-09-19 | tweet |
| 22 | 1601140512140017665 | @bamboo_master_m | 2024-09-18 | tweet |
| 23 | 1084942466376257537 | @bayeslord | 2023-10-10 | tweet |
| 24 | 15795722 | @bcjordan | 2023-12-08 | tweet |
| 25 | 18647228 | @beeeteeegeee | 2014-12-08 | tweet |
| 26 | 8486712 | @bilalfarooqui | 2015-11-22 | tweet |
| 27 | 1749988677927997440 | @binarybardo | 2024-09-14 | tweet |
| 28 | 14865350 | @bitcloud | 2023-02-25 | tweet |
| 29 | 1391996311830876165 | @bluewmist | 2024-09-28 | tweet |
| 30 | 1526026497537978368 | @bozohar | 2024-08-31 | tweet |
| 31 | 14608670 | @bradneuberg | 2020-03-04 | tweet |
| 32 | 1788762145360154624 | @branchcodex | 2024-09-29 | tweet |
| 33 | 1281109705495130113 | @brandbydan | 2024-09-23 | tweet |
| 34 | 103504694 | @bryancsk | 2024-03-12 | tweet |
| 35 | 878311861384613888 | @bubblebabyboi | 2023-12-28 | tweet |
| 36 | 1658003376813264896 | @build_boost | 2024-09-23 | tweet |
| 37 | 14594667 | @built | 2013-07-13 | tweet |
| 38 | 2924512411 | @c_sands82 | 2024-10-10 | tweet |
| 39 | 84597767 | @chenoehart | 2016-08-11 | tweet |
| 40 | 1069370111218266113 | @codexeditor | 2022-12-10 | tweet |
| 41 | 2479657507 | @creativebuilds | 2024-09-22 | tweet |
| 42 | 1204841211909038080 | @ctjlewis | 2022-12-03 | tweet |
| 43 | 279697896 | @ctzn5 | 2014-11-23 | tweet |
| 44 | 8917142 | @dakami | 2012-07-17 | tweet |
| 45 | 7017692 | @daniellemorrill | 2015-06-06 | tweet |
| 46 | 217856128 | @djcows | 2024-09-16 | tweet |
| 47 | 153811467 | @ellieaskswhy | 2016-06-19 | tweet |
| 48 | 375748255 | @eloffd | 2023-12-02 | tweet |
| 49 | 1343378911858749443 | @elysianowl | 2024-11-07 | tweet |
| 50 | 1688091027964563457 | @fjzeit | 2024-08-24 | tweet |
| 51 | 2281005510 | @garybasin | 2019-09-21 | tweet |
| 52 | 21930409 | @gdbassett | 2014-02-04 | tweet |
| 53 | 2880789464 | @gnopercept | 2022-12-13 | tweet |
| 54 | 1281068231122247681 | @goth600 | 2022-12-30 | tweet |
| 55 | 216707150 | @granawkins | 2023-08-10 | tweet |
| 56 | 26428817 | @heyellieday | 2023-11-12 | tweet |
| 57 | 1655217834568437763 | @holyr00d | 2024-10-10 | tweet |
| 58 | 1402692914480885765 | @hououintyouma | 2024-05-14 | tweet |
| 59 | 1825932587585490944 | @hsvsphere | 2024-09-15 | tweet |
| 60 | 1406316765991276548 | @hunteralanier | 2024-09-13 | tweet |
| 61 | 270774346 | @icodeagents | 2023-12-31 | tweet |
| 62 | 1292185901762830344 | @im2bim | 2024-01-13 | tweet |
| 63 | 362795192 | @izzyz | 2023-12-13 | tweet |
| 64 | 1174606205559267328 | @jachaseyoung | 2021-02-27 | tweet |
| 65 | 1624073236131586048 | @jaelruble | 2023-12-10 | tweet |
| 66 | 1165044870362189824 | @jaivinwylde | 2024-08-04 | tweet |
| 67 | 242353754 | @jjohnpotter | 2023-10-30 | tweet |
| 68 | 141664648 | @johncena | 2024-10-08 | tweet |
| 69 | 15937405 | @johnsonr | 2012-10-20 | tweet |
| 70 | 1309747655367483393 | @junglesilicon | 2024-01-21 | tweet |
| 71 | 1555287533990293504 | @ken67547214 | 2024-09-12 | tweet |
| 72 | 1728923635723952129 | @ki11switch03 | 2024-01-02 | tweet |
| 73 | 1740153535931486208 | @kindgracekind | 2024-01-15 | tweet |
| 74 | 161453383 | @kittingercloud | 2024-09-15 | tweet |
| 75 | 1548400261021872133 | @knowclarified | 2023-12-25 | tweet |
| 76 | 1726929803331436544 | @krushnarajx | 2024-10-12 | tweet |
| 77 | 1828136284067389440 | @kuberdenis | 2024-09-09 | tweet |
| 78 | 48093881 | @leashless | 2015-01-21 | tweet |
| 79 | 1325102346792218629 | @leo_guinan | 2024-02-02 | tweet |
| 80 | 937297245933670400 | @levi7hart | 2023-12-17 | tweet |
| 81 | 1131444876220833792 | @liljuuliet | 2024-09-18 | tweet |
| 82 | 1192091185 | @loftwah | 2024-01-22 | tweet |
| 83 | 768838722120982533 | @loganthorneloe | 2023-12-10 | tweet |
| 84 | 1596042051770060800 | @lydianmodal | 2024-09-07 | tweet |
| 85 | 969368234389483520 | @madeofmistak3 | 2019-02-17 | tweet |
| 86 | 129294741 | @manitcor | 2024-01-09 | tweet |
| 87 | 818340 | @marshallk | 2012-10-18 | tweet |
| 88 | 3626343557 | @mattdursh | 2023-12-24 | tweet |
| 89 | 21020735 | @mattfahrner | 2020-02-17 | tweet |
| 90 | 1352485983200022533 | @megs_io | 2023-11-30 | tweet |
| 91 | 92281665 | @mikejcasey | 2014-02-27 | tweet |
| 92 | 1378862677871751174 | @mimi10v3 | 2022-11-02 | tweet |
| 93 | 926177097193869312 | @mlsophist | 2024-10-22 | tweet |
| 94 | 2405531671 | @mpopv | 2023-11-16 | tweet |
| 95 | 815450888 | @mrjasonwilmot | 2016-01-28 | tweet |
| 96 | 14466330 | @msimoni | 2024-04-21 | tweet |
| 97 | 344510772 | @mynamebedan | 2023-09-05 | tweet |
| 98 | 1365432687503278083 | @neirenoir | 2024-02-18 | tweet |
| 99 | 1566363555821142018 | @neutruly | 2024-09-26 | tweet |
| 100 | 1606842089861484547 | @nick_from_texas | 2024-02-26 | tweet |
| 101 | 1147551707670466560 | @nikolaj_nobody | 2023-12-27 | tweet |
| 102 | 1777265957481709568 | @noncanonicaleae | 2023-12-03 | tweet |
| 103 | 1088508074753703937 | @nooriefyi | 2024-10-05 | tweet |
| 104 | 1614073277877452801 | @offsitedark | 2024-09-22 | tweet |
| 105 | 1252277511746183168 | @parafactual | 2021-01-25 | tweet |
| 106 | 7347012 | @polemitis | 2015-01-14 | tweet |
| 107 | 151936663 | @prestonjbyrne | 2014-12-28 | tweet |
| 108 | 1134927411047309312 | @prmshra | 2023-12-30 | tweet |
| 109 | 54666727 | @puellavulnerata | 2013-05-05 | tweet |
| 110 | 3014397933 | @raider99k | 2024-01-27 | tweet |
| 111 | 1091372796343709697 | @rand_longevity | 2024-09-19 | tweet |
| 112 | 259897904 | @redaction | 2023-11-23 | tweet |
| 113 | 16319253 | @reedsealfoss | 2023-09-06 | tweet |
| 114 | 1750857753466109952 | @renzocarbonara | 2024-10-19 | tweet |
| 115 | 1359981346119155719 | @repligate | 2024-05-04 | tweet |
| 116 | 350969975 | @roberthaisfield | 2020-08-23 | tweet |
| 117 | 1727973479843049472 | @scentsees | 2024-10-13 | tweet |
| 118 | 1836490059417006081 | @scheminglunatic | 2024-09-30 | tweet |
| 119 | 1712589743073148928 | @slimefren132450 | 2024-09-22 | tweet |
| 120 | 720619115812151296 | @socialimpactcap | 2019-02-16 | tweet |
| 121 | 1426942191163826178 | @soul0engineer | 2023-12-02 | tweet |
| 122 | 1428510394960732161 | @sporadicalia | 2023-11-14 | tweet |
| 123 | 912478616813920256 | @sterlingcooley | 2024-02-16 | tweet |
| 124 | 32746100 | @stewartalsopiii | 2019-11-16 | tweet |
| 125 | 2355801826 | @stratejake | 2023-12-28 | tweet |
| 126 | 1270343734119608323 | @sydsteyerhart | 2023-11-15 | tweet |
| 127 | 1732071117798404096 | @techbrotino | 2024-01-14 | tweet |
| 128 | 1763192773824368640 | @theaiobserverx | 2024-05-05 | tweet |
| 129 | 1006806636407771137 | @thebraingoddess | 2024-01-01 | tweet |
| 130 | 255856851 | @thecoffeejesus | 2024-03-30 | tweet |
| 131 | 24116295 | @thinkwiselymatt | 2023-12-15 | tweet |
| 132 | 1845603320481673216 | @thuleanfuturist | 2024-11-10 | tweet |
| 133 | 1749802995083292674 | @timeinvariancex | 2024-01-28 | tweet |
| 134 | 563212765 | @tlehmanifold | 2018-01-07 | tweet |
| 135 | 1729573289268301824 | @tomwatkins1994 | 2024-09-22 | tweet |
| 136 | 203458226 | @tsarnick | 2023-10-24 | tweet |
| 137 | 1460283925 | @tszzl | 2020-03-26 | tweet |
| 138 | 16288000 | @ultimape | 2016-05-20 | tweet |
| 139 | 31951039 | @unormal | 2015-08-11 | tweet |
| 140 | 1639716189642317825 | @user78717c | 2024-09-22 | tweet |
| 141 | 3178126114 | @viemccoy | 2024-01-03 | tweet |
| 142 | 1827847457696571392 | @voltycodes | 2024-09-16 | tweet |
| 143 | 1513762121498390529 | @vveeveeanna | 2023-10-31 | tweet |
| 144 | 828928062196551680 | @wagieweeb | 2024-12-08 | tweet |
| 145 | 17047955 | @wilkieii | 2013-08-23 | tweet |
| 146 | 1724991718422892544 | @wordgrammer | 2024-09-24 | tweet |
| 147 | 1684958423043944449 | @xlr8harder | 2023-08-13 | tweet |
| 148 | 648863 | @xone_4 | 2024-02-19 | tweet |
| 149 | 30439303 | @yoheinakajima | 2024-01-01 | tweet |
| 150 | 2278664208 | @eigenhector | 2019-02-22 | tweet |
| 151 | 15303081 | @cybervedaa | 2009-07-18 | tweet |
| 152 | 23959236 | @quantamancer | 2012-07-13 | tweet |
| 153 | 37402033 | @wastedinc | 2012-08-25 | tweet |
| 154 | 181719808 | @carolsabikjaffe | 2012-08-26 | tweet |
| 155 | 58569413 | @ryanintheus | 2012-09-09 | tweet |
| 156 | 309810611 | @d0eb01 | 2012-09-09 | tweet |
| 157 | 109367231 | @juliarbarrett | 2012-11-03 | tweet |
| 158 | 247332938 | @weaverwerx | 2012-11-16 | tweet |
| 159 | 711183564 | @triciagnome | 2012-11-17 | tweet |
| 160 | 48372778 | @zarine1 | 2012-12-14 | tweet |
| 161 | 17099665 | @r4vi | 2012-12-29 | tweet |
| 162 | 52911532 | @embaimer | 2013-01-07 | tweet |
| 163 | 48889083 | @stillchip | 2013-01-18 | tweet |
| 164 | 347958486 | @marveli57 | 2013-01-22 | tweet |
| 165 | 592348624 | @thetruebigrussd | 2013-03-31 | tweet |
| 166 | 15755519 | @benrobbins | 2013-05-08 | tweet |
| 167 | 9469312 | @basus | 2013-05-09 | tweet |
| 168 | 18969322 | @joshuaziering | 2013-05-25 | tweet |
| 169 | 274008990 | @anabsinthefairy | 2013-07-06 | tweet |
| 170 | 7853992 | @codeodor | 2013-07-25 | tweet |
| 171 | 138012644 | @emvdn | 2013-07-27 | tweet |
| 172 | 1184187588 | @knighthooddecoy | 2013-07-29 | tweet |
| 173 | 505843622 | @andrewbamazing | 2013-08-03 | tweet |
| 174 | 6981492 | @ftrain | 2013-08-08 | tweet |
| 175 | 14115995 | @treyka | 2013-08-09 | tweet |
| 176 | 1202502936 | @darthlumbergh | 2013-08-23 | tweet |
| 177 | 218549284 | @elikellendonk | 2013-08-26 | tweet |
| 178 | 15382673 | @mattuebel | 2013-09-05 | tweet |
| 179 | 476052883 | @docbuglove | 2013-09-05 | tweet |
| 180 | 13143662 | @dynama | 2013-09-19 | tweet |
| 181 | 296023958 | @twopaddocks | 2013-09-25 | tweet |
| 182 | 16100760 | @jprichardson | 2013-12-06 | tweet |
| 183 | 14061661 | @ramsey_isler | 2013-12-08 | tweet |
| 184 | 39685512 | @blaine_mcafee | 2013-12-22 | tweet |
| 185 | 1043861 | @codeputer | 2014-02-02 | tweet |
| 186 | 119293693 | @attrc | 2014-02-23 | tweet |
| 187 | 1699413122 | @skyeelijah | 2014-02-28 | tweet |
| 188 | 399412477 | @el33th4xor | 2014-06-14 | tweet |
| 189 | 320347087 | @angelgarcia74 | 2014-11-27 | tweet |
| 190 | 17749840 | @tusharsingh | 2014-12-08 | tweet |
| 191 | 161334287 | @ahmadmanga | 2014-12-08 | tweet |
| 192 | 7441202 | @avatarx | 2014-12-27 | tweet |
| 193 | 18042584 | @adesome | 2014-12-27 | tweet |
| 194 | 18276692 | @pizzaboy192 | 2015-01-05 | tweet |
| 195 | 324714133 | @marchochstein | 2015-03-26 | tweet |
| 196 | 18231563 | @tparekh | 2015-04-08 | tweet |
| 197 | 314575393 | @asknbid | 2015-05-31 | tweet |
| 198 | 7738 | @kazanjy | 2015-06-27 | tweet |
| 199 | 14375294 | @bitfield | 2015-07-12 | tweet |
| 200 | 16800940 | @steneosmundsen | 2015-09-02 | tweet |
| 201 | 20466813 | @lizasperling | 2015-09-02 | tweet |
| 202 | 26688669 | @jennrosenblatt | 2015-09-29 | tweet |
| 203 | 1308071 | @iamruinous | 2015-10-04 | tweet |
| 204 | 8804562 | @kobi | 2015-10-04 | tweet |
| 205 | 15530531 | @codyleach | 2015-10-12 | tweet |
| 206 | 16442222 | @josh_berry | 2015-10-29 | tweet |
| 207 | 24604432 | @pausingreality | 2015-11-18 | tweet |
| 208 | 573934917 | @alexfyi | 2015-11-19 | tweet |
| 209 | 2237679162 | @pnprender | 2015-11-27 | tweet |
| 210 | 17881816 | @colortheory | 2015-11-30 | tweet |
| 211 | 2352666902 | @laughing_mantis | 2015-12-05 | tweet |
| 212 | 1973461 | @bhudgeons | 2015-12-18 | tweet |
| 213 | 37268018 | @faneuman | 2015-12-26 | tweet |
| 214 | 2421317989 | @jackfru1t | 2016-02-19 | tweet |
| 215 | 482658141 | @ndwpdx | 2016-05-06 | tweet |
| 216 | 19293647 | @gdynek | 2016-05-20 | tweet |
| 217 | 13143952 | @rplevy | 2016-06-19 | tweet |
| 218 | 4505102716 | @thosakwe_old | 2016-06-19 | tweet |
| 219 | 144491509 | @iqandreas | 2016-08-19 | tweet |
| 220 | 15702521 | @rneppell | 2016-08-24 | tweet |
| 221 | 12039262 | @amit_pande | 2016-12-23 | tweet |
| 222 | 173326511 | @gauravssnl | 2017-11-23 | tweet |
| 223 | 129315638 | @marktabnet | 2017-12-10 | tweet |
| 224 | 2836533129 | @kentgruber | 2017-12-29 | tweet |
| 225 | 2323067102 | @startuployalist | 2018-01-20 | tweet |
| 226 | 1576622322 | @roxiebrookshire | 2018-03-06 | tweet |
| 227 | 113576598 | @jeffc8192 | 2018-05-10 | tweet |
| 228 | 32405561 | @redgirlva | 2018-11-10 | tweet |
| 229 | 393891833 | @davontheweb | 2018-11-27 | tweet |
| 230 | 17492561 | @yortw | 2019-01-07 | tweet |
| 231 | 37771355 | @sbmiller5 | 2019-01-27 | tweet |
| 232 | 1010176645523820544 | @louisanslow | 2019-01-28 | tweet |
| 233 | 2360506939 | @mykngee | 2019-01-30 | tweet |
| 234 | 3401329973 | @infosecexec | 2019-01-30 | tweet |
| 235 | 256900512 | @farbodsaraf | 2019-02-03 | tweet |
| 236 | 3094974153 | @racheltobac | 2019-02-09 | tweet |
| 237 | 8046872 | @ctp | 2019-02-22 | tweet |
| 238 | 14423572 | @aoighost | 2019-02-22 | tweet |
| 239 | 295298739 | @phillipwylie | 2019-03-04 | tweet |
| 240 | 259839167 | @parthenon1 | 2019-03-17 | tweet |
| 241 | 17190487 | @zarchasmpgmr | 2019-07-12 | tweet |
| 242 | 49896662 | @davidsven | 2019-07-13 | tweet |
| 243 | 59165565 | @aaronmiller8 | 2019-08-02 | tweet |
| 244 | 2262994542 | @jkw_iii | 2019-10-20 | tweet |
| 245 | 22154502 | @weveloper | 2020-02-15 | tweet |
| 246 | 824725174075400194 | @rachiebytes | 2020-02-16 | tweet |
| 247 | 550397832 | @kirstenminshall | 2020-02-22 | tweet |
| 248 | 536473412 | @fungreeze | 2020-03-16 | tweet |
| 249 | 152812797 | @jeff_niedbalski | 2020-04-18 | tweet |
| 250 | 173226355 | @cindykerns | 2020-05-18 | tweet |
| 251 | 15989043 | @bgalbs | 2021-01-30 | tweet |
| 252 | 7730802 | @feonixrift | 2021-02-01 | tweet |
| 253 | 431912377 | @kabel5 | 2021-08-10 | tweet |
| 254 | 14682476 | @akarp | 2021-08-13 | tweet |
| 255 | 16308563 | @nolangray_ | 2022-03-11 | tweet |
| 256 | 20112537 | @courtnycotten | 2022-08-13 | tweet |
| 257 | 300425634 | @migugf | 2022-12-04 | tweet |
| 258 | 1097195707596005378 | @xeno097 | 2022-12-08 | tweet |
| 259 | 23906382 | @mattpoulsen | 2023-01-01 | tweet |
| 260 | 454015346 | @chrishoodau | 2023-07-19 | tweet |
| 261 | 1097624696319660032 | @scottphuston | 2023-08-01 | tweet |
| 262 | 1270472223711735808 | @lnstadrum | 2023-09-05 | tweet |
| 263 | 1349769222218506240 | @flatcrocodile | 2023-09-05 | tweet |
| 264 | 1677756726634840064 | @danilaimmortal | 2023-11-05 | tweet |
| 265 | 354393213 | @igorskyflyer | 2023-11-08 | tweet |
| 266 | 337709874 | @peter_shirley | 2023-11-18 | tweet |
| 267 | 808128730182877184 | @samcodes_io | 2023-12-10 | tweet |
| 268 | 1256361048472530944 | @george_madeja | 2023-12-10 | tweet |
| 269 | 1727027029701218305 | @eacchelios | 2023-12-11 | tweet |
| 270 | 25410111 | @lawaashley | 2023-12-16 | tweet |
| 271 | 1452170292 | @neefertem | 2023-12-16 | tweet |
| 272 | 449849919 | @frankyballarani | 2023-12-18 | tweet |
| 273 | 1725734349889306624 | @ha5xxx | 2023-12-18 | tweet |
| 274 | 16000590 | @warrbo | 2023-12-25 | tweet |
| 275 | 24197908 | @aphysicist | 2023-12-26 | tweet |
| 276 | 1613691148257853441 | @thepaleocyborg | 2023-12-26 | tweet |
| 277 | 3221 | @lux | 2023-12-28 | tweet |
| 278 | 172621475 | @baube19 | 2023-12-28 | tweet |
| 279 | 211890657 | @profeluke | 2023-12-28 | tweet |
| 280 | 1696255321155465216 | @hannahsox12 | 2023-12-28 | tweet |
| 281 | 296364801 | @vertinski | 2023-12-29 | tweet |
| 282 | 1390026989457842179 | @aikenotto | 2023-12-29 | tweet |
| 283 | 1614007101923229698 | @kacperochmanski | 2023-12-29 | tweet |
| 284 | 15345209 | @schlagetown | 2023-12-30 | tweet |
| 285 | 795179014201679872 | @foomagemindset | 2023-12-31 | tweet |
| 286 | 1344993061588361216 | @brickroad7 | 2023-12-31 | tweet |
| 287 | 14938578 | @astralmatrix | 2024-01-01 | tweet |
| 288 | 920702654241824768 | @ja3k_ | 2024-01-01 | tweet |
| 289 | 1239697967587766276 | @stonewrot | 2024-01-01 | tweet |
| 290 | 1356950639037849603 | @dev_puns | 2024-01-01 | tweet |
| 291 | 14518666 | @beala | 2024-01-02 | tweet |
| 292 | 2914868665 | @markovmagnifico | 2024-01-02 | tweet |
| 293 | 580214990 | @bmorphism | 2024-01-03 | tweet |
| 294 | 1505984318132219906 | @liminaldoge | 2024-01-03 | tweet |
| 295 | 1085777520077737984 | @kirkieui | 2024-01-04 | tweet |
| 296 | 1640466067238576129 | @the_bit_signal | 2024-01-04 | tweet |
| 297 | 1695001741853343744 | @klastheis | 2024-01-05 | tweet |
| 298 | 1725943905860935680 | @omnius_eacc | 2024-01-06 | tweet |
| 299 | 3881398032 | @mistymvd | 2024-01-09 | tweet |
| 300 | 1720585599566897152 | @g1lg4m3sh_enki | 2024-01-13 | tweet |
| 301 | 1353070159749996550 | @ocolegro | 2024-01-14 | tweet |
| 302 | 2543327522 | @jod35_ | 2024-01-17 | tweet |
| 303 | 36929212 | @triptothemoon | 2024-01-20 | tweet |
| 304 | 776693404973535232 | @arubikscube | 2024-01-21 | tweet |
| 305 | 1707741459099602944 | @glassbeadsdev | 2024-01-27 | tweet |
| 306 | 775591533722660865 | @sammy__tod | 2024-01-29 | tweet |
| 307 | 1230297757409169408 | @mitibennett | 2024-01-30 | tweet |
| 308 | 19424509 | @sixfootbrit | 2024-02-03 | tweet |
| 309 | 1735036498901094400 | @newspeakdev | 2024-02-11 | tweet |
| 310 | 1682395297845067778 | @reflectivesynth | 2024-02-19 | tweet |
| 311 | 1587728555416264704 | @wayofthevalley | 2024-02-26 | tweet |
| 312 | 1666658446303985664 | @this_rod | 2024-02-26 | tweet |
| 313 | 1691967521476546560 | @dux_navis | 2024-02-26 | tweet |
| 314 | 25038761 | @sunny_gonna | 2024-03-04 | tweet |
| 315 | 13149052 | @tomchapin | 2024-04-10 | tweet |
| 316 | 171313785 | @aprilwensel | 2024-04-20 | tweet |
| 317 | 1734966888650690560 | @vorpal_strikes | 2024-05-04 | tweet |
| 318 | 1772547938323177472 | @websim_ai | 2024-05-04 | tweet |
| 319 | 5878722 | @rubberducky_ai | 2024-06-12 | tweet |
| 320 | 1390348230 | @dennizor | 2024-06-13 | tweet |
| 321 | 1637387340665561090 | @louisvarge | 2024-06-19 | tweet |
| 322 | 1393963303773351936 | @noveltokens | 2024-07-25 | tweet |
| 323 | 1251722616294998018 | @dicortona | 2024-08-12 | tweet |
| 324 | 832594482 | @arthurcolle | 2024-08-15 | tweet |
| 325 | 18158568 | @drvexis | 2024-08-17 | tweet |
| 326 | 965765352213815296 | @eddyvgg | 2024-08-18 | tweet |
| 327 | 1314527082563608576 | @julian_ferrone | 2024-08-26 | tweet |
| 328 | 99658308 | @westoncb | 2024-08-27 | tweet |
| 329 | 1706039547983749120 | @gh0stpen | 2024-08-31 | tweet |
| 330 | 22242886 | @gragtah | 2024-09-02 | tweet |
| 331 | 1444897247372664832 | @pingtoven | 2024-09-03 | tweet |
| 332 | 1306881559463636994 | @spectrumofreas1 | 2024-09-06 | tweet |
| 333 | 2958112949 | @thezolbatar | 2024-09-07 | tweet |
| 334 | 1467999416892022790 | @benfieldddd | 2024-09-07 | tweet |
| 335 | 2577711 | @egregorerising | 2024-09-08 | tweet |
| 336 | 88007463 | @hdpbilly | 2024-09-13 | tweet |
| 337 | 1146206152922816513 | @fleekfuturist | 2024-09-13 | tweet |
| 338 | 1762848244353126401 | @blunderfestlol | 2024-09-14 | tweet |
| 339 | 158149370 | @misslilyai | 2024-09-15 | tweet |
| 340 | 1656153049570725888 | @tommyborumjokes | 2024-09-15 | tweet |
| 341 | 192283517 | @walla_majic | 2024-09-17 | tweet |
| 342 | 1350267738229501953 | @meteor_cultist | 2024-09-17 | tweet |
| 343 | 1521019710455787522 | @greebled_bouba | 2024-09-17 | tweet |
| 344 | 1524073416768335872 | @_kiyosh1 | 2024-09-17 | tweet |
| 345 | 16867135 | @gabohbeaumont | 2024-09-18 | tweet |
| 346 | 984427744070074368 | @liskova_kristen | 2024-09-18 | tweet |
| 347 | 1317327383628705793 | @arthurmacwaters | 2024-09-18 | tweet |
| 348 | 249819412 | @felixcarmona46 | 2024-09-19 | tweet |
| 349 | 1340206816894939138 | @sudonickk | 2024-09-19 | tweet |
| 350 | 102838043 | @nickdamian0 | 2024-09-20 | tweet |
| 351 | 1719817018734518272 | @n4v1g8 | 2024-09-20 | tweet |
| 352 | 1165447139671101442 | @goosecaps | 2024-09-21 | tweet |
| 353 | 1420746576054550530 | @pattern_seek | 2024-09-21 | tweet |
| 354 | 1271201957777039361 | @avrzan | 2024-09-22 | tweet |
| 355 | 1447306061518557184 | @piquantparvenu | 2024-09-22 | tweet |
| 356 | 1555949995525918723 | @alia0209 | 2024-09-22 | tweet |
| 357 | 1660858259211964417 | @gouthamcanttwt | 2024-09-22 | tweet |
| 358 | 417605061 | @mickeyshaughnes | 2024-09-23 | tweet |
| 359 | 1416472998157160450 | @bipedalmyles | 2024-09-25 | tweet |
| 360 | 1586130060037210113 | @techton10 | 2024-09-25 | tweet |
| 361 | 20060362 | @ericbuess | 2024-09-26 | tweet |
| 362 | 1215151829677461505 | @finiteagent | 2024-09-26 | tweet |
| 363 | 1509150683249143811 | @astledsa | 2024-09-26 | tweet |
| 364 | 1653154966629138432 | @imyerf | 2024-09-26 | tweet |
| 365 | 1094657901849923584 | @gabriel_export | 2024-09-27 | tweet |
| 366 | 1335621522304561155 | @julianfried | 2024-09-27 | tweet |
| 367 | 140255012 | @asyncze | 2024-09-28 | tweet |
| 368 | 1028788348654108672 | @cyberneticmelon | 2024-09-28 | tweet |
| 369 | 1226662155795288071 | @alightcone | 2024-09-28 | tweet |
| 370 | 1517541771793870853 | @aem3rald | 2024-09-28 | tweet |
| 371 | 1783173947061616640 | @dj_nroge | 2024-09-28 | tweet |
| 372 | 1837677234837966848 | @shaymwah | 2024-09-28 | tweet |
| 373 | 52283 | @tene | 2024-09-29 | tweet |
| 374 | 16397051 | @kittytreats | 2024-09-29 | tweet |
| 375 | 24999378 | @cantide1 | 2024-09-29 | tweet |
| 376 | 1424815044 | @sayethofficial | 2024-09-29 | tweet |
| 377 | 1620771495088689155 | @badmanwizard | 2024-09-29 | tweet |
| 378 | 1316364425008418817 | @alkahestmu | 2024-09-30 | tweet |
| 379 | 282116067 | @meshachthomas | 2024-10-01 | tweet |
| 380 | 580130682 | @eversionlikely | 2024-10-01 | tweet |
| 381 | 789952996889067520 | @mcubbinofficial | 2024-10-01 | tweet |
| 382 | 1224856850350387205 | @neetchick | 2024-10-01 | tweet |
| 383 | 1330982723314397189 | @manuhortet | 2024-10-01 | tweet |
| 384 | 1367190681098272770 | @ttwrusr | 2024-10-01 | tweet |
| 385 | 1701675041891459072 | @shaydpharms | 2024-10-01 | tweet |
| 386 | 1463669836039532547 | @neomewtwo | 2024-10-02 | tweet |
| 387 | 1702803858316005377 | @johnnymcivor | 2024-10-04 | tweet |
| 388 | 1835535254410407936 | @probertsonn | 2024-10-04 | tweet |
| 389 | 127020980 | @geero_gero | 2024-10-05 | tweet |
| 390 | 1153785776 | @rjmacarthy | 2024-10-05 | tweet |
| 391 | 15193828 | @313formation | 2024-10-06 | tweet |
| 392 | 1775433925319655424 | @tushitgargg | 2024-10-06 | tweet |
| 393 | 1496027449473253385 | @0xa412109 | 2024-10-10 | tweet |
| 394 | 1559581716489969664 | @remusrisnov | 2024-10-10 | tweet |
| 395 | 1810717910186479618 | @mnstrlara | 2024-10-10 | tweet |
| 396 | 2354291 | @adin | 2024-10-12 | tweet |
| 397 | 17323179 | @varun_mathur | 2024-10-12 | tweet |
| 398 | 1782401663648591872 | @acheronenjoyer | 2024-10-12 | tweet |
| 399 | 488651889 | @skyesharkie | 2024-10-13 | tweet |
| 400 | 1272964813 | @dashboardobserv | 2024-10-13 | tweet |
| 401 | 1585973810125234176 | @zacharysisson3 | 2024-10-13 | tweet |
| 402 | 1488514927950286849 | @framewave22 | 2024-10-14 | tweet |
| 403 | 1689618593212772352 | @lucidexon | 2024-10-14 | tweet |
| 404 | 1588630376825720832 | @patrickocr | 2024-10-15 | tweet |
| 405 | 1671148549315399683 | @mage_ofaquarius | 2024-10-16 | tweet |
| 406 | 463331529 | @dikmenmec | 2024-10-18 | tweet |
| 407 | 1590182101856358400 | @promethurious | 2024-10-18 | tweet |
| 408 | 3120770731 | @tawnniee | 2024-10-20 | tweet |
| 409 | 969297301675106304 | @thedevilops | 2024-10-20 | tweet |
| 410 | 1417405529895362581 | @zohaib_khan512 | 2024-10-20 | tweet |
| 411 | 1496930042294980608 | @allusionalley | 2024-10-20 | tweet |
| 412 | 1701637398151716864 | @brycicle77 | 2024-10-21 | tweet |
| 413 | 1561430940219580419 | @fireandvision | 2024-10-22 | tweet |
| 414 | 1573796941112430592 | @sean_from_earth | 2024-10-22 | tweet |
| 415 | 1415191363130257410 | @ansidrake10 | 2024-10-26 | tweet |
| 416 | 1845655873521356800 | @satsuki_jojo | 2024-10-26 | tweet |
| 417 | 1717708836285661184 | @lossdecay | 2024-11-02 | tweet |
| 418 | 274826721 | @1a1n1d1y | 2024-11-03 | tweet |
| 419 | 3064833273 | @gravy_pouch | 2024-11-03 | tweet |
| 420 | 3169089013 | @sixbangs | 2024-11-03 | tweet |
| 421 | 1437075480423849984 | @sageofsapien | 2024-11-03 | tweet |
| 422 | 2893876847 | @cluhtch_ | 2024-11-08 | tweet |
| 423 | 1707852450739232769 | @peach2k2 | 2024-11-09 | tweet |
| 424 | 73691428 | @uchiha_madala | 2024-11-10 | tweet |
| 425 | 156381558 | @0xasuran | 2024-11-10 | tweet |
| 426 | 1527629962013982720 | @techmarine0 | 2024-11-10 | tweet |
| 427 | 1840536776215064576 | @nliuuuu | 2024-11-10 | tweet |
| 428 | 1828561463482658816 | @mlpropulsion | 2024-11-15 | tweet |
| 429 | 42115012 | @summeroff | 2024-11-16 | tweet |
| 430 | 1068217495918690304 | @atlantis__labs | 2024-11-16 | tweet |
| 431 | 237877368 | @wllottnwldr | 2024-11-23 | tweet |
| 432 | 4081141273 | @trashpuppy | 2024-11-24 | tweet |
| 433 | 1444974365670400000 | @shashankdaima | 2024-11-25 | tweet |
| 434 | 1617903092099432448 | @aylacroft | 2024-11-25 | tweet |
| 435 | 767333176826032128 | @effectfully | 2024-12-08 | tweet |
| 436 | 1458818877052182528 | @yonismolyar | 2024-12-08 | tweet |
| 437 | 1696326972240977920 | @sam_burns_tech | 2024-12-08 | tweet |
| 438 | 18698597 | @jstock37 | 2024-12-09 | tweet |
| 439 | 1854983551818641408 | @namedobject | 2024-12-09 | tweet |
| 440 | 1897778557 | @lawofcons | 2024-12-15 | tweet |
| 441 | 1721828924513005568 | @earnestpost | 2024-12-23 | tweet |
| 442 | 1850292050555748352 | @kharcapital | 2024-12-23 | tweet |
| 443 | 1863391350881677312 | @hibakod | 2024-12-28 | tweet |
| 444 | 3392532640 | @getwreckedfiat | 2024-03-12 | community-tweet |
| 445 | 1683868614670311424 | @bemiskonner | 2024-02-12 | community-tweet |
| 446 | 1809255843952840704 | @dansvision01 | 2024-09-08 | community-tweet |

---
Recorded as a registry event in
~/workspace/nova-fox-restructure/DEV-LOOP-LOG.md (EE 1395 entry).
Working script: on awsbox, ~/nova-phox/xfactor-rewards/ holds the
pre-state backups; the amendment ran via SQ REST from the hub
(xf_rewards.py, modes backup / amend-one / amend-rest / verify).
