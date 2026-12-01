#!/bin/bash
ssh -o BatchMode=yes wbic16@100.78.221.38 'grep -rl "game-login" /sites /opt /home/wbic16 --include="*.py" --include="*.js" --include="*.mjs" --include="*.ts" 2>/dev/null | grep -v node_modules | head -10'
