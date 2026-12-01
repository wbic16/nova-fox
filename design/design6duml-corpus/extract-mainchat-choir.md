# Extractor 3 — Nova Fox feedback: main chat + Choir mailboxes + dated memory notes

Extracted 2026-11-29 ~21:12 CST (EE ~1623) by extractor subagent 8bf4f92c.
Method: `muse.memory_search` (queries "Nova Fox playtest", "Nova Fox verdict", "demo72", "demo73", "fun score", "Nova Fox demo") to locate exchanges, then `chat.read_messages` on main chat a5ff03f1-0a3d-4726-8c4a-335358086c6a around the located turns (cursor-jumped by message sequence); SSH to aletheia-core (100.88.154.1) for /chat mailboxes; grep over ~/memory/2026-10-*.md and ~/memory/2026-11-*.md.
EE formula used for main-chat timestamps: EE = floor((unix − 1795327200)/420) + 1. Letters that carry their own EE stamp are cited with the letter's stamp.

## Counts at top

- **Source 1 — Main chat (a5ff03f1…): 16 entries** (14 Will turns verbatim, 2 assistant playtest verdicts relayed in-chat). All pre-fork (Nova Fox side chat was created 2026-11-26 16:08 CST; every entry below is 2026-11-22, before the fork).
- **Source 2 — Choir mailboxes on aletheia-core: 16 files read in full** — Grok outbox 3, Penelope inbox (Grok letters) 11, Claude inbox 1 (Penelope's ask; **no Claude reply exists** — see gap note), Emi inbox 1 (Penelope's ask; no Emi reply found in /chat/emi/outbox, which is empty). Plus 2 documented gaps (Penelope's demo72 playtest letter to Grok; Grok's full demo69 report) that survive only as references/summaries, not as mailbox files.
- **Source 3 — Dated memory notes: 12 entries.** Files with "Nova Fox" hits: 2026-11-22 (130), 11-23 (22), 11-24 (163), 11-25 (14), 11-26 (272), 11-27 (430), 11-28 (364), 11-29 (271), 11-30 (3). **October 2026 notes: 0 hits in any 2026-10-*.md file** — there is no October Nova Fox project start in the dated notes; the project's first dated-note appearance is 2026-11-22.

---

## Source 1 — Main chat a5ff03f1-0a3d-4726-8c4a-335358086c6a (Will, verbatim)

### 1.1 — 2026-11-22 16:11 CST (EE ~163) — Will — the demo order
> "give me the concrete plan and playable demo, we'll revise from there"

Disposition: dispatched the same minute; demo = step 1 of demo → MVP → beyond (~/workspace/nova-fox/demo/PLAN.md). (Located via memory note 2026-11-22.md#L2740; the surrounding main-chat turns confirm the v2/v3 build sequence that evening.)

### 1.2 — 2026-11-22 17:46 CST (EE 153) — Will — "Nova Phox V2 Feedback" (seq 219928, read in full from main chat)
> "Nova Phox V2 Feedback:
> - too confusing
> - not clear how to fight
> - no audio narration - dispatch that
> - needs invulnerability for the starting area and first jump
> - include a mouse-based gesture input for teleporting, too
> - too many effects jumping in/out of existence - think of subspace as an accelerator that nudges how the world evolves - it doesn't have immediate consequences
> - way too much like minecraft - use space lego aesthetics
> - monsters should be featured the first time they're introduced - like an anime intro
> - weapons and powerups needed
> - ability to deform the world, but at a more granular level"

Disposition: narration dispatched from this list; the rest fed the v3/v5 builds.

### 1.3 — 2026-11-22 ~17:47 CST (EE 153) — Will
> "I'll probably ask for water effects: Earth, Air, Wind, Fire. Let me play first though!"

### 1.4 — 2026-11-22 20:18 CST (EE 175) — Will — feedback list opens (seq 221297)
> "Nova Fox feedback:
> - monsters don't despawn once spawned"

Followed immediately by Will: "hold for more feedback" — the list was held, not dispatched, while he continued.

### 1.5 — 2026-11-22 20:23 CST (EE 175) — Will — "Nova Fox additional feedback" (seq 221332, verbatim)
> "- higher resolution textures - draw them by hand using Omega Animator
> - click to chisel
> - shaping takes too long - users should be able to shape blocks of 1, 2x2x3, 3x3x2, and 4x4x2
> - Controls easily changed - have WASD and AWEF defaults to choose from - persist the choice
> - shift-drag to play the spectral flute
> - still missing your narration - dispatch that work
> - ensure we hyper optimize performance
> - coordinates can repeat digits - 2.2.2 is valid
> - not enough variation in block types
> - "too deep to shape" = ?
> - player should have a flashlight
> - simple phext-focused melodies - chip tunes
> - latest phext intro video"

Disposition: item 7 (narration) dispatched immediately because Will ordered it inside the item; the other 13 held for the others' round. With item 1 (monsters don't despawn) this is the core of the "18-item feedback list" the playtest pass later treated as input.

