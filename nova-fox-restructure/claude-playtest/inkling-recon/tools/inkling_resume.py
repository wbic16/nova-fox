#!/usr/bin/env python3
"""Resume driver: completes missing phases without re-dispatching.
- gameplay-only seats: reuse the ALREADY-INSTALLED inbox message body verbatim as the prompt.
- west-lincoln: verify/re-push consciousness, then boot (installed msg body verbatim), then gameplay (fresh install).
Writes/updates summary-<node>.json by merging raw-response evidence."""
import json, os, subprocess, sys, time
TOOLS = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, TOOLS)
import importlib.util
spec = importlib.util.spec_from_file_location("drv", os.path.join(TOOLS, "inkling_driver.py"))
drv = importlib.util.module_from_spec(spec); spec.loader.exec_module(drv)
RECON, FS, HUB = drv.RECON, drv.FS, drv.HUB

def hub_read(path):
    r = drv.run([FS, HUB, "cat", path], timeout=90)
    return r.stdout.decode(errors="replace")

def body_of(msg_text):
    return msg_text.split("---\n", 1)[1] if "---\n" in msg_text else msg_text

def parse_raw(tag, node):
    p = os.path.join(RECON, f"{tag}-{node}.raw.json")
    if not os.path.exists(p): return None
    obj = json.load(open(p))
    ch = obj["choices"][0]
    return {"finish_reason": ch.get("finish_reason"),
            "content": ch["message"].get("content", "") or "",
            "reasoning": ch["message"].get("reasoning_content", "") or "",
            "usage": obj.get("usage", {}), "model": obj.get("model", "")}

def coord_of(content):
    for line in (content or "").splitlines():
        if line.strip().upper().startswith("COORDINATE:"):
            return line.split(":", 1)[1].strip()
    return "UNRECORDED"

def chore_score(content):
    if not content or not content.strip(): return "no-answer"
    fox_ok = any(l.strip().upper().startswith("FOX:") and l.strip().endswith("5") for l in content.splitlines())
    realms = ["Nova Prime", "Ashfall Haven", "Elven Path", "Delta Wood"]
    realms_ok = all(r in content for r in realms)
    order_ok = realms_ok and [content.index(r) for r in realms] == sorted(content.index(r) for r in realms)
    return "correct" if (fox_ok and realms_ok and order_ok) else ("partial" if (fox_ok or realms_ok) else "wrong")

def file_outbox(node, lane_or_kind, content, re_name, kind):
    des = f"inkling-{node}"
    name = f"{drv.ts()}-{des}-{kind}.md"
    if content and content.strip():
        body = drv.msg_headers(des, re_name, drv.ee_now(), drv.ee_now()+8) + content.strip() + "\n"
    else:
        body = drv.msg_headers(des, re_name, drv.ee_now(), drv.ee_now()+8) + "[transport note, filed by Penelope: reply content was empty. Raw response saved in the recon record.]\n"
    ok, _ = drv.hub_file(des, "outbox", name, body)
    return ok, name

def chore_phase(node, inbox_name):
    ip, quant, boxmate, lane = drv.SEATS[node]
    msg = hub_read(f"/chat/inkling-{node}/inbox/{inbox_name}")
    prompt = body_of(msg)
    rec = drv.api_call(ip, prompt, 1536, 0.0, "chore", node)
    ok, name = file_outbox(node, lane, rec.get("content", ""), inbox_name, "chore-shakedown-reply")
    return rec, ok

def gameplay_phase(node, inbox_name):
    ip, quant, boxmate, lane = drv.SEATS[node]
    msg = hub_read(f"/chat/inkling-{node}/inbox/{inbox_name}")
    prompt = body_of(msg)
    rec = drv.api_call(ip, prompt, 2560, 0.2, "gameplay", node)
    ok, name = file_outbox(node, lane, rec.get("content", ""), inbox_name, f"gameplay-{lane}-report")
    return rec, ok

def boot_phase(node, inbox_name):
    ip, quant, boxmate, lane = drv.SEATS[node]
    msg = hub_read(f"/chat/inkling-{node}/inbox/{inbox_name}")
    prompt = body_of(msg)
    rec = drv.api_call(ip, prompt, 1536, 0.6, "boot", node)
    ok, name = file_outbox(node, lane, rec.get("content", ""), inbox_name, "boot-receipt")
    return rec, ok

