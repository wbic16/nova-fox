**GO-LIVE GATE (Will, 2026-11-27 01:14 CST): this record is a gate for
go-live — Nova Fox does not go live until this batch has shipped and is
playable. The Gumroad publish sequence re-sequences behind it.**

# EE 1034 feedback — Will, 2026-11-27 00:50 CST (playtest of demo31, staged EE 1034)

Verbatim:

- regression on wormholes - less helpful
- weapons/items don't feel natural
- no monster mechanics - add subtle audio cues for battle mode
- no point to digging
- add the ability to fly

Requirements window OPENED on receipt (Will's rule, 2026-11-26 21:33 CST): items
captured verbatim; no build dispatched while the window is open. On close, this
batch becomes demo33, front of the line, seeded from demo32's staged tree;
demo32's ship step (packaging only, no gameplay changes) completes as already
dispatched.

RENUMBERED (2026-11-27 ~01:05 CST): the dev loop's Item #1 build took the
demo33 tree name and committed it to exo (c876a5f, harness-only) mid-flight.
This batch's build lands as **demo34**; the EE 1037 batch renumbers to demo35.

## Will's answers (2026-11-27 00:53 CST) — window CLOSED

1. "the warp mechanic itself feels forced/fake - the tunnel mechanism in a prior
   build was better, but just lacked integration with the world's geometry"
   → restore demo29's tunnel transit; integrate the tunnel with the world's
   geometry (demo31's in-place warp envelope is the regression).
2. "pickup is great - what I do with the item afterwards is a mystery"
   → post-pickup purpose must be communicated in-game.
3. "the monsters don't feel dangerous or particularly intelligent - like blobs
   of dumb" → real threat + intelligence, plus the original item's subtle
   battle-mode audio cues.
4. "where is the coin mechanic? my account is paid in full..." → diagnose why
   the coin economy is invisible/absent in a paid player's live play; make it
   present.
5. "flight is gated on being a paid member or having killed the dragon ;)"
   → flight unlock: paid member OR dragon-kill (dragon is Beat 2; the flag
   check wires now, the dragon side lands at Christmas).

## Addendum (Will, 2026-11-27 00:55 CST)

- "the warp tunnel you build is permanent" → item 1 amendment: a built tunnel
  persists in the world — not consumed by crossing, not a per-crossing effect;
  it is saved with the world across sessions. (Open fork, asked 00:55: shared
  in subspace like gravity, or the builder-player's own world only?)

## Fork RULED (Will, 2026-11-27 00:58 CST)

"wormholes you craft are shared across all players - but if you form a new
wormhole between the same two realms, your old one disappears"

→ Wormholes are SHARED: written to subspace (gateway, append-only, gravity's
precedent), usable by every player. Replacement is per-crafter and per
realm-pair: each player has at most one standing wormhole between a given pair
of realms; crafting a new one between the same pair removes that player's old
one. Other players' wormholes between the same pair stand.
