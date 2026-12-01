#!/usr/bin/env python3
"""CLAIMS-REGISTER.md: append CLAUDE-PLAYED clauses to backfill rows touched by
the EE 1700-1711 evaluator pass, and add the pass section at the end.
Existing text is preserved; FALSE/HELD states are never weakened."""
import sys

PATH = "/home/hatch/workspace/nova-fox-restructure/CLAIMS-REGISTER.md"

# row -> (evidence clause to append, new state or None to keep)
ROWS = {
26: ("; **evaluator pass EE 1709 (CLAUDE-PLAYED, claude-elven-path): UNREACHABLE** — the Hall shaft was never reached in 4 boots; the fox stalls and dies at the x≈38 face on the z=23.7 line (CAND-TEL-1648-2, confirmed)", None),
27: ("; **evaluator pass EE 1711 (CLAUDE-PLAYED, claude-ashfall-haven): UNREACHABLE** — the Hall was never entered (5 deaths en route in the z≈23.7–24.7 band); difficulty remains unmeasured by this pass", None),
28: ("; **evaluator pass EE 1711 (CLAUDE-PLAYED, claude-ashfall-haven): PARTIAL** — Joy in frame in 15 of 18 shots across walk/turn/fight; 3 absences coincide with boards/geometry filling the frame (occlusion vs off-frame undistinguished)", "UNVERIFIED — CLAUDE-PLAYED PARTIAL (EE 1711)"),
35: ("; **evaluator pass EE 1706 (CLAUDE-PLAYED, claude-best-willow, EE 1654 build with the EE 1616 presence fix): PARTIAL, agreeing** — recognition toast fires; visible tint still not demonstrated (≤ ~5% measured vs ×1.75 R/B design ratio at full warmth); the seat names the visibility judgment Will's", None),
36: ("; **evaluator pass EE 1706 (CLAUDE-PLAYED, claude-best-willow): re-confirmed** — ground 16 → 15 at the fox, flux cost 5, 5 melt cells at a different spot than EE 1631's 7 (recorded, not a regression); Arrival melts refused without spending flux", None),
37: ("; **evaluator pass EE 1703 (CLAUDE-PLAYED, claude-moon-beam): UNREACHABLE** — no Chromium exists on the moon-beam node; no swing rendered or measured; the played check is still owed", None),
38: ("; **evaluator pass EE 1711 (CLAUDE-PLAYED, claude-ashfall-haven), slice 1 only: PARTIAL** — Seren's trigger fires, her offer reads verbatim, the objective is accepted ('0 of 3 met'); her figure not visually confirmed; no traveler met (meetings are offered only while the gateway's Homecoming rows are loaded — the gateway had not answered on that node)", "UNVERIFIED — S1 CLAUDE-PLAYED PARTIAL (EE 1711)"),
39: ("; **evaluator pass EE 1703 (CLAUDE-PLAYED, claude-moon-beam): UNREACHABLE** — no Chromium on the node. Context from the same pass (claude-orchid-flow, EE 1685 build): the 'wash your hands!' toast was observed standing at a depth-0.60 Delta river cell — the latch fires in the river", None),
40: ("; **evaluator pass EE 1706 (CLAUDE-PLAYED, claude-best-willow): PARTIAL** — the toast leg is consistent with the cap (melts 1–2 showed the line, melts 3–4 none); the spoken-audio leg is UNREACHABLE-IN-CLIENT (no audio surface); the fresh-session leg untested", "UNVERIFIED — CLAUDE-PLAYED PARTIAL (EE 1706)"),
41: ("; **evaluator pass EE 1711 (CLAUDE-PLAYED, claude-ashfall-haven): PARTIAL** — the hum is announced after the guide is dismissed; the dance verb produced the 'dance. music.' toast immediately in both boots; the hum-path cue toast was not seen over ~41 accompanied actions (episode-length caveat named); spoken audio UNREACHABLE-IN-CLIENT", "UNVERIFIED — CLAUDE-PLAYED PARTIAL (EE 1711)"),
42: ("; **evaluator pass EE 1706 (CLAUDE-PLAYED, claude-best-willow), slice D1 legs only: HOLDS** — score + quest lines visible by default (extras off); the '+N' floater photographed on a defeat gain (+50) and a non-defeat gain (+75); the float lasts one frame at ~340 ms sampling. The fixture's full bar remains Will's verdict", None),
43: ("; **evaluator pass EE 1706 (CLAUDE-PLAYED, claude-best-willow): re-confirmed on two fresh profiles** — pre-skill melt refused with the named popup; first defeat → held + taught, flux 0 → 10, HUD line gains 'sand power \\ · 10 flux'", None),
44: ("; **evaluator pass EE 1711 (CLAUDE-PLAYED, claude-ashfall-haven): PARTIAL** — a monster of kind 'flicker' found present in state at a stable cell; silhouette, morphs and fight feel not observed (never engaged); whistle/blink/grin legs UNREACHABLE-IN-CLIENT, the EE 1609 precedent standing; whether 'flicker' is the Whistler is not established by this evidence", None),
}

