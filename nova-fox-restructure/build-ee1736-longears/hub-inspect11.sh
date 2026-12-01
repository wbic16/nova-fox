#!/bin/bash
set -u
D=~/nf-build-ee1736/builds/demo169
cd "$D"
grep -n "no breath and no charm motion" test3.mjs
sed -n "$(grep -n 'no breath and no charm motion' test3.mjs | cut -d: -f1),+4p" test3.mjs
node -e '
const fs=require("fs"); const g=fs.readFileSync("game3.js","utf8");
const a=g.indexOf("tall and narrow"), b=g.indexOf("if (kind === \"mesa\")");
console.log("a",a,"b",b,"len",b-a);
const pb=g.slice(a,b);
for (const t of ["longearsEars.fox","longearsEars.behind","NOT via mat()","longearsFaceMats","a vertical oval","the white 1928 face","the seam where ear meets head, worried smooth","LONGEARS_FACE_D","left lid hangs from the top; right lid stands on the bottom","longearsEyeLids.left"]) console.log(t, pb.includes(t));
console.log("first mesa-if occurrences:", [...g.matchAll(/if \(kind === "mesa"\)/g)].map(m=>m.index).slice(0,5));
console.log("tall occurrences:", [...g.matchAll(/tall and narrow/g)].map(m=>m.index));
'
