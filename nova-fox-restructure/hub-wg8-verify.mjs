import { terrainAmpDelta, terrainCellDelta, terrainFingerprint, deltaH, heightAt, baseHeightAt, boulderClusterGate, groveCell } from "./world.js";
const worked = { nova:[0,null], ashfall:[0,null], trust:[0,null], elven:[0,null], "ni-knight":[1,null], logos:[2,null], orchid:[0,22], halycon:[1,null], delta:[2,null], willow:[2,null], plain:[2,26] };
for (const [id,[amp,cell]] of Object.entries(worked)) {
  const a=terrainAmpDelta(id), c=terrainCellDelta(id);
  console.log(id, "ampDelta", a, a===amp?"OK":"MISMATCH", "cellDelta", c, (cell===null||c===cell)?"OK":"MISMATCH", "boulderGate", boulderClusterGate(id).toFixed(2), "groveCell", groveCell(id));
}
for (const id of ["nova","ashfall","logos","plain"]) console.log("fingerprint", id, JSON.stringify(terrainFingerprint(id)));
let maxd=0; for(let x=300;x<400;x++)for(let z=300;z<400;z++) maxd=Math.max(maxd,Math.abs(deltaH("logos",x,z)));
console.log("logos max|deltaH| sample", maxd);
console.log("nova deltaH at 100,100 =", deltaH("nova",100,100), "; logos heightAt-base at 350,350 =", heightAt("logos",350,350)-baseHeightAt("logos",350,350));
