# DIAGNOSIS — ROW 96 SM — The Scatter's damagePopup class glow (the EE 3911 not-taken remainder) — EE 6120

## Source of record
- EE 3272 spec (branch ee3272-row96-sm, DIAGNOSIS-ROW-96-SM-ee3272.md + MR-ENTRY-ROW-96-SM-ee3272.md): scatterScentLook(kind) derives popup colour = scentSurfaceTint(0xd8f4ff, cls) AND glow = scentUiAccent(cls), cls = scentClassFor("smallone") = S-GLIMMER; other kinds / unknown class / state class (S-DANGER) -> null. Player path: damagePopup(word, classColour, null, classGlow) — damagePopup gained a 4th glow param and clears textShadow for every other popup.
- EE 3911 port (in exo) took the colour but NOT the glow: damagePopup stayed 3-arg at builds/demo369/game3.js:22033, no textShadow handling. This PR is the not-taken deviation, landed alone.
- Lumora's PR #31 ruling (GitHub comment 7928531236, EE 6106-6107) booked this glow as the live remainder of Row 96's Sm leg; PR #37 scoping (EE 6119) carried it unchanged. Row 96's Sm leg stays incomplete until it lands.

## The leg
- scentUiAccent(classId, alpha = SCENT_UI_ALPHA_MAX = 0.35) (world.js, phext scroll 8.1.27) returns an rgba(r, g, b, a) string or null; S-GLIMMER anchor #b8a0ff -> rgba(184, 160, 255, 0.35).
- In-tree textShadow precedent: candLegsRecallGlow() returns `0 0 5px ${scentUiAccent(...)}` and is assigned to style.textShadow. This PR uses that exact form: textShadow = glow ? `0 0 5px ${glow}` : "".
- damagePopup gains 4th param glow = null and sets el.style.textShadow on every call — every existing 2/3-arg caller gets the clear automatically.
- New pure helper scatterPopupGlow(kind) beside scatterPopupCss in the ROW96 block: scentUiAccent(cls) with the same guards as scatterScentHex (class must exist in SCENT_CLASSES and must not be a state class); null otherwise. scatterDodgeScent's existing return contract is unchanged (PIN-R96 pins depend on it).
- Both dodge sites (applyStrikeHit on m, tryStrike on best) pass the glow as the 4th arg with null as 3rd (ownerId); colour argument, popup word, m5Seam/m4Touch calls unchanged.

## Named-open
- UNPLAYED: no play pass claimed for this leg.
