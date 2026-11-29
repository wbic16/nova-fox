set -e
python3 /tmp/t3-patch-loader.py
cd ~/nf-env/areas/t3lite/builds/demo57 && python3 build3.py --lite
~/nf-env/bin/nf-unit.sh t3lite builds/demo57 2>&1 | tail -3
