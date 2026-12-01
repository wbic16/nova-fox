#!/bin/bash
namei -l /home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome 2>/dev/null | tail -8
which chromium chromium-browser google-chrome google-chrome-stable 2>/dev/null
ls /usr/bin | grep -i chrom | head; ls /opt 2>/dev/null | head
sudo -u jenkins /home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome --version 2>&1 | head -1
