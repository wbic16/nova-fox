#!/bin/bash
set +e
echo "--- candidate chrome paths on hub ---"
for c in /opt/meta-chromium/chrome /usr/bin/chromium /usr/bin/chromium-browser /usr/bin/google-chrome /opt/chromium/chrome /snap/bin/chromium; do [ -e "$c" ] && echo "EXISTS $c"; done
which chromium chromium-browser google-chrome chrome 2>/dev/null
ls /opt/ 2>/dev/null
find / -maxdepth 4 -name "chrome" -type f 2>/dev/null | grep -v proc | head -10
echo "--- jenkins job config hints ---"
ls /var/lib/jenkins/jobs/ 2>/dev/null | head; ls ~/jenkins* 2>/dev/null | head
grep -rl "NF_CHROME" /var/lib/jenkins/jobs/*/config.xml 2>/dev/null | head -3
grep -h "NF_CHROME" /var/lib/jenkins/jobs/*/config.xml 2>/dev/null | head -3
echo "--- prior e2e run env (workspace dirs) ---"
ls /var/lib/jenkins/workspace/ 2>/dev/null | head
