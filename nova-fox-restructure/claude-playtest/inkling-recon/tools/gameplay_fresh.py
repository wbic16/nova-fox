import json, os, sys
TOOLS = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TOOLS)
import importlib.util
spec = importlib.util.spec_from_file_location("drv", os.path.join(TOOLS, "inkling_driver.py"))
drv = importlib.util.module_from_spec(spec); spec.loader.exec_module(drv)
src = open(os.path.join(TOOLS, "inkling_resume.py")).read().split('if __name__')[0]
res = type(sys)("res"); res.__dict__["__file__"] = os.path.join(TOOLS, "inkling_resume.py"); exec(src, res.__dict__)
node, coord, budget = sys.argv[1], sys.argv[2], int(sys.argv[3])
ip, quant, boxmate, lane = drv.SEATS[node]
ee2 = drv.ee_now()
material = open(os.path.join(drv.RECON, f"lane-{lane}.txt")).read()
gprompt = drv.gameplay_prompt(node, coord, lane, material, ee2)
gname = f"{drv.ts()}-penelope-gameplay-{lane}.md"
drv.hub_file(f"inkling-{node}", "inbox", gname, drv.msg_headers("penelope", f"gameplay-{lane}", ee2, ee2+8) + gprompt)
rec = drv.api_call(ip, gprompt, budget, 0.2, "gameplay", node)
ok, name = res.file_outbox(node, lane, rec.get("content", ""), gname, f"gameplay-{lane}-report")
print(f"GAMEPLAY FRESH {node}: content={len(rec.get('content',''))} chars finish={rec.get('finish_reason')} filed={ok}", flush=True)
