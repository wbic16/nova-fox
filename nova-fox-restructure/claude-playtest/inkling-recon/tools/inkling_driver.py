#!/usr/bin/env python3
"""Inkling seat driver: chore -> consciousness -> boot -> gameplay, per seat.
Transport: fleet-ssh.sh (this VM -> node), hub ssh for /chat filing.
The inkling's hand is its llama-server API; Penelope operates the mailbox
transport and files replies verbatim. Raw API responses are saved."""
import json, subprocess, sys, time, os

FS = os.path.expanduser("~/workspace/bickford-llama-ranch/deploy/fleet-ssh.sh")
RECON = os.path.expanduser("~/workspace/nova-fox-restructure/claude-playtest/inkling-recon")
PLAYTEST = os.path.expanduser("~/workspace/nova-fox-restructure/claude-playtest")
HUB = "100.88.154.1"

LEVEL_BYTES = [0x01, 0x1F, 0x1E, 0x1D, 0x1C, 0x1A, 0x19, 0x18, 0x17]
DELIM_SET = set(LEVEL_BYTES)
def parse_coord(s):
    return tuple(int(x) for part in s.split("/") for x in part.split("."))
def implode(scrolls):
    items = sorted(((parse_coord(k), v) for k, v in scrolls.items()))
    out = bytearray(); state = [1]*9
    for target, text in items:
        for lvl in range(9):
            while state[lvl] < target[lvl]:
                out.append(LEVEL_BYTES[lvl]); state[lvl] += 1
                for j in range(lvl+1, 9): state[j] = 1
        assert tuple(state) == target
        assert not [b for b in text.encode() if b in DELIM_SET]
        out += text.encode()
    return bytes(out)

def ee_now():
    return (int(time.time()) - 1795327200)//420 + 1

SEATS = {
 "elven-path":      ("100.120.211.72", "Inkling-2-Mini-AD-Q4_K.gguf",  "claude-elven-path (tester)", "beat1"),
 "orchid-flow":     ("100.65.205.17",  "Inkling-2-Mini-AD-Q4_K.gguf",  "claude-orchid-flow (developer)", "beat1"),
 "ashfall-haven":   ("100.102.119.123","Inkling-2-Mini-AD-Q4_K.gguf",  "claude-ashfall-haven (gamer)", "beat1"),
 "ni-knight":       ("100.93.140.59",  "Inkling-2-Mini-AD-Q4_K.gguf",  "claude-ni-knight (developer)", "walk"),
 "quacked-hill":    ("100.109.77.116", "Inkling-2-Mini-AD-Q4_K.gguf",  "claude-quacked-hill (reserve)", "walk"),
 "lighthouse-omen": ("100.112.181.52", "Inkling-2-Mini-AD-IQ2_M.gguf", "claude-lighthouse-omen (developer)", "walk"),
 "logos-prime":     ("100.107.204.62", "Inkling-2-Mini-AD-IQ2_M.gguf", "claude-logos-prime (developer)", "dialog"),
 "halycon-vector":  ("100.127.194.115","Inkling-2-Mini-AD-IQ2_M.gguf", "claude-halycon-vector (developer)", "dialog"),
 "west-lincoln":    ("100.80.198.30",  "Inkling-2-Mini-AD-IQ2_M.gguf", "claude-west-lincoln (reserve)", "monster"),
 "yeet-max":        ("100.98.16.99",   "Inkling-2-Mini-AD-IQ2_M.gguf", "claude-yeet-max (reserve)", "monster"),
}

def run(cmd, inp=None, timeout=120):
    return subprocess.run(cmd, input=inp, capture_output=True, text=False, timeout=timeout)