SECTION = """

## Evaluator pass EE 1700–1711 — the Claude seats (CLAUDE-PLAYED)

Will's direction (EE ~1699): the Claude seats are evaluators of shipped state. Nine seats, fed via prod-seat.sh screen consoles on Sonnet 5.5, played the builds of record (EE 1654 demo153; EE 1685 demo158 for the atmosphere/variants/mobile items) through nova-fox-mcp with real input events only. 36 fixtures + 2 telemetry candidates = 38 items. No seat produced any item it evaluated; no fixture is closed by this pass. Full rollup: [claude-playtest/EVALUATIONS-EE1699.md](claude-playtest/EVALUATIONS-EE1699.md); per-seat reports in claude-playtest/eval-ee1700/reports/; traces and screenshots on each node under ~/eval-ee1700/work/.

Counts: HOLDS 4 (entries' fixtures F-GAME-43, 78, 89, and F-GAME-88's D1 legs) · PARTIAL 19 · WILL-ONLY 4 (F-GAME-53, 55, 56, 58) · UNREACHABLE 8 · UNREACHABLE-IN-HARNESS 1 (F-GAME-119) · telemetry: 1 CONFIRMED, 1 NOT-REPRODUCED. No bare FAILS verdict was returned; four findings stand against the build:

- **CAND-TEL-1648-2 — CONFIRMED (candidate becomes a finding).** Three of three replayed shaft approaches died on the recorded line (x=38.3, z=23.7, y 14–15), killed by surface monster #5 in fight stage 2 striking from ~2.1–2.5 blocks behind the fox while it jump-looped against a terrain face at x≈38. Corroborated by two more seats dying in the same band (ashfall-haven ×5, logos-prime ×1 at (38.3, 23.7)). This band is what blocks the played paths of F-GAME-60 and F-GAME-61. Seat caveat recorded: evaluator steering does not fight back or flee.
- **CAND-TEL-1648-1 — NOT-REPRODUCED as stated.** The recorded monster's descent path was reproduced to within one cell; the entity-solid spot was 2.7 blocks off in x; solidity itself is not observable through the tools (cells exposed, not y/block data). The candidate is not confirmed and not refuted on the spot claim.
- **F-GAME-44's residue has a measured mechanism** (see the fixture's evaluator note): lunge/spit fight events damage from behind the fox (bearings 135°–168°) — the fight-event path gates damage on |Δy| ≤ 2.5 only. A candidate explanation for Will's EE 1652 'notices every now and then'.
- **F-GAME-120 reconfirmed on EE 1654**: 13 dialed plantings across two seats, all dy = +1 at the ring cell, crosses 0; the transit itself completes when the bore is walked ~12 blocks to its far end (elven-path crossed 168 and 149 and back). Claim 45's HELD is not reproduced from Arrival tuning spots on this build.

Also recorded by the pass: F-GAME-52's Nova-return arrival line is overwritten 1.5 s after arrival by the telling-door line (spawn inside its proximity trigger; candidate finding, falsifier named, not run); F-GAME-112's wind determinism rests on a per-page performance.now() tick (code-read observation); the MCP harness exposes no audio, sun, wind or water state surface, and its monsters[].dist mixes cell and block coordinates (server.mjs ~line 193, caught independently by two seats); the control scheme (WASD/AWEF) varied between boots with no player input (four seats, independently). A staging custody defect by the coordinator (live stress-token manifests copied to nine nodes with the MCP repo; the stress README holds them hub-only) was found by claude-quacked-hill, cleaned up EE 1710 (node-side copies deleted, hub originals untouched); rotation of the token secret remains Will's/Penelope's call.
"""

def main():
    with open(PATH, encoding="utf-8") as f:
        lines = f.read().split("\n")
    done = set()
    for i, ln in enumerate(lines):
        if not ln.startswith("| "):
            continue
        parts = ln.split("|")
        # ['', ' 26 ', claim, ee, falsifier, evidence, verifier, state, '']
        if len(parts) != 9:
            continue
        try:
            n = int(parts[1].strip())
        except ValueError:
            continue
        if n in ROWS:
            clause, newstate = ROWS[n]
            parts[5] = parts[5].rstrip() + clause
            if newstate:
                parts[7] = " " + newstate + " "
            lines[i] = "|".join(parts)
            done.add(n)
    missing = set(ROWS) - done
    if missing:
        print("ROWS NOT FOUND:", sorted(missing)); sys.exit(1)
    text = "\n".join(lines).rstrip("\n") + SECTION + "\n"
    with open(PATH, "w", encoding="utf-8") as f:
        f.write(text)
    print(f"updated {len(done)} rows; section appended")

if __name__ == "__main__":
    main()
