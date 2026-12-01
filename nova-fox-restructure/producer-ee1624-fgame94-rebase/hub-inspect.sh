#!/bin/bash
set +e
echo "=== INSPECT WORLD SPAWN + TEST3 TAILS ==="
for f in base-world.js other-world.js current-world.js; do
  echo "--- $f spawnHp def ---"
  grep -n "spawnHp" /tmp/ee1624/$f
  echo "--- $f spawnMonster hp/maxHp/strikeFlinch lines ---"
  grep -n "strikeFlinchTicks\|maxHp:" /tmp/ee1624/$f | head -20
done
echo "--- current world spawn block (grep spawnMonster) ---"
grep -n "spawnMonster" /tmp/ee1624/current-world.js | head
sed -n '2650,2805p' /tmp/ee1624/current-world.js > /tmp/ee1624/cur-spawn.txt; cat /tmp/ee1624/cur-spawn.txt
echo "=====OTHER SPAWN====="
sed -n '2640,2720p' /tmp/ee1624/other-world.js
echo "=====BASE SPAWN hp line====="
grep -n "hp: kind" /tmp/ee1624/base-world.js
echo "--- merged world non-conflict F94 markers ---"
grep -n "spawnHp\|monsterHpBar\|MONSTER_HP_BAR\|strikeFlinch" /tmp/ee1624/merged-world.js | head -40
echo "--- test3 tails ---"
for f in base-test3.mjs other-test3.mjs current-test3.mjs; do echo "--- $f lines=$(wc -l < /tmp/ee1624/$f) headers ---"; grep -n "PRESENCE FIX\|F-GAME-93 (EE 1610)\|F-GAME-94" /tmp/ee1624/$f | head -20; echo "tail:"; tail -6 /tmp/ee1624/$f; done
echo "--- merged test3 conflict sides summary ---"
python3 - <<'PY'
import re
s=open("/tmp/ee1624/merged-test3.mjs").read()
m=re.search(r"<<<<<<< [^\n]*\n(.*?)=======\n(.*?)>>>>>>> [^\n]*\n", s, re.S)
cur,oth=m.group(1),m.group(2)
print("cur_lines",cur.count("\n"),"oth_lines",oth.count("\n"))
print("cur_head",cur.splitlines()[0] if cur else "")
print("oth_head",oth.splitlines()[:4])
print("cur_tail",repr(cur[-200:]))
print("oth_tail",repr(oth[-200:]))
print("suffix_head",repr(s[m.end():m.end()+120]))
print("prefix_tail",repr(s[max(0,m.start()-200):m.start()]))
PY
echo "=== INSPECT DONE ==="
