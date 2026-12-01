import pathlib, subprocess, json
src = pathlib.Path("/home/wbic16/nf-ee1427/builds/demo88/world.js").read_text()
outdir = pathlib.Path("/tmp/fgame61-candidates")
for H, p3, p2 in [(28, 9, 18), (28, 10, 19), (29, 9, 19), (29, 10, 20)]:
    t = src.replace('kind === "guardian" ? 6 :', f'kind === "guardian" ? {H} :', 1)
    t = t.replace("return m.hp <= 2 ? 3 : m.hp <= 4 ? 2 : 1;",
                  f"return m.hp <= {p3} ? 3 : m.hp <= {p2} ? 2 : 1;", 1)
    p = outdir / f"world-{H}-{p3}-{p2}.mjs"; p.write_text(t)
    r = subprocess.run(["node", "probe-fgame61.mjs", str(p)], cwd="/home/wbic16/nf-ee1427/builds/demo88",
                       capture_output=True, text=True)
    d = json.loads(r.stdout.strip().splitlines()[-1])["run1"]
    print(f"hp={H} thirds=({p3},{p2}) ttk={d['ttk']} dmg={d['dmgTaken']} strikes={d['strikes']}")