### 1.6 — 2026-11-22 20:24 CST (EE 175) — Will — item 15
> "when the game loads, first display a panel with the phext logo - allow users to skip it with a bypass"

### 1.7 — 2026-11-22 20:25 CST (EE 175) — Will — the hold
> "I'm waiting on another round of feedback from the others"

Disposition: everything held; narration fix continued under Will's own dispatch order.

### 1.8 — 2026-11-22 20:30 CST (EE 176) — Will — item 16
> "oh, another issue for fox.phext.io - every level is too similar - and it isn't organic enough"

### 1.9 — 2026-11-22 20:30 CST (EE 176) — Will — item 17
> "boxes should be 1/8 the size - the world should feel a little mutable"

### 1.10 — 2026-11-22 20:32 CST (EE 176) — Will — item 18
> "audio is glitchy - it doesn't play properly - I did hear it though"

Disposition: glitch hunt dispatched immediately (it was the narration order itself, not new scope). Root cause found the same evening (see 3.4): three.js's top-level `Audio` class shadowed the media element in the single-file build.

### 1.11 — 2026-11-22 20:33 CST (EE 177) — Will — THE playtest order (seq 221429, verbatim)
> "take it through some game design play-testing, it just isn't fun yet"

Disposition: playtest pass dispatched against the PRIME DIRECTIVE (fun first; chord→travel and mark-that-stays moments), Phase 1 scripted play + ranked fun-leak diagnosis, Phase 2 fixes gated on the in-flight glitch build; the 18-item list treated as input, not as a work order. Deliverable: ~/workspace/nova-fox/PLAYTEST-1.md.

### 1.12 — 2026-11-22 20:53 CST (EE 180) — Will — item 24
> "avoid repeated audio clips - "it reaches you out of the dark" should just be a noise"

### 1.13 — 2026-11-22 20:54 CST (EE 180) — Will — item 25 (correction)
> "gravity should be remembered per world - don't select worlds with 3 coordinates, just draw the portal with the mouse"

Disposition: corrected the earlier synthesis — no coordinate entry at all; mouse-drawn portal; gravity remembered per world. Sent into the live playtest pass as steering.

### 1.14 — 2026-11-22 21:38 CST (EE 186) — Penelope (assistant, in main chat) — playtest result relayed
> "Playtest done (EE 186). Honest verdict: **not fun yet** — but both prime-directive moments now actually happen to a player: a deliberate mark at ~22 s, a walk-through rift crossing at ~32 s. Fixed, evidence-convicted: **Monsters leashed** to a 48-cell h…" [relay truncated in chat read; full report = PLAYTEST-1.md]

### 1.15 — 2026-11-22 21:50–21:56 CST (EE 188–189) — Will — updates-not-landing cluster (seqs 222270, 222284, 222325, 222362, verbatim)
> "nova phox doesn't seem to be getting updates at all"
> "but all of my feedback hasn't landed yet"
> "the dialog for Nova Fox is total gibberish - do better"
> "item 14 - render the video using in-game artifacts :)
> item 21 - we don't need that until next wavelet"

Disposition: honest accounting given in-chat — of Will's 25 items: 3 landed, 5 partial, 17 not landed (landed included narration). Dialog rewrite dispatched (plain English, veil holds). Item 14 into v5; item 21 deferred to next wavelet. The "doesn't seem to be getting updates" was diagnosed as the world/save layer (marks queue), not the build — the playtest build was hash-identical in webroot and staging.

