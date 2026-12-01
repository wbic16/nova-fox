#!/bin/bash
set -u
echo "=== JOB CONFIG ==="
sudo cat /var/lib/jenkins/jobs/nova-fox-e2e-demo27/config.xml 2>/dev/null | head -n 200
echo "=== triggers grep ==="
sudo grep -A3 -i 'trigger\|TimerTrigger\|spec\|authToken\|buildWrappers\|builders' /var/lib/jenkins/jobs/nova-fox-e2e-demo27/config.xml 2>/dev/null || true
echo "=== jenkins cli / url ==="
ls -l /var/lib/jenkins/jenkins-cli.jar /usr/share/java/jenkins-cli.jar 2>/dev/null || echo "no cli jar in those paths"
curl -s -o /tmp/jenkins-root.html -w "root_http:%{http_code}\n" http://100.88.154.1:8080/ || true
curl -s -o /dev/null -w "job_http:%{http_code}\n" http://100.88.154.1:8080/job/nova-fox-e2e-demo27/ || true
curl -s -o /dev/null -w "build_post_http:%{http_code}\n" -X POST http://100.88.154.1:8080/job/nova-fox-e2e-demo27/build || true
echo "=== queue after probe POST (should be unchanged if 403) ==="
sudo cat /var/lib/jenkins/queue.xml
echo "=== builds list after probe ==="
sudo ls -1 /var/lib/jenkins/jobs/nova-fox-e2e-demo27/builds/ | sort -n
echo "=== uptime recheck ==="
systemctl show jenkins -p MainPID -p ActiveEnterTimestamp
pgrep -af cdp_test3 || echo "no cdp"
