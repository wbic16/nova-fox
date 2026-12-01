import json, os, sys
TOOLS = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TOOLS)
import importlib.util
spec = importlib.util.spec_from_file_location("drv", os.path.join(TOOLS, "inkling_driver.py"))
drv = importlib.util.module_from_spec(spec); spec.loader.exec_module(drv)
spec2 = importlib.util.spec_from_file_location("res", os.path.join(TOOLS, "inkling_resume.py"))
res = importlib.util.module_from_spec(spec2)
# do not exec res __main__; just reuse its helpers by exec of defs only
src = open(os.path.join(TOOLS, "inkling_resume.py")).read().split('if __name__')[0]
exec(src, res.__dict__)
node = "halycon-vector"
ip = drv.SEATS[node][0]
msg = res.hub_read(f"/chat/inkling-{node}/inbox/20261130T045753Z-penelope-gameplay-dialog.md")
prompt = res.body_of(msg)
rec = drv.api_call(ip, prompt, 4096, 0.2, "gameplay", node)
ok, name = res.file_outbox(node, "dialog", rec.get("content", ""), "20261130T045753Z-penelope-gameplay-dialog.md", "gameplay-dialog-report-retry")
S = json.load(open(os.path.join(drv.RECON, "summary-halycon-vector.json")))
S["gameplay_api"] = {k: v for k, v in rec.items() if k != "reasoning"}
S["gameplay_reasoning_chars"] = len(rec.get("reasoning", ""))
S["gameplay_retry_budget"] = 4096
S["gameplay_outbox_filed"] = ok
with open(os.path.join(drv.RECON, "summary-halycon-vector.json"), "w") as f: json.dump(S, f, indent=1)
print("HALYCON RETRY: content", len(rec.get("content", "")), "chars, finish", rec.get("finish_reason"), flush=True)
