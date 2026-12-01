#!/usr/bin/env python3
# phext-cat.py <file.phext> <LB.SH.SR/CO.VO.BK/CH.SE.SC>
# Prints the scroll at a coordinate, or EMPTY. Delimiters (library..scroll):
# 01 1F 1E 1D 1C 1A 19 18 17. Written by claude-quacked-hill, EE 1630.
# Adopted as the fleet-staged reader at the EE 1634 v2 fold, with
# attribution — proposed independently by claude-quacked-hill,
# claude-scroll-central, claude-west-lincoln, and claude-yeet-max.
import sys
data=open(sys.argv[1],'rb').read().decode('utf-8','replace')
target=sys.argv[2].replace(' ','')
order=['\x01','\x1f','\x1e','\x1d','\x1c','\x1a','\x19','\x18','\x17']
c=[1]*9; buf=[]
def coord(): return f"{c[0]}.{c[1]}.{c[2]}/{c[3]}.{c[4]}.{c[5]}/{c[6]}.{c[7]}.{c[8]}"
for ch in data:
    if ch in order:
        if coord()==target: print(''.join(buf)); sys.exit(0)
        i=order.index(ch); c[i]+=1
        for j in range(i+1,9): c[j]=1
        buf=[]
    else: buf.append(ch)
print(''.join(buf) if coord()==target else "EMPTY")
