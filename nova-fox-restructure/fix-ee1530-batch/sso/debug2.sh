#!/bin/bash
ss -ltnp | grep -E "8932|8931" || netstat -ltnp 2>/dev/null | grep 8932
ps aux | grep -i "http.server\|mock" | grep -v grep