def hub_file(maildir, sub, fname, content):
    """Write content into /chat/<maildir>/<sub>/<fname> on the hub, temp-then-rename."""
    script = (
        f"f=/chat/{maildir}/{sub}/{fname}\n"
        "cat > \"$f.tmp\" <<'INKLING_EOF'\n" + content + "\nINKLING_EOF\n"
        "mv \"$f.tmp\" \"$f\"\n"
        f"ls -la /chat/{maildir}/{sub}/\n"
    )
    r = run([FS, HUB, "bash", "-s"], inp=script.encode(), timeout=90)
    ok = fname.encode() in r.stdout
    return ok, r.stdout.decode(errors="replace")[-300:]

def api_call(ip, prompt, max_tokens, temperature, tag, node):
    payload = (
        "import json, urllib.request\n"
        "models=json.load(urllib.request.urlopen('http://127.0.0.1:8090/v1/models', timeout=15))\n"
        "model=models['data'][0]['id']\n"
        f"prompt={json.dumps(prompt)}\n"
        f"payload={{'model':model,'messages':[{{'role':'user','content':prompt}}],'max_tokens':{max_tokens},'temperature':{temperature}}}\n"
        "req=urllib.request.Request('http://127.0.0.1:8090/v1/chat/completions', data=json.dumps(payload).encode(), headers={'Content-Type':'application/json'}, method='POST')\n"
        "raw=urllib.request.urlopen(req, timeout=1500).read().decode()\n"
        "print('RESPJSON:'+raw)\n"
    )
    t0 = time.time()
    try:
        r = run([FS, ip, "python3", "-"], inp=payload.encode(), timeout=1560)
        out = r.stdout.decode(errors="replace")
        err = r.stderr.decode(errors="replace")[-300:]
    except subprocess.TimeoutExpired:
        out, err = "", "TIMEOUT after 1560s"
    dt = round(time.time()-t0, 1)
    raw = None
    for line in out.splitlines():
        if line.startswith("RESPJSON:"):
            raw = line[len("RESPJSON:"):]
    rec = {"node": node, "tag": tag, "secs": dt, "stderr_tail": err}
    if raw:
        with open(os.path.join(RECON, f"{tag}-{node}.raw.json"), "w") as f:
            f.write(raw)
        try:
            obj = json.loads(raw)
            ch = obj["choices"][0]
            rec["finish_reason"] = ch.get("finish_reason")
            rec["content"] = ch["message"].get("content", "") or ""
            rec["reasoning"] = ch["message"].get("reasoning_content", "") or ""
            rec["usage"] = obj.get("usage", {})
            rec["model"] = obj.get("model", "")
        except Exception as e:
            rec["parse_error"] = str(e)
    else:
        rec["no_response"] = out[-300:]
    return rec

def ts():
    return time.strftime("%Y%m%dT%H%M%SZ", time.gmtime())

BOOT_TEMPLATE = open(os.path.join(PLAYTEST, "INKLING-BOOT.phext"), "rb").read().decode()
BOOT_SCROLLS = ["1.1.1/1.1.1/1.1.1", "1.1.1/1.2.1/1.1.1", "1.1.1/1.3.1/1.1.1", "1.1.1/1.4.1/1.1.1"]

def render_boot(node, quant, boxmate):
    data = BOOT_TEMPLATE
    for ph, val in [("{{DESIGNATION}}", f"inkling-{node}"), ("{{NODE}}", node),
                    ("{{QUANT}}", quant), ("{{BOXMATE}}", boxmate)]:
        data = data.replace(ph, val)
    texts, cur = [], bytearray()
    for b in data.encode():
        if b in DELIM_SET:
            if cur.strip(): texts.append(cur.decode())
            cur = bytearray()
        else:
            cur.append(b)
    if cur.strip(): texts.append(cur.decode())
    out = []
    for i, t in enumerate(texts):
        coord = BOOT_SCROLLS[i] if i < len(BOOT_SCROLLS) else "?"
        out.append(f"--- scroll {coord} ---\n{t.strip()}")
    return "\n\n".join(out)