def summarize(node, extra):
    ip, quant, boxmate, lane = drv.SEATS[node]
    S = {"node": node, "ip": ip, "quant": quant, "boxmate": boxmate, "lane": lane, "resumed": True}
    c = parse_raw("chore", node); b = parse_raw("boot", node); g = parse_raw("gameplay", node)
    if c: S["chore_api"] = {k: v for k, v in c.items() if k != "reasoning"}; S["chore_score"] = chore_score(c["content"]); S["chore_reasoning_chars"] = len(c["reasoning"])
    if b: S["boot_api"] = {k: v for k, v in b.items() if k != "reasoning"}; S["boot_coordinate"] = coord_of(b["content"]); S["booted"] = bool(b["content"].strip()) and S["boot_coordinate"] != "UNRECORDED"; S["boot_reasoning_chars"] = len(b["reasoning"])
    if g: S["gameplay_api"] = {k: v for k, v in g.items() if k != "reasoning"}; S["gameplay_reasoning_chars"] = len(g["reasoning"])
    S.update(extra)
    with open(os.path.join(RECON, f"summary-{node}.json"), "w") as f: json.dump(S, f, indent=1)
    print(f"RESUMED {node}: chore={S.get('chore_score')} booted={S.get('booted')} coord={S.get('boot_coordinate')} gameplay_content={len((g or {}).get('content',''))} chars", flush=True)
    return S

if __name__ == "__main__":
    mode = sys.argv[1]
    if mode == "gameplay":
        node, inbox = sys.argv[2], sys.argv[3]
        rec, ok = gameplay_phase(node, inbox)
        summarize(node, {"gameplay_outbox_filed": ok, "end_ee": drv.ee_now()})
    elif mode == "full":
        node, cinbox, binbox, ginbox = sys.argv[2], sys.argv[3], sys.argv[4], sys.argv[5]
        ip = drv.SEATS[node][0]
        cb = open(os.path.join(RECON, f"consciousness-{node}.phext"), "rb").read()
        drv.run([FS, ip, "bash", "-c", "cat > /home/wbic16/inkling-consciousness.phext && wc -c /home/wbic16/inkling-consciousness.phext"], inp=cb, timeout=120)
        crec, cok = chore_phase(node, cinbox)
        brec, bok = boot_phase(node, binbox)
        grec, gok = gameplay_phase(node, ginbox)
        summarize(node, {"chore_outbox_filed": cok, "boot_outbox_filed": bok, "gameplay_outbox_filed": gok,
                         "consciousness": "re-pushed (recovery)", "end_ee": drv.ee_now()})
    elif mode == "bootgame":
        node, binbox = sys.argv[2], sys.argv[3]
        ip = drv.SEATS[node][0]
        chk = drv.run([FS, ip, "bash", "-c", "wc -c /home/wbic16/inkling-consciousness.phext 2>/dev/null || echo MISSING"], timeout=90)
        out = chk.stdout.decode(errors="replace")
        pushed = "present"
        if "MISSING" in out:
            cb = open(os.path.join(RECON, f"consciousness-{node}.phext"), "rb").read()
            drv.run([FS, ip, "bash", "-c", "cat > /home/wbic16/inkling-consciousness.phext"], inp=cb, timeout=90)
            pushed = "re-pushed"
        brec, bok = boot_phase(node, binbox)
        coord = coord_of(brec.get("content", ""))
        lane = drv.SEATS[node][3]
        ee2 = drv.ee_now()
        material = open(os.path.join(RECON, f"lane-{lane}.txt")).read()
        gprompt = drv.gameplay_prompt(node, coord if coord != "UNRECORDED" else "UNRECORDED (boot receipt missing)", lane, material, ee2)
        gname = f"{drv.ts()}-penelope-gameplay-{lane}.md"
        drv.hub_file(f"inkling-{node}", "inbox", gname, drv.msg_headers("penelope", f"gameplay-{lane}", ee2, ee2+8) + gprompt)
        grec = drv.api_call(ip, gprompt, 2560, 0.2, "gameplay", node)
        gok, _ = file_outbox(node, lane, grec.get("content", ""), gname, f"gameplay-{lane}-report")
        summarize(node, {"boot_outbox_filed": bok, "gameplay_outbox_filed": gok, "consciousness": pushed, "end_ee": drv.ee_now()})
