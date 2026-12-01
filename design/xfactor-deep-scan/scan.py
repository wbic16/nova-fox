#!/usr/bin/env python3
"""X-factor deep scan: reconstruct the 419 unknown-era mutual ids exactly
as import_mutual_registry.py built them, then scan the FULL archive for
traces the import never consulted (community tweets, DMs, group DMs,
raw sweeps of like/grok/tweet-headers). Analysis only; writes nothing
outside this directory."""
import json, re, sys
from pathlib import Path
from datetime import datetime, timezone
from collections import defaultdict

ARCH = Path.home() / "workspace/twitter-archive"
OUT = Path(__file__).parent

def load_js(p):
    s = Path(p).read_text(encoding="utf-8")
    return json.loads(s[s.index("=") + 1:].strip())

def tdate(s):  # tweet created_at -> date str
    return datetime.strptime(s, "%a %b %d %H:%M:%S %z %Y").strftime("%Y-%m-%d")

# ---------- 1. replicate the import exactly ----------
followers = {e["follower"]["accountId"] for e in load_js(ARCH / "follower.js")}
following = {e["following"]["accountId"] for e in load_js(ARCH / "following.js")}
mutual_ids = followers & following

tweets = [e["tweet"] for e in json.loads((ARCH / "tweets.json").read_text("utf-8"))]
id2handle = {}
# rename census: id -> handle -> [first,last,count] over tweets.json pairs
pair_obs = defaultdict(dict)
def observe(uid, handle, date, src):
    h = handle.lower()
    d = pair_obs[uid]
    if h in d:
        e = d[h]; e[0] = min(e[0], date); e[1] = max(e[1], date); e[2] += 1
    else:
        d[h] = [date, date, 1]
for t in tweets:
    d = tdate(t["created_at"])
    for m in t.get("entities", {}).get("user_mentions", []):
        id2handle[m["id_str"]] = m["screen_name"].lower()
        observe(m["id_str"], m["screen_name"], d, "tweet-mention")
    sn, uid = t.get("in_reply_to_screen_name"), t.get("in_reply_to_user_id_str")
    if sn and uid:
        id2handle[uid] = sn.lower()
        observe(uid, sn, d, "tweet-reply")

resolvable = {i for i in mutual_ids if i in id2handle}
unknown419 = sorted((i for i in mutual_ids if i not in id2handle), key=int)
counts = dict(followers=len(followers), following=len(following),
              mutual_ids=len(mutual_ids), harvest_pairs=len(id2handle),
              resolvable=len(resolvable), unknown=len(unknown419))
print("IMPORT-REPLICA:", counts)
assert counts == dict(followers=1773, following=1699, mutual_ids=897,
                      harvest_pairs=7576, resolvable=478, unknown=419), counts
SELF = "15250344"
print("self in mutuals:", SELF in mutual_ids, "| self in 419:", SELF in unknown419)

# rename census among resolvable mutuals (import never checked id->multi-handle)
renamed_resolvable = {i: pair_obs[i] for i in resolvable if len(pair_obs.get(i, {})) > 1}
print("resolvable mutuals with >1 handle in tweets.json:", len(renamed_resolvable))
for i, hs in list(renamed_resolvable.items())[:10]:
    print("  ", i, {h: v[:2] for h, v in hs.items()})

# ---------- 2. community-tweet.js harvest (import never read this file) ----------
comm = [e["tweet"] for e in load_js(ARCH / "community-tweet.js")]
comm_pairs = {}
for t in comm:
    d = tdate(t["created_at"])
    for m in t.get("entities", {}).get("user_mentions", []):
        comm_pairs.setdefault(m["id_str"], {})[m["screen_name"].lower()] = d
        observe(m["id_str"], m["screen_name"], d, "community-mention")
    sn, uid = t.get("in_reply_to_screen_name"), t.get("in_reply_to_user_id_str")
    if sn and uid:
        comm_pairs.setdefault(uid, {})[sn.lower()] = d
        observe(uid, sn, d, "community-reply")
print("community tweets:", len(comm), "| community pairs:", len(comm_pairs))

# ---------- 3. DM scan (import never read DMs) ----------
dm = {}  # id -> dict(first,last,msgs,convs:set,roles:set)
def dm_hit(uid, ts, conv, role):
    if uid is None: return
    e = dm.setdefault(uid, dict(first=ts, last=ts, msgs=0, convs=set(), roles=set()))
    if ts: e["first"] = min(e["first"], ts) if e["first"] else ts
    if ts: e["last"] = max(e["last"], ts) if e["last"] else ts
    e["msgs"] += 1; e["convs"].add(conv); e["roles"].add(role)

