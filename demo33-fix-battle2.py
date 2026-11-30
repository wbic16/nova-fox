#!/usr/bin/env python3
"""demo34 probe diagnosis: battleState reports the audio context's truth."""
import pathlib, sys
p = pathlib.Path(sys.argv[1])
s = p.read_text()
old = """  battleState: () => ({ on: battleOn, ins: sfx.stats.battleIns, outs: sfx.stats.battleOuts }),"""
new = """  battleState: () => ({ on: battleOn, ins: sfx.stats.battleIns, outs: sfx.stats.battleOuts, ctx: !!sfx.ctx, cstate: sfx.ctx ? sfx.ctx.state : "none" }),"""
assert s.count(old) == 1
p.write_text(s.replace(old, new))
print("battleState ctx ok")
