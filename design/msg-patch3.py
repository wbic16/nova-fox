#!/usr/bin/env python3
"""P-1 probe hooks in NOVA_FOX3, beside tunnelsState."""
import pathlib

D = pathlib.Path.home() / "nf-env/areas/demo43/engine/integration"
p = D / "game3.js"
s = p.read_text(encoding="utf-8")

old = """  tunnelsState: () => ({ standing: sub.tunnels.size, known: tunnelKnownRecords().length,
    link: state.riftLink ? (state.riftLink.tunnel ? state.riftLink.tunnel.key : null) : null }),"""
new = """  tunnelsState: () => ({ standing: sub.tunnels.size, known: tunnelKnownRecords().length,
    link: state.riftLink ? (state.riftLink.tunnel ? state.riftLink.tunnel.key : null) : null }),
  geoState: () => ({ online: BACKEND.online, rows: BACKEND.geoRows.length,
    known: geoKnownRecords().length,
    applied: [...sub.geo.entries()].map(([r, m]) => [r, m.size]) }),
  geoBlockAt: (realm, x, y, z) => {
    const cx = Math.floor(x / CHUNK), cz = Math.floor(z / CHUNK);
    return chunkBlock(genChunk(sub, realm, cx, cz), x - cx * CHUNK, y, z - cz * CHUNK);
  },
  geoRefusal: (realm, x, y, z, block) => geoEditRefusal(realm, x, y, z, block),"""
assert s.count(old) == 1, f"anchor count {s.count(old)}"
s = s.replace(old, new)
p.write_text(s, encoding="utf-8")
print("hooks added")
