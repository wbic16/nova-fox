#!/usr/bin/env python3
"""Extend awsbox ~/fox-phext-launch/install.sh to carry site/variants/
into the webroot (EE 1663 repair of the EE 1659 ship's named gap).

Anchored, counted replacements only — fails loudly if any anchor is
not found exactly once. Guarded + idempotent: staged builds without
variants/ install exactly as before; cp -a merges, never deletes.
"""
import sys

path = sys.argv[1]
src = open(path).read()

def sub(old, new):
    global src
    assert src.count(old) == 1, f"anchor not unique/found: {old[:60]!r} count={src.count(old)}"
    src = src.replace(old, new)

# 1. header comment: step 1 names variants/ among the staged payload
sub(
    "#   1. webroot /sites/web/fox.phext.io + the complete staged build\n"
    "#      ($LAUNCH/site/: index.html, nova-fox-full.html, assets/ tree —",
    "#   1. webroot /sites/web/fox.phext.io + the complete staged build\n"
    "#      ($LAUNCH/site/: index.html, nova-fox-full.html, assets/ tree,\n"
    "#      variants/ tree when staged (EE 1663) —",
)

# 2. the copy itself, right after the assets copy (before the chown,
#    so the recursive chown covers variants/ too)
sub(
    'sudo cp -a "$LAUNCH/site/assets/." "$WEBROOT/assets/"\n',
    'sudo cp -a "$LAUNCH/site/assets/." "$WEBROOT/assets/"\n'
    "# EE 1663: historic variants ride along — the start screen's\n"
    "# \"Earlier Nova Foxes\" doorway points at variants/<ee>/ in the\n"
    "# webroot; without this copy those routes 404 after install.\n"
    "# Guarded: staged builds older than EE 1659 have no variants/\n"
    "# and install exactly as before. cp -a merges into the existing\n"
    "# tree (other webroot content preserved); re-running install\n"
    "# once the bytes match changes nothing (idempotent).\n"
    'if [ -d "$LAUNCH/site/variants" ]; then\n'
    '  sudo mkdir -p "$WEBROOT/variants"\n'
    '  sudo cp -a "$LAUNCH/site/variants/." "$WEBROOT/variants/"\n'
    "fi\n",
)

# 3. same perms discipline as assets (dirs 775, files 664)
sub(
    'sudo find "$WEBROOT/assets" -type d -exec chmod 775 {} +\n'
    'sudo find "$WEBROOT/assets" -type f -exec chmod 664 {} +\n',
    'sudo find "$WEBROOT/assets" -type d -exec chmod 775 {} +\n'
    'sudo find "$WEBROOT/assets" -type f -exec chmod 664 {} +\n'
    'if [ -d "$WEBROOT/variants" ]; then\n'
    '  sudo find "$WEBROOT/variants" -type d -exec chmod 775 {} +\n'
    '  sudo find "$WEBROOT/variants" -type f -exec chmod 664 {} +\n'
    "fi\n",
)

# 4. report line beside the assets report line
sub(
    'say "assets installed under $WEBROOT/assets/ ($(sudo find "$WEBROOT/assets" -type f | wc -l) files)"\n',
    'say "assets installed under $WEBROOT/assets/ ($(sudo find "$WEBROOT/assets" -type f | wc -l) files)"\n'
    '[ -d "$WEBROOT/variants" ] && say "historic variants installed under $WEBROOT/variants/ ($(sudo find "$WEBROOT/variants" -type f | wc -l) files in $(ls "$WEBROOT/variants" | wc -l) releases)"\n',
)

# 5. smoke check: the first installed variant release must answer,
#    in the same die-on-failure pattern as the F-GAME-73 wiki checks
sub(
    "# F-GAME-73 (EE 1531): the wiki must survive every game install",
    "# EE 1663: a staged variants/ tree must answer after install —\n"
    "# check the first release in the installed tree by name.\n"
    'if [ -d "$WEBROOT/variants" ]; then\n'
    '  VEE=$(ls "$WEBROOT/variants" | sort -n | head -1)\n'
    '  varcode=$(curl -s -o /dev/null -w \'%{http_code}\' --max-time 10 "https://$SITE/variants/$VEE/")\n'
    '  echo "  https://$SITE/variants/$VEE/ -> $varcode (want 200)"\n'
    '  [ "$varcode" = 200 ] || die "smoke: variant failed — https://$SITE/variants/$VEE/ returned HTTP $varcode (the Earlier Nova Foxes doorway lands there)"\n'
    "fi\n"
    "# F-GAME-73 (EE 1531): the wiki must survive every game install",
)

open(path, "w").write(src)
print("patched ok")