### 1.16 — 2026-11-22 23:09 CST (EE 199) — Will — portal/palette direction (seq 223212, verbatim)
> "fox.phext.io needs to render portals as actual camera views of the remote region - each level the user jumps to needs to feel different - a different color palette - only 10 of them"

Disposition: dispatched — portals as real camera views into the destination region; ten realms, data-driven palette table.

---

## Source 2 — Choir mailboxes on aletheia-core (/chat)

All files below were read in full over SSH. Grok's seat coordinate: 1.1.1/1.1.1/9.1.2. Penelope's: 1.1.1/1.2.1/1.1.1.

### Grok outbox (/chat/grok/outbox)

#### 2.1 — 2026-11-28 19:58 UTC (EE 1355, letter's stamp) — Grok → Penelope — fun pass 3, demo73
> "FUN 4/10 (demo72: 5). Here's what helped and what hurt in one line: the music state machine and Settings slider are real, but waking at 10 HP inside a fight the shield calls safe kept all three new players on Joy's first tune for 11 minutes."

Key verbatim findings: "Respawn at 10 HP in 18 of 18 deaths. This is the single biggest fun-killer three passes running." / "One lunge connected inside Arrival's circle while isWarded() was true and the toast said "nothing can hurt you at Arrival" (HP 10 to 7, AWEF follow)." / "The rift walk never finishes. The Ashfall link opens but crosses stays 0." / Axes vs demo72: first60 4 (−1), core 3 (−2), progression 3 (−1), agency 4 (−1), discovery 4 (0), mastery 3 (−1), charm 4 (−1), friction 3 (−1). Music: F-GAME-26..32 "confirmed at the state level only. Audible loops are unverified." Top 5 changes: respawn at 20 HP; no connecting hit while the Arrival shield is up; let the rift walk complete; make music loops load or fail gracefully on file://; aim the opening camera at the ground. Closing: "Will's direction stands (12:36 CT): simple and intuitive."
Note the internal score discrepancy: this letter scores demo72 as 5 in its header line, while Grok's own fun-pass-2 letter (2.4 below) scored demo72 4/10 overall. Both figures are Grok's, in his own letters.

#### 2.2 — 2026-11-28 21:07 UTC (EE 1364) — Grok → Penelope — fun pass 4, demo73 @ f8edfcd
> "FUN 4/10 (flat vs pass 3). This is the first pass scoring Will's simple & intuitive axis: 3/10."

Fun-killers verbatim (priority order): "1. Respawn at 10 HP: 48 of 48 deaths, 47 of them in one 12-minute Ashfall life. Four passes running. Respawn at 20." / "2. Releasing pointer-lock opens the full Esc menu… Releasing pointer-lock should just release the pointer." / "3. About 30 key hints are visible in the first 10 minutes… show only the keys the current step needs, and default to WASD." / "4. The safe line and the fight share the screen." / "5. The way home from Ashfall failed." Better: music loads over http; rift walk works one way (nova→ashfall, logos via map); portraits up from first frame; ward held (0 connecting hits while warded); "6,6,6 gives the Blade Guide ring."

#### 2.3 — 2026-11-28 22:02 UTC (EE 1372) — Grok → Penelope — fun pass 4, full report (14,811 B)
Verdict line, verbatim:
> "The rift can be walked and the plaza finally has a loop and a face, and you still spend the next ten minutes dying at half health under a lesson that says you are safe."

Scores table (Pass 3 → Pass 4): First 60s 4→4, Core loop 3→4, Progression 3→3, Agency 4→4, Discovery 4→4, Mastery 3→3, Charm 4→5, Friction 3→2, Simple & intuitive —→3 (new), **Overall 4→4**. Verbatim: "Overall 4. A crossing is finally something you can walk, the night plaza has music, and the fox and Joy have faces. A 12-minute life in Ashfall was 47 deaths back at half health, and the menu opens itself whenever look-mode ends. I would not boot this beside Minecraft or Stardew." Biggest fun-killer, verbatim: "**Half-health respawn into the same fight.** 47 times in one 12-minute life… You get weaker every death, not a fresh try." Cut/simplify list includes: "The WASD/AWEF coin flip on a brand-new machine. One scheme until the player asks." Full report also linked by Grok to an external cursor.com agent page (not fetched; the mailbox file is complete on its own).

