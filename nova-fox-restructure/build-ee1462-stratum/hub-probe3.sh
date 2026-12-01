#!/bin/bash
set +e
cd ~/nf-repo/builds/demo92 || exit 9
cat > ./probe3-tmp.mjs <<'EOF'
import { Subspace } from "./world.js";
function stage(snare,ticks){
  const s=new Subspace(); s.getScroll("delta",0,0); s.getScroll("delta",1,0); s.monsters.length=0;
  const m=s.spawnMonster("delta",30,10,"stratum"); m.aggro=false; m.engaged=false; m.hx=m.gx; m.hy=m.gy;
  if(snare) m.snareTicks=snare;
  for(let i=0;i<ticks;i++) s.tick({realmId:"delta",bx:21,bz:21});
  return [m.gx,m.px];
}
for(const t of [4,6,8,10]) console.log(t,"plain",stage(0,t),"snare",stage(999,t));
EOF
node ./probe3-tmp.mjs; rm -f ./probe3-tmp.mjs
