#!/bin/bash
uptime
curl -sk -o /dev/null -w "stand-in index: %{http_code} %{size_download}B in %{time_total}s\n" https://127.0.0.5/index.html
ps aux --sort=-%cpu | head -6
