#!/usr/bin/env python3
# demo34: align game3.js tunnel glue with world.js's actual API
# (ends.a/ends.b, tunnel.key, per-tunnel tunnelServes, end-based
# tunnelProgress, Map-based sub.tunnels).
import sys

def rep(src, old, new, n=1):
    c = src.count(old)
    assert c == n, f"anchor count {c} != {n} for: {old[:70]!r}"
    return src.replace(old, new)

for d in sys.argv[1:]:
    p = d + "/game3.js"
    s = open(p).read()
    s = rep(s,
      '    if (!changed.includes(tunnelKey(t))) continue;\n    for (const e of [t.a, t.b]) {',
      '    if (!changed.includes(t.key)) continue;\n    for (const e of [t.ends.a, t.ends.b]) {')
    s = rep(s,
      '    link.tunnel = tunnelServes(standing, link.a.realmId, link.b.realmId,\n'
      '      Math.floor(link.a.x), Math.floor(link.a.z));',
      '    link.tunnel = standing.find((t) =>\n'
      '      tunnelServes(t, link.a.realmId, link.b.realmId, link.a.x, link.a.z) ||\n'
      '      tunnelServes(t, link.b.realmId, link.a.realmId, link.b.x, link.b.z)) || null;')
    s = rep(s,
      '  const served = tunnelServes(standing, a.realmId, b.realmId, a.mx, a.mz)\n'
      '    || tunnelServes(standing, a.realmId, b.realmId, b.mx, b.mz);',
      '  const served = standing.find((t) =>\n'
      '    tunnelServes(t, a.realmId, b.realmId, link.a.x, link.a.z) ||\n'
      '    tunnelServes(t, b.realmId, a.realmId, link.b.x, link.b.z)) || null;')
    s = rep(s,
      '  const old = standing.find((t) => t.crafter === playerName &&\n'
      '    ((t.a.realmId === a.realmId && t.b.realmId === b.realmId) ||\n'
      '     (t.a.realmId === b.realmId && t.b.realmId === a.realmId)));',
      '  const old = standing.find((t) => t.crafter === playerName &&\n'
      '    ((t.ends.a.realmId === a.realmId && t.ends.b.realmId === b.realmId) ||\n'
      '     (t.ends.a.realmId === b.realmId && t.ends.b.realmId === a.realmId)));')
    s = rep(s,
      '  const end = tun.a.realmId === state.realm ? tun.a : tun.b;',
      '  const end = tunnelEndAt(tun, state.realm);\n  if (!end) return;')
    s = rep(s,
      '  const p = tunnelProgress(tun, state.realm, state.pos.x, state.pos.z);\n  if (!p) { endTransit(); return; }',
      '  const end = tunnelEndAt(tun, state.realm);\n  if (!end) { endTransit(); return; }\n  const p = tunnelProgress(end, state.pos.x, state.pos.z);')
    s = rep(s,
      '  tunnelsState: () => ({ standing: sub.tunnels.length, known: tunnelKnownRecords().length,\n'
      '    link: state.riftLink ? (state.riftLink.tunnel ? tunnelKey(state.riftLink.tunnel) : null) : null }),',
      '  tunnelsState: () => ({ standing: sub.tunnels.size, known: tunnelKnownRecords().length,\n'
      '    link: state.riftLink ? (state.riftLink.tunnel ? state.riftLink.tunnel.key : null) : null }),')
    open(p, "w").write(s)
    print("game3.js tunnel API aligned in", d)
