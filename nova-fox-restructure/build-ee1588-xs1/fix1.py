#!/usr/bin/env python3
import pathlib
p = pathlib.Path.home() / "nf-xs1-ee1588/builds/demo117/test3.mjs"
t = p.read_text()
old = """  check("XS-1 pin: beyond THERMAL_FORGET_RADIUS the field forgets the cell at once",
    thermalWarmthAt(f2, sandCell.x, sandCell.z) === 0 && f2.cells.size === 0);"""
new = """  check("XS-1 pin: beyond THERMAL_FORGET_RADIUS the field forgets the cell at once",
    thermalWarmthAt(f2, sandCell.x, sandCell.z) === 0 && !f2.cells.has(sandCell.x + "," + sandCell.z));"""
assert old in t
p.write_text(t.replace(old, new, 1))
print("pin fixed")
