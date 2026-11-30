#!/usr/bin/env python3
# demo34: align the EE 1034 tunnel pins with world.js's actual API.
import sys

def rep(src, old, new, n=1):
    c = src.count(old)
    assert c == n, f"anchor count {c} != {n} for: {old[:70]!r}"
    return src.replace(old, new)

for d in sys.argv[1:]:
    p = d + "/test3.mjs"
    s = open(p).read()
    s = rep(s,
      '  TUNNEL_LEN, TUNNEL_BLOCKS, makeTunnel, tunnelLine, tunnelRetireLine,',
      '  TUNNEL_LEN, tunnelBlockFor, tunnelEndAt, makeTunnel, tunnelLine, tunnelRetireLine,')
    s = rep(s,
      '  check("a craft line parses back to its tunnel",\n'
      '    parsed.length === 1 && parsed[0].kind === "craft" &&\n'
      '    parsed[0].crafter === "fox-one" && parsed[0].a.mx === 20 &&\n'
      '    parsed[0].b.realmId === "ashfall" && parsed[0].ts === 1000);',
      '  check("a craft line parses back to its tunnel",\n'
      '    parsed.length === 1 && parsed[0].kind === "tun" &&\n'
      '    parsed[0].tunnel.crafter === "fox-one" && parsed[0].tunnel.ends.a.mx === 20 &&\n'
      '    parsed[0].tunnel.ends.b.realmId === "ashfall" && parsed[0].ts === 1000);')
    s = rep(s,
      '    standing.find((t) => t.crafter === "fox-one").a.mx === 44);',
      '    standing.find((t) => t.crafter === "fox-one").ends.a.mx === 44);')
    s = rep(s,
      '    standing.some((t) => t.crafter === "fox-two" && t.a.mx === 20));',
      '    standing.some((t) => t.crafter === "fox-two" && t.ends.a.mx === 20));')
    s = rep(s,
      '  check("a standing tunnel serves a link whose mouth is at its mouth",\n'
      '    tunnelServes(standing, "nova", "ashfall", 21, 8) === standing.find((t) => t.crafter === "fox-two"));\n'
      '  check("no tunnel serves a mouth far from every standing mouth",\n'
      '    tunnelServes(standing, "nova", "ashfall", 90, 90) === null);',
      '  check("a standing tunnel serves a ring planted at its mouth",\n'
      '    standing.some((t) => t.crafter === "fox-two" && tunnelServes(t, "nova", "ashfall", 20.5, 8.5)));\n'
      '  check("no tunnel serves a ring far from every standing mouth",\n'
      '    !standing.some((t) => tunnelServes(t, "nova", "ashfall", 90.5, 90.5)));')
    s = rep(s,
      '  check("applyTunnels reports the new bore", changed.includes(tunnelKey(t1)));',
      '  check("applyTunnels reports the new bore", changed.includes(t1.key));')
    s = rep(s,
      '  const scrollText = s.tunnels.map(tunnelLine).join("\\n");',
      '  const scrollText = [...s.tunnels.values()].map(tunnelLine).join("\\n");')
    s = rep(s,
      '    s2.tunnels.length === 1 && tunnelKey(s2.tunnels[0]) === tunnelKey(t1));',
      '    s2.tunnels.size === 1 && [...s2.tunnels.values()][0].key === t1.key);')
    s = rep(s,
      '  const prog = tunnelProgress(t1, "nova", 20 + TUNNEL_LEN - 2, 8);',
      '  const prog = tunnelProgress(t1.ends.a, 20 + TUNNEL_LEN - 2 + 0.5, 8.5);')
    open(p, "w").write(s)
    print("test3.mjs tunnel pins aligned in", d)
