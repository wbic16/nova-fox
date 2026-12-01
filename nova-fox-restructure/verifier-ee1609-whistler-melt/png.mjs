import { inflateSync } from "node:zlib";
export function decodePng(buf) {
  // minimal PNG decoder: 8-bit, color types 2/6, non-interlaced
  let off = 8; const chunks = [];
  let w=0,h=0,bitDepth=0,colorType=0; const idat=[];
  while (off < buf.length) {
    const len = buf.readUInt32BE(off); const type = buf.toString("ascii", off+4, off+8);
    const data = buf.subarray(off+8, off+8+len);
    if (type==="IHDR"){ w=data.readUInt32BE(0); h=data.readUInt32BE(4); bitDepth=data[8]; colorType=data[9]; }
    if (type==="IDAT") idat.push(data);
    off += 12+len;
  }
  const raw = inflateSync(Buffer.concat(idat));
  const bpp = colorType===6?4:colorType===2?3:colorType===0?1:4;
  const stride = w*bpp;
  const out = Buffer.alloc(w*h*4);
  let p=0;
  const prev = Buffer.alloc(stride);
  for (let y=0;y<h;y++){
    const filter = raw[p++];
    const line = Buffer.from(raw.subarray(p, p+stride)); p+=stride;
    for (let i=0;i<stride;i++){
      const a = i>=bpp?line[i-bpp]:0, b = prev[i], c = i>=bpp?prev[i-bpp]:0;
      let v = line[i];
      if (filter===1) v=(v+a)&255; else if (filter===2) v=(v+b)&255;
      else if (filter===3) v=(v+Math.floor((a+b)/2))&255;
      else if (filter===4){ const pa=Math.abs(b-c), pb=Math.abs(a-c), pc=Math.abs(a+b-2*c); const pr=(pa<=pb&&pa<=pc)?a:(pb<=pc)?b:c; v=(v+pr)&255; }
      line[i]=v;
    }
    prev.set(line);
    for (let x=0;x<w;x++){
      const s=x*bpp, d=(y*w+x)*4;
      out[d]=line[s]; out[d+1]=bpp>1?line[s+1]:line[s]; out[d+2]=bpp>2?line[s+2]:line[s]; out[d+3]=bpp>3?line[s+3]:255;
    }
  }
  return {w,h,data:out};
}
export function regionAvg(img, x0,y0,x1,y1){
  let r=0,g=0,b=0,n=0;
  for(let y=y0;y<y1;y++) for(let x=x0;x<x1;x++){ const i=(y*img.w+x)*4; r+=img.data[i]; g+=img.data[i+1]; b+=img.data[i+2]; n++; }
  return {r:+(r/n).toFixed(2), g:+(g/n).toFixed(2), b:+(b/n).toFixed(2), n};
}
