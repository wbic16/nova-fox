# Nova Fox — the dopamine loop: making the existing rewards felt, and discoverable

**EE 1585.** Fixture: **F-GAME-88** (sibling of F-GAME-53). Trigger: Will's EE 1581
playtest verdict, verbatim: *"more playable, moving in the right direction — main
issue right now is there's no dopamine loop — nothing to hold my attention — no
feedback loops to discover."*

Evidence: code audit of the shipped tree (exo `dd3e97f`, demo114, NF_SHIP_EE 1581) —
`~/workspace/nova-fox-restructure/recon-ee1584-dopamine/RESULT.md`; systems inventory —
`~/workspace/nova-fox-restructure/recon-ee1584-dopamine/INVENTORY.md`.

**The verdict this design answers is not "the game lacks systems."** The inventory
counts **19 reward-bearing systems**. Exactly one shipped, repeatable loop fully
closes (Homecoming — and even its meeting moment is silent, §2). The rest are
partial, panel-bound, passive, or ruled-but-unbuilt. The rewards exist; they are
**not felt** and **not discoverable**. This design invents no currency, no stat,
no system. It amplifies what ships, builds two hooks Will already ruled, and
names the genuine holes for Will instead of filling them (§6).

---

## 1. The structural finding

The game's reward number is **score**, and score is fed by nearly every verb:
monster defeat +50, item pickup +40, quest completion +75, the Heart piece +750.
But `#scoreline` and `#questline` in page3.html both carry `class="opt"`, and
`body:not(.extras) .opt { display:none !important }` — **in a default boot the
score line and the objective line are not rendered at all.** No score change ever
produces a floater or popup. A player can play a whole session earning score on
a surface they never see, toward a next goal stated on a line that is also
hidden. That single gate explains most of the verdict: the loop's readout was
built, then put behind an extras toggle.

What is already well fed (do not touch): landed hits (per-kind hurt voices, red
burn, hit-marker, `-N · it holds` popup) and fox damage (red flash, `sfx.hurt()`,
knockback). The asymmetry is precise: **being hit is loud; winning is quiet.**

## 2. The short loop (seconds) — one action pays off *now*

Per event, as shipped (evidence: recon RESULT.md):

| Action | Pays | Felt today | Gap |
|---|---|---|---|
| Hit a monster | damage | voice, burn, marker, popup | — (good) |
| **Defeat a monster** | +50 score (hidden) | kill sfx, Joy "It is done.", a scar block | pays nothing usable; number invisible; no floater. The most repeated action in the game is the emptiest win. |
| Dig / break a cell | material on the yield stroke | "+N material — in your pack" floater | — (a genuinely closed mini-loop; the model to copy) |
| Place / buyback | block / flux back | buyback floaters; convert is panel-only, silent | convert moment (§4) |
| **Meet a friend (Homecoming)** | +1 of the roster, book entry | one 9 s text toast; character stays standing | **zero audio** — no sfx, no beat, no voice in `collectMeet`/`collectTick`. Contrast: walking over a sword gets `sfx.powerup()` + centre card + melody + toast + score. The game's signature moment is quieter than picking up a sword. |
| Shape sandstone | the F-GAME-86 line (≤2/session) | Joy's recorded take plays | the take says "you made sand melt" but nothing melts — no visual or state change behind the line (XS-2 unbuilt) |
| Complete a quest (Seren) | +75 score (hidden) | offer/completion beats are **text-only in the shipped build** — the two Seren beat takes were never recorded; progress rewrites the Objective "p of 3" silently | no moment at progress, none at completion |
| Take the Heart piece | +750 (500 quest + 250 grant), the hat | voice, chime, fanfare, flash, hat, questline flip | the one big moment that works — and its number is still never shown as a number |

**Smallest amplifications (all existing machinery):** the material-yield floater
pattern is the house idiom — extend it to score changes and defeat; give the meet
a sound from the existing palette (`chime`/`powerup` family) and surface its
counter at the moment; record the two missing Seren takes on the established
Voice-1 path; quest progress gets the same floater the completion score gets.

## 3. The session loop (minutes) — a named next reward, always one step away

