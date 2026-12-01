import json, sys
for seat in sys.argv[1:]:
    raw = open(f"ink-{seat}.raw.json", errors="replace").read()
    i = raw.find("{")
    try:
        d = json.loads(raw[i:])
    except Exception as e:
        print(f"## {seat}: UNPARSEABLE ({e}); head: {raw[:200]!r}"); continue
    ch = d["choices"][0]; msg = ch["message"]
    u = d.get("usage", {})
    print(f"## inkling-{seat}: finish={ch.get('finish_reason')} prompt_tokens={u.get('prompt_tokens')} completion_tokens={u.get('completion_tokens')} reasoning_chars={len(msg.get('reasoning_content') or '')}")
    print("---CONTENT---")
    print(msg.get("content") or "(EMPTY)")
    print("---END---")
