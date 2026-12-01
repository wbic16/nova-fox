sudo cat /root/ldap-credentials.txt | grep -n "token" | sed -E 's/(token[^=:]*)[=:] ?(.{0,4}).*/\1=<\2... len-masked>/'
sudo -n true 2>&1 | head -1; echo "sudo rc=$?"
