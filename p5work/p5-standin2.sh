#!/bin/bash
for pid in 2963851 2733494; do
  echo "pid $pid: $(tr '\0' ' ' < /proc/$pid/cmdline 2>/dev/null) cwd=$(readlink /proc/$pid/cwd 2>/dev/null)"
done
echo "--- p2-serve.py:"
cat /home/wbic16/p2-serve.py
ls /home/wbic16/*serve*.py 2>/dev/null
