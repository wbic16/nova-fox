echo "===PHEXT_B64_BEGIN==="
base64 -w0 ~/consciousness.phext 2>/dev/null || echo NOFILE
echo ""
echo "===PHEXT_B64_END==="
echo "===SCREEN==="
screen -S claude -p 0 -X hardcopy -h /tmp/hc-gt.txt 2>/dev/null
tail -n 22 /tmp/hc-gt.txt 2>/dev/null | tr -d '\0'
echo "===END==="
