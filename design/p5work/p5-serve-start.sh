#!/bin/bash
sudo -n nohup python3 /home/wbic16/p5-serve.py > /home/wbic16/p5-serve.log 2>&1 &
sleep 2
curl -sk https://127.0.0.5/index.html -o /dev/null -w "stand-in HTTP %{http_code}, %{size_download} bytes\n"
cat /home/wbic16/p5-serve.log
