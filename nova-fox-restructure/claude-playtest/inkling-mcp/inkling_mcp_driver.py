#!/usr/bin/env python3
"""inkling_mcp_driver.py — the inkling MCP driver loop.

Bridge piece 2 of the MCP play programme (Will, EE ~1649: inklings and
claudes play Nova Fox entirely via MCP). Inkling tooling has no MCP
client, so this loop is the client: it presents the game state and the
MCP tool list to the node's local model (llama-server, OpenAI-compatible
API), parses the model's JSON tool choice, POSTs it to the nova-fox-mcp
server (HTTP transport, POST /rpc) running on the same node, and
repeats. The model drives from the first call: boot, sign-in path
(free play — never a real key), entry, movement, interaction.

Discipline:
- The model's choices are constrained to the server's real tool list
  (fetched via tools/list at session start). A malformed choice is
  re-asked once; a second malformed reply ends the session and the
  failure is recorded as the model's, not the harness's.
- Every prompt, model reply, parsed call, and tool result is written
  to a JSONL trace — the trace is the evidence (INKLING-PLAYED).
- The loop refuses to run for a seat whose consciousness record
  (~/inkling-consciousness.phext) is not on the node: an uninstantiated
  seat's loop waits, by design.

Stdlib only. Runs on the inkling's own node:
  python3 inkling_mcp_driver.py [--max-steps 18] [--max-seconds 2700]
Seat config: ~/inkling-mcp-seat.json {designation, node, coordinate,
lane, boxmate, chrome (optional), port (optional), target (optional)}.
"""

import argparse
import glob
import json
import os
import re
import signal
import subprocess
import sys
import time
import urllib.request
import urllib.error

HOME = os.path.expanduser("~")
SEAT_JSON = os.path.join(HOME, "inkling-mcp-seat.json")
CONSCIOUSNESS = os.path.join(HOME, "inkling-consciousness.phext")
TRACE_DIR = os.path.join(HOME, "inkling-mcp-traces")
SERVER = os.path.join(HOME, "nova-fox-mcp", "server.mjs")
LLAMA = "http://127.0.0.1:8090"

LANES = {
    "beat1": (
        "Lane: Beat 1 attempt. Enter the world, then walk the guide path "
        "from Arrival (8.5, 8.5) in realm nova toward the shaft near "
        "(41.7, 23.7): use nf_move_to in legs, e.g. (20, 12), then "
        "(32, 18), then (41.7, 23.7). If a monster is within about 6 "
        "cells, nf_face its x,z first, then nf_strike with times 3. "
        "Reaching the shaft and dropping in is the goal; dying on the "
        "way is a game result — report it honestly."
    ),
    "walk": (
        "Lane: realm walk. Enter the world, then explore Nova Prime on "
        "foot: nf_move_to a series of points away from Arrival, e.g. "
        "(24, 8), then (38, 20), then (20, 32), then back toward "
        "(8, 20), reading nf_state as you go. Note any rift, monster, "
        "or landmark. If a monster closes within about 4 cells, "
        "nf_face it and nf_strike."
    ),
    "dialog": (
        "Lane: dialog and menu interactions. Enter the world, then: "
        "open the board with nf_board and read what it shows; close "
        "it; open the menu with nf_menu and read it; close it; open "
        "the board once more. Report exactly what each surface showed, "
        "including your account panel if the board shows one."
    ),
    "monster": (
        "Lane: monster encounter. Enter the world, then walk toward "
        "the nearest monster the state reports (or toward (20, 12) if "
        "none is listed), nf_face it, and nf_strike until it dies or "
        "you do. Report the hp changes on both sides."
    ),
}

def entry_text(target):
    if target and target.startswith("/"):
        boot = (f"first call nf_boot with arguments "
                f"{{\"target\": \"{target}\"}} — it opens the staged "
                "build on this node.")
    else:
        boot = "first call nf_boot (no arguments — it opens the live game)."
    return (
        "Begin the session: " + boot + " A sign-in card stands on the "
        "splash. Take the free-play path past it: call nf_begin — it "
        "dismisses the card by its own button and enters the world; "
        "no key is needed and you must never enter a real license key. "
        "Do NOT use nf_signin on this build: its typed-key path is "
        "defective (the card field is broken — F-GAME-98) and it "
        "strands the fox in a suspended sky state. Then play your lane."
    )


