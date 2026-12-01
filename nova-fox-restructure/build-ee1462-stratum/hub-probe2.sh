#!/bin/bash
set +e
cd ~/nf-repo/builds/demo92 || exit 9
cat > ./probe2-tmp.mjs <<'EOF'
import { Subspace, FAMILIAR_RANGE_CELLS } from "./world.js";
console.log("FAMILIAR",FAMILIAR_RANGE_CELLS);
function stage(realm,kind,snare){
  const s=new Subspace(); s.getScroll(realm,0,0); s.getScroll(realm,1,0); s.monsters.length=0;
  const m=s.spawnMonster(realm,30,10,kind); m.aggro=false; m.engaged=false; m.hx=m.gx; m.hy=m.gy;
  if(snare) m.snareTicks=snare;
  for(let i=0;i<12;i++) s.tick({realmId:realm,bx:21,bz:21});
  return [m.gx,m.gy,m.px,m.py,m.engaged,m.mode];
}
console.log("trust stratum",stage("trust","stratum",0));
console.log("trust surface",stage("trust","surface",0));
console.log("delta undercut",stage("delta","undercut",0));
console.log("delta stratum",stage("delta","stratum",0));
console.log("trust stratum snare",stage("trust","stratum",999));
console.log("delta stratum snare",stage("delta","stratum",999));
EOF
node ./probe2-tmp.mjs; rm -f ./probe2-tmp.mjs
