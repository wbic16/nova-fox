set +e
echo "now_cst=$(TZ='America/Chicago' date '+%Y-%m-%d %H:%M:%S %Z')"
JDIR=/var/lib/jenkins/jobs/nova-fox-e2e
echo "nextBuildNumber=$(cat $JDIR/nextBuildNumber)"
ls $JDIR/builds | sort -n | tail -5
for n in 38 39; do if [ -d $JDIR/builds/$n ]; then echo "BUILD$n EXISTS"; grep -o '<result>[^<]*</result>' $JDIR/builds/$n/build.xml|head -1; grep -o '<duration>[^<]*</duration>' $JDIR/builds/$n/build.xml|head -1; ls $JDIR/builds/$n/; grep -iE 'passed|Finished:' $JDIR/builds/$n/log | tail -5; else echo "BUILD$n ABSENT"; fi; done
echo "--- FAIL lines in /tmp/nf-e2e-38/e2e.log ---"
grep '^FAIL' /tmp/nf-e2e-38/e2e.log
echo "fail_count=$(grep -c '^FAIL' /tmp/nf-e2e-38/e2e.log) ok_count=$(grep -c '^  ok' /tmp/nf-e2e-38/e2e.log)"
tail -3 /tmp/nf-e2e-38/e2e.log
echo "--- r6 files ---"; ls -l --time-style=full-iso /tmp/r6-*.txt /tmp/r6-*.log 2>&1; head -40 /tmp/r6-jenkins38.log 2>&1; echo "---r6-postbuild head---"; head -40 /tmp/r6-postbuild.txt 2>&1
cat /proc/loadavg
