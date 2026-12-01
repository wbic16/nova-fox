#!/bin/bash
# Runs ON the hub: inspect img tags in body order on the live front page.
set -u
python3 - <<'PYEOF'
import re
h = open("/tmp/front-live.html", encoding="utf-8", errors="replace").read()
print("context around first refs:", repr(h[1300:1420]))
imgs = [(m.start(), m.group(0)[:130]) for m in re.finditer(r"<img[^>]*>", h)]
print("img tags:", len(imgs))
for pos, tag in imgs: print(pos, tag)
heart = h.find("braided light")
cover = h.find("golden nova")
print("alt positions — cover:", cover, "heart:", heart, "| cover leads:", 0 <= cover < heart)
rescue = h.find("story of a rescue")
print("heart img before rescue passage:", 0 <= heart < rescue)
PYEOF