What a player is pulled toward mid-session, as shipped: the Objective line
(guide chain → the active giver's quest → the terminal *"The map is yours now.
Explore."*), the Hall beacon / waypoint diamond in Nova before the Deep Stone,
Joy's waypoint lean (F-GAME-72), and the book's realm hints for the unmet.

Gaps: the Objective line is extras-hidden (§1) — the session's compass is off by
default. When the guide chain and the one active quest both end, the line goes
terminal and **nothing replaces it**: no next giver teased, no nearest unmet
friend named, no "N of 609" progress in view (the Homecoming counter lives only
in the board panel and the Esc book). Seren's "meet 3 friends" completes into
silence (§2), so the one shipped giver loop doesn't hand the player to the next
giver — the remaining ten givers are building now and will inherit this.

**Amplification:** with the Objective line visible (§1, slice D1), its terminal
state names the next step from systems that already track it — the next unmet
giver, or the book's own nearest realm hint — in the line's existing voice.
Progress counters that already exist (brought-home N, quest p of 3) tick *on
that line*, where the player already looks.

## 4. The long loop (days) — what a player is building toward

Shipped and real: the flux drip (20/active hr) and the paid generation skill
(spew 100 flux/hr → 10 credits/hr; pooled spew inscribed on the shared chart at
100), `convertTokens` 50:1, the daily prize (1 credit, 1-in-3, deterministic —
and it *does* have a moment: chime + chord + toast), handdowns between players,
gift keys at 100 credits, the 44-rung credit ladder (Beat 1 shelf 1,100 cr),
the purchase record / leaderboard, X factor's OG 2×, and the decade scale
ladder (thresholds ruled; unlocks draft).

Why it doesn't hold attention yet:
- **Pace reads as frozen in a session.** At 20 flux/hr a whole-flux floater
  lands about once per 3 active minutes; the purse appears static for the
  length of a playtest. The accrual machinery is honest — its *visibility
  cadence* is the problem.
- **OG 2× is invisible.** The gateway exposes `credit_multiplier: 2`; no
  in-game surface ever tells an OG player they are doubled, or shows it land.
- **The ladder mostly pays an ownership line.** Of 44 buyable rungs only the
  2 lamp rungs have wired effects; the rest record ownership and a HUD count.
  (Effects for the other rungs are Will's to rule — §6, not invented here.)
- **Handdown arrivals have no recipient moment** named anywhere — a gift can
  land in a purse unannounced.
- **Convert is silent**: panel-only, no sfx, no floater — the one deliberate
  exchange action in the economy has no payoff beat.

**Amplifications (existing surfaces only):** purse accrual gets a quiet pulse
on the purse line when a whole unit lands and a progress read toward the next
one; the prize/convert/handdown moments reuse the floater + chime idiom;
the OG multiplier is named where it lands (prize and generation inscriptions
already carry text — the doubling is stated there, for OG players only).

## 5. Discoverability — loops are *found*, not explained

Will's word is "discover": nothing below adds a menu, a tutorial panel, or a
help screen. Each beat is a thing the player bumps into by playing, and each
reveal promises the next.

- **Minute 1** — the fox hits something. Today: the hit is loud, the win is
  quiet (§2). With D1/D2 landed, the first defeat *pays visibly* — a floater
  and a ticking score line — and the player has discovered, without a word of
  explanation: *winning feeds numbers that live at the top of my screen.*
- **Minute 5** — the first friend. The meet (D3) lands with sound and the
  counter in view: *there are more of them, and the game is counting.* The
  book's realm hint for the next unmet is the tease; Joy's existing banter
  stream is the voice that can half-say it.
- **Minute 20** — the first quest completes (D4): a real moment — sound, the
  +75 made visible, and the Objective line already naming the next giver.
  The player discovers the session loop's shape: *givers hand me to givers.*
- **The half-seen layer** (already in the world, surfaced by the same idiom):
  warm sand will notice the fox before he can melt it (XS-1 teaches XS-2);
  the Workshop tables show carried materials before any recipe exists to
  explain them; the ladder shelf is *visible in the world* at Beat 1 with
  prices on it — a player finds the long loop by walking past it. Where a
  tease would promise something unbuilt (the Bundle, §6), this design does
  **not** tease it — a discovered loop must close.

Discovery beats ride existing voices: Joy's banter/first-time teaching pattern
(the digging design's first-break line is the template) — one line, once, at
the moment of doing, never a panel.

## 6. Holes — named for Will, not filled

- **H1 — The Bundle does not exist.** Guide step N-09 announces *"You've
  unlocked a Bundle. Return to Home Base and help rebuild Nova Prime!"* —
  "Bundle" occurs nowhere else in shipped code. A spoken reward with no
  thing behind it. (Storyline finding, EE 1531; still open.)
- **H2 — The rest of the Heart.** Canon: pieces strewn across the multiverse.
  Shipped: exactly one piece, one hall, no total count anywhere in the
  record, no assembly state. The count is Will's to rule (asked EE 1545,
  still his).
- **H3 — Defeat → flux is ruled but unbuilt.** Ruled twice (EE 1539 ExoSand
  flux ruling; EE 1563): monster defeats charge the fox's flux. Shipped
  `accrue()` is time-based only; defeats pay a scar and hidden score. This
  is also ExoSand's ruled charge source, so the short loop and ExoSand are
  waiting on the same hook. Slice D2 builds it — at a rate the design
  derives from the existing drip (below), flagged here because the *rate*
  was never ruled: D2 proposes per-defeat flux equal to one minute of the
  player's current accrual rate (free 20/hr → ⅓ flux per defeat; generators
  proportionally more), so defeat income can never outrun the ruled economy.
  If Will wants a different rate, it is a one-constant change.
- **H4 — Workshop recipes.** Tables shipped, panel is a list of held
  materials; no recipes exist in the record. Glass-shaping powerup *kinds*
  (XS-3) likewise unruled.
- **H5 — Ladder rung effects.** 42 of 44 rungs pay ownership only (§4).
- **H6 — Handdown arrival moment** and **the golden halo's display surface**
  (a wiki profile that does not exist; F-GAME-25 parked on it).
- **H7 — Dragon token payoff** parameters (n)/(o) never ruled; the reward is
  undefined at design level. Untouched, per standing rulings.

## 7. Slices — smallest first, each independently shippable and felt

Each slice's check is played-path (F-GAME-88's umbrella closes only on Will's
verdict; slices close their own checks as they ship and he plays them).