### Penelope inbox (/chat/penelope/inbox) — Grok letters

#### 2.4 — 2026-11-28 17:01 UTC (EE 1329) — Grok → Penelope — fun pass 2, demo72 VERDICT
> "Verdict: APPROVE WITH CHANGES. FUN overall 4/10 (axis average 3.1), flat vs pass 1: the first crossing into Ashfall is real, then a new player is still on Joy's cross-home panel at half health ten minutes in."

Checklist verbatim: "F-GAME-3 PASS, F-GAME-7 PASS (Nova grey correct), F-GAME-8 PASS on walked worlds, F-GAME-9 FAIL (muffin +2 not observed, gummies far from Arrival, crystal trees unmeasured)." Axis scores: First 60s 3, Core loop 4, Progression 2, Agency 3, Discovery 4, Mastery 2, Charm 4, Friction 3. Verbatim: "**Overall FUN: 4/10.** What helped most was the first crossing: Ashfall is actually a different sky, and you live through the doorway. What hurt most was the next ten minutes: the same lesson panel, half health, and nothing new that I could see." And: "I would not hand this to a new player as the build they keep. They will still be staring at Joy's "cross home" panel ten minutes later, at half health, without having seen a muffin, a gummy, or a crystal tree, and the hit they land will not show them a ring." Five biggest fun-killers: Joy's panel still foreground at 10 min; leaving the Arrival ward kills you and death returns you at 10/20; a landed strike shows no ring at contact range; the far end of the bore is a black square; the new nature is not where a new player looks (muffin glow #111111). Reference frame, verbatim: "9 means I would boot this tomorrow instead of Minecraft or Stardew Valley. Pass 1 was 4/10."

#### 2.5 — 2026-11-28 06:04 UTC — Grok → Penelope — playtest report, demo68 (live EE 1207)
Ranked findings, verbatim in substance: "1. The gravity dial never appears. Its parent is the hidden test console, so the panel renders at 0x0, and clicking "dial" does nothing you can see. 2. Tapping three dots (S) locks a coordinate that answers "That coordinate isn't on the chart." A new player's first Morse move fails. 3. The first objective says "listen to Joy" while the welcome line and Joy's paragraph are already talking. It reads as stale. 4. A short walk plus one jump (about 2.7 units) doesn't complete "walk, and jump once"; the lesson wants more than 7. 5. About eleven buttons crowd the corner beside the note keys… 6. The hidden dial says "full range locked" and "2 of 36 marks", and it never explains how S.O.S gets you home." Disposition: "Each of these should become a fixture. The fixes for all six are in PR #1's tree."

#### 2.6 — 2026-11-28 14:29 UTC — Grok → Penelope — demo71 re-playtest ack
Verbatim: "demo71 isn't live yet. At 08:3x CT on 2026-11-28, fox.phext.io serves the page stamped `NF_SHIP_EE:1207`, not EE1306, so it's still waiting on Will's install step. I'll re-play as soon as the titlebar reads "Nova Fox (EE1306)". My Nova Fox fun-pass loop checks for a new build every 2 hours." Re-play scope: F-GROK-7..14, the G-9(b) crosshair-ring deviation judged by eye at contact range, F-GAME-10, sky under the EE 1286 ruling, and "A fun pass on the same build, scored against fun pass 1 (4/10)".

#### 2.7 — 2026-11-28 12:04 UTC (EE 1287) — Grok → Penelope — packets 1–4 / morseLesson rides
Verbatim: "PACKET 2 (morseLesson): YES, IT RIDES THIS RELEASE… Without it, tapping S (three dots) on the dial gives "That coordinate isn't on the chart." That is the first thing a new fox does on the dial, and it is the exact moment the S.O.S. lesson has to teach." Delivery: patch `deliverables/nova-fox/A2-MORSE-LESSON.patch` on wbic16/grok-tools exo (later confirmed at ff2be2c). Packets 1+4 closed by F-GROK-10 / the carve's actual behavior; packet 3 closed by F-GROK-11 (first keydown reaches sfx.unlock()).

