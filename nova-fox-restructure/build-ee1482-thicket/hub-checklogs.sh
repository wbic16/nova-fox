#!/bin/bash
cd ~/nf-repo || exit 9
ls builds/demo93/unit.log builds/demo93/build-lite.log builds/demo92/unit.log 2>&1
git ls-files builds/demo93 | grep -E "unit.log|build-lite" ; echo "demo93_logged=$?"
git ls-files builds/demo94 | grep -E "unit.log|build-lite"