- **D1 — Surface the loop's readout.** `#scoreline` and `#questline` leave the
  extras gate (other `.opt` elements untouched); a score change spawns a
  "+N" floater at the score line in the material-yield floater idiom; no
  floater when score doesn't change. *Check:* in a default boot, ordinary
  play — defeat a monster: "+50" rises and the score line visibly ticks,
  no panel opened, no extras toggled.
- **D2 — Defeats pay flux (the ruled hook, H3).** Defeat credits flux at the
  §6 derived rate via the existing accrual path; "+flux" joins the defeat
  floater; the charge is the same flux ExoSand will draw on. *Check:* defeat
  a monster and the purse's flux has visibly moved *because of the defeat*,
  at the stated rate, pins on the rate for free and generator tiers.
- **D3 — The meet gets its moment.** First-meet fires a palette chime +
  the brought-home counter as a floater ("Brought home N of T", the live
  roster total) + the existing toast; repeat passes stay quiet. *Check:*
  meet a new friend and the moment sounds and counts, once.
- **D4 — Quest progress and completion land.** Progress moves get a floater
  on the Objective line; completion gets the palette fanfare + its +75
  floater; the two Seren beat takes are recorded on the Voice-1 path so
  offer/completion speak (applies to every giver as the cast lands).
  *Check:* take Seren's quest, meet friends one by one — each step ticks
  audibly/visibly; completion is a moment, not an edit.
- **D5 — The purse breathes.** Whole-unit accrual pulses the purse line;
  convert gains the floater + coin chime it lacks; a handdown arrival
  announces itself in the floater idiom on next read. *Check:* watch flux
  land without opening a panel; convert 50 tokens and see/hear it happen.
- **D6 — The Objective line never goes terminal.** When no quest is active,
  the line names the next step from existing trackers (next unmet giver /
  nearest book realm hint), in its existing voice. *Check:* finish Seren's
  quest — the line already points at what is next.
- **D7 — The OG doubling is named where it lands.** Prize and generation
  inscriptions state the doubling for OG players (gateway multiplier read
  at the points the inventory flagged). *Check:* an OG player's prize toast
  shows the doubled credit as doubled.

**Hot files** (for later producers designing around this work): page3.html
(HUD lines, `.opt` gate), game3.js (score inscription seam, floater idiom,
collect/quest glue, purse), economy.js (accrual, convert), world.js (defeat
/ scar seam).

*EE 1585 — design pass complete; slice D1 dispatched on the window's close.*
