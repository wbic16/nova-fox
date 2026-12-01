#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "===PER-COMMIT SHORTSTAT==="
echo "-- 8b14131..2783839 (probe commit) --"
git diff --shortstat 8b141318e70ed36cd82b3763e3b708e862e7df91..278383929f4fef6212b76ccd2705651708d53009
echo "non_demo93_files_in_probe=$(git diff --name-only 8b141318e70ed36cd82b3763e3b708e862e7df91..278383929f4fef6212b76ccd2705651708d53009 | grep -v '^builds/demo93/' | wc -l)"
echo "demo93_files_in_probe=$(git diff --name-only 8b141318e70ed36cd82b3763e3b708e862e7df91..278383929f4fef6212b76ccd2705651708d53009 | grep -c '^builds/demo93/')"
echo "probe_status_summary:"; git diff --name-status 8b141318e70ed36cd82b3763e3b708e862e7df91..278383929f4fef6212b76ccd2705651708d53009 | cut -f1 | sort | uniq -c
echo "cdp_in_probe:"; git diff --name-status 8b141318e70ed36cd82b3763e3b708e862e7df91..278383929f4fef6212b76ccd2705651708d53009 -- builds/demo93/cdp_test3.mjs
echo "-- 2783839..039e1b9 (fix commit) --"
git diff --shortstat 278383929f4fef6212b76ccd2705651708d53009..039e1b995a7ad11b436679f67ffdaca5c56eaaf1
git diff --name-status 278383929f4fef6212b76ccd2705651708d53009..039e1b995a7ad11b436679f67ffdaca5c56eaaf1
echo "-- combined 8b14131..039e1b9 --"
git diff --shortstat 8b141318e70ed36cd82b3763e3b708e862e7df91..039e1b995a7ad11b436679f67ffdaca5c56eaaf1
echo "combined_total_files=$(git diff --name-only 8b141318e70ed36cd82b3763e3b708e862e7df91..039e1b995a7ad11b436679f67ffdaca5c56eaaf1 | wc -l)"
echo "combined_non_demo93_files=$(git diff --name-only 8b141318e70ed36cd82b3763e3b708e862e7df91..039e1b995a7ad11b436679f67ffdaca5c56eaaf1 | grep -v '^builds/demo93/' | wc -l)"
echo "combined_cdp_status:"; git diff --name-status 8b141318e70ed36cd82b3763e3b708e862e7df91..039e1b995a7ad11b436679f67ffdaca5c56eaaf1 -- builds/demo93/cdp_test3.mjs
echo "===DONE==="
