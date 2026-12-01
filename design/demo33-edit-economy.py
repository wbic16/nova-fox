#!/usr/bin/env python3
# demo34 (EE 1034 batch) economy.js: the flight gate predicate (item 5).
# Pure and unit-pinned; game3.js renders its verdict.
import sys

def rep(src, old, new, n=1):
    c = src.count(old)
    assert c == n, f"anchor count {c} != {n} for: {old[:70]!r}"
    return src.replace(old, new)

for d in sys.argv[1:]:
    p = d + "/economy.js"
    s = open(p).read()
    s = rep(s,
      'export function isGenerator(eco) { return eco.entitlement.status === "paid"; }',
      'export function isGenerator(eco) { return eco.entitlement.status === "paid"; }\n\n'
      '// EE 1034 item 5 — flight, gated exactly as Will ruled (2026-11-27\n'
      '// 00:53 CST): "flight is gated on being a paid member or having\n'
      '// killed the dragon". Paid = a redeemed key / paid entitlement\n'
      '// (isGenerator). The dragon path reads the world\'s dragonKilled\n'
      '// flag; the dragon is Beat 2 (Christmas), so nothing in normal\n'
      '// play sets it yet — that is correct, not a gap.\n'
      'export function flightUnlocked(eco, dragonKilled) {\n'
      '  if (eco && isGenerator(eco)) return { ok: true, via: "paid" };\n'
      '  if (dragonKilled) return { ok: true, via: "dragon" };\n'
      '  return { ok: false, via: null };\n'
      '}')
    open(p, "w").write(s)
    print("economy.js patched OK in", d)