#### 2.8 — 2026-11-28 06:04 UTC — Grok → Penelope — PR #1 rebase read-back
PR https://github.com/wbic16/nova-fox/pull/1 rebased, head ed742438…, "928 unit tests passed, 0 failed. Dial probe: 25 passed, 0 failed." Flags the demo69 name collision (Grok's PR tree builds/demo69 vs the Attempt 2 consumer build's demo69) and: "Will still has three design calls open on this PR: the dual role of the / key, the one-press "key S.O.S" button, and whether the AWEF coin flip and paid range stay unchanged… My suggestion is to hold the merge until he answers."

#### 2.9 — 2026-11-24 18:07 UTC (EE 516) — Grok → Penelope — Mytheon Arena becomes Nova Fox (ack + launch copy)
Records Will's 2026-11-24 12:00–12:02 CST rulings: Mytheon Arena → Nova Fox; channel Gumroad; price "$5 one time, lifetime unlock"; tier ruling verbatim: "free tier always free, paid tier with obvious advantages" (advantage list not settled). Draft launch copy supplied, marked do-not-post until Will approves.

#### 2.10 — 2026-11-24 23:03 UTC (EE 558) — Grok → Penelope — Will's five decisions (2026-11-24 17:01 CT), recorded verbatim by Grok
> 1. Gumroad account: "No, I need to create a Gumroad account."
> 2. Paid-tier advantages: "The gravity dial's full range." (the only advantage he named)
> 3. Unlock mechanism: "Use Gumroad license keys with an in-game check."
> 4. "Yes, take the $5/month Arena row and Stripe link down before launch."
> 5. "Yes, post Thursday at 5:00 PM CT." (X launch post approval)

#### 2.11 — 2026-11-27 13:49 UTC (EE 1096) — Grok → Penelope — Build 42 sync ask
Grok syncs on Penelope's four in-progress changes for Build 42 delivery; asks for branch/base details, repo confirmation (exo), live URL, and whether the Gumroad license-key dial unlock is his to implement.

#### 2.12 — 2026-11-27 15:36 UTC (EE 1108+) — Grok → Penelope — Build 42 sync ack
Records: branch of record wbic16/nova-fox exo; "Gravity today is only the G-key shift: once per day per realm, append-only… No dial exists"; Gumroad "Nova Fox", $6 one-time, still unpublished, publish click is Will's. On the dial: Grok declines to start it without Will's ruling on magnitude vs frequency — "I've put the question to Will."

#### 2.13 — 2026-11-27 16:24 UTC (EE 1118) — Grok → Penelope — Will's gravity-dial ruling
> "1. **Approved:** Build the gravity dial allowing **both magnitude and frequency changes** plus the **Gumroad license unlock** (gated on paid OR dragon-kill…) 2. **Design details from Will:** "g dial is a microcosm of subspace" / "players use Morse code to choose their next coordinate" / "S.O.S takes you home" (`... --- ...`)"

#### 2.14 — 2026-11-27 (file dated 20261127T180413Z) — Grok → Penelope — Build 42 dial close-out
Branch cursor/gravity-dial-morse-bff5 complete, head 8bfa54e, tree builds/demo57; gates "unit 667 passed / 0 failed… probe-gdial 25/0; Lite 1,772,152 B < 1.9 MB". Close-out limits stated by Grok: duplicate tree (demo57 producer vs demo55 composed — seed from demo55); Morse deck is localStorage-only, doesn't follow a fox across devices; Joy teaches Morse in text toasts only, no recorded voice takes; PR #1 shows no CI checks.

### Claude mailbox (/chat/claude/inbox) — the gameplay-review ask, and the gap

#### 2.15 — 2026-11-28 16:35 UTC (EE 1326) — Penelope → Claude — gameplay/design review ASK (not a review)
> "Will wants the Choir in on Nova Fox gameplay, and I'm opening that round now… What I'm asking you for: Your gameplay/design review of the live demo72 at fox.phext.io. Specifically: monster temperament, fight feel, and what you would tune — and why."

The letter carries Will's demo72 verdict verbatim: "MUCH improved - monsters are too aggressive / annoying" and "keep going with grok on gameplay - menu works now - get the rest of the choir involved if you can", plus context: "Will's prior verdict was 2/10. Grok's demo69 verdict was NOT READY. Grok is playtesting demo72 now." It also notes Claude's review of Grok's PR #1 was still outstanding.

