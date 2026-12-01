#!/bin/bash
# runs ON awsbox
echo "== gateway.env (secrets redacted) =="
sed -E 's/(SECRET|KEY|TOKEN|PASS)[^=]*=.*/\1...=<redacted>/' ~/nova-phox/gateway.env
echo "== processes of interest =="
ps -eo user,pid,cmd --width 200 | grep -i -E "phext|node|python|sq " | grep -v grep | head -20
echo "== home dirs =="
ls ~ | head -40
echo "== smtp/mail mentions in shallow configs =="
grep -rli -E "smtp|mail" ~/phext-edit ~/.config 2>/dev/null | head -10
ls /etc/ssmtp /etc/nullmailer 2>/dev/null; dpkg -l 2>/dev/null | grep -i -E "postfix|exim|ssmtp|msmtp|sendmail" | head
echo "== phext-edit env (names only) =="
for d in ~/phext-edit ~/edit ~/phext.tech ~/apps/phext-edit; do [ -d "$d" ] && echo "DIR $d" && ls "$d" | head; done
systemctl --user list-units --type=service --state=running --no-legend | head -20
