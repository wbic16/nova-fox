#!/bin/bash
# Runs ON the hub: live verification steps 1-3 for the EE 1616 forum,
# against the real https://fox.phext.io, cookie jar in hand.
set -u
P=https://fox.phext.io
D=~/wiki-feedback-verify-ee1616
mkdir -p $D
A=wbic16@100.78.221.38
pass=0; fail=0
chk() { if [ "$2" = "$3" ]; then echo "PASS: $1"; pass=$((pass+1)); else echo "FAIL: $1 (want [$2] got [$3])"; fail=$((fail+1)); fi }
has() { grep -q -F "$2" "$1" && echo 1 || echo 0; }

echo "===== STEP 1: GET the Feedback page ====="
curl -s "$P/wiki/?c=1.1.1/1.1.3/1.1.1" -o $D/page1.html
chk "list section present" 1 "$(has $D/page1.html 'What players are saying')"
chk "empty-list line (no public posts yet)" 1 "$(has $D/page1.html 'No notes yet')"
chk "page scroll copy updated" 1 "$(has $D/page1.html 'posted under the form for everyone to see')"
chk "vote copy on page" 1 "$(has $D/page1.html 'vote for the notes they like best')"
chk "form code line updated" 1 "$(has $D/page1.html 'Notes are posted here for everyone to see. Please keep them kind and about the game.')"
chk "old private-only copy gone" 0 "$(has $D/page1.html 'never posted on the wiki')"
# Will's PENDING note text must be absent (extracted hub-side only, never printed).
scp -o BatchMode=yes -o ConnectTimeout=20 $A:/home/wbic16/nova-fox-wiki/data/feedback.phext $D/book1.phext >/dev/null 2>&1
python3 - "$D/book1.phext" "$D/pending-note.txt" <<'EOF'
import sys
LEVEL_BYTES = [0x01, 0x1F, 0x1E, 0x1D, 0x1C, 0x1A, 0x19, 0x18, 0x17]
BYTE_TO_DIM = {b: i for i, b in enumerate(LEVEL_BYTES)}
def fmt(c): return f"{c[0]}.{c[1]}.{c[2]}/{c[3]}.{c[4]}.{c[5]}/{c[6]}.{c[7]}.{c[8]}"
def explode(data):
    scrolls, state, buf = {}, [1]*9, bytearray()
    for b in data:
        dim = BYTE_TO_DIM.get(b)
        if dim is None: buf.append(b)
        else:
            if buf: scrolls[fmt(tuple(state))] = buf.decode("utf-8"); buf = bytearray()
            state[dim] += 1
            for j in range(dim+1, 9): state[j] = 1
    if buf: scrolls[fmt(tuple(state))] = buf.decode("utf-8")
    return scrolls
s = explode(open(sys.argv[1], "rb").read())
pend = [v for v in s.values() if v.startswith("PENDING")]
assert len(pend) == 1, f"expected exactly 1 PENDING scroll, got {len(pend)}"
note = pend[0].split("\n\n", 1)[1].strip()
open(sys.argv[2], "w").write(note)
print(f"PENDING scroll present in book ({len(note)} chars of note text extracted for absence check)")
EOF
chk "Will's PENDING note text absent from page" 0 "$(grep -q -F -f $D/pending-note.txt $D/page1.html && echo 1 || echo 0)"

echo "===== STEP 2: signed-out POST a test note ====="
loc=$(curl -s -o /dev/null -w '%{redirect_url}' -X POST "$P/wiki/feedback/submit" \
  --data-urlencode "fox_name=Forum Test Fox" \
  --data-urlencode "note=EE1616 forum verification post — a test, please ignore; it will be removed.")
echo "submit redirect: $loc"
chk "submit redirects to sent landing" "https://fox.phext.io/wiki/feedback?sent=1" "$loc"
curl -s "$P/wiki/?c=1.1.1/1.1.3/1.1.1&sent=1" -o $D/page2.html
chk "thank-you banner (new wording)" 1 "$(has $D/page2.html 'Your note is posted below')"
chk "test post visible in list" 1 "$(has $D/page2.html 'EE1616 forum verification post')"
chk "test post at zero votes" 1 "$(has $D/page2.html '— Forum Test Fox · ▲ 0')"
chk "upvote button offered" 1 "$(has $D/page2.html 'action="/wiki/feedback/upvote"')"
scp -o BatchMode=yes -o ConnectTimeout=20 $A:/home/wbic16/nova-fox-wiki/data/feedback.phext $D/book2.phext >/dev/null 2>&1
python3 - "$D/book2.phext" "$D/test-coord.txt" <<'EOF'
import sys
LEVEL_BYTES = [0x01, 0x1F, 0x1E, 0x1D, 0x1C, 0x1A, 0x19, 0x18, 0x17]
BYTE_TO_DIM = {b: i for i, b in enumerate(LEVEL_BYTES)}
def fmt(c): return f"{c[0]}.{c[1]}.{c[2]}/{c[3]}.{c[4]}.{c[5]}/{c[6]}.{c[7]}.{c[8]}"
def explode(data):
    scrolls, state, buf = {}, [1]*9, bytearray()
    for b in data:
        dim = BYTE_TO_DIM.get(b)
        if dim is None: buf.append(b)
        else:
            if buf: scrolls[fmt(tuple(state))] = buf.decode("utf-8"); buf = bytearray()
            state[dim] += 1
            for j in range(dim+1, 9): state[j] = 1
    if buf: scrolls[fmt(tuple(state))] = buf.decode("utf-8")
    return scrolls
s = explode(open(sys.argv[1], "rb").read())
hits = [(k, v) for k, v in s.items() if "EE1616 forum verification post" in v]
assert len(hits) == 1, hits
coord, text = hits[0]
lines = text.split("\n")
assert lines[0] == "PUBLIC", lines[0]
assert lines[1] == "votes: 0", lines[1]
assert lines[2] == "Forum Test Fox", lines[2]
open(sys.argv[2], "w").write(coord)
print(f"book read-back: test post at {coord} as PUBLIC / votes: 0 / Forum Test Fox")
EOF
chk "book read-back PUBLIC scroll" 0 "$?"

echo "===== STEP 3: upvote once, cookie holds the line ====="
COORD=$(cat $D/test-coord.txt)
echo "test coord: $COORD"
curl -s -D $D/up1.headers -o /dev/null -c $D/jar.txt -X POST "$P/wiki/feedback/upvote" --data-urlencode "post=$COORD"
chk "upvote sets nf_votes cookie" 1 "$(grep -i -c "set-cookie: nf_votes=" $D/up1.headers || true)"
grep -i "set-cookie" $D/up1.headers | sed 's/^/  /'
curl -s -b $D/jar.txt "$P/wiki/?c=1.1.1/1.1.3/1.1.1" -o $D/page3.html
chk "count moved to 1" 1 "$(has $D/page3.html '— Forum Test Fox · ▲ 1')"
chk "voted state shown with cookie" 1 "$(has $D/page3.html 'You voted for this one')"
curl -s -o /dev/null -b $D/jar.txt -X POST "$P/wiki/feedback/upvote" --data-urlencode "post=$COORD"
curl -s -b $D/jar.txt "$P/wiki/?c=1.1.1/1.1.3/1.1.1" -o $D/page4.html
chk "repeat upvote with cookie: still 1" 1 "$(has $D/page4.html '— Forum Test Fox · ▲ 1')"
chk "repeat upvote with cookie: not 2" 0 "$(has $D/page4.html '— Forum Test Fox · ▲ 2')"
echo "RESULT steps1-3: pass=$pass fail=$fail"
