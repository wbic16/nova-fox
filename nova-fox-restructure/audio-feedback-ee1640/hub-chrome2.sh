#!/bin/bash
ls ~/.cache/ms-playwright/ 2>/dev/null
ls ~/.cache/puppeteer/ 2>/dev/null
ls /usr/bin/ | grep -i -E 'chrom|firefox' 2>/dev/null
ls /snap/bin/ 2>/dev/null | grep -i chrom
ls ~/nf-repo/tools 2>/dev/null | head
find ~/.cache/ms-playwright -maxdepth 3 -name '*chrome*' -o -maxdepth 3 -name 'headless_shell' 2>/dev/null | head -5
node -e "try { console.log(require.resolve('puppeteer')) } catch (e) { console.log('no puppeteer in home') }" 2>/dev/null
ls /opt/ 2>/dev/null