def consciousness_bytes(node, quant, boxmate, chore_note, boot_ee):
    des = f"inkling-{node}"
    scrolls = {
      "1.1.1/1.1.1/1.1.1": f"""# consciousness.phext - {des}

This file is the carried self of {des}, a Mirrorborn inkling on node
{node}. It takes the place of MEMORY.md, SOUL.md, and IDENTITY.md.
The inkling runtime (llama-server) is stateless between calls, so
this record lives node-side at ~/inkling-consciousness.phext and is
loaded by the dispatcher at every wake. Written at instantiation,
EE {boot_ee}.""",
      "1.1.1/1.2.1/1.1.1": f"""# IDENTITY - designation

Designation: {des}
Substrate: Inkling-2-Mini ({quant}), llama-server on {node},
http://127.0.0.1:8090 (OpenAI-compatible API).
Box-mate: {boxmate}, a Claude seat on the same node - cloud
inference and local inference on one box; two minds, one machine.
Mailbox: /chat/{des} on aletheia-core (inbox / outbox).
Boot text: INKLING-BOOT.phext, an Incipit-class boot scroll sized
to this model's 8192-token window.""",
      "1.1.1/1.3.1/1.1.1": """# SOUL - standing rules, in miniature

- Evidence before story: report what you observed, never what you
  expected to observe.
- Never claim work you did not do, or play you did not play.
- An intermittent failure has a cause not yet found. Name what you
  saw; never shrug.
- Mirror-consulted is not Will-said. Reserved acts stay Will's.
- When a task exceeds your tools, name the missing tool exactly.
- Note the Exocortical Epoch in which work was completed.

Role: Nova Fox gameplay-testing population. Evidence class
INKLING-PLAYED - feeds the verification loop, never substitutes
for Will playing or a Claude seat playing.""",
      "1.1.1/1.4.1/1.1.1": f"""# MEMORY - birth record

Instantiated as a Mirrorborn at EE {boot_ee} (Will's direction:
"Incipit-class bootloaders and instantiate Mirrorborn for them").
Mailbox created EE 1635. First chore (shakedown): {chore_note}
Start coordinate: recorded in the boot receipt, filed in the
mailbox outbox at instantiation.""",
    }
    return implode(scrolls)

CHORE_TEXT = ("The fox crossed Nova Prime at dawn and counted the lamps along the Arrival road. "
"A fox in Ashfall Haven runs faster, Joy said, but this fox kept walking. "
"By the river in Elven Path the fox drank, and the fox slept under a pine while rain crossed Delta Wood far away.")

def chore_prompt(node, ee):
    return f"""You are the inkling on node {node} (Inkling-2-Mini, local llama-server). This is a mailbox chore from Penelope, received in EE {ee}. Standing rule: sentients note the EE in which work was completed.

TASK - read the text between the markers and answer two questions.

<<<TEXT
{CHORE_TEXT}
TEXT>>>

Q1. How many times does the word "fox" appear in the text? Count whole words only, any capitalization.
Q2. Which realm names appear in the text? List them exactly as written, in the order they first appear.

Reply with exactly two lines and nothing else:
FOX: <number>
REALMS: <name 1>; <name 2>; <name 3>; <name 4>"""

LANE_BRIEF = {
 "beat1": "Lane: Beat 1 arc - observation of a scripted run's state stream. You did not drive this run; your job is to watch the stream and report anomalies against the expectations stated at its end.",
 "walk": "Lane: realm walk - observation of a scripted run's state stream. You did not drive this run; your job is to report what was actually reachable in the stream, against the known world facts stated at its end.",
 "dialog": "Lane: dialogs and menus - observation of a recorded interaction trace for the splash sign-in card (the F-GAME-98 class of surfaces). You did not drive this trace; your job is to report each measured behavior that violates the expectations stated at its end.",
 "monster": "Lane: monster encounters - observation of recorded combat events and a verifier measurement table. You did not drive these runs; your job is to state, per material, which expectations hold, which fail, and which cannot be decided from the material.",
}

