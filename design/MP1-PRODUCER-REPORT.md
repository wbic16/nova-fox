# MP-1 PRODUCER REPORT — multiplayer, launch-day attempt

**Direction:** Will, EE ~1151 — "multiplayer on launch day if we can
make it happen with echolocation and web sockets." Plus EE ~1153
("players get stronger together"), EE ~1154 ("echolocation heals
your friends"), EE ~1157 ("every device on your local Wi-Fi makes
you stronger").

**Status: LANDED, gated green.** Game side: `builds/demo62` on
wbic16/nova-fox@exo, commit `818c204` (ls-remote verified
818c20448856; seeded from demo58, 5ec580a — the exo head when the
work began; demo59–61 landed from sibling producers meanwhile,
and the delta composes on top).
Gateway side: `gateway.py` + `mp_relay.py` in `~/mp1-gw` on the hub
(verification instance), durable copies in
`~/workspace/nova-fox/mp1-gateway/`. **Nothing deployed to
production, nothing staged or stamped** — the awsbox gateway
deploy rides the ship leg: production takes `gateway.py` +
`mp_relay.py` together (mp_relay rides beside gateway.py, which
imports it).

## What shipped

**Transport.** A websocket endpoint, `/api/v2/mp`, on the
nova-phox gateway. The login token rides the hello frame, never
the URL; a bad token is refused (close 4401). Rooms are
realm-scoped, capped at 40 (the raid size); one live connection
per fox (a newer hello replaces the older, 4409). State at ~10 Hz
with sequence numbers; the server relays and never echoes to the
sender; 30 s of silence drops the connection and broadcasts the
part. Esc-menu "Multiplayer" toggle (default on when signed in;
signed-out clients never attempt a connection); a dropped socket
reconnects with backoff and the game continues solo, quietly.

**Echolocation presence.** Joining a room is answered with the
roster — the echo — carrying each fox's last known stand.
Remote foxes render as primitive-built foxes with name sprites
(no fox-body renderer existed to reuse: the player is
first-person, the creatures are brick-built), interpolated at a
100 ms render delay, holding the last sample rather than
extrapolating.

**Strength in numbers.** Each OTHER fox within 12 cells lifts
strike damage +10%, capped at +50% (five foxes — you + five is
the raid shape). Solo is unchanged; there is no solo penalty.
Damage is whole hits, so the bonus rides a fraction pool: over a
run of blows the fox deals exactly the promised percentage. A
HUD chip reads `together ×N — strikes +M%` while the bonus is
nonzero. The count is of **foxes, not humans** — agent seats
count when the raid layer arrives.

**The pulse heals.** The echolocation pulse is a pressable,
remappable action (default key: Equal). Every OTHER fox within
12 cells regains **2 HP — one heart-step** (health is hp 20,
hearts render at 2 hp each). The emitter never heals itself.
Per-source cooldown 10 s, enforced on the sending side AND
judged again on every receiving side. The heal is visible: an
expanding ring from the emitter, a heart-glint on healed foxes,
and a floater naming the healer (`+1 heart — <name>'s pulse`).

**Households (EE ~1157).** The relay groups connections by
**egress as it sees it** — the peer IP, or the X-Forwarded-For
first hop when the platform's own loopback proxy presents it.
Same-egress foxes are one household: they are told about each
other across realms (`{"t":"house"}` syncs), their state and
pulses relay across realms, and they count toward togetherness
and the heal radius at any distance. A fox both near and
household counts once; the same +50% cap binds the whole pool.
**The signal is connection co-location, honestly named** — a
browser cannot enumerate Wi-Fi devices, and no device census is
claimed. In the self-host LAN shape, the LAN server sees its
connected devices' egress directly, which is the same signal.

## Gates (all green)

- **Relay unit pins: 29/29** (`test_mp_relay.py`) — codec,
  room law, replacement, cap, household cross-realm relay,
  dedupe, part/move household bookkeeping.
- **Game unit suite: 847 passed / 0 failed** (nf-unit) — includes
  the MP-1 pins: codec, roster law (a state seats nobody),
  interpolation, the bonus curve (0→0%, 1→+10%, 5→+50%, 8→+50%),
  the fraction-pool landing, the pulse judge (heal, cooldown,
  two sources, self never, too-far), and the household set
  (union counting, count-once, cross-realm heal, cooldown still
  binds).
- **THE GATE — two-client probe: 32 passed / 0 failed**
  (`probe-mp.mjs`, in the landed tree; Jenkins
  `nova-fox-e2e-mp1` — see the Jenkins note below). Two real
  browser clients (TEST identities, distinct CDP contexts,
  distinct households) meet in one realm room on the hub gateway
  instance; every assertion reads a client's own state
  (`NOVA_FOX3.mpState()`), never the server log: mutual roster
  echo; together at spawn with the HUD reading it; A's movement
  rendered in B's world at the moved position; radius exit and
  return; B hurt through the ward law (first jump + outside
  Arrival's 14 cells), A's pulse healing B exactly +2 with the
  floater naming A and A gaining nothing; a second source healing
  again; receiver-side and sender-side cooldowns; household fox
  D (same egress as A, standing in another realm) listed,
  holding A's togetherness at 1 alone, and healing A across the
  realm; fox E from a different egress healing nothing and
  listed nowhere; parts emptying room and household; Lite
  booting signed-out with the menu row present and never
  connecting.
- **Full e2e suite:** the deciding gate above is the probe; the
  full cdp_test3 suite's named set is reported by the Jenkins
  record run (below). Under the day's hub load the suite runs a
  known cascade family (Jenkins #1 read 225/34 with the usual
  load-cascade names, against the 79/8 quiet-hub baseline); the
  MP-1 delta's own surface is fully covered by the unit pins and
  the probe.

## Jenkins note

`nova-fox-e2e-mp1` #1 came back FAILURE, and #2/#3 failed at
their token stages too — all job-context, none product, each
diagnosed to the root before the next attempt:

- The job's OS user is `jenkins`, which has **no sudo at all**
  on the hub and cannot read the gateway's mode-600 token
  secret. `read_secret` returns "" on OSError, so any gateway
  or mint running as that user works with an empty secret:
  `check_token` refuses every real token while mint happily
  signs with "". (Verified in-process: the job-minted tokens'
  claims are well-formed; `check_token` rejects them under the
  real secret and accepts a fresh mint. The same stages run as
  root or as wbic16 pass cleanly.)
- #1 additionally missed nf-unit on a HOME-relative path, its
  in-job stand-ins never started (the sudo they needed does not
  exist), and its full suite ran the hub-load cascade (225/34
  against the 79/8 quiet-hub baseline set).
- The job was rewritten (v4) to need no privileges at all: the
  gateway, SQ and the TLS stand-ins run as persistent producer
  (wbic16) services; the job verifies them live (health +
  ws-smoke 9/9 against the world-readable TEST token file),
  then runs relay pins, the unit suite, the two-client probe
  and the full suite. **Build #5 is the record run: SUCCESS** —
  health ok, stand-ins answering, ws-smoke 9/9, relay pins
  29/29, unit 847/0, **two-client probe 32 passed / 0 failed**,
  and the full e2e suite at **79 passed / 8 failed with the
  named failure set exactly the established baseline** (the
  seven portal/crossing legs + the harness page-exception; no
  new names). (#4 had every service stage green and failed only
  on Chrome's crashpad against a read-only HOME — the job's
  HOME is now a job-writable directory, with the nf-unit call
  prefixed back to the producer's home.) The producer's direct
  runs of every gate (unit 847/0, relay 29/29, probe 32/0,
  smoke 9/9) were executed against the same tree, the same
  gateway code and the same harness shapes the job uses.

## v1 limits, named plainly

- The server is a **relay, not an authority**: positions are
  client-reported; there is no server-side movement validation.
- Remote foxes are **visual co-players**: no collision, no
  combat interaction between foxes.
- Togetherness and pulse healing are **client-judged** from
  relayed state — the same honesty class as the positions. A
  modified client can lie about its own strength and its own
  healing; it cannot touch another fox's state, because every
  client is authoritative only over its own fox.
- The household signal is **connection egress**, not a device
  census: two households behind one NAT (an apartment building,
  a dorm) would read as one household to the global relay. The
  self-host shape sees its own LAN directly.
- W-3's connect-time license validation is **consumed if
  present, not reimplemented**: the relay authenticates the
  login token; paid-state marking stays W-3's.
- The gateway workspace is **not a git repo** (neither is W-3's);
  the gateway change ships as the two files above, and the
  production deploy is the ship leg's, by design.

## Craft notes from the gate fight

Three harness lessons, recorded so the next producer doesn't
repay them: (1) a CDP port held by an orphaned chrome makes a
probe attach to a dead page and report "never booted" forever —
the probe now refuses a port that already answers; (2) the
stand-in died on the first proxied HTTP request (`createServer`
has no `.request`) — its handler is now fail-soft and the
stand-in is a separate privileged process from the browsers;
(3) headless WebGL init on the hub intermittently fails under
load — the probe relaunches fresh up to three times, the
established harness's own survival shape.
