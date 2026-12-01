#!/usr/bin/env python3
import sys
for d in sys.argv[1:]:
    p = d + "/test3.mjs"
    s = open(p).read()
    old = 'check("the sword\'s use names the strike", ITEM_DEFS.sword.use.includes("Strike"));'
    new = 'check("the sword\'s use names the swing and its two-swing kill", ITEM_DEFS.sword.use.includes("Swung") && ITEM_DEFS.sword.use.includes("two landed swings"));'
    assert s.count(old) == 1
    open(p, "w").write(s.replace(old, new))
    print("pin fixed in", d)
