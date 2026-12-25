import json,subprocess
X,C,N,B=json.load(open('.github/probe/data.json'))
for lang in ('en','ru','ja'):
    o=subprocess.run(['/tmp/ctp','-AppleLanguages',f'({lang})'],input='\x01'.join(X).encode(),capture_output=True,check=True).stdout.decode().split('\n')
    M=[dict(q.split(':') for q in l.split(',') if q) for l in o[:len(X)]]
    def bad(R): return [i for i,(m,r) in enumerate(zip(M,R)) if any(k in r and str(r[k])!=v and int(v)>=3 for k,v in m.items())]
    c,n,b=bad(C),bad(N),bad(B)
    print(lang,'texts',len(X),'other than macOS 27.2',len(c),'after differs',len(n),'before differs',len(b))
    for i in [i for i in n if i in set(c)][:25]: print('   ',ascii(X[i]),{k:(v,N[i].get(k)) for k,v in M[i].items() if str(N[i].get(k))!=v})
