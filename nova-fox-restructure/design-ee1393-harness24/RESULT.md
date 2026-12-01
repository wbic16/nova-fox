# RESULT — Nova Fox DESIGN recon, item "#24 harness hardening" (EE 1393 tick)

Read-only, hub-side on aletheia-core via fleet-ssh.sh. No files modified on hub, no builds/tests/Jenkins.

## Hub state
- ~/nf-repo HEAD a2534458aba858d91873594c7a94fb23b1ae6de2 (matches EE 1390 stamp), branch exo, tracked-clean (5 known untracked dirs/files only); builds/demo77 clean.
- Target: builds/demo77/cdp_test3.mjs — 135,333 B, 2,448 lines.

## The #24 leg (cdp_test3.mjs L974–976, verbatim)
check("the landed hit sounds the contact noise, not a voice (feedback #24)",
  (await evalJs("NOVA_FOX3.sfxStats().contactNoises")) > noisesBefore,
  `ctx=${ctxAtHit} noises ${noisesBefore} -> ${await evalJs("NOVA_FOX3.sfxStats().contactNoises")}`)

## Findings
- Single snapshot, NOT a poll: after the HP waitFor (L969, 30s) returns, L974 samples contactNoises exactly once; the detail string (L976) re-samples separately, so printed value can differ from tested value.
- No damage-source attribution: no monster id/reference captured; any state.hp < hpBefore within 30s counts as "monster contact"; the noise increment is not tied to a specific hit.
- "Not a voice" half is not asserted in this leg (no narration/speaking check).
- Precondition (L958–966, A2-HARNESS): audio ctx created "the played way" — one real tune note via key("1","Digit1") at L966; noisesBefore L967, hpBefore L968.
- Reusable helper: waitFor(expr, timeoutMs, label) at L235–243 (250 ms poll, ~80 uses, incl. L969 itself and L1348 ctx==='running'). Direct analogue: waitFor("NOVA_FOX3.sfxStats().contactNoises > " + noisesBefore, <timeout>, "contact noise"). Also sleep L33; manual poll precedents crossHomeToNova, strike-until-kill loop.
- Game side (context): game3.js checkMonsterContact() calls sfx.contactNoise() in the same pass after hurtPlayer(...), gated on state.hp < before and non-guardian kind (call site L5774; contactNoise() L477–482 increments stats.contactNoises only when ctx exists and not muted). Harness detects the HP drop only on waitFor's 250 ms poll, then samples the counter once with no grace window — the race the hardening removes.
- Harness-only confirmed: contactNoise hits only in game3.js; world.js zero; "feedback #24" in cdp_test3.mjs only at L948 (comment) and L974 (check). No game-file changes needed.
- Jenkins #54 noises 0→0 / #49–53 pass claim: NOT corroborated from on-disk clone evidence in this recon (no Jenkins log in builds/demo77); it stands as recorded in DEV-LOOP-LOG.md EE 1355/1392 only.
