import subprocess, hashlib, pathlib
outdir=pathlib.Path.home()/"workspace/nova-fox-restructure/harvest-ee1817"
items=[("ideas","1.1.1/1.1.7/1.1.1","d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb",125946),
("board","1.1.1/1.1.2/1.1.1","304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df",3524),
("purchase","1.1.1/1.1.3/1.1.1","cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1",65),
("ledger","1.1.1/1.1.4/1.1.1","62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a",438)]
lines=[]
for name,coord,base_sha,base_bytes in items:
    url=f"https://phext.tech/api/v2/select?p=nova-phox-world&c={coord}"
    outfile=outdir/f"{name}.out"
    # curl for saved body to avoid urllib truncation
    r=subprocess.run(["curl","-sS","-w","\n%{http_code}","-A","nova-fox-harvest-ee1817",url],capture_output=True,timeout=60)
    raw=r.stdout
    # last line is status code after newline
    body, _, code = raw.rpartition(b"\n")
    try: status=int(code)
    except: status=-1
    outfile.write_bytes(body)
    sha=hashlib.sha256(body).hexdigest()
    idea=sum(1 for ln in body.split(b"\n") if ln.startswith(b"IDEA|"))
    ident="byte-identical" if (sha==base_sha and len(body)==base_bytes) else "DIFFERS"
    lines.append(f"{name} coord={coord} http={status} bytes={len(body)} sha256={sha} IDEA_lines={idea} vs_ee1816_baseline={ident} baseline_bytes={base_bytes} baseline_sha256={base_sha}")
    lines.append(f"  head={body[:200]!r}")
(outdir/"gateway.out").write_text("\n".join(lines)+"\n")
print("\n".join(lines))
