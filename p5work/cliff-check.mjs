import { heightAt } from "./engine/integration/world.js";
// min step up across the barrow ring (nova): inside vs outside columns
let min = 99, arg = null;
for (let z = 22; z <= 49; z++) for (let x = 36; x <= 67; x++) {
  const inside = x >= 38 && x <= 65 && z >= 24 && z <= 47;
  if (!inside) continue;
  for (const [dx, dz] of [[1,0],[-1,0],[0,1],[0,-1]]) {
    const ox = x + dx, oz = z + dz;
    const oIn = ox >= 38 && ox <= 65 && oz >= 24 && oz <= 47;
    if (oIn) continue;
    const step = heightAt("nova", x, z) - heightAt("nova", ox, oz);
    if (step < min) { min = step; arg = [x, z, ox, oz]; }
  }
}
console.log("min ring step-up:", min, "at", arg);
console.log("shaft mouth h:", heightAt("nova", 45, 31), "arrival h:", heightAt("nova", 8, 8));
