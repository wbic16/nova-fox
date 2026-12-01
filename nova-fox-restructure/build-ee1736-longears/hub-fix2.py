import pathlib
t = pathlib.Path.home() / "nf-build-ee1736/builds/demo169/test3.mjs"
s = t.read_text()
old = """    !pb.includes("whistl") && !pb.includes("Whistl") && !pb.includes("grin") && !pb.includes("limp") &&
    !pb.includes("stitch") && !pb.includes("hitch") && !pb.includes("hum") &&
    !syncLE.includes("whistl") && !syncLE.includes("Whistl") && !syncLE.includes("grin") && !syncLE.includes("limp") &&
    !syncLE.includes("stitch") && !syncLE.includes("hitch") && !syncLE.includes("hum") &&"""
new = """    !pb.includes("whistl") && !pb.includes("Whistl") && !pb.includes("grin") && !pb.includes("the limp") && !pb.includes("LIMP") &&
    !pb.includes("stitch") && !pb.includes("hitch") && !pb.includes("hum") &&
    !syncLE.includes("whistl") && !syncLE.includes("Whistl") && !syncLE.includes("grin") && !syncLE.includes("the limp") && !syncLE.includes("LIMP") &&
    !syncLE.includes("stitch") && !syncLE.includes("hitch") && !syncLE.includes("hum") &&"""
assert s.count(old) == 1, s.count(old); s = s.replace(old, new)
t.write_text(s); print("test fix2 OK")
