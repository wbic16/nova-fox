# X-factor deep scan — what the 419 "unknown-era" accounts really are

Analysis only. No game code touched, no registry rows written, no
external lookups — every fact below comes from Will's own X archive
(`~/workspace/twitter-archive/`, tweets through 2025-06-16) and the
import's own code (`backend/import_mutual_registry.py`).

EE stamp: EE 1393 by this VM's formula
(EE = floor((unix − 1795327200)/420)+1, computed at write time).
Will's direction was logged in the house record as EE ~1398 — the
same VM-vs-house offset the X-FACTOR-DESIGN.md stamp note records;
not smoothed.

Will's direction, verbatim: "X-factor - run a deep scan on my
archive to identify the accounts that have diverged from public
view - 419 seems absurdly high - counting me would be 420..."

Two quick answers up front: **you are not in the 419** (your
accountId 15250344 is not in the mutual set at all — an account
cannot follow itself), and **the scan finds no diverged accounts**.
The 419 is an instrument artifact, and the evidence for that is
below.

---

## 1. The 419, accounted for — counts first

The scan first rebuilt the import's join exactly (followers 1,773
∩ following 1,699 = 897 mutual ids; tweets.json harvest 7,576
id↔handle pairs; 478 resolvable; **419 unresolvable** — all counts
reproduce the design §1.1 sheet exactly), then scanned every
archive source the import never read. Result:

| Class | Count | What it means |
|---|---|---|
| RE-DATED | **3** | Handle + first contact found (community tweets — a file the import never opened). All 3 are OG under the standing rule. |
| DM-ONLY (dated, no handle) | **35** | No handle anywhere, but real DM traces with first/last dates: 18 held actual 1:1 conversations, 4 more sent messages in group DMs, 13 appear only as group-DM roster members (all in 2025). |
| RENAMED | **0** | No account in the 419 — and none among the 478 resolvable mutuals either — shows more than one handle across the whole interaction record. |
| VANISHED-FROM-SNAPSHOT | **0** | By construction: the 419 are *defined* by presence in both final follow lists. |
| STILL UNKNOWN | **381** | No trace in any archive file beyond the follow snapshot itself. |
| **Total** | **419** | ✓ sums to 419 |

So **38 of the 419 (9%) carry interaction traces the import's
instrument never read**, and 381 are follow-graph-only.

## 2. How the 419 were manufactured

