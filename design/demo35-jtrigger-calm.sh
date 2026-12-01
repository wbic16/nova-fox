#!/bin/bash
# Wait for a load lull (1-min avg < 10 on 16 cores), then trigger the job.
JOB=${1:?job name}
for i in $(seq 1 33); do
  L=$(awk '{print $1}' /proc/loadavg)
  echo "load1=$L (check $i)"
  OK=$(awk -v l="$L" 'BEGIN{print (l < 10.0) ? 1 : 0}')
  if [ "$OK" = "1" ]; then
    /home/wbic16/demo35-jtrigger.sh "$JOB"
    exit 0
  fi
  sleep 45
done
echo "no lull in ~25 min; not triggering"
exit 1
