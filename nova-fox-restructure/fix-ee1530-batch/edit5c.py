import pathlib
D = pathlib.Path.home()/"nf-ee1522/builds/demo101"
w = (D/"world.js").read_text()
old = """  const base = Math.atan2(-fx, -fz) + Math.PI; // world angle of the offset frame
  // offset world direction: forward rotated by aNew (sign convention:
  // rel() measures from forward toward the right vector (cos yaw, -sin yaw))
  const rx = Math.cos(yaw), rz = -Math.sin(yaw);
  const dx = fx * Math.cos(aNew) + rx * Math.sin(aNew);
  const dz = fz * Math.cos(aNew) + rz * Math.sin(aNew);
  void base;
"""
new = """  // Offset world direction: forward rotated by aNew toward the right.
  const rx = Math.cos(yaw), rz = -Math.sin(yaw);
  const dx = fx * Math.cos(aNew) + rx * Math.sin(aNew);
  const dz = fz * Math.cos(aNew) + rz * Math.sin(aNew);
"""
assert old in w; w = w.replace(old, new)
(D/"world.js").write_text(w)
print("edit5c ok")
