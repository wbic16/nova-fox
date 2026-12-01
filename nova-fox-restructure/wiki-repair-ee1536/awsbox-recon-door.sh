#!/bin/bash
# Runs ON awsbox: inspect what the door landing actually serves.
set -u
B=http://127.0.0.1:8082
curl -s "$B/wiki/?from=game&ee=1522" > /tmp/door.html
curl -s "$B/wiki/" > /tmp/root.html
echo "door bytes: $(wc -c < /tmp/door.html)  root bytes: $(wc -c < /tmp/root.html)"
echo "identical: $(cmp -s /tmp/door.html /tmp/root.html && echo yes || echo no)"
for pat in 'Feedback' '<form' 'name="note"' 'action=' 'id="1.1.1/1.1.3/1.1.1"' '1.1.3' 'Send' 'sign in'; do
  echo "door grep [$pat]: $(grep -c "$pat" /tmp/door.html)"
done
echo "== what is in root shell around 'Feedback' =="
grep -o '.\{80\}Feedback.\{80\}' /tmp/root.html | head -5
echo "== article/section tags in root =="
grep -o -E '<(article|section)[^>]*>' /tmp/root.html | head -20
echo "== What's New rendering in /wiki/all =="
curl -s "$B/wiki/all" > /tmp/all.html
grep -o '.\{40\}What.\{40\}' /tmp/all.html | head -4
