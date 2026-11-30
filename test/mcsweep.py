import mcgame, sys, collections
lvl=int(sys.argv[1]); n=int(sys.argv[2]); maxply=int(sys.argv[3])
ends=collections.Counter(); ev=collections.Counter(); ts=[]
for s in range(n):
    for side in (1,2):
        b,r,t,e=mcgame.play(side,lvl,100*lvl+s*2+side,maxply)
        ends[r]+=1; ev.update(e); ts+=t
print('level',lvl,'games',2*n,dict(ends),dict(ev),'avg %.2fs max %.2fs'%(sum(ts)/len(ts),max(ts)), flush=True)
