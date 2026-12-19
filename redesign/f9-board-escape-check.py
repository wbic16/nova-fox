#!/usr/bin/env python3
# F9 board escape check (panel fix F9 / security S-2, EE 5659): player names
# reaching the leaderboard innerHTML sinks must pass through the codebase's
# own escaper, fkeyEsc (defined at 9.9.35/8.1.1/1.1.1). The sinks are
# fragment scrolls, so a behaviour test cannot reach them in isolation;
# this check reads the phext scrolls directly. It FAILS on the pre-F9 base
# (both name interpolations raw) and on either mutant: unescaping the row()
# name, or unescaping the board-daily mine-row name.
# Copyright (c) Phext, Inc.
import pathlib, sys
LEVEL = [0x01, 0x1F, 0x1E, 0x1D, 0x1C, 0x1A, 0x19, 0x18, 0x17]
def explode(d):
    scrolls = {}; coord = [1]*9; cur = bytearray(); lvl = {b:i for i,b in enumerate(LEVEL)}
    for b in d:
        if b in lvl:
            scrolls[tuple(coord)] = bytes(cur); cur = bytearray()
            l = lvl[b]; coord[l] += 1
            for j in range(l+1, 9): coord[j] = 1
        else: cur.append(b)
    scrolls[tuple(coord)] = bytes(cur); return scrolls
root = pathlib.Path(__file__).resolve().parent.parent
sc = explode((root / "nova-fox.phext").read_bytes())
def body(c): return sc[c].decode("utf-8", "replace")
row_scroll = body((3,3,4,8,1,1,1,1,1))    # renderBoard row() template
sink_scroll = body((4,4,23,8,1,1,1,1,1))  # board-alltime / board-daily innerHTML sink
esc_scroll = body((9,9,35,8,1,1,1,1,1))   # fkeyEsc definition
fails = []
def chk(name, cond):
    print(("PASS " if cond else "FAIL ") + name)
    if not cond: fails.append(name)
chk("fkeyEsc defined at 9.9.35/8.1.1/1.1.1", "function fkeyEsc(s)" in esc_scroll)
chk("row() name escaped (fkeyEsc(r.name))", "realmname2\">${fkeyEsc(r.name)}</span>" in row_scroll)
chk("row() name not raw", "realmname2\">${r.name}</span>" not in row_scroll)
chk("sink is the board-alltime/board-daily scroll", "board-alltime" in sink_scroll and "board-daily" in sink_scroll)
chk("mine-row name escaped (fkeyEsc(d.mine.name))", "realmname2\">${fkeyEsc(d.mine.name)}</span>" in sink_scroll)
chk("mine-row name not raw", "realmname2\">${d.mine.name}</span>" not in sink_scroll)
print(f"F9-BOARD-ESCAPE-CHECK {'PASS' if not fails else 'FAIL ' + str(fails)}")
sys.exit(1 if fails else 0)