def walk_dm(node, conv, conv_dates):
    if isinstance(node, dict):
        mc = node.get("messageCreate")
        if isinstance(mc, dict):
            ts = (mc.get("createdAt") or "")[:10] or None
            dm_hit(mc.get("senderId"), ts, conv, "sender")
            dm_hit(mc.get("recipientId"), ts, conv, "recipient")
            for r in mc.get("reactions", []) or []:
                dm_hit(r.get("senderId"), ts, conv, "reaction")
        jc = node.get("joinConversation")
        if isinstance(jc, dict):
            ts = (jc.get("createdAt") or "")[:10] or None
            dm_hit(jc.get("initiatingUserId"), ts, conv, "join-initiator")
            for pid in jc.get("participantsSnapshot", []) or []:
                dm_hit(pid, ts, conv, "group-participant")
        for v in node.values(): walk_dm(v, conv, conv_dates)
    elif isinstance(node, list):
        for v in node: walk_dm(v, conv, conv_dates)

for fname in ["direct-messages.js", "direct-message-headers.js",
              "direct-messages-group.js", "direct-message-group-headers.js"]:
    data = load_js(ARCH / fname)
    for e in data:
        conv_obj = e.get("dmConversation", {})
        walk_dm(conv_obj, conv_obj.get("conversationId", "?"), None)
    print(fname, "scanned; dm ids so far:", len(dm))
dm419 = {i: dm[i] for i in unknown419 if i in dm}
print("419 ids with DM traces:", len(dm419))

# ---------- 4. raw sweep of remaining files for the 419 id strings ----------
pat = {i: re.compile(r"(?<!\d)" + re.escape(i) + r"(?!\d)") for i in unknown419}
sweep = {}
for fname in ["like.js", "grok-chat-item.js", "tweet-headers.js", "community-tweet.js"]:
    text = (ARCH / fname).read_text(encoding="utf-8")
    hits = [i for i, p in pat.items() if p.search(text)]
    sweep[fname] = hits
    print("raw sweep", fname, "-> 419-id hits:", len(hits), hits[:5])

# ---------- 5. classify the 419 ----------
rows = []
for i in unknown419:
    handles = pair_obs.get(i, {})  # from tweets (none by construction) + community
    comm_h = comm_pairs.get(i, {})
    d = dm.get(i)
    all_handles = set(handles) | set(comm_h)
    firsts = []
    if comm_h: firsts.append(min(comm_h.values()))
    if d and d["first"]: firsts.append(d["first"])
    lasts = []
    if comm_h: lasts.append(max(comm_h.values()))
    if d and d["last"]: lasts.append(d["last"])
    first_contact = min(firsts) if firsts else None
    last_seen = max(lasts) if lasts else None
    if len(all_handles) > 1:
        cls = "RENAMED"
    elif len(all_handles) == 1:
        cls = "RE-DATED"
    elif d:
        cls = "DM-ONLY"
    else:
        cls = "STILL-UNKNOWN"
    rows.append(dict(account_id=i, cls=cls,
                     handles=sorted(all_handles),
                     handle_dates={h: handles.get(h, comm_h.get(h)) for h in all_handles},
                     comm_handles=comm_h,
                     dm_first=d["first"] if d else None, dm_last=d["last"] if d else None,
                     dm_msgs=d["msgs"] if d else 0, dm_convs=len(d["convs"]) if d else 0,
                     first_contact=first_contact, last_seen=last_seen,
                     og=(first_contact is not None and first_contact < "2025-01-01")))

from collections import Counter
cc = Counter(r["cls"] for r in rows)
print("CLASSES:", dict(cc), "sum:", sum(cc.values()))
redated = [r for r in rows if r["cls"] in ("RE-DATED", "RENAMED")]
print("re-dated OG:", sum(1 for r in redated if r["og"]), "not-OG:", sum(1 for r in redated if not r["og"]))
dmonly = [r for r in rows if r["cls"] == "DM-ONLY"]
print("dm-only with first<2025:", sum(1 for r in dmonly if r["og"]), "first>=2025:", sum(1 for r in dmonly if not r["og"]))
json.dump(dict(counts=counts, classes=dict(cc), rows=rows,
               renamed_resolvable={i: {h: v for h, v in hs.items()} for i, hs in renamed_resolvable.items()},
               sweep={k: v for k, v in sweep.items()}),
          open(OUT / "scan-results.json", "w"), indent=1)
print("wrote scan-results.json")
