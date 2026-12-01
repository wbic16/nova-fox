#!/bin/bash
# runs ON awsbox
echo "== host =="; hostname; whoami
echo "== nova-phox dir =="; ls -la ~/nova-phox/ | head -40
echo "== gateway hash =="; sha256sum ~/nova-phox/gateway.py
echo "== service =="; systemctl --user is-active nova-phox-api.service; systemctl --user show nova-phox-api.service -p ExecStart -p EnvironmentFiles --no-pager | head -5
echo "== unit file =="; cat ~/.config/systemd/user/nova-phox-api.service 2>/dev/null | sed -E 's/(SECRET|KEY|TOKEN|EMAIL)=[^ ]*/\1=<redacted>/g'
echo "== env files in nova-phox =="; ls -la ~/nova-phox/*.env ~/nova-phox/*.txt ~/nova-phox/*.conf 2>/dev/null; grep -ril "giveaway" ~/nova-phox/ 2>/dev/null | head
echo "== mail transport =="; command -v sendmail postfix msmtp ssmtp nullmailer 2>/dev/null; ls /etc/postfix/main.cf /etc/msmtprc ~/.msmtprc 2>/dev/null; systemctl list-units --type=service --state=running --no-legend 2>/dev/null | grep -i -E "postfix|exim|mail" | head
echo "== python smtp to localhost test (no send) =="; python3 -c "import smtplib; s=smtplib.SMTP('127.0.0.1',25,timeout=4); print('smtp banner:', s.noop()); s.quit()" 2>&1 | head -3
echo "== nginx api proxy =="; grep -n "api/v2\|game-login\|18942" /etc/nginx/sites-available/phext.tech 2>/dev/null | head -20
echo "== health =="; curl -s http://127.0.0.1:18942/api/v2/health; echo
echo "== ledger pre-hash via SQ =="; curl -s -H "Authorization: Bearer $(cat ~/nova-phox/sq-key.txt 2>/dev/null || echo MISSING)" "http://127.0.0.1:18941/api/v2/select?p=nova-phox-world&c=1.1.1/1.1.4/1.1.1" -o /tmp/ledger-recon.txt -w "%{http_code}\n" 2>/dev/null; sha256sum /tmp/ledger-recon.txt 2>/dev/null; wc -c /tmp/ledger-recon.txt 2>/dev/null
