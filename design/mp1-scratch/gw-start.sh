#!/bin/bash
# gw-start — launch the MP-1 verification gateway with the env
# exported by the caller. Lives as a file so no inline env-prefix
# line ever stands between the secret and the process.
cd /home/wbic16/mp1-gw || exit 1
exec python3 gateway.py
