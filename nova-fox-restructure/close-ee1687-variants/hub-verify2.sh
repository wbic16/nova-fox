#!/bin/bash
set +e
cd ~/nf-repo || exit 1
STAMP=7a64ec35f50cedcd3a82d8d19df133babc748cfa
echo "extract layout:"
ls /tmp/close1687_demo158/ 2>&1 | head -40
# archive root contains builds/demo158; with --strip-components=1 the tree is demo158/ directly
TREE=/tmp/close1687_demo158/demo158
if [ ! -f "$TREE/regen-variants.py" ]; then
  rm -rf /tmp/close1687_demo158; mkdir -p /tmp/close1687_demo158
  git archive $STAMP builds/demo158 | tar -x -C /tmp/close1687_demo158 2>&1; echo "re_extract_exit:$?"
  TREE=/tmp/close1687_demo158/builds/demo158
fi
ls "$TREE" | head -40
echo "regen script present: $(test -f $TREE/regen-variants.py && echo YES || echo NO)"
echo "nf-variants archive present: $(ls ~/nf-variants/manifest.json 2>&1)"
cd "$TREE" && python3 regen-variants.py --verify-only 2>&1; echo "regen_verify_exit:$?"
