#!/bin/bash
set +e
echo "whoami=$(whoami)"
ls -l /root/ldap-credentials.txt 2>&1
echo "sudo_n_test:"; sudo -n cat /root/ldap-credentials.txt > /tmp/cred-test.txt 2>/tmp/cred-err.txt; echo "exit=$? bytes=$(wc -c < /tmp/cred-test.txt) err=$(cat /tmp/cred-err.txt)"
echo "plain_cat:"; cat /root/ldap-credentials.txt > /tmp/cred-test2.txt 2>/tmp/cred-err2.txt; echo "exit=$? bytes=$(wc -c < /tmp/cred-test2.txt) err=$(cat /tmp/cred-err2.txt)"
echo "--- line shapes (key names + value lengths only, NO values) ---"
python3 - <<'PYEOF'
for path in ['/tmp/cred-test.txt','/tmp/cred-test2.txt']:
    try:
        lines=open(path).read().splitlines()
    except Exception as e:
        print(path,'ERR',e); continue
    print(path,'lines',len(lines))
    for ln in lines:
        if ':' in ln:
            k,v=ln.split(':',1)
            print(' key=',repr(k.strip()),' vlen=',len(v.strip()))
        elif '=' in ln:
            k,v=ln.split('=',1)
            print(' key=',repr(k.strip()),' vlen=',len(v.strip()))
        else:
            print(' other_line_len=',len(ln))
PYEOF
echo "--- precedent extraction test ---"
RAW=$(sudo -n cat /root/ldap-credentials.txt 2>/dev/null || cat /root/ldap-credentials.txt 2>/dev/null || true)
echo "RAW_LEN=${#RAW}"
TOKEN=$(printf '%s' "$RAW" | awk -F: '/builders_api_token/{gsub(/[ \r]/,"",$2); print $2}' | head -1)
echo "TOKEN_LEN_AWK:${#TOKEN}"
TOKEN2=$(printf '%s' "$RAW" | grep 'builders_api_token' | head -1 | sed 's/.*builders_api_token:[[:space:]]*//' | tr -d ' \r')
echo "TOKEN_LEN_SED:${#TOKEN2}"
echo "=== TOKDIAG DONE ==="
