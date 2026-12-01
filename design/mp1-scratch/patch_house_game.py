#!/usr/bin/env python3
"""patch_house_game — apply the household (EE ~1157) glue changes
to the area tree's game3.js, whose MP-1 glue was spliced by
patch_game.py. Fail-closed: every anchor must match its expected
count or nothing is written."""
import sys

PATH = sys.argv[1]
src = open(PATH, encoding="utf-8").read()
EDITS = [
    # the mp object carries its household beside its room
    ("  roster: mpNewRoster(), seq: 0,",
     "  roster: mpNewRoster(), house: mpNewHouse(), seq: 0,", 1),
    # both teardown paths forget the household too
    ("mp.roster.clear(); mpClearMeshes();",
     "mp.roster.clear(); mp.house.clear(); mpClearMeshes();", 2),
    # the message router learns the house sync + freshness notes
    ('  if (msg.t === "pulse") { mpOnPulse(msg, now); return; }',
     '  if (msg.t === "pulse") { mpHouseNote(mp.house, msg, now); mpOnPulse(msg, now); return; }\n'
     '  if (msg.t === "house") { mpHouseApply(mp.house, msg, mp.selfId, now); return; }\n'
     '  if (msg.t === "s") mpHouseNote(mp.house, msg, now);', 1),
    # the pulse judge hears about the household
    ("    [state.pos.x, state.pos.y, state.pos.z], msg, mp.lastPulseBy, now);",
     "    [state.pos.x, state.pos.y, state.pos.z], msg, mp.lastPulseBy, now, mp.house);", 1),
    # togetherness counts the household
    ("mpTogether(mp.roster, [state.pos.x, state.pos.y, state.pos.z], now)",
     "mpTogether(mp.roster, mp.house, [state.pos.x, state.pos.y, state.pos.z], now)", 1),
    # the probe surface names the household
    ("    lastHeal: mp.lastHeal, pulsesSent: mp.pulsesSent,",
     "    house: [...mp.house.values()].map((e) => ({ id: e.id, name: e.name, realm: e.realm })),\n"
     "    lastHeal: mp.lastHeal, pulsesSent: mp.pulsesSent,", 1),
]
for old, new, want in EDITS:
    if new in src and old not in src:
        continue  # already applied
    got = src.count(old)
    if got != want:
        print("ANCHOR MISS (%d != %d): %s" % (got, want, old[:60]))
        sys.exit(1)
    src = src.replace(old, new)
open(PATH, "w", encoding="utf-8").write(src)
print("game household glue: patched")
