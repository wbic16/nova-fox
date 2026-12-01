#!/bin/bash
echo "=== build-full tail ==="; tail -6 /tmp/p1640/build-full.log
echo "=== build-lite tail ==="; tail -6 /tmp/p1640/build-lite.log
echo "=== unit tail ==="; tail -4 /tmp/p1640/unit.log
echo "=== unit F98 lines ==="; grep -c 'F-GAME-98' /tmp/p1640/unit.log
