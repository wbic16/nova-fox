import pathlib
D = pathlib.Path.home()/"nf-ee1522/builds/demo101"
w = (D/"world.js").read_text()
old = """  const fx = -Math.sin(yaw), fz = -Math.cos(yaw);
  const rel = (vx, vz) => {
    let a = Math.atan2(vx * fz - vz * fx, vx * fx + vz * fz);
    return a;
  };"""
new = """  const fx = -Math.sin(yaw), fz = -Math.cos(yaw);
  const rx0 = Math.cos(yaw), rz0 = -Math.sin(yaw); // the right vector
  // Angle of a vector from the forward axis, toward the right.
  const rel = (vx, vz) => Math.atan2(vx * rx0 + vz * rz0, vx * fx + vz * fz);"""
assert old in w; w = w.replace(old, new)
(D/"world.js").write_text(w)
print("edit5b ok")
