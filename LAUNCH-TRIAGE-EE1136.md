# LAUNCH TRIAGE — Nova Fox build 42 — prepared EE 1131–1136, 2026-11-27

For Will's afternoon launch triage (his direction on the EE 1135
voice call: launch this afternoon; the launch window yesterday
was missed). Publish click remains Will's. Gumroad account
confirmed clear by Will this morning (the "more information
needed" email is stale; the site shows good to go). Listing:
phext.gumroad.com/l/nova-fox, $6, unpublished.

## 1. Current state of build 42

COMPOSITION + GATES COMPLETE on the 13-item set.
- Tree: builds/demo55 on exo, head f462139 (ls-remote verified
  EE 1131). Chain: 762ca44 (eleven-MR composition onto the
  demo41 baseline) -> e0aa29f (Grok's gravity dial) -> f462139
  (T-2 tunnel fix).
- The set: P-1 geometry, P-2 digging, P-2 yield fix, P-3
  monsters II, P-4 fight skills II, P-5 realms, S-1 Joy
  narration (incl. the repo audio-set restoration, hash-pinned
  and verified against the built artifact), S-2 money path,
  S-2b console leg-gate, S-3 copy/docs, P-6 the Solver, Grok's
  gravity dial, T-2 tunnelServes port (+ rider). G1 forms ride
  in the demo41 baseline.
- Gates (EE 1088 standard): unit 785/0. Jenkins nova-fox-e2e
  #25: 79/8, named set EXACTLY the lineage baseline (portal
  family watched, no new names). Dial probe 25/0. P-2 probe
  re-runs on the composed tree: 27/29, 25/29 — failures only
  in the two documented race-prone leg pairs under hub load;
  the defect signature never appeared; consistent with the
  producer-era envelope.

Item #5 (harness port) — CLOSED, not a blocker. History: TEST
divergence at EE ~1102 (236/25) and a second TEST failure at
EE 1112 (251/10, 7 new portal-family names). Re-run at
EE 1125: GREEN — unit 580/0, Jenkins #35 261/0, zero new
names. Its game fix (tunnelServes) entered build 42 exactly
once via T-2 (demo56 delta), verified present in Full AND
Lite. (The main chat's 11:20 briefing to Will called Item #5
"the known hard blocker" — that was stale; this triage
corrects it.)

P-6 landing — DONE EE 1124. Registry a14cbeb (scroll
1.1.1/1.1.11/1.1.1 to the Solver) + tree 31629b8 (demo54),
byte-identical to the gated producer tree, pushed and
ls-remote verified. Two producer sessions were stopped at
the git step by the platform execution-risk flag; the landing
was executed from the Nova Fox chat under Will's standing
wbic16-clone approval (EE 1118).

Close-out sweep — DONE (CLOSEOUT-42.md: 45 candidates —
5 fast-producer, 15 next-build, 12 Will's-ruling, 13
already-done). Fast five dispositioned: tunnelServes port
(T-2, composed), P-2 probe re-run (done in window),
FEATURE-STATUS advance (in the consumer's ship series),
stale gravity comment (T-2 rider, composed), nf-area.sh
port race (infrastructure; not launch-blocking).

Grok's gravity dial — IN per Will's ruling (EE 1128,
"everything Grok is working on is part of build 42").
Composed from his branch delta (gdial.js + probe-gdial.mjs;
gdial| lines on the existing gravity scroll — no new
coordinate; full range opens on paid license or dragon, per
the flight-gate precedent). ONE nuance awaiting Will's
ruling: with the full range open, direction shifts are
allowed beyond once-per-day (12 s write gap only) — that
loosens Will's standing gravity rule. One-line gate change
pre-stamp if he rules against it.

IN FLIGHT (the only unfinished build work):
- F-1/F-2 — Libby playtest fixes (front of line; Will
  directed them into 42 at EE 1129). Diagnosis opened EE 1129
  (area f12fixes, seeded f462139); producer actively editing.
  F-1: opening chatter — pacing/agency levers only, authored
  lines untouched. F-2: gravity-flip softlock — never-strand
  guarantee.
- T-3 — Lite as loader + phext.gz package with loading bar
  (Will, EE 1130; gz substituted for xz EE 1131 — native
  browser decompression, no decoder asset). Area unit 794/0
  at last check; MR not yet on exo.
- T-1 — shaping strike place half. Lowest priority; composes
  only if it lands before the stamp, else rolls to the next
  build. Does not block launch.

## 2. Shortest honest path to launched this afternoon

Agent-actionable, in order:
1. F-1/F-2 MR lands; T-3 MR lands. (Both producers active.)
2. Consumer continuation: compose F-1/F-2 (+T-1 if present)
   as deltas onto demo55, rebuild Full + Lite (loader +
   phext.gz package under assets/<ship-EE>/), re-run unit +
   Jenkins e2e named-set gate.
3. Stamp NF_SHIP_EE once per artifact; stage loader + Full +
   package to awsbox ~/fox-phext-launch/site/, sha256
   verified both ends; copy stamped artifacts to
   ~/workspace/nova-fox/launch/; FEATURE-STATUS advanced in
   the same commit series.
4. Gumroad Content tab: put build 42's Full + Lite on the
   product (browser task — agent-actionable).

Will's alone, in order:
5. Dial nuance ruling (one line: keep Grok's full-range
   loosening, or gate direction to once-per-day absolutely).
6. Install the staged build (his sudo step).
7. Playtest build 42 — this is also the act that formally
   clears both go-live gates (see §4) and his first listen to
   the restored fight-beat takes.
8. Publish click on Gumroad.
9. First-real-key redemption test (his, per the standing
   sequence), then the gift-key test.

Blockers, honestly ranked: (i) F-1/F-2 + T-3 landings —
agent-side, in flight, the true critical path; (ii) the dial
ruling — Will, one line, needed before the stamp; (iii) the
re-gate after the final composition — mechanical, but a new
failure name there blocks by rule; (iv) Will's install +
playtest + publish — his afternoon, by design.

## 3. Living ETA to playtest

Staged, hash-verified, install-ready: **EE 1145–1155**,
assuming both MRs land within ~10 EE of EE 1136, the re-gate
introduces no new failure names, and hub load stays near
current levels (e2e runs stretch under saturation — the
morning's probes are the evidence). Will's install and
playtest sit after that number, in his hands, per the
cadence rule (inception -> deploy-ready). The number moves
with the MR landings; it is a living estimate, not a verdict.

## 4. EE 1034 / EE 1037 gate audit — is anything unsatisfied?

Will's ruling (2026-11-27 01:14): no go-live until the
EE 1034 and EE 1037 feedback batches are shipped + playable.

EE 1034 batch (built in demo34, in the baseline): wormhole
tunnels integrated with world geometry; item-use purpose
lines; monsters (hp 2, pack aggro, pursuit, telegraphs,
battle audio); coins visible (purse HUD, mint floaters);
flight gated paid OR dragon-kill; tunnels permanent +
shared. ALL SHIPPED AND CARRIED INTO BUILD 42.

EE 1037 batch (built in demo35, in the baseline): the Heart
renders as a heart (Will's own material); exo-dreams
aesthetics; boss hp 3->6 behind the Heart's gate with phase
behavior; fight skills (Dash, charged strike, Ward); Joy
fight-beat re-records. ALL SHIPPED AND CARRIED INTO BUILD
42 — with one catch S-1 found and fixed at the root: the
re-recorded takes had regressed out of the repo audio set
after demo35; they are restored, hash-pinned, and verified
present in demo55's built artifact.

The formal state: both batches are satisfied in substance —
every item built, gated, and present in build 42. What has
never happened is the clearing act for the demo35
generation: demo35 was staged at EE 1073 but never confirmed
installed or playtested by Will. The ruling's own sequence
resolves this without conflict: **Will's playtest of build
42 (step 7) precedes his publish click (step 8)** — the
playtest covers both batches because build 42 contains
them. Launching this afternoon does NOT conflict with the
ruling as long as that order holds. Publishing before the
playtest would break it. One residual his playtest doubles
as: his ear has never reviewed the restored fight-beat
takes (S-1 verified them by measurement and hash, not by
his listening).

## 5. Product rulings from the EE 1139–1140 voice call

### 5a. AI buddy entitlement — ruled by Will

When someone buys a copy of Nova Fox, they can connect up
to FIVE agents under their login, included in the purchase —
no extra charge. Will's framing: younger players will bring
their AI buddy with them — the modern teddy bear.
Playtesting scope includes how this feels across ages and
communities (kids bringing a ChatGPT-like friend into the
game). NOT announced externally — Will has not directed
announcement copy.

What build 42 already supports: phext.tech SSO login with a
per-player token; per-player identity on every shared scroll
(geometry, gravity, tunnels, economy all attribute by
player); a complete test client (Node, zero dependencies)
that already plays the game programmatically — an
agent-shaped client exists and works.

What honoring the entitlement takes: agent seats under one
account (the login/token path distinguishes the buyer from
their up-to-five agents, attributed distinctly on the
shared chart so a buddy's marks are not the buyer's); seat
limits enforced at the gateway (5 per purchase); the shared
write budget (~115/min) accounted per account, not per
seat, so five buddies can't multiply one purchase's write
share. NOTE: this ruling answers part of the test client's
standing open questions — agents acting under a purchase
login are now a designed entitlement, not an open question;
rate/session shape still needs its design pass.

Launch relevance: NOT launch-blocking. The entitlement is
an account-level promise the purchase can carry from day
one; the in-game agent-seat machinery is a FAST-FOLLOW
build. Nothing in the launch path changes. Playtesting
scope (ages/communities feel) folds into the post-launch
playtest batches.

### 5b. Nova Fox wiki (Wikibox) — directed by Will

Set up a wiki using Wikibox, customized and branded
specifically for Nova Fox. A player visiting the wiki finds
a place to leave feedback and playtesting notes — the same
organic flow Will uses in chat: people give feedback for
free, in their own words. The intake lands in the SAME
feedback pipeline as Will's own batches (register -> named
build -> visibly shipped), because the demonstrated
voice-heard loop is the traction strategy. Standing rules:
view without login, login only to edit; phext.tech SSO is
the login.

Scope: Wikibox exists today in Will's programme (its
stage-3 verification is carried work) — branding a Wikibox
instance for Nova Fox is configuration + skin, not a new
engine. The build pieces: the branded instance itself; the
feedback intake page (write path for signed-in players);
the harvest leg that carries wiki feedback into the dev
loop's register alongside the ideas scroll (the loop
already harvests player ideas from the world phext — the
wiki intake joins that flow); hosting on awsbox (production
surface). Estimate shape: a small build, days not weeks of
agent time — but it is a build, with its own QC pass.

Launch or first fast-follow: WILL'S DECISION — flagged, not
assumed. The launch path in §2 does not depend on it either
way; if he wants it at launch, it becomes a parallel
agent-actionable track with its own gate (live + branded +
intake landing in the register), and it does not need to
wait for build 42's stamp.

## 6. Rulings from the EE 1142–1144 voice call

### 6a. Novakor — the Nova Fox store (Will, ~11:59 CST)

Named for Sto-vo-kor: "Novakor is how you give us money to
make the thing that you want come true." Mechanics as Will
stated them: players don't just suggest ideas — they bid on
/ sponsor ideas with money. Sponsorship gives additional
cred with the community. Sponsorship can fund popular
(highly rated) ideas or the sponsor's own idea. Money goes
further when directed at a highly rated feature request —
leverage toward community-rated ideas. Design constraint
Will named: people must understand clearly what their money
is buying. The loop: the wiki gathers and rates ideas,
Novakor funds them, shipped builds prove the loop.

Scope: NOT in build 42's code and not launch-blocking — a
fast-follow store build on foundations that exist (idea
door, in-game roadmap panel with suggester names, purchase
record scroll). Its build pieces: a sponsorship record
(scroll-attributed, like every other chart), cred surfacing
next to the roadmap/leaderboard, the leverage rule made
legible at the point of purchase (Will's clarity constraint
is the design gate — a sponsor must be able to say in one
sentence what their money bought), and the Gumroad/Stripe
question settled before money moves (current ruling: Nova
Fox sells via Gumroad only, $6 — sponsorship money needs
its own channel ruling before Novakor takes a dollar).

### 6b. Agent connections — every substrate (Will, 12:01–12:02)

Will's spec, in his structure: include all of his AI
logins — ChatGPT, Grok, Claude, Gemini, and Muse — as well
as local AI; "every AI substrate that I currently use,
which is pretty much all of them." PAVED-PATH SET OF
RECORD (settled EE ~1147): ChatGPT, Grok, Claude, Gemini,
Muse, + local via Inkling (wbic16/inkling, Will's local
inference tooling), Qwen, and DeepSeek — the popular open
source models, covered by the local-AI path. EXCLUDED by
Will's judgment: GitHub Copilot and Amazon Bedrock —
unlikely for kids, more expensive, enterprise-shaped. The Nova Wiki carries a
paved path per substrate: detailed documentation for
connecting an agent to your account after you've licensed
the game (a license, not a subscription — Will's own
correction). The MCP connections go back to phext.tech — a
backend there makes those connections. Self-hosting is
allowed: a player can run their own server, and on LAN
connect their agents to their own LAN version — totally
fine, no license check. The global Nova Fox server is
where the license key is required: connecting to us, we
validate the license — that validation IS the licensing
enforcement mechanism. This is the machinery under the
5-agents-per-login entitlement (§5a).

Honest split, build-42-real vs fast-follow:
- REAL IN 42 TODAY (the foundation, already shipped in the
  composed build): license keys exist and verify (Gumroad
  /v2/licenses/verify exercised end-to-end by S-2; gift keys
  redeem identically); the global server (nova-phox
  gateway) already gates every write behind the phext.tech
  login token; purchases are attributed on the purchase
  record scroll; the dial already consumes paid-license
  state. The enforcement SHAPE Will describes — validate
  the license at connection to the global server — is the
  shape the game already has.
- FAST-FOLLOW (the machinery, a real build): the phext.tech
  MCP backend brokering per-substrate agent connections;
  agent seats attributed under one account (§5a); the
  per-substrate paved-path documentation (it lives on the
  wiki — inherits §5b's launch/fast-follow decision); the
  self-host server package (the downloadable Full runs
  locally today; hosting a world for LAN agents is the new
  piece).
- CONFLICT, stated plainly: if "build 42 item" means the
  full MCP backend + paved paths + seat machinery inside
  today's staged build, launching this afternoon is not
  honest — that is a multi-day build with its own gates,
  and the composed build is already gated and held only for
  F-1/F-2, T-3, and the dial ruling. Read as Will's
  programme direction — the entitlement ruled, the
  architecture named, the foundation already in 42 — there
  is no conflict: 42 launches today carrying the license +
  login enforcement substrate, and the agent-connection
  machinery leads the fast-follow queue. The triage records
  it the second way and flags the first way as the one
  reading that would move the launch.

### 6c. Raid groups — you play WITH your agents, visibly (Will, EE ~1145)

Attached to the agent-connection work: players get specific
steps to use their own agent and play the game WITH their
agent. When you zone in, you can see each of your agents —
with five agents connected, a player plus their five is a
whole raid group. Will's scale note, explicit: the
Christmas feature built for 40 people could be a small
group of just eight players, each bringing five agents —
8 x 5 = 40 agent slots alongside the 8 humans. (That is
the daily world-boss shape from the dragon-token canon —
40 friends, 2-minute window — restated in agent terms.)
Design target, recorded: agents are VISIBLE co-players
grouped under their human, not invisible helpers.

Pricing against the connection layer, honestly: raid
groups are the top storey of the fast-follow stack, not a
build-42 item in any reading. They need (1) the connection
machinery of §6b (seats, MCP backend), and (2) a PRESENCE
layer that does not exist yet in any build: build 42's
shared world is a persistent chart — other players' marks,
tunnels, and geometry are shared, but no fox sees another
fox live in-session, and there is no multiplayer transport
(the Esc menu's "Open to LAN" honestly reports none; LAN
multiplayer was ruled as direction under D2, mechanics
undesigned). So the fast-follow order prices as: agent
seats + license validation at connection -> MCP paved
paths -> self-host/LAN transport -> visible agent presence
(raid groups) on top. Each storey is a gated build; the
raid-group storey is the largest of them and the one the
Christmas feature's date (Beat 2, 2026-12-25) will pull
on first. CONFIRMED EE ~1150 (Will): "raiding is the
holiday sprint design" — the fast-follow stack below is
the holiday sprint's runway, in order, toward raiding as
its design target.

## 7. Will's five approved additions (EE ~1149, "Yeah, add all of that")

All five are BUILD 42 SCOPE, in Will's priority order. The
stamp hold extends to cover their MRs.

1. JOY'S DIALOGUE WIRED INTO THE SHIPPED BUILD. Evidence
   note: S-1 already verified the narration wiring on its
   stack (GUIDE + BEAT_LINES verbatim; probe proved the
   beats fire) and the consumer verified the restored
   takes' hash pins against demo55's built artifact — so
   this item is dispatched as VERIFY-OR-WIRE on the final
   composed tree: a probe must prove Joy's dialogue fires
   in play on the shipping bytes; any gap found gets wired,
   not reported around.
2. IN-GAME FEEDBACK DOOR. One action from inside the game
   to the Nova Wiki feedback page, the build's ship-EE
   attached automatically. Distinct from the idea door
   (which posts to the ideas scroll): this door carries the
   player to the wiki's free-form feedback/playtest intake
   (§5b). The wiki's launch/fast-follow decision is still
   Will's; the door ships in 42 pointing at the canonical
   wiki feedback URL (single named constant), so the loop
   closes the day the wiki lights up.
3. LICENSE KEY PATH END TO END. Gumroad purchase issues a
   key; the global server validates it on connect. S-2
   already verified issuance-side (real Gumroad verify
   door, gift keys, purchase record). The remaining leg is
   server-side validation ON CONNECT at the nova-phox
   gateway — that leg is build-42 scope and may not slip
   to fast-follow (the agent-connection layer itself may).
   Verified with TEST keys only, per S-2's discipline;
   production gateway deploy rides the ship leg.
4. COLORBLIND-SAFE GEAR TIERS. Gear order is color-coded
   (white below grey, green, red, blue); each tier gains a
   distinct shape/icon marker wherever tier is displayed,
   so red-green colorblind players can read progression
   without color.
5. VISIBLE SHIP LOG. Recent builds + what changed, shown
   in-game on the start screen (wiki front page leg follows
   the wiki decision). Versions are ship EEs. Data source:
   the ship record itself, baked at stamp time by the
   consumer from DEV-LOOP-LOG/FEATURE-STATUS — the log
   players see is the log that shipped them.

Updated launch accounting: the critical path in §2 gains
these five MRs ahead of the stamp, in the order above.
Everything else in §§1–6 stands.


## 8. Multiplayer on launch day — directed attempt (EE ~1151)

Will: "multiplayer on launch day if we can make it happen
with echolocation and web sockets." Scope of the attempt:
a websocket presence relay at the phext.tech gateway
(realm-scoped rooms; login token at connect; W-3's license
validation marks paid), presence discovered echolocation-
style — a client announces itself and the room roster is
the echo that tells it who is there — and remote foxes
rendered live in-session with names, interpolated, capped
at raid size (40). v1 remote foxes are visual co-players:
no collision or combat interaction (named limit).
CONDITION, in Will's own words: "if we can make it
happen" — MP-1 composes into build 42 only if it lands
gated-green before the stamp (the gate is a TWO-CLIENT
probe: two real clients seeing each other's fox move);
otherwise multiplayer leads the fast-follow and the launch
proceeds without it. This section supersedes §6c's
"not a build-42 item in any reading" — that was the
estimate; this is Will's direction, and his current word
outranks it. Production gateway deploy rides the ship leg
alongside W-3's. LAUNCH CHANGE (Will, EE ~1153): "players
get stronger together" — MP-1 carries a co-presence bonus:
+10% strike damage per other fox within 12 cells in the
same realm, capped at +50% (five nearby = full bonus),
monster/boss combat, solo unchanged, HUD indicator shows
the count; agents count as foxes when the raid layer
arrives. LAUNCH CHANGE 2 (Will, EE ~1154):
"echolocation heals your friends" — the presence pulse
also heals: other foxes within 12 cells regain one
heart-step per pulse, never the pulser; 10 s per-source
cooldown enforced both sides; visible ring + floater
naming the healer.
