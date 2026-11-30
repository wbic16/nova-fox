# Nova Fox demo19 — the control-scheme preference (EE 989)

Will's direction (2026-11-26 16:17 CST): recognize him and give him AWEF
automatically — account wbic1, machine lilly — or at least let him set a
scheme preference in local storage. Built as demo19, seeded byte-for-byte
from demo5 (index.html 4,931,903 B, sha256 98207789…; demo5 verified
untouched after the build, same hash). Not staged, not deployed.

**demo19/index.html: 5,412,508 B, sha256
0a967fd20917d28a7c1d7255257a9223f566aff87da06324110fe60ffa5281e3**
(the growth over demo5 is the two embedded N-03 variant recordings).

## The detection limit, stated plainly

A web page cannot read the visitor's Chrome profile/account name or
their machine's hostname. No web API exposes either — not the user
agent, not any permission-gated interface; the information simply is
not in the browser's surface for pages. This build does not fake it
(no UA sniffing dressed up as identification). The honest mechanism
that achieves the actual goal is the stored preference below: Chrome
profiles and localStorage are per-machine, per-profile, so on Will's
Chrome profile on lilly, once the preference says AWEF it persists —
he gets AWEF there every time, automatically, forever, with no
detection involved. Every player gets the same control.

If account-based recognition is ever wanted, the route is the one
that already exists: the phext.tech game-login token. A scheme
preference could ride the player's chart record keyed by that token,
so the scheme would follow the account across machines. Flagged as
the possible future route — not built here.

## Where the flip lived

Nowhere in the code. The coin flip was Will's ruling (2026-11-26
15:07, recorded in integration/NARRATION.md at N-03) but it never
landed in any tree: demo5's `state.scheme` simply defaults to "WASD"
(game3.js), a stored v5 controls record (`nova-phox-controls`) could
override it, and the bottom-right keys button toggled and persisted
it. Likewise the N-03 variant selection existed only as script and
recordings — the shipped build embedded a single shared N-03, and
the guide's move panel printed the WASD letters regardless of
scheme. demo19 implements the ruled behavior whole: flip, variants,
and the preference in front of both.

## The resolution order, as built

Decided in a new pure module, `scheme.js` (unit-tested; inlined by
build3.py like world.js/economy.js), applied once at boot in
game3.js:

1. **Stored preference** — localStorage `nf.scheme`, exactly `'wasd'`
   or `'awef'` (anything else is not a preference and falls through).
2. **Legacy record** — the scheme already held by the v5 controls
   record (`nova-phox-controls`), so a choice made with the old keys
   button carries over instead of being re-flipped away.
3. **The coin flip** — `Math.random() < 0.5`, Will's ruled 50/50.

Whatever resolves is written back to **both** stores at boot
(`nf.scheme` in its lowercase dress, the controls record in game
dress), so the flip happens at most once per browser, the scheme is
stable across sessions on that browser, and a corrupt stored value
heals itself at the next boot instead of crashing it. All parsing is
defensive: non-strings, unknown names, and a broken flip all fall
through to a real scheme.

## The toggle

Two faces of one control, both labeled **"Controls: WASD / AWEF"**
in the game's ghost-button dress:

- **On the title panel** (`#btn-scheme-splash`, in the splash panel
  under "begin") — the surface a player first lands on, so the
  scheme can be set before the first step. Its press is claimed at
  the button (mousedown/touchstart/click all stop propagation), so
  setting the scheme never steps the panel aside the way any other
  splash press does.
- **The keys button** in the bottom-right cluster (the v5 button,
  relabeled from "keys:" to "Controls:"), for changing mid-session.

Both call one door, `setScheme()`, which sets `state.scheme` and
persists both stores. That is the whole application mechanism:
`state.scheme` is read live by the movement table, the key handler,
the touch stick, and demo12's strike hint, so the new scheme —
movement keys and every on-screen letter — applies the moment the
toggle is pressed, with no reload and no re-lettering code anywhere.
If the guide's move lesson is on screen when the scheme changes, it
re-renders in the new scheme (words and voice, below).

## The N-03 variant follows the resolved scheme

build3.py now also embeds Joy's per-scheme takes from
`../narration-audio-joy/` under the beat IDs **N-03-WASD** and
**N-03-AWEF**. When the guide reaches the move step, the beat is
resolved by `schemeBeatId(state.scheme, …)`: the player's own
variant when the build carries it, the shared N-03 otherwise. The
move panel's printed letters follow the same variable (a new
`linesAwef` on the step). Voice, panel, and keys cannot disagree,
because all three read the one `state.scheme`.

## One discrepancy flagged, not fixed

The code's AWEF mapping — consistent across the movement table, the
touch stick, the strike rule, and the toggle toast — is **W
forward, F back, A left, E right** (WASD shifted onto the home row).
The N-03 AWEF text Will authored for the script describes **F
forward, A back, W left, E right** — a different layout. demo19's
on-screen move letters describe the code's real mapping (the panel
must not lie about the keys), which means the recorded AWEF variant
now audibly disagrees with the keys it names. Reconciling them —
change the movement table to the script, or re-record the variant to
the table — is a ruling for Will, deliberately not made here; the
mapping itself was not touched (demo12's strike hint and the e2e
suite are built on it).

## Tests

- **Unit (test3.mjs): 229 passed, 0 failed** — demo5's 210 baseline
  plus 19 new scheme checks: stored beats flip (both directions),
  stored beats legacy, legacy beats flip, flip decides when nothing
  is stored, corrupt values at every layer fall back without
  crashing, a broken flip resolves to WASD, write-back round-trips,
  variant selection with and without the recordings, and the built
  file carrying the resolution, the title toggle, and both variants.
- **Scheme e2e (new, cdp_scheme_test.mjs, private CDP port 9351):
  30 passed, 0 failed.** First play flips and stores; reload keeps
  it; `nf.scheme=awef` set before load makes AWEF active with both
  toggles wearing its name; the title toggle flips live, persists,
  and does not dismiss the panel; the move lesson queues N-03-AWEF
  and prints the AWEF letters; a mid-lesson toggle re-letters to
  WASD and queues N-03-WASD; cleared storage re-resolves and stays;
  a corrupt value (`banana`) boots to a real scheme and is
  rewritten; zero console errors.
- **Full e2e (cdp_test3.mjs, private port 9349): 128 passed, 7
  failed** — the 7 are exactly the touch-emulation cluster that
  constitutes demo5's known baseline (126/7; demo19's total is +2
  for the new pin/persistence checks). Every scheme check passes;
  both portal crossings pass; zero console errors. The suite pins
  `nf.scheme='wasd'` and reloads before its WASD-written legs (F
  strikes there; in AWEF it walks backward) — the preference
  machinery itself is exercised by the scheme leg above. Note: a
  first full-suite attempt under the day's peak contention finished
  110/25, its failures cascading from the return-rift crossing
  timeout (the known portal defect under load) — including the one
  scheme check, which an isolated probe of the identical sequence
  (pin → reload → dismiss → toggle, all three stored values read
  back) showed passing cleanly; the rerun above supersedes it.

## Files

New: `demo19/scheme.js`, `demo19/cdp_scheme_test.mjs`.
Changed in demo19 only: `game3.js` (resolution at boot, `setScheme`/
`syncSchemeControls`, move-step variant beat + letters, toggle
wiring), `page3.html` (title-panel toggle, keys-button label),
`build3.py` (scheme.js inlined; N-03 variants embedded),
`test3.mjs` (+19 checks), `cdp_test3.mjs` (port 9349, demo19 URL,
scheme pin, nf.scheme persistence assertions). demo5 and every
other tree untouched.
