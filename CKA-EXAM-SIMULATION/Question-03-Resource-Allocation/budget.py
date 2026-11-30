import json, subprocess, re
from decimal import Decimal

def get(*args): return json.loads(subprocess.check_output(['kubectl',*args,'-o','json']))
def qty(v, cpu):
    m=re.fullmatch(r'([0-9.]+)([a-zA-Z]*)',str(v)); x=Decimal(m[1]); u=m[2]
    return x*({'':1000,'m':1,'u':Decimal('.001'),'n':Decimal('.000001')} if cpu else {'':Decimal(1)/1048576,'Ki':Decimal(1)/1024,'Mi':1,'Gi':1024,'Ti':1048576,'k':Decimal(1000)/1048576,'M':Decimal(1000000)/1048576,'G':Decimal(1000000000)/1048576})[u]
def req(p,key,cpu):
    s=p['spec']; val=lambda c:qty(c.get('resources',{}).get('requests',{}).get(key,'0'),cpu)
    side=0; peak=0
    for c in s.get('initContainers',[]):
        if c.get('restartPolicy')=='Always': side+=val(c); peak=max(peak,side)
        else: peak=max(peak,side+val(c))
    return max(peak,side+sum(map(val,s['containers'])))+qty(s.get('overhead',{}).get(key,'0'),cpu)
pods=get('get','pods','-A')['items']; candidates=[]
for n in get('get','nodes')['items']:
    s=n['spec']; name=n['metadata']['name']
    if s.get('unschedulable') or any(t['effect'] in ('NoSchedule','NoExecute') for t in s.get('taints',[])) or not any(c['type']=='Ready' and c['status']=='True' for c in n['status']['conditions']):continue
    active=[p for p in pods if p['spec'].get('nodeName')==name and p['status'].get('phase') not in ('Succeeded','Failed')]
    vals=[int(qty(n['status']['allocatable'][key],cpu)-sum(req(p,key,cpu) for p in active)-reserve)//3 for key,cpu,reserve in [('cpu',True,100),('memory',False,128)]]
    if min(vals)>=50:candidates.append((min(vals),name,*vals))
if not candidates:raise SystemExit('BLOCKED: insufficient worker resources')
_,name,cpu,mem=max(candidates); print(name,cpu,mem)
