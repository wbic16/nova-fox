import json, os, sys
TOOLS = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TOOLS)
import importlib.util
spec = importlib.util.spec_from_file_location("drv", os.path.join(TOOLS, "inkling_driver.py"))
drv = importlib.util.module_from_spec(spec); spec.loader.exec_module(drv)
src = open(os.path.join(TOOLS, "inkling_resume.py")).read().split('if __name__')[0]
res = type(sys)("res"); res.__dict__["__file__"] = os.path.join(TOOLS, "inkling_resume.py"); exec(src, res.__dict__)
node, binbox, budget = sys.argv[1], sys.argv[2], int(sys.argv[3])
ip = drv.SEATS[node][0]
msg = res.hub_read(f"/chat/inkling-{node}/inbox/{binbox}")
prompt = res.body_of(msg)
rec = drv.api_call(ip, prompt, budget, 0.6, "boot", node)
ok, name = res.file_outbox(node, "boot", rec.get("content", ""), binbox, "boot-receipt-retry")
coord = res.coord_of(rec.get("content", ""))
print(f"BOOT RETRY {node}: coord={coord} content={len(rec.get('content',''))} chars finish={rec.get('finish_reason')} filed={ok}", flush=True)
