#!/bin/bash
cd ~/nf-tune2/builds/demo73 || exit 1
echo "=== strike geometry ==="; grep -n "strikeTarget\|1.3\|tryStrike" game3.js | head -n 20
echo "=== spawn/arrival init ==="; grep -n "ARRIVAL\|spawnPos\|state.pos.set\|resetRun\|new Subspace" game3.js | head -n 30
echo "=== subspace ctor ==="; grep -n "this.loginGuard\|this._playerCell = \|constructor" world.js | head
echo "=== strike tests ==="; grep -n "strikeTarget\|closest approach\|1.3" test3.mjs | head
