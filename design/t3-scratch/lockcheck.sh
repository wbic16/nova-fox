D=~/nf-env/areas/t3lite/builds/demo57
grep -c "requestPointerLock" "$D/game3.js" || true
grep -n "requestPointerLock\|requestFullscreen" "$D/game3.js" | head -5
grep -n "window.top\|window.parent\|frameElement" "$D/game3.js" "$D/page3.html" | head -5
grep -n "localStorage" "$D/game3.js" | head -3
