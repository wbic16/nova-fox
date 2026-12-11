// BORE-INTERIOR RE-ASSERTION (EE 4041, producer fix for the Row 60
// wedge named in live-dump-row60-wedge-ee4039): an inscribed override
// (a monster-death SCAR) stamped after the tunnel bore carve in
// genChunk re-sealed a standing tunnel's passage and wedged the
// straight probe. The fix re-asserts ONLY bore-interior AIR cells
// (tunnelBlockAt === BLOCK.AIR) after the geo + override passes;
// shell/lining cells are untouched, so hand carves through the
// lining and geo carves still stand. This narrows the standing
// "overrides last: what was written, stays" rule for bore interiors
// only — the passage itself is guaranteed open.
//
// Pins run on the tree at dirUrl (a directory URL). PIN-BORE-1 is
// the leg pin: it must FAIL on pristine demo368 by name. PIN-BORE-2
// and PIN-BORE-3 are GUARDs and must PASS on both trees.
export async function borePins(dirUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const W = await import(new URL("./world.js", dirUrl).href);

  const endA = { realmId: "nova", mx: -42, mz: -43, dx: 0, dz: -1, floorY: 14, gdir: 1 };
  const endB = { realmId: "ashfall", mx: 10, mz: 11, dx: 0, dz: 1, floorY: 13, gdir: 1 };
  const cell = (sub, x, y, z) => {
    const cx = Math.floor(x / W.CHUNK), cz = Math.floor(z / W.CHUNK);
    const d = W.genChunk(sub, "nova", cx, cz);
    return W.chunkBlock(d, x - cx * W.CHUNK, y, z - cz * W.CHUNK);
  };
  const withTunnel = () => {
    const sub = new W.Subspace();
    const tun = W.makeTunnel("fox-3543", endA, endB, 1);
    sub.applyTunnels([tun]);
    return { sub, tun };
  };

  // PIN-BORE-1 (leg): the b380 dumped scar at (-43,16,-51), inside
  // the bore interior of the b380 transit tunnel, must read AIR.
  {
    const { sub, tun } = withTunnel();
    sub.setOverride("nova", -43, 16, -51, W.BLOCK.SCAR);
    const b = cell(sub, -43, 16, -51);
    const tb = W.tunnelBlockAt(tun, "nova", -43, 16, -51);
    pin("PIN-BORE-1", tb === W.BLOCK.AIR && b === W.BLOCK.AIR,
      `tunnelBlockAt=${tb} genChunk=${b} (want AIR/AIR; baseline reads SCAR)`);
  }
  // PIN-BORE-2 (guard): the same scar outside any bore still stands.
  {
    const { sub } = withTunnel();
    sub.setOverride("nova", -30, 16, -51, W.BLOCK.SCAR);
    const b = cell(sub, -30, 16, -51);
    pin("PIN-BORE-2", b === W.BLOCK.SCAR, `genChunk=${b} (want SCAR)`);
  }
  // PIN-BORE-3 (guard): a lining-shell override inside the bore
  // footprint still stands — only interior AIR cells are re-asserted.
  {
    const { sub, tun } = withTunnel();
    sub.setOverride("nova", -44, 16, -51, W.BLOCK.SCAR);
    const b = cell(sub, -44, 16, -51);
    const tb = W.tunnelBlockAt(tun, "nova", -44, 16, -51);
    pin("PIN-BORE-3", tb !== W.BLOCK.AIR && tb !== null && b === W.BLOCK.SCAR,
      `tunnelBlockAt=${tb} genChunk=${b} (want shell/SCAR)`);
  }
  return { pins, failed: pins.filter((p) => !p.ok).map((p) => p.id.split(":")[0]) };
}
