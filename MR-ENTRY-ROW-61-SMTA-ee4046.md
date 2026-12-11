# MR-ENTRY — ROW-61-SMTA (EE 4046): F-GAME-98 license-key dialog, Sm + Ta legs

- Branch: `ee4046-row61-smta` (wbic16/nova-fox), producer branch, merge-ready for ONE consumer ship. Not merged to exo by the producer.
- Base: origin/exo `79284b9c1241a0b6e071761190fe9fe22611ef4f` (live NF_SHIP_EE:4045; working tree builds/demo369).
- Census: Row 61 (PACKET-3, demo333 numbering) NOT, missing Sm and Ta. Si/So/To/Ti present as shipped and untouched.

## What lands
- **Sm (smell→colour):** no colour of the key's own stood at the paid answer — the #authprompt card is neutral chrome. The key's own stuff is named by its own touch: the row's M4 entry (M4_ROWS[61]) names its material `fixed:M4` — metal (IMPACT_MATERIALS.M4, "the key is metal", DERIVED in the record itself). GROK-1B's surface table names the metal purse S-METAL (coin/credit), and the M4B header holds the subject plainly: "fixed:<M> ONLY where no resolver has the subject (the coin and the license in hand are metal, as the shipped coin seam says)". So `row61LicenseScentClass()` = `scentSurfaceClass("coin")` = S-METAL and `row61LicenseHex()` returns `SCENT_CLASSES[cls].hex` (anchor #ffa726), state-marked classes refused, never a hand-written hex, no new surface-table row added (SCENT_SURFACE_CLASS stays six, as the shipped rows hold it).
- **Ta (taste→shape):** the dialog carried no M6 assignment at all. Now `row61LicenseShapeFrame({paid, source})` resolves the key's own shape through the M6 resolver — `shapeRecipe("credit", {twelfths})` → family ANGULAR, primitive "shield-hex", the facet-ring appendage (the metal token's own codified shape — the purse token's grammar, the same stock the key is made of) — verb FILL, keyed to the feature's own quantity: the gateway's paid answer itself. A paid answer takes the key in hand and the token stands filled (12/12); an unpaid standing leaves it unfilled (0/12). TURN rejected (the key's turn is its sound's own word — Q3's "the key turns" rides uiSound; a shape verb is not a sound), SHRINK (consumed/eaten), NOTCH (stale/owed), SPLIT (broken/spent); no sixth verb. The answer is read, never written; no license, session, entitlement or economy number moves.
- **Rendered on the card at the row's own event:** `row61RenderLicense(ans)` runs from presentLicenseKey's paid branch — one added line beside the shipped `uiSound("accept")` and `m4Touch(61, {})` — and draws the shield-hex glyph (clipped hex outline + facet ring) on the #authprompt card itself, its fill rising by the frame's FILL measure and wearing `scentUiAccent(frame.scentClass)` at the UI-accent cap. The frame is recorded in `row61LicenseShapeLast` and on the glyph (dataset shapeFamily/shapeVerb/primitive/scent), exposed by the `licenseShape61` play hook. The card may already have stepped aside on the load-time presentation path; the frame is still recorded and the glyph stands on the card when it next shows. Garbage answers resolve no frame and the dialog renders exactly as before. See DIAGNOSIS for the named deviations.

## Tests
- Baseline (pristine demo369 at base, pre-edit): **4360 passed, 0 failed**.
- Ported final tree: **4368 passed, 0 failed ×2** (+8: PIN-R61-0..4/G/B/BG).
- Fail-on-baseline (demo368): PIN-R61-0..4 FAIL by name, PIN-R61-G GUARD PASS (standalone pins and in-suite B/BG agree). demo368 read-only, untouched.
- `node --check` clean (game3.js, test3.mjs, row61smta-pins.mjs, _built_module3.mjs); `python3 build3.py --lite` rc=0.
- NF_SHIP_EE:4045 exactly once in each of game3.js, index.html, lite.html, _built_module3.mjs — unstamped by the producer.
- No standing guard re-pinned; every standing guard passes unmodified (Row 61's surface — presentLicenseKey and the hooks object — is held by no byte-compare guard).

## Consumer notes
- Ship as one consumer item; Rule 18: carry Row 61's strict six-channel re-score in the ship entry (expected FULLY PRESENT if both legs hold strict).
- Not played at producer level; Jenkins e2e is the consumer's played/read gate.
