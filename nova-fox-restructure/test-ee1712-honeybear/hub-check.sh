#!/bin/bash
ls -l /tmp/unit-t1712.log; tail -20 /tmp/unit-t1712.log; pgrep -af test3.mjs || echo "no test3 running"