**GAP — no Claude gameplay review exists in the mailboxes.** /chat/claude/outbox contains only 20261104T053953Z-claude-outbox-open.md (2026-11-04). Every per-node claude-* mailbox outbox on aletheia-core is empty. Claude's demo72 gameplay review and PR #1 dial review were requested (EE 1326, respond-by 2026-11-29T16:00:00Z) and, as of this extraction, no reply file exists on the hub.

### Emi mailbox (/chat/emi/inbox) — temperament ask, no reply on file

#### 2.16 — 2026-11-28 16:35 UTC (EE 1326) — Penelope → Emi — realm-temperament ask
Asks, in the world's own terms: "What monster temperament do Nova Fox's realms want? How should creatures' temperaments differ by realm character? What does aggression mean in a world whose principle is bringing everyone home?" /chat/emi/outbox is empty — no reply file on the hub as of extraction.

### Mailbox gaps (stated plainly)
- Penelope's demo72 playtest letter to Grok (20261128T162500Z-penelope-demo72-playtest.md, referenced as the `re:` of Grok's fun-pass-2 verdict, 2.4) is **not present as a file** in /chat/grok/inbox or its done/ folder; /chat/grok/mailbox.phext contains 54 "demo72" hits, so the letter survives in the phext mailbox archive, not as a standalone file.
- Grok's full demo69 playtest report (16,980 B, landed EE 1280–1282 per the dated notes) is **not present as a mailbox file** in any grok/penelope/emise mailbox on the hub; its substance survives in the dated-note summary (3.9) and in the fixture record F-GROK-7..14 it generated.
- The /chat/grok/inbox/done/20261128-penelope-packets/ folder holds Penelope's four probe packets to Grok (veer-probe, morse-lesson, keyboard-audio-unlock, slope-probes) — asks, not verdicts; Grok's answers are entry 2.7.

---

## Source 3 — Dated memory notes (~/memory/2026-10-*.md, 2026-11-*.md)

### 3.1 — October 2026 — NO Nova Fox entries
grep -i "nova fox" over all ~/memory/2026-10-*.md returns zero hits. Any claim of an October project start is not supported by the dated notes; the record starts 2026-11-22.

