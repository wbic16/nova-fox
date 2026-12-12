# MR-ENTRY — ROW 96 SM — The Scatter's smell→color leg — EE 3272 (claude-logos-prime, PRODUCER; ends at merge-ready)

- **Item:** Row 96, The Scatter (Small One dodge). Census verdict NOT, missing exactly Sm. The dodge event now wears the Small One's M3 class (S-GLIMMER) through the class machinery: popup colour (shipped pale lerped toward the class anchor at the ≤0.35 accent cap), class glow, and a 600 ms decaying emissive flash on the body. Evidence per leg: `DIAGNOSIS-ROW-96-SM-ee3272.md`.
- **Console model:** this seat reports Sonnet 5.5, not Opus; built anyway as briefed.
- **Tree / branch:** `builds/demo346` (copy-tree of demo345, exo head `e52e4d5`), branch `ee3272-row96-sm`. No earlier-queued MR delta pending beyond exo.
- **RULE 15 FLAG:** `GROK-1B.md` / `GROK-1C.md` are not on exo; the class vocabulary was read from the shipped world.js tables (nothing invented).
- **Delta footprint:** game3.js only (ROW96SM block ~35 lines before `smallOneFlinchAt`; two dodge call sites; `damagePopup` +glow param; one body-flash block before `mesh.visible`), test3.mjs (+6 pins, 2 named re-pins), index.html/lite.html regenerated. world.js and all other files byte-identical to demo345. `assets/3153/` generated, gitignored.
- **Tests:** baseline demo345 4072/0 → **4078 passed / 0 failed ×2**. `node --check` clean on game3.js, test3.mjs. `NF_SHIP_EE:3153` appears once in index.html, UNSTAMPED (as carried).
- **Pins:** PIN-ROW96SM-1 (class from the table, cap, glow, other kinds null), -2 (event behaviour + envelope), -3 (wiring both sites, glow reset, body flash), -4 GUARD (no new class/sound/verb, world.js identical, S-DANGER never used, sound+touch intact), -5 baseline guard, -6 section green. **On pristine demo345 with this test file:** the re-pin `smallone-dodge` and -1/-2/-3 FAIL by construction. **Mutants (discarded, all caught):** class swapped to S-SWEET (-1), flash weight zeroed (-3), SCATTER_SCENT_MS=0 (-2).
- **Named re-pins:** `smallone-dodge` (the word is now checked through `scatterDodgeScent`); `PIN-GUARDIAN-3` (tryStrike byte-compare measures the new dodge line normalised back to the shipped literal call; every other byte must still match).
- **Honest limits:** unplayed — no play pass or browser for this item; the popup's colour shift is deliberately small (≤0.35 cap), the body flash is the larger read and is unseen. The flash yields in proportion to heat so S-DANGER's ember is never replaced. Jenkins e2e + stress rung 4 BLOCKED by name at producer level — the consumer runs the gate.
- **Not done (by rule):** no staging, no NF_SHIP_EE stamp, no awsbox, no merge, no force-push.

## Commit
commit 17653d6 (plus this footer's follow-up commit).
