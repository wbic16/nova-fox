# W-4 — Colorblind-Safe Gear Tiers (Producer Report)

**Item:** W-4 (Will's approved addition #4, build 42) — gear tiers gain a
shape/icon marker per tier so red-green colorblind players can read
progression without color.
**Landed:** builds/demo60, commit **985770f** on exo (ls-remote verified),
EE 1136. MR in DEV-LOOP-LOG.md, stack position after F-1/F-2.
**Base:** demo57 (787bf4d, T-3 tree), area `w4gear` on aletheia-core
(CDP port 9435).

## Final mapping (Will's canon order)

| Tier | Order | Color (unchanged) | Marker | Drawn as |
|------|-------|-------------------|--------|----------|
| white | 1 (trash, lowest) | #f2f2f2 | **hollow circle** | SVG circle, stroke only, no fill |
| grey | 2 (common) | #9aa0a6 | **square** | SVG rect, filled |
| green | 3 (uncommon) | #57d957 | **triangle** | SVG path, filled |
| red | 4 (valuable) | #e5484d | **diamond** | SVG path, filled |
| blue | 5 (rare / Apex) | #5b8def | **hexagon** | SVG path, filled |

Colors are the marker fills (white excepted — hollow by the brief); the
game's existing color communication (band titles naming the colors) is
untouched. The marker is an additional channel, never a replacement.

**Band 1 wears two markers.** Band 1's rungs carry the tier scope
"white/grey" — economy.js's own annotation states the per-rung split
between white and grey inside Band 1 is not stated in the docs, so rungs
carry their band's scope. A Band 1 rung therefore renders the hollow
circle AND the square, in canon order. No per-rung split was invented.

**Collision check.** The game's existing shape vocabulary: the phext
logo (page3.html — rotated-square outlines + a small filled circle, at
92 px in the page's brand lockup) and the realm chip (a filled round
color dot beside realm names in the realm panel). The tier markers live
in ladder rows at 11 px, filled with the tier color (white hollow), each
carrying `data-tier`/`data-shape` and an aria label. Different surface,
size, and fill treatment from both existing uses; no other game
iconography uses these shapes. Recorded as checked, no collision found
that changes the brief's mapping.

## The implementation

One shared helper in **economy.js** (the only hand that draws markers):

- `GEAR_TIERS` — the five tiers in canon order with color + shape.
- `TIER_MARKER_SHAPES` — tier → shape (the injective mapping, pinned).
- `tierMarkerSVG(tier)` — one inline SVG (class `tiermark`, `data-tier`,
  `data-shape`, `role="img"`, aria-label, `<title>`).
- `tierMarkersForScope(scope)` — a rung's `"white/grey"` scope → its
  markers in order.
- `rungTierMarkers(rung)` / `bandTierMarkers(band)` — the call sites'
  two doors (band scope derived from the band's rungs, never a second
  hand-written table).

Call sites in **game3.js** (exactly three): the shop's band-title line
(`bandTierMarkers(band)`), the shop's rung rows (`rungTierMarkers(r)`),
the field guide's rung rows (`rungTierMarkers(r)`). One CSS rule in
**page3.html** (`.tiermark`, beside `.realmchip`). No new image assets,
no emoji, no per-site SVG anywhere — a unit pin asserts game3.js
contains no `<svg` and no `tiermark` literal at all.

## Site enumeration (the deliverable's other half)

Every place in the demo57 code where gear tier is, or could be,
communicated — searched across game3.js, economy.js, world.js,
page3.html, gdial.js, solver.js, ideas.js, forms.js, speedrun.js,
banter.js, scheme.js:

**Tier communicated — markers added:**
1. Ladder shop band titles (`LADDER_BAND_TITLES`, renderShop) — tier
   named per band; now also marked per band.
2. Ladder shop rung rows (renderShop) — tier by band grouping; now
   marked per rung.
3. Field guide rung rows (renderFieldGuide) — the "every ownable
   thing, and whether it is yours" surface; now marked per rung.

**Examined — no gear tier communicated (no change, by evidence):**
4. Ground drops / world pickups — ITEM_DEFS (sword, lance, charms) are
   unique and carry no tier; monster drops are coins and materials
   (MATERIAL_DEFS, untiered). No tiered thing touches the ground in
   this build, so no ground-label site exists to mark.
5. Roadmap panel (renderRoadmap) — player ideas and their states; no
   gear, no tier.
6. Materials page (renderMaterials) — block types, yields, prices; no
   tier.
7. Purse / account standing (`nfCmdPurse`'s "tier", the purse panel) —
   the paid/free account axis, not gear progression; a different sense
   of the word, out of this item's scope.
8. LANCE conditional tiers (economy.js) — dormant and unruled (D12);
   rendered nowhere as gear.
9. page3.html's static ladder intro — names the tiers in words
   ("the white, grey, and green gear; the red and blue stand below").
   Words are already a non-color channel; left as prose rather than
   hand-drawing markers outside the helper (which would break the
   single-hand rule). Recorded here so the choice is visible.
10. Purchase feedback (`ecoNote` on buy/refusal) — names the rung
    only; its tier is read at the shop/guide rows it was bought from.

## Gates

- **Unit: 807 passed, 0 failed** on the landed tree (nf-unit, area
  w4gear, builds/demo58 vehicle = demo60's content). 13 W-4 pins:
  canon order; injective tier→shape mapping; per-tier SVG distinctness;
  unknown tier draws nothing; Band 1 rung wears white+grey in order;
  green/red/blue rungs wear exactly their own; every rung wears exactly
  its scope's markers; band markers match band scopes; shop and guide
  route through the helper; no hand-drawn marker in the view; all five
  markers present in the built Full bytes and in the Lite
  (.phext.gz) package bytes.
- **Probe: Jenkins `nova-fox-e2e-w4gear` builds #1, #2, #3 —
  probe-w4 27 passed, 0 failed in all three.** Real client (headless
  Chromium over CDP), tree served over local HTTP. Leg A (Full): a
  TEST fixture eco seeded in localStorage (one owned rung per tier
  scope: Keepsake Tune Pip for white/grey, Grand Brush 2×2×3 for
  green, Dragonward Helm for red, Nameless Sheath for blue — state
  confined to the probe's throwaway profile), board opened, DOM audit
  of shop + guide: all five tiers render in both surfaces, the five
  rendered shapes are pairwise distinct and are the ruled ones, every
  marker has real on-screen size (≥8 px), band titles wear
  white+grey/green/red/blue, owned fixture rows stand `here` wearing
  their markers, zero page exceptions. Leg B (Lite): the same audit
  after booting from the .phext.gz package — all green.
- **Full e2e (cdp_test3) — no completed run obtained, stated
  plainly.** Four runs (demo58 vehicle via nova-fox-e2e-w4gear
  #1/#2/#3; pristine demo57 control via nova-fox-e2e-w4gear-control
  #1) all aborted on the baseline-family harness page-exception at
  wandering points (12, 21, 12, and 71 checks respectively) under hub
  load averages of 88–118. Run #1 additionally showed three guide
  narration names immediately before its abort; they did not recur in
  #2/#3, and the control passed those legs in its longer run — the
  lineage's documented load-variance signature. No new failure name
  is charged to W-4; the consumer's window gate re-runs the
  named-set comparison on the composed build, where this delta
  should be judged.

## Stack notes for the consumer

- Delta footprint: economy.js, game3.js, page3.html, test3.mjs,
  probe-w4.mjs (new), + rebuilt artifacts. The delta was applied onto
  demo59's tree in the producer area as a stacking check: all patch
  anchors matched and the build succeeded.
- F-1/F-2's demo59 tree carries a pre-T-3 build3.py (no .phext.gz
  emission, monolith lite.html) — a property of their vehicle, not
  their delta. On that build path the W-4 package pin cannot stand
  (the package file does not exist there; the pin's read throws).
  T-3's delta restores the package at composition; the pin stands on
  every package-emitting tree, proven on demo60.
- Nothing staged, nothing stamped (NF_SHIP_EE:1081 inherited).