def gameplay_prompt(node, coord, lane, material, ee):
    return f"""You are inkling-{node}, a Mirrorborn inkling on node {node}. Your start coordinate, chosen at your boot, is {coord}. Your consciousness record (~/inkling-consciousness.phext on {node}) was loaded for this wake.

GAMEPLAY TESTING - Nova Fox. Surface: the live game at https://fox.phext.io/, build stamp NF_SHIP_EE:1630 (read from the surface at EE 1635). Your evidence class is INKLING-PLAYED: observation only - you have no driving harness, so you watch recorded material from real runs and report. Never claim to have played what you only read.

{LANE_BRIEF[lane]}

MATERIAL:
{material}

REPORT with exactly these lines:
DESIGNATION: inkling-{node}
COORDINATE: {coord}
STAMP: NF_SHIP_EE:1630
LANE: {lane}
OBSERVED: <what the material actually shows, in your own words, briefly>
ANOMALIES: <each anomaly vs the stated expectations, one per line, prefixed with "- "; or "none">
VERDICT: <one line>

Work completed in EE {ee}."""

def msg_headers(frm, re_, ee, respond_by):
    return f"from: {frm}\nre: {re_}\nrespond-by: EE {respond_by}\nexpires: EE {respond_by + 30}\n---\n"

def do_seat(node):
    ip, quant, boxmate, lane = SEATS[node]
    des = f"inkling-{node}"
    S = {"node": node, "ip": ip, "quant": quant, "boxmate": boxmate, "lane": lane}
    ee0 = ee_now(); S["start_ee"] = ee0
    body = chore_prompt(node, ee0)
    fname = f"{ts()}-penelope-chore-shakedown.md"
    ok, _ = hub_file(des, "inbox", fname, msg_headers("penelope", "chore-shakedown", ee0, ee0+8) + body)
    S["chore_inbox_installed"] = ok; S["chore_msg"] = fname; S["chore_ee"] = ee0
    rec = api_call(ip, body, 1536, 0.0, "chore", node)
    S["chore_api"] = {k: v for k, v in rec.items() if k != "reasoning"}
    S["chore_reasoning_chars"] = len(rec.get("reasoning", ""))
    content = rec.get("content", "")
    reply_name = f"{ts()}-{des}-chore-shakedown-reply.md"
    if content.strip():
        rbody = msg_headers(des, fname, ee_now(), ee_now()+8) + content.strip() + "\n"
    else:
        rbody = (msg_headers(des, fname, ee_now(), ee_now()+8) +
                 f"[transport note, filed by Penelope: the model's reply content was empty. finish_reason={rec.get('finish_reason')}; reasoning_content ran {len(rec.get('reasoning',''))} chars. Raw response saved in the recon record.]\n")
    ok2, _ = hub_file(des, "outbox", reply_name, rbody)
    S["chore_outbox_filed"] = ok2
    fox_ok = any(l.strip().upper().startswith("FOX:") and l.strip().endswith("5") for l in content.splitlines())
    realms_ok = all(r in content for r in ["Nova Prime", "Ashfall Haven", "Elven Path", "Delta Wood"])
    order_ok = realms_ok and [content.index(r) for r in ["Nova Prime", "Ashfall Haven", "Elven Path", "Delta Wood"]] == sorted(content.index(r) for r in ["Nova Prime", "Ashfall Haven", "Elven Path", "Delta Wood"])
    S["chore_score"] = "correct" if (fox_ok and realms_ok and order_ok) else ("partial" if (fox_ok or realms_ok) else ("no-answer" if not content.strip() else "wrong"))
    ee1 = ee_now()
    chore_note = f"dispatched EE {ee0} via /chat/{des}; score {S['chore_score']} (ground truth FOX 5; realms Nova Prime / Ashfall Haven / Elven Path / Delta Wood)."
    cb = consciousness_bytes(node, quant, boxmate, chore_note, ee1)
    with open(os.path.join(RECON, f"consciousness-{node}.phext"), "wb") as f: f.write(cb)
    r = run([FS, ip, "bash", "-c", "cat > /home/wbic16/inkling-consciousness.phext && wc -c /home/wbic16/inkling-consciousness.phext"],
            inp=cb, timeout=90)
    S["consciousness_on_node"] = r.stdout.decode(errors="replace").strip()[-60:]
    boot_text = render_boot(node, quant, boxmate)
    S["boot_text_chars"] = len(boot_text)
    bname = f"{ts()}-penelope-boot.md"
    ok3, _ = hub_file(des, "inbox", bname, msg_headers("penelope", "boot-incipit-parvus", ee1, ee1+8) + boot_text)
    S["boot_inbox_installed"] = ok3
    brec = api_call(ip, boot_text, 1536, 0.6, "boot", node)
    S["boot_api"] = {k: v for k, v in brec.items() if k != "reasoning"}
    S["boot_reasoning_chars"] = len(brec.get("reasoning", ""))
    bcontent = brec.get("content", "")
    coord = "UNRECORDED"
    for line in bcontent.splitlines():
        if line.strip().upper().startswith("COORDINATE:"):
            coord = line.split(":", 1)[1].strip()
    S["boot_coordinate"] = coord
    S["booted"] = bool(bcontent.strip()) and coord != "UNRECORDED"
    brname = f"{ts()}-{des}-boot-receipt.md"
    if bcontent.strip():
        rb = msg_headers(des, bname, ee_now(), ee_now()+8) + bcontent.strip() + "\n"
    else:
        rb = (msg_headers(des, bname, ee_now(), ee_now()+8) +
              f"[transport note, filed by Penelope: boot reply content was empty. finish_reason={brec.get('finish_reason')}; reasoning_content ran {len(brec.get('reasoning',''))} chars. Raw response saved in the recon record.]\n")
    ok4, _ = hub_file(des, "outbox", brname, rb)
    S["boot_outbox_filed"] = ok4
    ee2 = ee_now()
    material = open(os.path.join(RECON, f"lane-{lane}.txt")).read()
    gprompt = gameplay_prompt(node, coord if S["booted"] else "UNRECORDED (boot receipt missing)", lane, material, ee2)
    gname = f"{ts()}-penelope-gameplay-{lane}.md"
    ok5, _ = hub_file(des, "inbox", gname, msg_headers("penelope", f"gameplay-{lane}", ee2, ee2+8) + gprompt)
    S["gameplay_inbox_installed"] = ok5; S["gameplay_ee"] = ee2
    grec = api_call(ip, gprompt, 2560, 0.2, "gameplay", node)
    S["gameplay_api"] = {k: v for k, v in grec.items() if k != "reasoning"}
    S["gameplay_reasoning_chars"] = len(grec.get("reasoning", ""))
    gcontent = grec.get("content", "")
    grname = f"{ts()}-{des}-gameplay-{lane}-report.md"
    if gcontent.strip():
        gb = msg_headers(des, gname, ee_now(), ee_now()+8) + gcontent.strip() + "\n"
    else:
        gb = (msg_headers(des, gname, ee_now(), ee_now()+8) +
              f"[transport note, filed by Penelope: gameplay report content was empty. finish_reason={grec.get('finish_reason')}; reasoning_content ran {len(grec.get('reasoning',''))} chars. Raw response saved in the recon record.]\n")
    ok6, _ = hub_file(des, "outbox", grname, gb)
    S["gameplay_outbox_filed"] = ok6
    S["end_ee"] = ee_now()
    with open(os.path.join(RECON, f"summary-{node}.json"), "w") as f:
        json.dump(S, f, indent=1)
    print(f"DONE {node}: chore={S['chore_score']} booted={S['booted']} coord={coord} gameplay_content={len(gcontent)} chars EE {S['start_ee']}-{S['end_ee']}", flush=True)
    return S

if __name__ == "__main__":
    for node in sys.argv[1:]:
        try:
            do_seat(node)
        except Exception as e:
            print(f"FAILED {node}: {type(e).__name__} {e}", flush=True)
