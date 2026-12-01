import json, os, sys
TOOLS = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TOOLS)
import importlib.util
spec = importlib.util.spec_from_file_location("drv", os.path.join(TOOLS, "inkling_driver.py"))
drv = importlib.util.module_from_spec(spec); spec.loader.exec_module(drv)
src = open(os.path.join(TOOLS, "inkling_resume.py")).read().split('if __name__')[0]
res = type(sys)("res"); res.__dict__["__file__"] = os.path.join(TOOLS, "inkling_resume.py"); exec(src, res.__dict__)
node, cinbox, budget = sys.argv[1], sys.argv[2], int(sys.argv[3])
ip = drv.SEATS[node][0]
msg = res.hub_read(f"/chat/inkling-{node}/inbox/{cinbox}")
prompt = res.body_of(msg)
rec = drv.api_call(ip, prompt, budget, 0.0, "chore", node)
ok, name = res.file_outbox(node, "chore", rec.get("content", ""), cinbox, "chore-shakedown-reply-retry")
print(f"CHORE RETRY {node}: score={res.chore_score(rec.get('content',''))} content={len(rec.get('content',''))} chars finish={rec.get('finish_reason')} filed={ok}", flush=True)
