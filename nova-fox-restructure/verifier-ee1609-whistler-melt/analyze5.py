import json
from PIL import Image
import numpy as np
from collections import deque
base='/home/hatch/workspace/nova-fox-restructure/verifier-ee1609-whistler-melt/'
d=json.load(open(base+'verify5-output.json'))
off=d['clock']['wall']-d['clock']['perf']
frames=d['whistler']['frames']
samples=d['whistler']['samples']

def clusters(mask):
    H,W=mask.shape; seen=np.zeros_like(mask); out=[]
    for y in range(H):
        for x in np.nonzero(mask[y]&~seen[y])[0]:
            q=deque([(y,int(x))]); seen[y,x]=True; pts=[]
            while q:
                cy,cx=q.popleft(); pts.append((cx,cy))
                for dy,dx in ((1,0),(-1,0),(0,1),(0,-1)):
                    ny,nx=cy+dy,cx+dx
                    if 0<=ny<H and 0<=nx<W and mask[ny,nx] and not seen[ny,nx]:
                        seen[ny,nx]=True; q.append((ny,nx))
            xs=[p[0] for p in pts]; ys=[p[1] for p in pts]
            out.append((len(pts), sum(xs)/len(xs), sum(ys)/len(ys), max(xs)-min(xs)+1, max(ys)-min(ys)+1))
    return sorted(out, reverse=True)

def region_avg(a, x0,y0,x1,y1):
    r=a[y0:y1, x0:x1].reshape(-1,3).mean(axis=0)
    return r, float(r.mean())

print("=== WARM RAMP (frames 0..42) ===")
tele=d['warm']['teleportPerf']; cool_wall=d['warm']['coolTeleportWall']; cool_perf=cool_wall-off
for f in frames[:43]:
    perf=f['ts']*1000-off
    a=np.asarray(Image.open(base+'frames5/'+f['file']).convert('RGB')).astype(int)
    _,g1=region_avg(a,20,150,200,320)     # left ground
    _,g2=region_avg(a,250,330,420,430)    # centre-bottom ground (through key bar, dimmed)
    _,sky=region_avg(a,600,15,780,55)     # sky control
    seg='warm' if perf<cool_perf else 'cool'
    print(f"{f['file']} perf {perf:.0f} dt {(perf-tele):+.0f} {seg} G1 {g1:.2f} G2 {g2:.2f} sky {sky:.2f}")

print("=== BLINK / GRIN (frames >=43) ===")
def nearest(perf):
    return min(samples, key=lambda s: abs(s['perf']-perf))
rows=[]
for f in frames[43:]:
    perf=f['ts']*1000-off
    s=nearest(perf)
    a=np.asarray(Image.open(base+'frames5/'+f['file']).convert('RGB')).astype(int)
    mx=a.max(axis=2); mn=a.min(axis=2)
    grey=(mn>95)&(mx-mn<40)
    band=np.zeros_like(grey); band[190:345, 330:485]=True
    cl=[c for c in clusters(grey&band) if c[0]>=10 and c[4]>=6 and c[3]<=40]
    eyes=sorted(cl, key=lambda c:-c[0])[:3]
    L=R=None; teeth=None
    if len(eyes)>=2:
        e=sorted(eyes[:2], key=lambda c:c[1])
        L,R=e[0],e[1]
    # teeth: wider cluster below eye line
    if L and R:
        ey=(L[2]+R[2])/2
        cand=[c for c in clusters(grey&band) if c[0]>=8 and c[3]>=16 and ey+12<c[2]<ey+55]
        if cand: teeth=cand[0]
    rows.append({'file':f['file'],'perf':round(perf),'ph':round(perf%3600),'eng':s['engaged'],'intro':s['intro'],
                 'L':L[0] if L else None,'R':R[0] if R else None,'teeth':teeth[0] if teeth else None})
    print(rows[-1])
json.dump(rows, open(base+'frames5-analysis.json','w'), indent=1)
# phase-bin medians for frames with both eyes found and no intro card
import statistics as st
good=[r for r in rows if r['L'] and r['R'] and not r['intro']]
print("frames with both eyes:", len(good), "of", len(rows))
for b0 in range(0,3600,600):
    bin_=[r for r in good if b0<=r['ph']<b0+600]
    if bin_:
        print(f"phase {b0}-{b0+600}: n={len(bin_)} Lmed={st.median([r['L'] for r in bin_])} Rmed={st.median([r['R'] for r in bin_])}")
for name, lo, hi in [('left-window',0,140),('right-window',220,360),('open-360-1800',360,1800),('open-1800-3600',1800,3600)]:
    bin_=[r for r in good if lo<=r['ph']<hi]
    if bin_: print(name, "n=",len(bin_), [(r['file'],r['ph'],r['L'],r['R']) for r in bin_])
eng=[r for r in rows if r['eng']]; pre=[r for r in rows if not r['eng']]
print("teeth present: engaged frames", sum(1 for r in eng if r['teeth']), "/", len(eng), " pre-engagement", sum(1 for r in pre if r['teeth']), "/", len(pre))
