#!/bin/bash
set -e
cd ~/nf-repo
git fetch origin exo
HEAD=$(git rev-parse origin/exo)
echo "parent: $HEAD"
WT=/home/wbic16/nf-wt-p5
git worktree remove --force "$WT" 2>/dev/null || true
git worktree add --detach "$WT" "$HEAD" 2>&1 | tail -1
mkdir -p "$WT/builds/demo51"
cp -a ~/nf-env/areas/p5realms/engine/integration/. "$WT/builds/demo51/"
cd "$WT"
git add builds/demo51
git status --porcelain | head -5
echo "files staged: $(git diff --cached --name-only | wc -l)"
git -c user.name="Emise Mirrorborn" -c user.email="emise@phext.io" commit -q -m "demo51: P-5 — realms with character (producer, build 42 sell-ready set): per-realm generation parameters (REALM_GEN — terrain mode/base/amp/amp2, tree density and canopy, block-mix, strata period) derived from each realm's identity and recorded on the realmgen scroll 1.1.1/1.1.10/1.1.1 (registry allocation 6f4b373); generation never reads the scroll — the derived table generates, the scroll is the public record, self-healing via reconcileRealmGen. Organic variation within realms: meadow surfaces modulated by a patch field (moss gathers on its low ground, dry flats on its high), boulders clustered along a cluster field's ridges, Nova's worn DIRT path from the arrival pad toward the barrow, Trust Fall's own period-9 strata phase, Halycon's shale dusting (the pre-change goldens showed its surface byte-identical to Logos'). Heights byte-identical in all 11 realms (golden-pinned against demo46); Ashfall's full columns byte-identical; Nova's columns identical below and above the worn surface row; P-1's geometry record layers over generation and survives regeneration (pinned). Route proof (realmRouteCheck) in the unit suite and the browser probe for all 11 realms; finding recorded in the producer report: the barrow ring's least step up is 6 — Nova's hall route is walk-to-the-apron, a shapeable cliff face, and an air-proven descent, and the check asserts exactly that. Gates: unit 630 passed / 0 failed (606 stack baseline + 24 P-5 pins); probe Jenkins nova-fox-e2e-p5realms-probe build #3 SUCCESS 19/0 (genesis lines for all 11 realms on the real realmgen scroll, crafter probe-p5-realms; two fresh contexts generate byte-identical fingerprints; routes pass in both); full suite Jenkins nova-fox-e2e-p5realms-full #1 244 passed / 15 failed against a same-conditions pristine-demo46 control (nova-fox-e2e-p5base-full #1) at 236/23 — 14 of the 15 names shared with the control, the 15th the known portal defect-2 leg whose defect-1 sibling failed in the control instead; no new failure names attributable to P-5 (the whole comparison is in the merge request, DEV-LOOP-LOG). Lite 1,733,613 B raw, under the 1.9 MB cap; NF_SHIP_EE stands as the tree carries it, untouched. Producer tree for build 42, stack position 5 (P-1 -> P-2 -> P-3 -> P-4 -> P-5 -> S-1 -> S-2 -> S-3), base demo46 (11d19cd) — NOT a ship: no stamp, no staging, webroot and Gumroad untouched."
git log --oneline -1
git push origin HEAD:exo 2>&1 | tail -2
git ls-remote origin exo
cd ~/nf-repo && git worktree remove --force "$WT"
echo "worktree removed"
