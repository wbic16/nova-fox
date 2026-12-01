#!/bin/bash
set -u
D=~/nf-build-ee1736/builds/demo169
cd "$D"
node -e '
const fs=require("fs"); const g=fs.readFileSync("game3.js","utf8");
const a=g.indexOf("tall and narrow");
const pb=g.slice(a, g.indexOf("if (kind === \"mesa\")", a));
const syncLE=g.slice(g.indexOf("function syncLongEars"), g.indexOf("function syncMonsterMeshes"));
for (const [name,txt] of [["pb",pb],["syncLE",syncLE]]) {
  for (const t of ["whistl","Whistl","grin","limp","stitch","hitch","hum","captain","honeybear"]) {
    const i=txt.indexOf(t); if (i>=0) console.log(name, t, JSON.stringify(txt.slice(Math.max(0,i-60), i+40)));
  }
}
console.log("pb len", pb.length, "syncLE len", syncLE.length);
'
