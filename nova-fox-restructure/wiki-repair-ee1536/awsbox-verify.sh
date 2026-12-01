#!/bin/bash
# Runs ON awsbox: loopback verification of the EE 1537 wiki repair.
set -u
B=http://127.0.0.1:8082
pass=0; fail=0
chk() { # chk <name> <expected> <actual>
  if [ "$2" = "$3" ]; then echo "PASS: $1"; pass=$((pass+1)); else echo "FAIL: $1 (want [$2] got [$3])"; fail=$((fail+1)); fi
}
code() { curl -s -o /dev/null -w '%{http_code}' "$@"; }

echo "== status =="
curl -s $B/api/wiki/status; echo
chk "front 200" 200 "$(code $B/wiki/)"
curl -s $B/wiki/ > /tmp/w-front.html
chk "front nav has how-to-play slug" 1 "$(grep -c '/wiki/how-to-play' /tmp/w-front.html)"
chk "front nav has heart-quest slug" 1 "$(grep -c '/wiki/the-heart-quest' /tmp/w-front.html)"
chk "front nav has All Pages" 1 "$(grep -c '/wiki/all' /tmp/w-front.html)"
chk "front keeps the line" 1 "$(grep -c 'A world is broken. You are the fox.' /tmp/w-front.html)"
for slug in how-to-play the-realms the-heart-quest joy-and-the-homecoming tunes-and-doors death-is-not-the-end whats-new bring-your-agent novakor raiding; do
  chk "slug /wiki/$slug 200" 200 "$(code $B/wiki/$slug)"
done
chk "retired stub /wiki/grok 404" 404 "$(code $B/wiki/grok)"
chk "coordinate ?c= dual-serve 200" 200 "$(code "$B/wiki/?c=1.1.1/1.1.2/1.1.1")"
chk "all-pages 200" 200 "$(code $B/wiki/all)"
curl -s $B/wiki/all > /tmp/w-all.html
for t in "How to Play" "The Realms" "The Heart Quest" "Joy and the Homecoming" "Tunes and Doors" "Death Is Not the End" "What's New" "Feedback" "Novakor" "Raiding" "Bring Your Agent"; do
  chk "index lists $t" 1 "$(grep -c "$t" /tmp/w-all.html)"
done
chk "search 200" 200 "$(code "$B/wiki/search?q=gravity")"
curl -s "$B/wiki/search?q=gravity" > /tmp/w-search.html
chk "search finds how-to-play" 1 "$(grep -c '/wiki/how-to-play' /tmp/w-search.html)"
echo "== feedback form =="
curl -s $B/wiki/feedback > /tmp/w-fb.html
chk "form posts to /wiki/feedback/submit" 1 "$(grep -c 'action="/wiki/feedback/submit"' /tmp/w-fb.html)"
chk "form has note field" 1 "$(grep -c 'name="note"' /tmp/w-fb.html)"
FB_BEFORE=$(sha256sum ~/nova-fox-wiki/data/feedback.phext | cut -d' ' -f1)
chk "signed-out POST submit 401" 401 "$(code -X POST -d 'name=Test&note=should-not-land' $B/wiki/feedback/submit)"
FB_AFTER=$(sha256sum ~/nova-fox-wiki/data/feedback.phext | cut -d' ' -f1)
chk "feedback book unchanged after refused POST" "$FB_BEFORE" "$FB_AFTER"
chk "thank-you state via coordinate form ?sent=1" 1 "$(curl -s "$B/wiki/?sent=1#1.1.1/1.1.3/1.1.1" -o /dev/null -w '%{http_code}' | grep -c 200)"
curl -s "$B/wiki/feedback?sent=1" > /tmp/w-fb-sent.html
grep -qi "thank" /tmp/w-fb-sent.html && chk "thank-you text on ?sent=1" 1 1 || chk "thank-you text on ?sent=1" 1 0
echo "== media intact =="
curl -s -o /tmp/m1.bin "$B/api/wiki/media/9.9.9/9.9.9/1.1.1"
chk "front image is the replacement webp" "0dcf440d4684554b9bc87c0bef2e383d39e02e41e351d76c19023cf853f08cbb" "$(sha256sum /tmp/m1.bin | cut -d' ' -f1)"
echo "RESULT: pass=$pass fail=$fail"
