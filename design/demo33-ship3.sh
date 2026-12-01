#!/bin/bash
set -e
A=~/nf-env/areas/demo33
rm -rf $A/builds/demo34/assets/1037 ~/nf-repo/builds/demo34/assets/1037
ls $A/builds/demo34/assets/ ~/nf-repo/builds/demo34/assets/
cd ~/nf-repo
git add builds/demo34 engine/integration docs/FEATURE-STATUS.md docs/SCROLL-REGISTRY.md
git status --short | grep -v '^??' | head -20
cat > /tmp/demo34-msg.txt <<'EOF'
demo34: EE 1034 feedback batch — GO-LIVE GATE 1 OF 2 (EE 1046)

Will's playtest of demo31 (EE 1034) ruled five items; this batch
answers all five, seeded from demo31 (c769f6f) rebased onto the
demo32 stamp (22aad83) per first-to-ship-gets-the-cake, stacked on
exo head without absorbing the loop's demo33 tree:
(1) wormholes: demo31's in-place warp envelope removed whole
("forced/fake"); the TUNNEL is back as a crafted bore of real blocks
stamped into both realms' chunks by the generator (straight,
axis-aligned, TUNNEL_LEN 15; near half lined in the home realm's
block, far half in the far realm's, crystal course every 5) — the
fox walks it himself, stepping back aborts. Crafted tunnels are
PERMANENT and SHARED: subspace records on scroll 1.1.1/1.1.8/1.1.1
(tun/tunx via the eco outbox, gravity's append-only discipline);
one standing tunnel per crafter per realm-pair — a re-craft retires
the crafter's old one (tunx written first). Named limit: a curved
bore would be non-block fakery, so the bore is straight.
(2) item purpose: every ownable item carries a use line; the pickup
card speaks blurb + use composed from the live bindings, the board
gains a field guide (weapons + what credits buy), the HUD names the
weapon in hand including the sword.
(3) monsters: surface familiars hold 2 hp; a struck thing's pack
shares its aggro (8 cells); pursuit intercepts the fox's velocity,
stalkers close faster from range, steps path diagonally and
wall-slide; contact damage (2) lands only after a ~0.35 s dwell
(the telegraph), recoil cut from 3 steps to 1. Battle audio from
the existing sfx kit: quiet two-tone cue in, softer fall out, low
detuned drone under an active fight. Cute interactions untouched.
(4) coins: diagnosed (FEEDBACK-1034-REPORT) — the economy ticked but
the first flux landed ~3 min in and the only balance was a fragment
of the carrying line, so a paid player saw no mechanic at all. Fix:
a dedicated #purse HUD (flux, credits, progress to the next coin,
"Generator N - paid in full" chip), mint floaters + soft chime,
once-per-session paid toast, purse click opens the shop. Rates are
ruled values, untouched.
(5) flight: gated exactly as ruled — paid member OR dragon-killed
(economy.flightUnlocked, pinned). Dragon flag wired + wal-logged;
nothing in normal play sets it (Beat 2). Remappable Fly binding
(default H); rise is away from the gravity surface, so inverted
flight descends the world Y onto the vault; locked players get a
refusal naming both unlock paths.
Docs: SCROLL-REGISTRY gains the wormhole scroll 1.1.1/1.1.8/1.1.1;
FEATURE-STATUS gains the five demo34 rows and supersession notes on
the demo29 cylinder and demo31 warp rows.
Packaging: the batch's code growth pushed Lite ~10 KB over the
1.9 MB hard cap; build3.py now strips full-line // comments from
the Lite module only (tokenizer-guarded, node --check fail-closed;
sources and Full untouched), freeing 222,906 B.
Gates (final stamped tree): unit 551/551 post-stamp; Jenkins
nova-fox-e2e-demo34-probe #4 SUCCESS (34/34: tunnel craft/walk/
permanence/served-reopen/abort, item purpose, telegraph + dwelt
hit + pack aggro + battle cues, purse/mint/paid-standing/shop,
flight locked + paid + inverted); nova-fox-e2e-demo34 #2 full
suite 79/8 = baseline set, failure names identical to demo26-32;
nova-fox-e2e-demo34-lite #2 SUCCESS 16/16.
Stamp NF_SHIP_EE:1046 exactly once. Full index.html 7,179,146 B
sha256 4382393487dfdea5f5d9e675d9cd290066294e9280df7a9bb6c3f299f5f1d0fd;
Lite lite.html 1,687,567 B sha256 7b4f00e761173bc26aeefe96d6aeb9a4d0be08868396b58c913c9c787438e3bf;
assets/1046/ with sha256 manifest.
EOF
git commit -F /tmp/demo34-msg.txt 2>&1 | tail -2
git log --oneline -1
