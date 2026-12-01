import sys
p = "/home/wbic16/nf-repo/docs/SCROLL-REGISTRY.md"
s = open(p, encoding="utf8").read()
row_anchor = "delta already stacked on by demo44 (P-4) |"
assert s.count(row_anchor) == 1, "row anchor not unique"
new_row = """
| 1.1.1/1.1.10/1.1.1 | **Realmgen** — each realm's generation parameters (verticality, density, block-mix) recorded in the world record (P-5, EE 1087 batch) | `BACKEND.genCoord` | Game: queueEcoLine `rgen|` lines (genesis recording in game3.js `reconcileRealmGen` — a fox queues the derived line for any realm whose standing line is missing or disagrees) | select read-back → `parseRealmGenScroll` / `resolveRealmGen` (world.js); `realmGenAgrees` verifies the record against the derived table | Append-only; last line per realm wins. Generation derives from realm identity (`realmGenParams`) and never reads the scroll — the scroll is the world's public record of its own character, verified and self-healing | **Built** — producer tree (P-5; tree + commit in DEV-LOOP-LOG) |"""
s = s.replace(row_anchor, row_anchor + new_row, 1)
a = "9 geometry (demo45)"
assert s.count(a) == 1
s = s.replace(a, "9 geometry (demo45) · 10 realmgen (P-5)", 1)
b = "**Next free: N = 10**"
assert s.count(b) == 1
s = s.replace(b, "**Next free: N = 11**", 1)
c = "`1.1.1/1.1.10/1.1.1`, then 11, 12, … in order."
assert s.count(c) == 1
s = s.replace(c, "`1.1.1/1.1.11/1.1.1`, then 12, 13, … in order.", 1)
open(p, "w", encoding="utf8").write(s)
print("registry edited OK")