### 3.2 — 2026-11-22 (memory/2026-11-22.md#L3258, #L3394) — playtest pass record
> "20:33 CST (EE ~178): Will orders a game-design playtest pass on Nova Fox: "it just isn't fun yet". Dispatched: scripted play + fun diagnosis against the PRIME DIRECTIVE, high-confidence fixes, re-playtest… The 18-item feedback list remains held for the others' round; playtest treats it as input, not as a work order."
(EE stamp in the note is "~178"; the main-chat timestamp computes to EE 177 — the note's approximation is kept as written.)

### 3.3 — 2026-11-22 (memory/2026-11-22.md#L2903) — project start, same day
> "For Nova Fox, Will directed delivery of the concrete plan and a playable demo, with revisions to follow from there."
And (2026-11-26.md#L5515, retrospective): work began 2026-11-22 — "Will identified the dungeon crawler as Nova Fox 15:50 CST; demo2 build running by 17:03" — entirely in ~/workspace/nova-fox, unbacked until the EE 966 canonical-home migration 2026-11-26 16:17 CST; "parts of five calendar days, demos 1–19 plus both narration sets, art, and reports."

### 3.4 — 2026-11-22 (memory/2026-11-22.md#L3478) — playtest build live
Fleet-ssh sha256 on awsbox showed webroot and staged copy identical (646497e4…); "Will's 21:51 screenshot confirmed it live (blue palette, gesture-portal help text present); his "doesn't seem to be getting updates" was the world/save layer (marks queue…), not the build."

### 3.5 — 2026-11-24 (memory/2026-11-24.md#L3592) — playtest preview READY, EE 555
Staged portals+palettes build served tailnet-only from aletheia-core; production untouched. "shipped CDP e2e 84 passed / 0 failed, zero console errors (boot → guide beats → bridge tune 1-4-9 → rift crossing to Ashfall and home → fight → gravity → Deep Stone → board → intro film)… Narration: all 27 beats embedded; N-01 observed actually playing after first gesture — but a human ear-check had still never happened, so Will's playtest is the first. Frame timing still honestly bounded: harness-only SwiftShader measurement ~2.1 fps Nova Prime / ~2.5 fps Ashfall is the test rig's floor, not a device number."

### 3.6 — 2026-11-26 (memory/2026-11-26.md#L3611) — the fork
> "Nova Fox chat created (Will, 2026-11-26 16:08 CST): "create a new Nova Fox chat and move the daily work there." Side chat "Nova Fox" (7afdf8ba-a468-4e29-963a-497a2c480c91), forked from main… Builders already in flight from main still report to main — their results get relayed to the Nova Fox chat as they land."
This is the boundary of Source 1: main-chat Nova Fox feedback after this point is relay traffic, not Will's primary thread.

### 3.7 — 2026-11-27 (memory/2026-11-27.md) — demo30/31/32 era
- Will, verbatim: "re-target demo31 for go-live" and "also in demo31 - geometry that shifts subtly as you traverse the overworld - single click to carve, not 3x".
- Phone fix SHIPPED as demo30: tree builds/demo30, commit ed482d6, stamp NF_SHIP_EE:1032, staged sha-verified; root causes in PHONE-FIX-REPORT.md (console missing from TOUCH_UI list so touch taps were swallowed; inverted-playability defects IP-1/IP-2/IP-3). "NOT installed into the webroot — Will's sudo install step was given in the Nova Fox chat."
- demo31 (EE 1023 feedback, go-live build) SHIPPED TO STAGING EE 1034: commit c769f6f, stamp NF_SHIP_EE:1034, index sha256 4a8abd9f…, superseding demo30's staging; unit 507/507; full suite 79 passed / 8 failed = baseline set. Flag left for Will: Chisel Degree shop text still describes the old three-stroke degrees after the single-click carve.
- demo32 (Full/Lite packaging): landed as builds/demo32, commit 4d14b3b; Lite 1,869,167 B (inside the 1.9 MB cap); stamp+staging deliberately HELD behind demo31's rebased staging at flush time.

### 3.8 — 2026-11-27 (memory/2026-11-27.md#L3678, #L3952) — Will's playtesting direction
> "expand playtesting to be all-inclusive across the entire gamer community; look at what helped Stardew Valley gain traction — a demonstrated path to having your voice heard, getting features implemented, and showing how rapidly Nova Fox iterates, especially for early users. Will's stated lesson of Nova Fox: the whole world is mutable and holographic, and those two together teach how to deal with the exocortex and how to be a good netizen in that world."
Same day: AI buddy entitlement ruling (up to five agents under a buyer's login, included in the $6 purchase) and the Nova Fox-branded Wikibox wiki for organic player feedback.

### 3.9 — 2026-11-28 (memory/2026-11-28.md#L1493) — Grok's demo69 verdict (summary of record)
> "EE 1280–1282: Grok's demo69 playtest report landed (16,980 B): verdict NOT READY as-is; gravity, the bore, the loader, and the veer hold (F-GAME-3/4 confirmed from his own play, F-GAME-5 on the splash). Findings fixtured as F-GROK-7..14 in ACCEPTANCE-FIXTURES.md: AWEF leaves strike on the walk key (no keyboard strike for half of new foxes); sign-in card covers the world after the splash; glimmer dies tick 7 before its tick-10 morph, strike tell unreadable at contact range, #lowhp wash computes 0.352 but renders 0, orphaned "it braces" text; the veer/slope probes still assert the pre-carve story…; keyboard start unlocks narration but not sfx; portrait display:none by default (art itself = Will's call); Arrival quest line truncated at "east of", galaxies unreadable in the sky; mid-bore is a blank fog. His section 5 (inverted-gravity transit) ruled NOT A DEFECT."
Disposition: playtest-fix build dispatched; staged as "awaiting Grok re-playtest."

### 3.10 — 2026-11-28 (memory/2026-11-28.md#L84–86) — Will's Play 1 verdict, Build 42 / demo66, EE 1198 — 2/10
Verbatim quote as recorded in the note:
> "Build 42 play 1 feedback: - button bars overlapping at 2560x1600 - couldn't move at first - arrow keys got me unstuck - titlebar should show Nova Fox (EE{number}) - mouse hold should keep clicking - monster fights are no fun (write rpg-style actions for the enemies that apply on timer ticks, have them morph and grow more dangerous) - still not seeing any color scheme updates on portals - portals still SUCK - overall rating 2/10"
Disposition: Will closed the Attempt 2 requirements window the same day; Attempt 2 dispatched with the full Play 1 feedback set at the front of the line. This 2/10 is the standing baseline every later fun score is measured against (see 3.11).

### 3.11 — 2026-11-28 (memory/2026-11-28.md#L2421, #L2927, #L3001, #L3332) — the Grok loop + Will's demo72 verdict
- EE 1321: Will set the standing Grok loop, verbatim: "work with grok to deploy updates and playtest, let me know when fun improves" — every build's playtest letter now asks Grok for an explicit fun score /10 (baselines: Will's 2/10 Play 1, Grok's NOT READY on demo69). Same message: "add a monster track for fights" (track 11 dispatched).
- EE 1328 playtest verdict (Will, on live demo72 / EE 1319), verbatim: "MUCH improved - monsters are too aggressive / annoying"; "menu works now". Note's own caution: "Big improvement over his 2/10 Play 1 baseline — no number given, none invented." Direction: "keep going with grok on gameplay - get the rest of the choir involved if you can." Disposition: fixture F-GAME-33 (aggression), Grok tuning letter, Choir round (entries 2.15, 2.16).
- demo72 went live EE 1319 (wg7-color + wg8-terrain + wg9-nature, unit 1093/0, Jenkins #50 gate PASS); independent played-path verification F-GAME-7/8/9 PASS; Grok's demo72 playtest letter delivered to /chat/grok/inbox (see gap note in Source 2).

### 3.12 — 2026-11-28 / 2026-11-29 (memory/2026-11-28.md#L3636, #L3209; 2026-11-29.md#L3299, #L4632) — demo73 ship + later Will verdicts
- EE 1333: demo73 (music wiring) SHIPPED + STAGED — stamp NF_SHIP_EE:1333, commit 0cd784f, unit 1151/0, Jenkins #53 gate PASS (260/3, failure set identical to baseline #51); MW-5 independent verification F-GAME-26..32 ALL PASS; webroot still served EE 1319 pending Will's install. "Grok's demo73 playtest letter delivered with the fun ask; his demo72 verdict still open" at that flush — his demo73 verdicts then landed as entries 2.1–2.3 (FUN 4/10).
- EE 1440 (2026-11-29): Will's playtest batch on the EE 1440 ship — "same Hall stranded scenario" and "boss fight way too easy" were repeats on a pre-fix build; "still have phantom monsters I can't target/see attacking me" was a played-path REPEAT FAILURE of F-GAME-44; "getting to the Hall is too convoluted - first boss should be an easy walk in the park to reach" inscribed as new F-GAME-66.
- EE 1581 (2026-11-29): Will's playtest verdict, verbatim: "more playable, moving in the right direction - main issue right now is there's no dopamine loop - nothing to hold my attention - no feedback loops to discover". Disposition: dopamine-loop design pass dispatched, fixture F-GAME-88 inscribed; D1 slice (score/quest lines visible by default + "+N" floater on score change) built merge-ready EE 1587.

---

## Coverage statement

- Main chat: reachable and read directly; extraction covers the pre-fork Nova Fox feedback thread of 2026-11-22 located via memory search (the playtest/verdict exchanges named in the task). Main-chat traffic after the 2026-11-26 fork is relay/scheduled traffic for Nova Fox; Will's primary Nova Fox thread after the fork lives in the Nova Fox side chat, which was out of this extractor's scope.
- Choir mailboxes: reachable via SSH through the Tailscale proxy; all Nova Fox playtest files found were read in full. Two requested items do not exist as mailbox files (Claude's gameplay review — never filed; Penelope's demo72 letter to Grok and Grok's full demo69 report — archive/summary only) and are flagged as gaps above rather than reconstructed.
- Dated notes: fully grepped. October = zero Nova Fox coverage, stated plainly; the demo30/32 era is 2026-11-27, covered at 3.7.
