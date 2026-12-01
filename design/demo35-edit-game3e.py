#!/usr/bin/env python3
# demo35 fix (probe builds 28-34): the ward-dash strike sampled
# the fox's POINT position once per frame during a 220 ms dash.
# At the frame rates a starved renderer (or a low-end machine
# running the Lite build) actually gets, the crossing frame is
# often the expiry frame — stepDashCombat's own dashUntil check
# then returns before the strike is sampled, and the pass reads
# as a miss. Fix: remember where the dash began and strike
# against the SWEPT segment (dash start -> current position),
# which is frame-rate independent. Same radius, same gates.
import sys, re

P = "/home/wbic16/nf-env/areas/demo35/engine/integration/game3.js"
src = open(P).read()

# 1) record the dash origin where the dash is consumed
anchor = "    state.dashUntil = dnow + DASH_MS;\n"
if anchor not in src:
    print("consume anchor not found"); sys.exit(2)
if "state.dashFromX = state.pos.x" in src:
    print("already applied"); sys.exit(0)
src = src.replace(anchor, anchor + "    state.dashFromX = state.pos.x; state.dashFromZ = state.pos.z;\n", 1)

# 2) swept-segment distance in stepDashCombat
old_check = """    const p = monsterWorldPos(m);
    const dx = state.pos.x - p.x, dz = state.pos.z - p.z;
    if (dx * dx + dz * dz > 2.1) continue;"""
assert old_check in src, "stepDashCombat check not found"
new_check = """    const p = monsterWorldPos(m);
    // Distance to the SWEPT segment (dash origin -> here), not
    // the point: at low frame rates the fox can cross a monster
    // between two sampled positions, and a point check reads
    // the crossing as a miss (EE 1037 probe builds 28-34).
    const ax = state.dashFromX ?? state.pos.x, az = state.dashFromZ ?? state.pos.z;
    const abx = state.pos.x - ax, abz = state.pos.z - az;
    const len2 = abx * abx + abz * abz;
    let t = len2 > 0 ? ((p.x - ax) * abx + (p.z - az) * abz) / len2 : 0;
    t = Math.max(0, Math.min(1, t));
    const ddx = p.x - (ax + abx * t), ddz = p.z - (az + abz * t);
    if (ddx * ddx + ddz * ddz > 2.1) continue;"""
src = src.replace(old_check, new_check, 1)
open(P, "w").write(src)
print("game3e applied")
