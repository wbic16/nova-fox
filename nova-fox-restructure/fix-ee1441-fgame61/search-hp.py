import pathlib, subprocess, sys, json
src = pathlib.Path("/home/wbic16/nf-ee1427/builds/demo88/world.js").read_text()
outdir = pathlib.Path("/tmp/fgame61-candidates"); outdir.mkdir(exist_ok=True)
for H in range(9, 63, 3):
    t = src.replace('kind === "guardian" ? 6 :', f'kind === "guardian" ? {H} :', 1)
    t = t.replace("return m.hp <= 2 ? 3 : m.hp <= 4 ? 2 : 1;",
                  f"return m.hp <= {H//3} ? 3 : m.hp <= {2*H//3} ? 2 : 1;", 1)
    assert f'kind === "guardian" ? {H} :' in t and f"m.hp <= {H//3} ? 3" in t, H
    p = outdir / f"world-{H}.mjs"; p.write_text(t)
    r = subprocess.run(["node", "probe-fgame61.mjs", str(p)], cwd="/home/wbic16/nf-ee1427/builds/demo88",
                       capture_output=True, text=True)
    try:
        d = json.loads(r.stdout.strip().splitlines()[-1])["run1"]
        print(f"hp={H:3d} ttk={d['ttk']:4d} dmg={d['dmgTaken']:3d} strikes={d['strikes']:3d} det-ok")
    except Exception:
        print(f"hp={H} FAILED rc={r.returncode} out={r.stdout[-200:]} err={r.stderr[-300:]}")
