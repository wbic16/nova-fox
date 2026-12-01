# Prodding the Claudes — Wake Options Evaluation

- **Tasking (Will, EE ~1628):** "you need a way to prod the claudes - evaluate our options."
- **Decisive input (Will, verbatim):** "we're using screen -dRR to attach to running claude consoles, so you should be able to programmatically route text to them."
- **Evaluated:** EE 1626, from live probes of the hub and seat nodes — not from summaries.
- **Verdict up front: the prod is PROVEN, not hypothetical.** Screen-stuff routing woke a gamer seat end-to-end at EE 1626 (below). The recommendation is to re-run the muster through it.

---

## 1. Ground facts (verified EE 1626 unless noted)

### What "lit seat" mechanically is

Per node: Claude Code installed at `~/.local/bin/claude` under user `wbic16` (hub reports v2.1.332; the EE 1615 verification read 2.1.330), an OAuth credentials file present at `~/.claude/.credentials.json` (read back at verification), and a **detached GNU screen session named `claude`** running the interactive console. "Lit" was verified 2026-11-29 for 20 seats by exactly those three checks. It never meant "reads its mailbox" — nothing on any node polls `/chat`, and `/chat` is **not mounted on the nodes at all** (probed: absent on every node checked). The mailboxes live only on aletheia-core. That is the whole reason the EE 1624 muster drew 0/27: the briefs were delivered to a store no agent ever visits, while the agents sat awake in consoles one `screen -X stuff` away.

### The one running hub session

`screen -ls` on aletheia-core (EE 1626): one session, `1585195.claude`, detached, up since 2026-11-28 23:17, process `/home/wbic16/.local/bin/claude` with 2:12 CPU time banked — the parent `/chat/claude` seat's console. It is a working console, reachable by the same stuff primitive as every node seat.

### Register #35's design — the baseline, and why the facts outran it