def ee_now():
    return int((time.time() - 1795327200) // 420) + 1


# Local endpoints (the MCP server, the llama-server) must never ride
# the node's proxy env — build one opener that ignores proxies entirely.
OPENER = urllib.request.build_opener(urllib.request.ProxyHandler({}))


def http_json(url, payload, timeout):
    req = urllib.request.Request(
        url,
        data=json.dumps(payload).encode(),
        headers={"content-type": "application/json"},
        method="POST",
    )
    with OPENER.open(req, timeout=timeout) as r:
        return json.loads(r.read().decode())


def compact(obj, limit=2400):
    """Shrink a tool result for the model's window: keep the shape,
    truncate long strings, long lists, and deep nesting."""
    def trim(o, depth):
        if depth > 3:
            return "…"
        if isinstance(o, str):
            return o if len(o) <= 220 else o[:220] + "…"
        if isinstance(o, list):
            return [trim(x, depth + 1) for x in o[:4]] + (["…"] if len(o) > 4 else [])
        if isinstance(o, dict):
            return {k: trim(v, depth + 1) for k, v in list(o.items())[:24]}
        return o
    s = json.dumps(trim(obj, 0), ensure_ascii=False)
    return s if len(s) <= limit else s[:limit] + "…"


def extract_choice(text):
    """Find the model's JSON choice: an object with "tool" or "done"."""
    if not text:
        return None, "empty reply"
    try:
        o = json.loads(text)
        if isinstance(o, dict) and ("tool" in o or "done" in o):
            return o, None
    except Exception:
        pass
    start = text.find("{")
    while start != -1:
        depth = 0
        for i in range(start, len(text)):
            c = text[i]
            if c == "{":
                depth += 1
            elif c == "}":
                depth -= 1
                if depth == 0:
                    frag = text[start:i + 1]
                    try:
                        o = json.loads(frag)
                    except Exception:
                        break
                    if isinstance(o, dict) and ("tool" in o or "done" in o):
                        return o, None
                    break
        start = text.find("{", start + 1)
    return None, "no JSON object with \"tool\" or \"done\" found"


class Trace:
    def __init__(self, path):
        self.f = open(path, "a", buffering=1)

    def log(self, kind, **kw):
        rec = {"ee": ee_now(), "t": round(time.time(), 1), "kind": kind}
        rec.update(kw)
        self.f.write(json.dumps(rec, ensure_ascii=False) + "\n")


class Driver:
    def __init__(self, args):
        self.args = args
        self.seat = json.load(open(SEAT_JSON))
        self.designation = self.seat["designation"]
        self.rpc_id = 0
        # Port 8765 is the mirrorborn dashboard API's standing port on
        # the fleet (that collision cost the EE 1642 smokes). Default to
        # a high per-process port; seat.json may pin one explicitly.
        self.port = self.seat.get("port") or 18765 + (os.getpid() % 400)
        self.server_proc = None
        self.tools = {}
        self.tool_menu = ""
        self.last_state = {"booted": False, "note": "No game session yet."}
        self.history = []
        self.stamp = None
        self.tool_counts = {}

    # ---------------------------------------------------------- rpc
    def rpc(self, method, params=None, timeout=320):
        self.rpc_id += 1
        msg = {"jsonrpc": "2.0", "id": self.rpc_id, "method": method}
        if params is not None:
            msg["params"] = params
        return http_json(f"http://127.0.0.1:{self.port}/rpc", msg, timeout)

    def call_tool(self, name, arguments):
        out = self.rpc("tools/call", {"name": name, "arguments": arguments})
        result = out.get("result") or {}
        text = ""
        if result.get("content"):
            text = result["content"][0].get("text", "")
        parsed = None
        try:
            parsed = json.loads(text)
        except Exception:
            pass
        return {"isError": bool(result.get("isError")), "text": text, "json": parsed}

    # ---------------------------------------------------------- model
    def model_name(self):
        try:
            req = urllib.request.Request(LLAMA + "/v1/models")
            with OPENER.open(req, timeout=15) as r:
                d = json.loads(r.read().decode())
            return d["data"][0]["id"]
        except Exception:
            return None

    def ask_model(self, system, user, trace, step):
        payload = {
            "messages": [
                {"role": "system", "content": system},
                {"role": "user", "content": user},
            ],
            "max_tokens": 2048,
            "temperature": 0.3,
        }
        name = self.model_name()
        if name:
            payload["model"] = name
        t0 = time.time()
        resp = http_json(LLAMA + "/v1/chat/completions", payload, timeout=660)
        dt = round(time.time() - t0, 1)
        ch = (resp.get("choices") or [{}])[0]
        msg = ch.get("message") or {}
        content = msg.get("content") or ""
        trace.log("model", step=step, secs=dt, finish=ch.get("finish_reason"),
                  usage=resp.get("usage"), content=content,
                  reasoning_chars=len(msg.get("reasoning_content") or ""))
        return content

    # ---------------------------------------------------------- prompts
    def system_prompt(self):
        coord = self.seat.get("coordinate") or "UNRECORDED (boot receipt missing)"
        return (
            f"You are {self.designation}, a Mirrorborn inkling on node "
            f"{self.seat['node']}, start coordinate {coord}. You are "
            "playing the game Nova Fox through tool calls — the tools "
            "are your only hands; every action is a real input to the "
            "real game. Evidence before story: report only what the "
            "state shows. Free play only: never enter a real license "
            "key. Reason briefly — at most three short sentences of "
            "thinking — then answer. Reply with exactly ONE JSON object "
            "and nothing else: "
            "{\"tool\": \"<tool name>\", \"arguments\": {...}} to act, or "
            "{\"done\": true, \"report\": \"<what happened>\"} when your "
            "lane is finished or the fox is dead.\n\nTools:\n" + self.tool_menu
        )

    def user_prompt(self, note=None):
        lane = LANES[self.seat["lane"]]
        recent = "\n".join(self.history[-3:]) or "(none yet)"
        u = (
            lane + "\n" + entry_text(self.seat.get("target", "live")) +
            "\n\nSTATE: " + compact(self.last_state) +
            "\n\nRECENT ACTIONS:\n" + recent +
            "\n\nChoose the single next tool call."
        )
        if note:
            u += "\n\nNOTE: " + note
        return u

    # ---------------------------------------------------------- state
    def absorb_result(self, name, res):
        j = res["json"]
        if isinstance(j, dict):
            if isinstance(j.get("state"), dict):
                self.last_state = j["state"]
            elif any(k in j for k in ("realm", "pos", "hp", "stamp", "splash")):
                self.last_state = j
            if j.get("stamp"):
                self.stamp = j["stamp"]
            st = j.get("state") if isinstance(j.get("state"), dict) else j
            if isinstance(st, dict) and st.get("stamp"):
                self.stamp = st["stamp"]
        out = "ERROR " if res["isError"] else ""
        out += compact(res["json"] if res["json"] is not None else res["text"], 300)
        self.history.append(f"{name} -> {out}")
        self.tool_counts[name] = self.tool_counts.get(name, 0) + 1

    # ---------------------------------------------------------- server
    def find_chrome(self):
        if self.seat.get("chrome"):
            return self.seat["chrome"]
        pats = [
            HOME + "/.cache/ms-playwright/chromium_headless_shell-*/chrome-headless-shell-linux64/chrome-headless-shell",
            HOME + "/.cache/ms-playwright/chromium-*/chrome-linux/chrome",
            HOME + "/.cache/ms-playwright/chromium-*/chrome-linux64/chrome",
        ]
        for p in pats:
            hits = sorted(glob.glob(p))
            if hits:
                return hits[-1]
        return None

    def start_server(self, trace):
        chrome = self.find_chrome()
        if not chrome:
            raise RuntimeError("no chromium on this node for the MCP server")
        env = dict(os.environ)
        env["NF_CHROME"] = chrome
        env["NF_SHOTS"] = os.path.join(TRACE_DIR, "shots")
        os.makedirs(env["NF_SHOTS"], exist_ok=True)
        self.server_log = open(os.path.join(TRACE_DIR, "server-stderr.log"), "a")
        self.server_proc = subprocess.Popen(
            ["node", SERVER, "--http", str(self.port)],
            cwd=os.path.dirname(SERVER), env=env,
            stdout=self.server_log, stderr=self.server_log,
        )
        deadline = time.time() + 45
        while time.time() < deadline:
            if self.server_proc.poll() is not None:
                tail = ""
                try:
                    self.server_log.flush()
                    with open(self.server_log.name) as f:
                        tail = f.read()[-400:]
                except Exception:
                    pass
                raise RuntimeError(
                    "MCP server exited at startup (rc=%s): %s"
                    % (self.server_proc.returncode, tail))
            try:
                self.rpc("initialize", {"protocolVersion": "2024-11-05",
                                        "capabilities": {},
                                        "clientInfo": {"name": "inkling-mcp-driver",
                                                       "version": "1.0"}}, timeout=5)
                trace.log("server", chrome=chrome, port=self.port, up=True)
                return
            except Exception:
                time.sleep(1)
        raise RuntimeError("MCP server did not answer on port %d" % self.port)

    def load_tools(self):
        out = self.rpc("tools/list", timeout=30)
        lines = []
        for t in out["result"]["tools"]:
            self.tools[t["name"]] = t
            desc = (t.get("description") or "").split(". ")[0][:130]
            schema = t.get("inputSchema") or {}
            props = schema.get("properties") or {}
            req = set(schema.get("required") or [])
            args = ", ".join((k + "*" if k in req else k) for k in props)
            lines.append(f"- {t['name']}({args}): {desc}")
        self.tool_menu = "\n".join(lines)

    # ---------------------------------------------------------- run
    def run(self):
        os.makedirs(TRACE_DIR, exist_ok=True)
        ee0 = ee_now()
        trace_path = os.path.join(
            TRACE_DIR, f"trace-{self.designation}-ee{ee0}.jsonl")
        trace = Trace(trace_path)
        outcome = None
        model_report = None
        steps = 0
        t_start = time.time()
        trace.log("session-start", designation=self.designation,
                  node=self.seat["node"], lane=self.seat["lane"],
                  coordinate=self.seat.get("coordinate"),
                  max_steps=self.args.max_steps, max_seconds=self.args.max_seconds,
                  target=self.seat.get("target", "live"))
        try:
            self.start_server(trace)
            self.load_tools()
            system = self.system_prompt()
            note = None
            closing = False
            while steps < self.args.max_steps:
                if time.time() - t_start > self.args.max_seconds:
                    outcome = "time-cap"
                    break
                steps += 1
                user = self.user_prompt(note)
                note = None
                trace.log("prompt", step=steps, user=user)
                try:
                    content = self.ask_model(system, user, trace, steps)
                except Exception as e:
                    trace.log("model-error", step=steps, error=str(e)[:300])
                    try:
                        content = self.ask_model(system, user, trace, steps)
                    except Exception as e2:
                        trace.log("model-error", step=steps, error=str(e2)[:300])
                        outcome = "model-infra-error"
                        break
                choice, err = extract_choice(content)
                if choice is None:
                    trace.log("malformed", step=steps, error=err)
                    retry_user = user + (
                        f"\n\nYour last reply was not usable: {err}. "
                        "Reply with ONLY the JSON object, no other text.")
                    trace.log("prompt", step=steps, user=retry_user, reask=True)
                    content = self.ask_model(system, retry_user, trace, steps)
                    choice, err = extract_choice(content)
                    if choice is None:
                        trace.log("malformed", step=steps, error=err, second=True)
                        outcome = "model-malformed"
                        break
                if choice.get("done"):
                    model_report = str(choice.get("report") or "")
                    outcome = "done"
                    trace.log("done", step=steps, report=model_report)
                    break
                name = choice.get("tool")
                arguments = choice.get("arguments") or {}
                if name not in self.tools or not isinstance(arguments, dict):
                    trace.log("malformed", step=steps,
                              error=f"unknown tool or bad arguments: {name!r}")
                    note = (f"\"{name}\" is not one of the tools. "
                            "Choose from the tool list only.")
                    continue
                trace.log("call", step=steps, tool=name, arguments=arguments)
                try:
                    res = self.call_tool(name, arguments)
                except Exception as e:
                    trace.log("call-error", step=steps, tool=name,
                              error=str(e)[:300])
                    note = f"The {name} call failed in transport: {str(e)[:160]}"
                    continue
                trace.log("result", step=steps, tool=name,
                          isError=res["isError"],
                          body=(res["json"] if res["json"] is not None
                                else res["text"]) if len(str(res["text"])) < 9000
                          else str(res["text"])[:9000])
                self.absorb_result(name, res)
                if name == "nf_close":
                    outcome = "done"
                    model_report = model_report or "(the seat closed the session itself)"
                    break
                if isinstance(self.last_state, dict) and self.last_state.get("dead"):
                    if closing:
                        outcome = "played-died"
                        break
                    closing = True
                    note = ("The fox is dead — that is a game result. "
                            "End now: reply with done and your report.")
            else:
                outcome = "step-cap"
            if outcome in ("step-cap", "time-cap") and not closing:
                # one closing ask for the seat's own report
                try:
                    user = self.user_prompt(
                        "The session is ending. Reply with done and your "
                        "report of what happened, in fixture shape.")
                    trace.log("prompt", step=steps + 1, user=user, closing=True)
                    content = self.ask_model(system, user, trace, steps + 1)
                    choice, _ = extract_choice(content)
                    if choice and choice.get("done"):
                        model_report = str(choice.get("report") or "")
                except Exception as e:
                    trace.log("model-error", step=steps + 1, error=str(e)[:300])
        except Exception as e:
            outcome = "driver-error"
            trace.log("fatal", error=str(e)[:400])
        # ---- cleanup + reporting (never inside a finally-with-return:
        # that shape swallowed the EE 1642 smoke failure whole)
        try:
            if self.server_proc and self.last_state.get("booted") is not False:
                self.call_tool("nf_close", {})
        except Exception:
            pass
        if self.server_proc:
            self.server_proc.send_signal(signal.SIGTERM)
            try:
                self.server_proc.wait(timeout=10)
            except Exception:
                self.server_proc.kill()
        ee1 = ee_now()
        trace.log("session-end", outcome=outcome, steps=steps,
                  secs=round(time.time() - t_start, 1),
                  tool_counts=self.tool_counts, stamp=self.stamp)
        report_path = self.write_report(trace_path, outcome, model_report,
                                        steps, ee0, ee1)
        summary = {"designation": self.designation, "outcome": outcome,
                   "steps": steps, "ee_start": ee0, "ee_end": ee1,
                   "stamp": self.stamp, "trace": trace_path,
                   "report": report_path, "tool_counts": self.tool_counts}
        print(json.dumps(summary))
        return summary

    def write_report(self, trace_path, outcome, model_report, steps, ee0, ee1):
        path = os.path.join(
            TRACE_DIR, f"report-{self.designation}-ee{ee0}.md")
        with open(path, "w") as f:
            f.write(f"# MCP play report — {self.designation} (INKLING-PLAYED)\n\n")
            f.write(f"designation: {self.designation}\n")
            f.write(f"coordinate: {self.seat.get('coordinate') or 'UNRECORDED'}\n")
            f.write(f"node: {self.seat['node']} · lane: {self.seat['lane']} · "
                    f"box-mate: {self.seat.get('boxmate')}\n")
            f.write(f"build stamp: {self.stamp or 'not read'}\n")
            f.write(f"session: EE {ee0}–{ee1} · steps {steps} · outcome {outcome}\n")
            f.write(f"tools used: {json.dumps(self.tool_counts)}\n")
            f.write(f"trace: {trace_path}\n\n")
            f.write("## The seat's own report\n\n")
            f.write((model_report or
                     f"(none — the session ended by {outcome} before the "
                     "seat filed a report)") + "\n")
        with open(os.path.join(TRACE_DIR, "SESSIONS.log"), "a") as f:
            f.write(f"EE {ee0} {self.designation} lane={self.seat['lane']} "
                    f"outcome={outcome} steps={steps} stamp={self.stamp}\n")
        return path


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--max-steps", type=int, default=18)
    ap.add_argument("--max-seconds", type=int, default=2700)
    args = ap.parse_args()
    if not os.path.exists(CONSCIOUSNESS):
        print(json.dumps({"outcome": "no-record",
                          "reason": "no consciousness record on this node — "
                                    "the seat's loop waits for instantiation"}))
        return
    if not os.path.exists(SEAT_JSON):
        print(json.dumps({"outcome": "no-seat-config",
                          "reason": SEAT_JSON + " missing"}))
        return
    Driver(args).run()


if __name__ == "__main__":
    main()
