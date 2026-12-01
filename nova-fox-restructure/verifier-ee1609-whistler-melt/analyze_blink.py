import json, sys
from PIL import Image
import numpy as np
base='/home/hatch/workspace/nova-fox-restructure/verifier-ee1609-whistler-melt/'
d=json.load(open(base+'verify3-output.json'))
w=d['whistler']; off=1796011309286.8
samples=w['samples']
def nearest_sample(wall):
    return min(samples, key=lambda s: abs(s['wall']-wall))
rows=[]
for f in w['frames']:
    perf=f['wall']-off
    s=nearest_sample(f['wall'])
    im=np.asarray(Image.open(base+'frames3/'+f['file']).convert('RGB')).astype(int)
    # world-centre region (exclude HUD panels: x 270-560, y 150-400)
    reg=im[150:400, 270:560]
    mx=reg.max(axis=2); mn=reg.min(axis=2)
    white=(mn>170)&(mx-mn<45)
    # clusters
    from collections import deque
    seen=np.zeros_like(white); cl=[]
    H,W=white.shape
    for y in range(H):
        for x in np.nonzero(white[y]&~seen[y])[0]:
            q=deque([(y,int(x))]); seen[y,x]=True; pts=[]
            while q:
                cy,cx=q.popleft(); pts.append((cx,cy))
                for dy,dx in ((1,0),(-1,0),(0,1),(0,-1)):
                    ny,nx=cy+dy,cx+dx
                    if 0<=ny<H and 0<=nx<W and white[ny,nx] and not seen[ny,nx]:
                        seen[ny,nx]=True; q.append((ny,nx))
            xs=[p[0] for p in pts]; ys=[p[1] for p in pts]
            cl.append((len(pts), sum(xs)/len(xs)+270, sum(ys)/len(ys)+150, max(xs)-min(xs)+1, max(ys)-min(ys)+1))
    cl.sort(reverse=True)
    rows.append({'file':f['file'],'perf':round(perf),'phase3600':round(perf%3600),'seg':s['seg'],'dist':s.get('dist'),'eng':s.get('engaged'),'op':s.get('opacity'),'clusters':cl[:4]})
    print(rows[-1]['file'], 'perf',rows[-1]['perf'],'ph',rows[-1]['phase3600'], s['seg'], 'd',s.get('dist'),'eng',s.get('engaged'),'op',s.get('opacity'),
          ' | '.join(f"a{a}@({cx:.0f},{cy:.0f}){wd}x{hh}" for a,cx,cy,wd,hh in cl[:4]))
json.dump(rows, open(base+'frames3-analysis.json','w'), indent=1)
