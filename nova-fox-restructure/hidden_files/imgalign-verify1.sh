#!/bin/bash
# Runs ON the hub: live signed-out verification of the wiki after the imagery deploy.
set -u
B=https://fox.phext.io
echo "=== /api/status ==="
curl -s "$B/api/status" | head -c 400; echo
echo "=== media slot 2 (cover) via /api/wiki/media ==="
curl -s -o /tmp/cover-live.bin -w "http=%{http_code} type=%{content_type} bytes=%{size_download}\n" "$B/api/wiki/media/9.9.9/9.9.9/1.1.2"
sha256sum /tmp/cover-live.bin
echo "=== media slot 2 via /api/media ==="
curl -s -o /tmp/cover-live2.bin -w "http=%{http_code} type=%{content_type} bytes=%{size_download}\n" "$B/api/media/9.9.9/9.9.9/1.1.2"
sha256sum /tmp/cover-live2.bin
echo "=== media slot 1 (heart) ==="
curl -s -o /tmp/heart-live.bin -w "http=%{http_code} type=%{content_type} bytes=%{size_download}\n" "$B/api/wiki/media/9.9.9/9.9.9/1.1.1"
sha256sum /tmp/heart-live.bin
echo "=== reader front page: image order ==="
curl -s "$B/wiki/" -o /tmp/front-live.html
python3 - <<'PYEOF'
h = open("/tmp/front-live.html", encoding="utf-8", errors="replace").read()
ci = h.find("1.1.2")
hi = h.find("1.1.1")
print("cover ref at", ci, "| heart ref at", hi, "| cover before heart:", 0 <= ci < hi)
for probe in ["Sentron", "LATTICE", "Example wiki", "Start here", "phext-binary"]:
    print("chrome probe", probe, ":", h.count(probe))
PYEOF
echo "=== privacy posture ==="
curl -s "$B/api/phexts"; echo
curl -s -o /dev/null -w "feedback scroll signed-out http=%{http_code}\n" "$B/api/scroll?name=feedback.phext&coord=1.1.1/1.1.1/1.1.1"
curl -s -o /dev/null -w "feedback shell signed-out http=%{http_code} -> %{redirect_url}\n" "$B/feedback/"
