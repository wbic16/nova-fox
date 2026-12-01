#!/bin/bash
command -v dig host nslookup 2>/dev/null
python3 -c "import dns.resolver; print('dnspython OK')" 2>&1 | head -1
dig +short MX gmail.com 2>&1 | head -3
