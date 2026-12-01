#!/bin/bash
cd ~/nf-repo
git show 341ed59537f0b131556f312548b47e42ff12cdde:builds/demo166/game3.js | sed -n '8610,8650p'
