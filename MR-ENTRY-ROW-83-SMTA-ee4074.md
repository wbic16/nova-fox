# MR-ENTRY — Row 83 Sm+Ta (EE 4074, producer)

Branch `ee4074-row83-smta` — one commit, producer stage only (not merged, not shipped).

Row 83 — F-GAME-121 Bouncer chirp retune — was NOT, missing exactly Sm and Ta (census PACKET-4):

- **Sm (was none of its own):** the bounce-arc halo swell is row 80's (INDIRECT, census-refused). Now the chirp resolves its own class at its own event: `row83ChirpScentClass("bouncer")` = `scentClassFor("bouncer")` = S-METAL (GROK-1B's kind table — the row's own M4 material is "kind", the Bouncer himself; no new row), hex from SCENT_CLASSES (#ffa726), state-marked refused, no hand hex, kind-gated to the bouncer — fired in syncBouncer's spring-due gate, beside the row's So, To and Si.
- **Ta (was none):** `row83ChirpShapeFrame` resolves the chirp's shape through the M6 resolver — `shapeRecipe("monster:bouncer")` → family BEAST, primitive "monster-bouncer", the kind's own silhouette key — verb FILL, twelfths keyed to the feature's own quantity: this Bouncer's own chirp count (one twelfth per spring-due chirp, capped at twelve; the count rides the frame uncapped). `row83StepChirp` draws an additive halo sprite on the Bouncer's own mesh in the frame's class hex, scaled by the frame's FILL measure, over the chirp tell's own 220 ms decay; frame recorded in `row83ChirpLast`, on the mesh as userData.chirpShape83, and exposed by the `chirp83` hook.

Rejected, named in DIAGNOSIS: the bounce-arc swell (INDIRECT), S-DANGER hit-heat (shared state overlay), Row 84's struck flash (a different event's answer), a surface/block-table class (the row's carrier is "kind"), a credit ANGULAR frame, the global bounce-cycle index as the FILL quantity, and NOTCH.

Pins: PIN-R83-0..4/G/B/BG (+8). Fail-on-baseline vs demo368: PIN-R83-0..4 FAIL by name, PIN-R83-G PASS. `node --check` clean; `build3.py --lite` rc=0; producer tree unstamped (NF_SHIP_EE:4072 ×1). Test counts and hashes: see the producer RESULT.

Consumer: merge, unit gate, Jenkins once, stamp, archive both homes, deploy.sh only, Gumroad, wiki-sync, work measure, Rule 18 re-score of Row 83, retire branch.
