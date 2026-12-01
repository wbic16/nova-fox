#!/bin/bash
set -e
A=~/nf-env/areas/demo33
cp ~/demo33-edit-world.py $A/
# seed builds/demo33 from the integration tree (identical at seed)
rm -rf $A/builds/demo33
cp -r $A/engine/integration $A/builds/demo33
python3 $A/demo33-edit-world.py $A/engine/integration
python3 $A/demo33-edit-world.py $A/builds/demo33
cd $A/engine/integration && node --check world.js 2>/dev/null || node -e "import('./world.js').then(()=>console.log('world.js imports OK'))"
