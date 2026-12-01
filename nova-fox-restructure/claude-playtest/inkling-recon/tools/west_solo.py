import json, os, sys
TOOLS = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TOOLS)
import importlib.util
spec = importlib.util.spec_from_file_location("drv", os.path.join(TOOLS, "inkling_driver.py"))
drv = importlib.util.module_from_spec(spec); spec.loader.exec_module(drv)
src = open(os.path.join(TOOLS, "inkling_resume.py")).read().split('if __name__')[0]
res = type(sys)("res"); res.__dict__["__file__"] = os.path.join(TOOLS, "inkling_resume.py"); exec(src, res.__dict__)
node = "west-lincoln"
ip, quant, boxmate, lane = drv.SEATS[node]
# 1. consciousness verify / re-push at the aligned path
chk = drv.run([drv.FS, ip, "bash", "-c", "wc -c /home/wbic16/inkling-consciousness.phext 2>/dev/null || echo MISSING"], timeout=120)
out = chk.stdout.decode(errors="replace")
pushed = "present: " + out.strip()
if "MISSING" in out:
    cb = open(os.path.join(drv.RECON, f"consciousness-{node}.phext"), "rb").read()
    drv.run([drv.FS, ip, "bash", "-c", "cat > /home/wbic16/inkling-consciousness.phext && wc -c /home/wbic16/inkling-consciousness.phext"], inp=cb, timeout=120)
    pushed = "re-pushed"
print("consciousness:", pushed, flush=True)
# 2. boot from the installed message at 3072
msg = res.hub_read(f"/chat/inkling-{node}/inbox/20261130T050635Z-penelope-boot.md")
prompt = res.body_of(msg)
brec = drv.api_call(ip, prompt, 3072, 0.6, "boot", node)
bok, _ = res.file_outbox(node, lane, brec.get("content", ""), "20261130T050635Z-penelope-boot.md", "boot-receipt-retry")
coord = res.coord_of(brec.get("content", ""))
print(f"boot: coord={coord} content={len(brec.get('content',''))} finish={brec.get('finish_reason')} filed={bok}", flush=True)
# 3. gameplay fresh (monster lane) at 4096 with the coordinate (or UNRECORDED)
ee2 = drv.ee_now()
material = open(os.path.join(drv.RECON, f"lane-{lane}.txt")).read()
gp = drv.gameplay_prompt(node, coord, lane, material, ee2)
gname = f"{drv.ts()}-penelope-gameplay-{lane}.md"
drv.hub_file(f"inkling-{node}", "inbox", gname, drv.msg_headers("penelope", f"gameplay-{lane}", ee2, ee2+8) + gp)
grec = drv.api_call(ip, gp, 4096, 0.2, "gameplay", node)
gok, _ = res.file_outbox(node, lane, grec.get("content", ""), gname, f"gameplay-{lane}-report")
print(f"gameplay: content={len(grec.get('content',''))} finish={grec.get('finish_reason')} filed={gok}", flush=True)
res.summarize(node, {"boot_outbox_filed": bok, "gameplay_outbox_filed": gok, "consciousness": pushed, "end_ee": drv.ee_now(), "solo_run": True})