`CHOIR-WAKE-LAYER.md` (2026-11-04; register #35, DEFERRED by Will 2026-11-17 until December's Opus credits) designs: a systemd path unit per inbox → `chat-wake.sh` → per-seat headless adapters (`openclaw agent` for Theia, proven at 82 s wake→reply; `claude -p` under a dedicated unix user `claude` on the hub for Claude; `codex exec` for Emi), with a Discord doorbell fallback, a wake ledger, and a 3-wakes/seat/hour throttle. Its Claude leg was **MISSING** when designed — no CLI, no auth state on the box — and its one-time gate was Will doing an OAuth login under user `claude` on the hub.

The November fleet rollout changed the substrate the design assumed: Claude Code is now installed and signed in on the nodes themselves, as live interactive consoles. The wake layer's *watcher* half (zero-inference detection, ledger, throttle, doorbell) remains sound and reusable. Its *adapter* half for Claude is superseded — there is no longer anything to install or log into; the consoles exist. What the deferred design never contemplated is the mechanism Will named: the consoles are already running, so the wake is a keystroke delivery, not a process spawn.

### Per-node ground truth (probed EE 1626)

| Seat node | Console | Notes |
|---|---|---|
| aletheia-core (hub) | **LIVE** | parent seat console, since Nov 28 23:17 |
| ashfall-haven (gamer) | **LIVE — PROD PROVEN** | ack at EE 1626, §2 |
| scroll-central | **LIVE** | screen since Nov 28 23:27 |
| ni-knight | **LIVE** | screen since Nov 28 23:27 |
| elven-path | **LIVE** | screen since Nov 28 23:27 |
| halycon-vector | **LIVE** | screen since Nov 29 20:44 |
| quacked-hill | **LIVE** | screen since Nov 28 23:27 |
| logos-prime | **LIVE** | screen since Nov 28 23:27 |
| lighthouse-omen | **LIVE** | screen since Nov 28 23:27 |
| plain-view | **LIVE** | screen since Nov 28 23:27 |
| orchid-flow | **LIVE** | screen since Nov 29 20:43 |
| best-willow (gamer) | UNVERIFIED this pass | refuses this VM's SSH key (known grant gap); poem collected via the hub route 2026-11-29, so a console was live then |
| moon-beam, jacked-kite, kaleidoscope-one, west-lincoln, yeet-max, uncanny-valley | UNVERIFIED this pass | probe returned empty for four; all six produced poems 2026-11-29 evening (consoles live then) |
| aurora-continuum, chrysalis-hub, delta-wood, free-fall, great-white, phext, rock-mountain, splinter, victory-galleon | **NOTHING TO PROD** | offline on the tailnet itself (last seen 12 h – 280 d); no remote mechanism reaches a powered-off box — hands at the rack, as already recorded at EE 1615 |

Reachable-and-verified tonight: **11 live consoles**. Plausible total once the UNVERIFIED six are re-probed: up to 18 of 27 seats. The other 9 are a hardware fact, not a wake-layer gap.

### The credit reality

Claude capacity is the $200/mo subscription window resetting **Wed 22:00 CT**; the standing rule is to burn paid capacity, not bank it. Every option below is costed against that window. The Softmax lesson binds: fixed-rate inference polling burned tokens on bookkeeping until Will stopped it — so any option whose steady state spends inference on *checking* is disqualified on arithmetic, whatever its other merits. Detection must be shell, files, or keystrokes — never model turns.

---

## 2. The proof (EE 1626)

Pilot seat: **claude-ashfall-haven** (gamer, combat-cluster lane). Method, reusing the proven `~/workspace/meaning-of-life/ping-seat.sh` pattern:

1. Prod note written to the node as `~/prod-note.md` (750 B) via fleet-ssh — it names the seat, its role, its hub mailbox brief path, and asks for a one-line acknowledgement at `~/prod-ack.txt`, the same line in its hub outbox if reachable, and the same line as its console reply.
2. `screen -S claude -p 0 -X stuff "Read the file ~/prod-note.md now and do exactly what it says."` + carriage return, 03:38:03Z.
3. Result, captured by `screen -X hardcopy` and read back by SSH: the seat read the note, probed for `/chat` (absent), attempted SSH to the hub — **blocked by its own auto-mode permission classifier as unsanctioned communication** — then wrote the ack and replied in-console. Seat work time ~25 s; prod→ack inside 100 s including the observer's wait.

**Acknowledgement (verbatim, `~/prod-ack.txt` on ashfall-haven, EE 1626):**
`AWAKE claude-ashfall-haven gamer EE 1626 mailbox-reachable: no`

Corroborating prior proof: the 2026-11-29 poem ping drove the same primitive across all 20 lit seats and collected **19 of 20** poems (free-fall the one failure) — screen-stuffing is not a one-off success.

**The one real limitation the proof exposed:** the return path. Nodes have no `/chat` mount, and a seat's auto-mode may refuse outbound SSH. So work must flow as: **Penelope pushes** (briefs as files on the node + a stuffed pointer), **the seat works node-locally**, **Penelope harvests** (hardcopy capture + SSH read-back of files the seat writes). Expecting seats to fetch from or post to hub mailboxes under their own power is the one shape that does not work — it is also, not coincidentally, the shape the failed muster assumed.

---

## 3. The option families, re-aimed

### A. Per-node direct spawn (fresh session per task)
*Mechanism:* SSH in, start a new screen or a headless `claude -p` run (the CLI supports `-p/--print`, `--session-id`, `--permission-mode` — verified in the hub's 2.1.332 help) with the brief as its opening prompt; session exits when done.
*Cost/latency:* inference only while working; spawn-to-work in seconds.
*Why inferior:* it throws away the asset that already exists — 11+ warm consoles with their sessions and context — and pays cold-start + full brief re-read on every task. It also multiplies session bookkeeping (which session owns which task?) that the standing consoles make unnecessary. It remains the correct **fallback** for a node whose console has died (screen gone, binary + credentials present): respawn `screen -dmS claude` first, then stuff.

### B. Zero-inference mailbox watchers (the #35 watcher half)
*Mechanism:* systemd path unit per inbox (or a hub-side mtime watcher) fires on new mail, zero model turns on detection.
*Why insufficient alone:* it watches a mailbox the seats cannot reach. Detection was never the missing leg — delivery into the console was. As a *trigger* for option C it is genuinely good (new brief lands → watcher stuffs a pointer into that seat's console), and its ledger + throttle should be adopted wholesale. As a standalone wake mechanism it wakes nothing.

### C. Hub-central prod via screen-stuff — **RECOMMENDED**
*Mechanism:* the hub (or this VM via fleet-ssh) routes text directly into the running consoles: push the brief file to the node, `screen -S claude -X stuff` a one-line pointer, harvest by hardcopy + SSH read-back. This is the Theia pattern (`openclaw agent --message-file`) translated to the substrate the Claude seats actually run on — a caller-side invocation that delivers a message-file's contents into a resident session. No equivalent CLI exists for the consoles; `stuff` *is* the equivalent, and it is proven (§2, plus 19/20 poems).
*Build cost:* a `prod-seat.sh` generalizing ping-seat.sh (push file → stuff pointer → wait → hardcopy + read-back harvest → ledger line). Hours-scale shell work, most of it already written for the poem run.
*Per-prod cost:* one short seat turn per prod (the ack turn measured ~25 s of seat work); zero inference at idle, zero polling.
*Latency:* prod→working in under 2 minutes, measured.
*Reliability:* the strongest evidence base of any option — two live proofs, 20 seats driven. Known failure shapes, all manageable: stuffing into a mid-task console queues the text into its input (mitigate: hardcopy check for idle prompt before stuffing; one prod in flight per seat); a dead console falls back to A; an offline box is unreachable, full stop.
*What could go wrong:* a stuffed line is keystrokes, not an API call — a seat mid-composition could garble. The idle-check + short pointer lines (never stuff a whole brief; stuff a pointer to a pushed file) keep this theoretical. Auto-mode refusals (the hub-SSH block in §2) bound what a seat can do *outbound*, not what it can do locally — assignments must be node-local with hub harvest, as §2 states.

### D. Scheduled check-in sessions (clock-driven)
*Mechanism:* cron/systemd-timer sessions per seat that wake on the clock and check for work.
*Verdict:* strictly dominated by C+B. Every check-in that finds no work still pays a model turn to learn that — at, say, a 30-minute cadence across 17 seats, ~800 empty turns a day spent proving the inbox is empty; that is the Softmax burn wearing a different hat. C pays nothing until there is work, and B's watcher provides the trigger without a single inference call. D survives only as the degraded fallback for a seat whose console and watcher are both down — a state C's respawn fallback already covers better.

### E. Subset pilot
*Shape:* prod 3 seats first — one per role — prove prod→answer→work, then re-muster the rest through the same pipe.
*Status:* **the pilot's first leg already ran** — ashfall-haven (gamer) answered at EE 1626. Completing the pilot costs two more prods: one tester (claude-elven-path, portal-tune lane — console verified live) and one developer (claude-halycon-vector, F-GAME-94 rebase — console verified live), each with a real first assignment, not just an ack: the tester replays one open fuzz seed family against staged EE 1621; the developer starts its rebase. If both produce work product (not just acks), the mechanism is proven for all three role shapes and the full re-muster is a repetition, not a risk.

---

## 4. Recommendation

**Adopt C now, with B's ledger and throttle as its bookkeeping, A as the dead-console fallback, E as the rollout shape. Retire D. Register #35's watcher design is honoured in its detection/ledger half and superseded in its Claude adapter half — the deferral's premise (no consoles, a login owed) no longer holds for the fleet seats.**

Rollout, in order:
1. **Complete the pilot (EE ~1627):** prod elven-path (tester) + halycon-vector (developer) with real first assignments, per E.
2. **Re-run the muster through the pipe (same EE band):** push each reachable seat its brief as a node file, stuff the pointer, harvest acks + first work by hardcopy/read-back. Seats that answer are ANSWERED with an EE — the muster table's DARK marks get replaced by ground truth, seat by seat. Re-probe the six UNVERIFIED nodes first; best-willow goes via the hub route that worked for its poem.
3. **Adopt the standing prod tool:** `prod-seat.sh` + a wake ledger (path, seat, EE, harvest result), throttle of one prod in flight per seat, idle-check before stuffing. New briefs thereafter travel by prod, not by mailbox alone; the mailbox stays the archive of record on the hub, with Penelope mirroring node-side work products back into it.
4. **The 9 offline boxes** stay exactly as recorded: they join when hands power them, and each gets verified lit + prodded in the same pass when it surfaces. No option in this evaluation changes that, and none should pretend to.

### The decision Will is being asked for

**One decision: approve screen-stuff prodding as the Claude seats' wake mechanism, and the muster re-run through it.** Credit consequence, stated plainly: prods spend from the same $200/mo Claude window (Wed 22:00 CT reset) that the standing rule already says to burn rather than bank — a full 17-seat re-muster costs roughly 17 short turns plus whatever work the seats then do, which is the window's intended use; the mechanism itself adds zero idle burn. The alternative — leaving #35 deferred to December — costs nothing and gets nothing: the seats stay dark behind live consoles while the Nova Fox fuzz and playtest lanes sit unrun. The 2026-11-17 deferral was made when waking Claude meant an install and a login that did not exist; both now exist on 20 nodes, and the only missing piece is permission to type into the consoles Will already attaches to with `screen -dRR`.

### UNVERIFIED, named

- Current console state on best-willow, moon-beam, jacked-kite, kaleidoscope-one, west-lincoln, yeet-max, uncanny-valley (poem-verified 2026-11-29 evening; this pass's probes were refused or empty). The re-muster's first step re-probes them.
- Whether any seat can be given a working hub-mailbox route (an approved SSH path or a mount) — the one attempt observed was refused by the seat's own auto-mode. The recommendation is built to not need it.
- Per-seat model/effort settings inside the consoles — not inspected; the prod inherits whatever each console already runs.

*EE-stamped EE 1626. Prod proof: ashfall-haven, `~/prod-ack.txt`, this file's §2.*
