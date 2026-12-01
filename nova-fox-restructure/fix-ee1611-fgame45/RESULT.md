# F-GAME-45 FIX — Your account on the board — RESULT (EE 1611–1612)

## Record first (done before any code)
- ACCEPTANCE-FIXTURES.md: F-GAME-45 annotated **PLAYED-PATH FAILED** (EE 1611) with Will's verbatim verdict: "no, I don't see my user account anywhere" (parent brief cites the verdict at EE ~1622; EE 1611 is the clock-formula value at record time). After the build: annotated BUILT-AWAITING-PLAYED-PATH (fix).
- CLAIMS-REGISTER.md: entry 19 state UNVERIFIED → **FALSE** (EE 1611), verifier Will (played). Claim: "your player ID is issued from your own name and is yours in the game" — made EE 1443, shipped EE 1458. Falsifier met: the player cannot see his account/ID anywhere in play.

## Diagnosis — where identity lives, and what a player could see
Recon on the shipped tree demo126 (exo head e0d4a6702e30dc715cc02b3fa868ee9129982868):
- **Record:** identity.js (427 lines) — state {v, id, n, ee, coord, home, homeChosen, hardcoreUnlocked, …} persisted by game3.js glue at localStorage "nova-phox-identity" (loadIdentityState / persistIdentity).
- **Issuance path:** game3.js `maybeIssueIdentity()` — called on backend sync; fires only when `isGenerator(eco)` (economy.js: entitlement.status === "paid") AND `eco.entitlement.purchaseNumber` stands AND `!identity.id`. It calls `issueIdentity(identity, playerName, eco.entitlement.purchaseNumber, Date.now(), identityTakenHomes())` — i.e. at the generator-grant claim read-back, the board number gives N (board number + 1; Will is $1), currentEE gives the arrival epoch, holographicCoordinate(playerName) gives the coordinate, registerHome gives the default home. The identity line is queued to the purchase scroll (queueIdentityLine / parseIdentityBoard).
- **Player-visible surfaces — exactly one, and it hid itself:** game3.js `renderIdentity()` → page3.html `<div id="board-identity">` inside the #board panel (between board-purchases and the "Your purse" heading; reached via renderBoard → renderEco → renderIdentity, board key B). Its first act was: `if (!homeSelectionOffered(identity, isGenerator(eco))) { el.innerHTML = ""; return; }` — homeSelectionOffered = paid && st.id. So:
  - free player → section blank;
  - paid player whose claim read-back had not landed → section blank;
  - paid + issued → section showed, under "Your written ID", only the combined ID string (`$N:EE/coord`) + a Home line + the home-coordinate chooser inputs. **No player name presented as the account name, no $N as its own field, no arrival EE as its own field** (the EE existed only embedded inside the ID string).
- **Everywhere else:** nothing. No HUD, purse, menu, or intro surface references the identity record for display (grep over game3.js/page3.html: renderIdentity is the sole display consumer; identityState() is exposed only on the test API object).
- Conclusion: issuance was real in code; visibility was not. Will's report is exactly what the code predicts.

## Fix
Surface chosen: the board panel's #board-identity — the account's standing home (it already carried the ID + home chooser, and the board is where purchases/purse/the written record already live). No new menu system.
- **identity.js:** new pure export `accountSummary(st, name, isPaid)` — returns {name, paid, issued, id, n, ee, coord, home, homeChosen} derived only from the record; n/ee fall back to parsing the standing ID string for saves carrying the ID without its parts; unissued states return issued:false and null value fields (never placeholders).
- **game3.js renderIdentity():** always renders `<h3>Your account</h3>` —
  - issued: `<name> — <full ID> — yours: …` · `Your number: $<n> · Arrived: EE <ee>` · `Home: <home> (chosen | your holographic default)`;
  - paid but unissued: pending wording (ID issued at claim read-back, will stand here);
  - free: honest free-tier wording (plays free, no written ID issued yet; an unlock key makes a generator and issues the ID).
  The home-coordinate chooser (inputs + write/reset) still renders only when homeSelectionOffered, unchanged below the account section.
- **test3.mjs:** accountSummary added to the identity import; +5 pins (see below).

## Test evidence
- Baseline (demo126, hub-side, before edits): **2121 passed, 0 failed**.
- demo129 after build3.py rebuild: **2126 passed, 0 failed** (+5, no existing pin touched):
  1. issued summary reads back the record's own values (dakami → n 2, ee 2001, id $2:2001/14.6.5/5.3.4/4.4.5, home == coord, homeChosen false);
  2. a chosen home is the home the account shows;
  3. free player: issued:false, id/n/ee/home/coord all null — not placeholders;
  4. paid-but-unissued: paid:true, issued:false, nulls;
  5. glue source pin: game3.js renders via accountSummary(identity, playerName, isGenerator(eco)) with "Your account" / "Your number:" / "Arrived: EE" / free-tier wording present.
- node --check clean (identity.js, game3.js); build3.py exit 0 (index.html Full 6,483,790 B).
- Footprint vs demo126 (diff -rq): identity.js, game3.js, test3.mjs hand-edited; _built_module3.mjs + index.html rebuilt. Nothing else.
- NF_SHIP_EE:1603 appears exactly once in demo129/index.html — inherited, **not stamped**.

## Ship state
- Branch `ee1611-fgame45-account` @ **9240f06b1d44d39492d31b7b2accdd43a6be2148**, pushed to origin; ls-remote == local HEAD (verified in commit.out). Worktree ~/nf-fgame45-ee1611 on aletheia-core. Tree demo129.
- NOT merged to exo, NOT staged, NOT stamped, no Jenkins, no awsbox contact — producer stance; the consumer ships it.
- F-GAME-45 closes only on Will's played verdict on a carrying build: open the board (B) → "Your account" shows his name, his $, his arrival EE, and his home coordinate.
- Records: ACCEPTANCE-FIXTURES.md (FAILED + fix annotations), CLAIMS-REGISTER.md entry 19 FALSE, DEV-LOOP-LOG.md MR entry (EE 1611–1612). Evidence scripts/outputs in this directory (recon*.out, setup.out, build.out, commit.out).
