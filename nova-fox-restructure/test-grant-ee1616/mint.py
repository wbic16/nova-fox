import os, json, sys, urllib.request, urllib.parse, urllib.error
base="/home/wbic16/nova-phox"
for line in open(base+"/gateway.env"):
    line=line.strip()
    if line and not line.startswith("#") and "=" in line:
        k,v=line.split("=",1); os.environ.setdefault(k.strip(), v.strip())
email=os.environ["NP_GIVEAWAY_APPROVAL_EMAIL"]
port=os.environ.get("NP_PORT","18942")
root="http://127.0.0.1:%s"%port
def req(method, path, data=None, ctype=None):
    r=urllib.request.Request(root+path, data=data, method=method)
    if ctype: r.add_header("Content-Type", ctype)
    try:
        with urllib.request.urlopen(r, timeout=60) as resp:
            return resp.status, resp.read().decode("utf-8","replace")
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode("utf-8","replace")
st, body = req("GET","/api/v2/giveaway/state"); print("STATE_BEFORE", st, body.strip()[:200])
form=urllib.parse.urlencode({"email":email,"name":"Will Bickford"}).encode()
st, body = req("POST","/api/v2/giveaway", form, "application/x-www-form-urlencoded")
print("CLAIM_POST_STATUS", st, "| page_len", len(body))
state=json.load(open(base+"/giveaway-claims.json"))
claims=state.get("claims",[])
mine=[c for c in claims if c.get("email")==email]
print("CLAIMS_TOTAL", len(claims), "| MINE", len(mine), "| STATUSES", [c.get("status") for c in mine])
assert mine, "claim not recorded"
claim=mine[-1]; cid=claim["id"]
print("CLAIM_EE", claim.get("claimed_ee"))
sys.path.insert(0, base)
import importlib.util
spec=importlib.util.spec_from_file_location("gateway", base+"/gateway.py")
gw=importlib.util.module_from_spec(spec); spec.loader.exec_module(gw)
tok=gw.giveaway_token(cid,"approve")
st, body = req("GET", "/api/v2/giveaway/approve?t="+urllib.parse.quote(tok))
print("APPROVE_GET_STATUS", st, "| page_says_approved:", "Approved" in body)
state=json.load(open(base+"/giveaway-claims.json"))
mine=[c for c in state.get("claims",[]) if c.get("email")==email]
c=mine[-1]
key=c.get("key") or ""
print("AFTER_STATUS", c.get("status"), "| DECIDED_EE", c.get("decided_ee"), "| KEY_PRESENT", bool(key), "| KEY_SHAPE_NFG", key.startswith("NFG-"), "| HASH_PRESENT", bool(c.get("key_hash")))
st, body = req("GET","/api/v2/giveaway/uptake"); print("UPTAKE", st, body.strip()[:300])
st2, body2 = gw.sq_request("GET", "/api/v2/select?p=%s&c=%s" % (gw.PHEXT, gw.ECO_COORD))
text=body2.decode("utf-8","replace") if isinstance(body2,(bytes,bytearray)) else str(body2)
h=c.get("key_hash","")
print("LEDGER_GIFT_ISSUED_PRESENT", ("gift-issued|%s|giveaway"%h) in text)
print("LEDGER_GIFT_REDEEMED_PRESENT", ("gift-redeemed|%s"%h) in text)