The import dated accounts from exactly one instrument:
`tweets.json`'s `entities.user_mentions` + `in_reply_to_*` fields
(the same source `contact-points.tsv` was mined from — tweets
only, per `wavefront/mine_contacts.py`: "Likes and DMs are never
read"). An account Will never mentioned or replied to **in a
tweet** got no handle, no `first_contact`, and — being a strict
mutual with an undatable era — landed in `og: unknown-era`.

What the import never consulted, and this scan did:

- `community-tweet.js` (153 of Will's community tweets) — yielded
  the only 3 handle resolutions.
- All four DM files (1:1 + group, messages + headers) — yielded
  dated traces for 36 of the 419 (35 DM-only + 1 of the re-dated).
- `like.js` — **cannot** resolve anyone: its entries carry a
  tweetId and an `i/web/status` URL, no author id or handle.
  A raw sweep for all 419 id strings found 0 hits there, and 0 in
  `grok-chat-item.js` and `tweet-headers.js` (the latter holds
  only Will's own tweets).
- tweets.json itself holds no deeper user objects (no
  `retweeted_status`/`quoted_status` embeds in this export), so
  the harvest the import ran was complete *for that file*.

Context that makes 419 unsurprising once the instrument is
named: the mutuals analysis (`mutuals-thread-task/ranking.json`)
counts **452 of the 897 mutuals as never-replied-to**. The 419
are, almost exactly, "mutuals Will never @-ed in a tweet."

## 3. The re-dated 3 — OG split

Under the standing rule (strict mutual ∧ first contact before
2025-01-01 — all 419 are strict mutuals by construction):

| accountId | handle | first contact | evidence | OG |
|---|---|---|---|---|
| 3392532640 | @getwreckedfiat | 2024-03-12 | mentioned in a community tweet, 2024-03-12 | **OG** |
| 1683868614670311424 | @bemiskonner | 2024-02-12 | DM conversation from 2024-02-12 (90 1:1 message events, last 2025-03-26); also mentioned in a community tweet 2024-09-20 | **OG** |
| 1809255843952840704 | @dansvision01 | 2024-09-08 | mentioned in a community tweet, 2024-09-08 | **OG** |

**Re-dated split: 3 OG / 0 not-OG.** If the registry adopts
these, the OG total moves 443 → 446. (This scan writes nothing;
adoption is a registry decision.)

## 4. The DM-only 35 — dated, handle-less, and very much present

No handle exists for these anywhere in the archive, but DM
evidence dates them. Evidence strength splits cleanly:

- **18 held real 1:1 DM conversations** (sender/recipient in
  `direct-messages.js`). Every pre-2025 trace in this class is a
  real conversation.
- **4 sent messages in group DMs** without a 1:1 thread.
- **13 appear only as group-DM roster members**, all first seen
  2025-03-06 → 2025-05-28 — one or two large group conversations
  formed in spring 2025 whose rosters include many quiet
  mutuals. Their dates are roster-appearance dates, weaker than
  conversation dates.

If Will rules that DM first contact counts as first contact,
their split is **17 OG (first DM before 2025) / 18 not-OG**:

- OG side (17): 273239400 (DM 2015-08-29 → 2015-12-09, 1:1) ·
  615125956 (2015-10-31, 1:1) · 2964584867 (2015-11-24, 1:1) ·
  1417754263 (2015-12-02, 1:1) · 37961617 (2015-12-04, 1:1) ·
  34310246 (2015-12-18, 1:1) · 3271912398 (2015-12-18, 1:1) ·
  2713875793 (2016-01-11, 1:1) · 2204738892 (2016-02-05, 1:1) ·
  37244056 (2016-03-09, 1:1) · 3395135895 (2016-07-04, 1:1) ·
  280532238 (2020-02-14, 1:1) · 1465636213935816713
  (2023-12-10 → 2024-02-25, 1:1, 79 events) · 603691417
  (2024-03-28 → 2024-06-22, 1:1, 85 events) · 1588428241727004672
  (2024-09-21 → 2025-04-08, 1:1) · 788193324536594432
  (2024-10-23 → 2025-02-01, group sender) · 1678709940322709504
  (2024-11-05 → 2025-02-18, 1:1)
- Not-OG side (18): 15068775 (2025-03-06, roster) · 290957541
  (2025-05-19 → 2025-05-20, 1:1) · 419052236 (2025-03-22,
  roster) · 594428548 (2025-03-28, roster) · 976267215812034560
  (2025-05-28, roster) · 1511034175025037315 (2025-03-07 →
  2025-04-08, roster) · 1519746597063696389 (2025-05-28 →
  2025-06-16, group sender — active to the archive's last day) ·
  1581571414779478017 (2025-05-28, roster) ·
  1581728743436976130 (2025-06-03 → 2025-06-16, 1:1 + group,
  heavy traffic to the last day) · 1586722394881802240
  (2025-05-28, roster) · 1665822590005305348 (2025-04-08,
  roster) · 1727148190867279872 (2025-04-07, roster) ·
  1728199945667457024 (2025-03-08, roster) ·
  1738550101679771648 (2025-03-28 → 2025-04-08, roster) ·
  1747070232613830656 (2025-04-08, roster) ·
  1761826067164131329 (2025-04-08, roster) ·
  1826315995532652544 (2025-05-28 → 2025-06-16, group sender) ·
  1212174768377495553 (2025-06-03 → 2025-06-10, group sender)

Note who is in this class: some of Will's most active 2025 DM
correspondents (hundreds of message events, running to
2025-06-16) are "unknown-era" purely because the relationship
lived in DMs and the dating instrument reads only tweets.
Last-seen years across the 35: 2025 ×21, 2024 ×2, 2020 ×1,
2016 ×4, 2015 ×7 — the 2015–2016 cluster went quiet a decade
ago but, per §5, were still mutuals at the 2025 snapshot.

## 5. The diverged set — none found, and the evidence says why

Will's hypothesis was that a large share of the 419 diverged
from public view (deleted, deactivated, suspended, renamed,
gone private), which is why they resist dating. Tested against
the archive, it does not hold:

1. **Snapshot presence.** All 419 are present in BOTH
   `follower.js` and `following.js` in the final snapshot at
   archive close (2025-06-16) — that is their definition. X
   strikes deleted and suspended accounts from follower lists;
   an account that had diverged in that sense before the export
   would not be sitting in both lists. Their presence is
   positive evidence of live, still-connected accounts on
   2025-06-16. (One honest limit: *gone private* cannot be
   excluded from archive data — a private account stays in the
   lists. But a private mutual is not a ghost: it still matches
   by accountId at login and receives the grant.)
2. **Renames: zero.** The harvest keys on accountId, so a rename
   could never hide an interacted-with account — it would
   resolve under its new handle. And the control measurement:
   among the 478 resolvable mutuals, **0** show more than one
   handle across the entire mention/reply record. Renaming is
   not measurably present in this population's archive at all.
3. **Positive traces.** 38 of the 419 have interaction evidence
   in files the import never read (§3–§4), including accounts
   in active conversation on the archive's final day.

The 419 resist dating for a duller reason: **the only dating
instrument reads tweets, and these relationships never touched
a tweet.** "Unknown-era" is a property of the instrument, not
of the accounts.

## 6. What remains truly unknown — the 381

381 accounts have **no trace in any archive file** beyond
membership in both follow lists: never mentioned or replied to
in 29,539 tweets, never in a community tweet, never in any DM
(1:1 or group, not even a roster), and likes/grok/headers carry
no trace of them (likes carry no author identity for anyone).
For these rows, the follow snapshot is the import's *only*
source — there is no interaction record of any kind to date,
and the snapshot itself is undated per account, so no era
evidence exists for them in principle. They are best described
as **quiet mutuals**: accounts Will follows and is followed by,
with zero recorded interaction in a decade-plus archive. The
full id list is Appendix A; the machine-readable per-account
rows are in `xfactor-deep-scan/scan-results.json` (script:
`xfactor-deep-scan/scan.py`, which also asserts the import's
counts before classifying).

## 7. Consequence for D-3, stated plainly

D-3 asked what tier the 419 unknown-era accounts get. After
this scan, that decision no longer covers 419 accounts:

- **3 accounts leave the pool outright** — re-dated, all OG
  (§3). The tier question never applied to them; it was a
  missing file read.
- **35 accounts are datable if DM first contact counts as
  first contact** — 17 OG / 18 not-OG under that reading (§4).
  Whether DM evidence counts is the one new ruling this scan
  surfaces.
- **The D-3 tier decision now actually covers 381 accounts**
  (or 416 if Will declines to count DM first contact, folding
  the 35 back in).

And one framing correction the evidence forces: whatever tier
Will picks for the remaining pool applies to accounts that
were **live mutuals at the 2025-06-16 snapshot** — not to
diverged or vanished accounts. There are no ghosts in the 419
that the archive can see.

---

## Appendix A — the 381 still-unknown accountIds

(Follow-snapshot-only rows; no interaction trace in any archive
file. Sorted numerically; generated from
`xfactor-deep-scan/scan-results.json`.)


50983, 662323, 1239971, 1761851, 2368891, 3633291, 5844102, 6456682, 6501482, 6532372, 7164742,
7488372, 8656352, 9445792, 9551792, 10318962, 11039392, 11558252, 11894962, 12192172, 12476942,
13442022, 14077832, 14326514, 14357700, 14367761, 14406185, 14427610, 14801554, 14900376, 14922155,
15011961, 15060420, 15335984, 15663872, 16851144, 16888514, 16922792, 17055552, 17879144, 18717036,
18987994, 19061050, 19070202, 19337121, 19914039, 20466744, 20691688, 20811534, 20946945, 21271464,
21487243, 21634130, 22200186, 22200898, 22209201, 22429454, 22665873, 22868434, 23001804, 23698936,
23942310, 24265049, 24381570, 24589305, 24631287, 24702345, 25835509, 26443289, 26598593, 26784152,
27105906, 27318357, 27405573, 28075451, 28191173, 30835369, 31439485, 31672479, 32279704, 33426216,
35054815, 35351610, 38786556, 39930469, 45233567, 47039998, 47632504, 49403457, 49849936, 50671683,
53445919, 54524462, 54925281, 55128931, 62330847, 67172981, 69750060, 75270099, 75807279, 75940441,
76180586, 81349385, 83636128, 88902573, 94309600, 97496021, 104243341, 114092197, 115600215,
120855054, 122122818, 125579048, 126610866, 132619297, 137126152, 145517328, 145708823, 148429062,
150544798, 154093780, 161282809, 161857509, 174013853, 174442637, 176758726, 177939659, 179909059,
186770117, 186800952, 190681215, 194679986, 198235414, 201534073, 212609147, 224414663, 230196814,
245151464, 250931567, 256513537, 262828811, 264287466, 265060217, 275596287, 278847889, 282183485,
286236458, 298067465, 302361317, 302526206, 313492535, 316669755, 332070107, 351606081, 383352099,
387001727, 405449912, 417270796, 424538460, 430049164, 432080159, 450519419, 451941697, 454396494,
463735426, 495387638, 505809619, 516332739, 528691600, 537322206, 541101645, 552881588, 578549372,
604787059, 728146574, 803815220, 804891446, 832992595, 837828661, 845493006, 918071354, 972538586,
1002133868, 1082024598, 1085246726, 1148935274, 1191969444, 1207314114, 1228309698, 1255825231,
1380926120, 1423249482, 1527260750, 1563435474, 1570838677, 1626940213, 1710845430, 1847643528,
1928187433, 1977132896, 2191618363, 2385705209, 2389513807, 2442900444, 2457518725, 2472920462,
2569370685, 2576474998, 2591771845, 2595100837, 2683046204, 2715557434, 2729679972, 2732312276,
2813223643, 2818005622, 2861069495, 2864492055, 2876345515, 2988404436, 2989768866, 3116705203,
3142389116, 3275025523, 3291672411, 3760227496, 3825977773, 4304304014, 4311025529, 4639216160,
4654845854, 4808087615, 709811518167195648, 715676620418322432, 719917326376767488,
725106041155915777, 731729481010806785, 736129618193846272, 752647900677738496, 772190126483079169,
784041641942417408, 786596880679514112, 800605607556329472, 802197601592508416, 811911064376012800,
813381723685785602, 818040396920094721, 829527062012633088, 829703351822536709, 834218107040313346,
854356066888544256, 855379543971856385, 864597520911142913, 875062082185637890, 883215872248102912,
901116117489508352, 942114650501545985, 968322505332043776, 1003395451788386305,
1012020758892220416, 1038930468098457601, 1067074033433366534, 1067074735748444166,
1082338523309633537, 1091934006348865537, 1092843484950773763, 1095833771528486912,
1102973989847216129, 1110658467075743744, 1113928666864549890, 1117672001785798656,
1120028522754531328, 1122266743777431552, 1148610659963297792, 1156049088066072576,
1156707215862063105, 1171152190972391424, 1174050810784886784, 1174078710183424000,
1175570374542548992, 1180471536018427904, 1187752098462490624, 1188270454303277056,
1190978020993044480, 1205358183465803778, 1212850455807586304, 1220744247114006529,
1224560542960050176, 1225171870141624323, 1227223380287533057, 1231187321774538752,
1252311458723086365, 1271916340471889920, 1272726259475382277, 1324124975930904582,
1333103885075050497, 1337491335444656129, 1338868418838085637, 1350274252075778051,
1350360832153157632, 1357086090331525120, 1364444389389443073, 1378634638189531136,
1380952040571088896, 1382538055345528833, 1387062268207140871, 1393410855237165058,
1422053414100475909, 1425881586621304833, 1428005742049648645, 1433017161438703618,
1433889584941699074, 1434273101706104837, 1448358796867293186, 1457016609780994049,
1457529721651187714, 1469079946723270659, 1476305738372980745, 1498112354608979973,
1499266443783061508, 1531177217044127745, 1536991539364171776, 1540906718707720192,
1567493470037630976, 1568800865175347206, 1570477039832145921, 1571160200551493644,
1579074256406822913, 1590404517434114050, 1593824203496722432, 1595531512270708737,
1603246170587140096, 1604622587434254337, 1619332871424024577, 1619609610561753088,
1644605079599849472, 1647599106964029448, 1649042184371597312, 1660287063277576193,
1661813906669535239, 1662498123631951875, 1668435493250318337, 1674695490821054466,
1674696116506353666, 1692110895554658304, 1695102946613071872, 1704343099965669376,
1710726478030147584, 1711210447045787648, 1711703504887394304, 1712943174119755776,
1718024180610879488, 1723005365431005184, 1725441614288408576, 1728798055309152256,
1731501644783988736, 1733747723470348288, 1738580194137448448, 1740442932585676800,
1742217699009150976, 1745282592566628352, 1757791827522912256, 1761623143523745792,
1768690506089762816, 1772019620645367808, 1772107399236603904, 1791956091221274624,
1797496771620560897, 1805977745920307200, 1806588459793973248, 1809878400951312384,
1811504556238393344, 1816778185813426176, 1816853896234401792, 1818255906355720192,
1820996738582519808, 1821169292215513089, 1824278482622550017, 1827773478600359936,
1869212179276173312, 1904684287347077120

— end of report —
