import ctypes
libc=ctypes.CDLL('libc.so.6')
def deal(seed):
    libc.srand(seed)
    deck=[(i//13)*16+i%13 for i in range(52)]
    for i in range(51,0,-1):
        j=(libc.rand()&0x7fffffff)%(i+1)
        deck[i],deck[j]=deck[j],deck[i]
    piles=[[] for _ in range(13)]
    j=0
    for t in range(7):
        for i in range(t+1):
            piles[6+t].append(deck[j]); j+=1
    piles[0]=deck[j:]
    return piles
red=lambda c:(c>>4) in (1,2)
def find(limit=200):
    for seed in range(1,limit):
        p=deal(seed)
        tops=[(6+t,p[6+t][-1]) for t in range(7)]
        for a,ca in tops:
            for b,cb in tops:
                if a!=b and red(ca)!=red(cb) and (ca&15)+1==(cb&15):
                    return seed,a,ca,b,cb
