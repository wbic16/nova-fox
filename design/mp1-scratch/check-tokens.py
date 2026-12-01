# In-process judge: check_token against each stored test token.
import json, sys
import gateway

toks = json.load(open("/home/wbic16/mp1-gw/test-tokens.json"))
for k in sorted(toks):
    ident = gateway.check_token(toks[k])
    print(k, "->", (ident or {}).get("sub") if ident else None)
z = gateway.mint_token("test-fox-z-mp1", "TESTFOX-Z-MP1")
print("fresh mint checks:", (gateway.check_token(z) or {}).get("sub"))
