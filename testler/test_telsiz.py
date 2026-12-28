"""Betigi oyunsuz, sahte bir VISE ile dener: python testler/test_telsiz.py  (gerekli: pip install lupa)"""
import re,random,collections,json,sys,math,os
from lupa.luajit21 import LuaRuntime
KOK=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','scripts','')
METIN=json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'metinler.json'),encoding='utf-8')); SRC=open(KOK+'Joune_Telsiz.luau',encoding='utf-8').read()
MOCK='''LOG={} KEY=false ST={} SES={} vise={log=function(s) LOG[#LOG+1]=s end,storage={get=function(k) return ST[k] end,set=function(k,v) ST[k]=v end},
audio={play_at=function(f) if NOFILE then return nil end local id=#SES+1 SES[id]={f=f,t=NOW} return id end,playing=function(i) return not SES[i].s and NOW-SES[i].t<3 end,stop=function(i) SES[i].s=true end},
input={just_pressed=function() local r=KEY KEY=false return r end},perf={now_ms=function() return NOW*1000 end},native={available=function() return true end,handle_valid=function(h) return h~=nil and h~=0 end,call=function(...) return PC(...) end},
ui={on_hud=function(f) HUD=f end,draw_rect=function() end,draw_text=function(x,y,t) TXT=t end},on_tick=function(f) TICK=f end,on_unload=function(f) UN=f end}
function require(n) if NOLIB then error("yok") end return {get_all_vehicles=function() return VEH end} end'''
MOCK=MOCK.replace('NOW-SES[i].t<3','NOW-SES[i].t<2.6').replace('get_all_vehicles=function() return VEH end','get_all_vehicles=function() return VEH end,get_all_peds=function() return PEDS() end').replace('vise={log=','vise={joaat=function(s) return s end,log=')
ROL=dict(gamze='merkez',guzin='merkez',berke='ekip',emirhan='ekip',hasim='heli')
def metin(a):
    s,k=a.split('/'); return METIN[s].get(k,'?')
def run(olay,sure,seed=1,**o):
    l=LuaRuntime(unpack_returned_tuples=True); g=l.globals(); g.NOW=0.0; l.execute(MOCK); g.NOFILE=o.get('dosyasiz'); g.NOLIB=o.get('libsiz'); l.execute(f'math.randomseed({seed}) VEH={{11,13,12,14}}')
    # polis: [uzaklik,...] yasayan polisler; parac: polis arabasinin uzakligi; olen: olen polis sayisi
    D=dict(sev=0,kac=0,arac='car',heli=False,hava=True,hpolis=True,olu=False,yak=False,vx=20,vy=0,ates=False,can=1000,yol=True,su=False,saat=12,polis=[],parac=None,olen=0,ic=0,silah='group_pistol',sivil=6,uzakyol=None,yuz=False,dal=False)
    Q=[0.0,0.0]; st=collections.Counter(); T={'car':1,'car2':1,'bike':2,'boat':3,'heli':4}; rnd=random.Random(seed); D['bozuk']=o.get('kopsuz')
    g.PEDS=lambda: l.table_from([7]+list(range(100,100+len(D['polis'])+D['olen']))+list(range(300,300+D['sivil'])))
    def call(n,sig,*a):
        n=n.split('::')[1]; st[n]+=1
        if n=='PLAYER_PED_ID': return 7
        if n=='GET_PLAYER_WANTED_LEVEL': return D['sev']
        if n=='_GET_EVASION_STATE_FOR_PED': return D['kac']
        if n=='IS_ENTITY_DEAD': return D['olu']
        if n=='IS_PLAYER_BEING_ARRESTED': return D['yak']
        if n=='IS_PED_IN_ANY_VEHICLE': return D['arac'] is not None
        if n=='GET_VEHICLE_PED_IS_USING': return 13 if D['arac']=='car2' else 11
        if n=='GET_ENTITY_MODEL': return 4 if a[0]==12 else 1 if a[0] in(13,14) else T[D['arac'] or 'car']
        if n.startswith('IS_THIS') or n.startswith('_IS_THIS'): return {'IS_THIS_MODEL_A_BIKE':2,'IS_THIS_MODEL_A_BOAT':3,'IS_THIS_MODEL_A_HELI':4}.get(n)==a[0]
        if n=='_IS_PED_A_COP':
            if D['bozuk']: raise Exception('imza')
            return 100<=a[0]<300
        if n=='IS_PED_DEAD_OR_DYING': i=a[0]-100; return i<D['olen']
        if n=='GET_ENTITY_COORDS':
            h=a[0]
            if h==7: return (Q[0],Q[1],0.0)
            if h==12: return (Q[0]+50,Q[1],40.0 if D['heli'] else 0.0)
            if h==14: return (Q[0]+(D['parac'] or 5000),Q[1],0.0)
            if 100<=h<300: i=h-100-D['olen']; return (Q[0],Q[1]+(D['polis'][i] if i>=0 else 30),0.0)
            return (Q[0]+400,Q[1],0.0)
        if n=='GET_ENTITY_SPEED': return math.hypot(D['vx'],D['vy'])
        if n=='IS_PED_SHOOTING': return D['ates'] and rnd.random()<.3
        if n=='_IS_CURRENT_PED_WEAPON_IN_GROUP': return a[1]==D['silah']
        if n=='GET_ENTITY_HEALTH': return D['can']
        if n=='IS_ENTITY_IN_WATER': return D['su']
        if n=='IS_POINT_ON_ROAD': # yol=False: durdugumuz yer yol degil; uzakyol: en yakin yolun uzakligi (None: yol yok)
            if D['yol']: return True
            return D['uzakyol'] is not None and math.hypot(a[0]-Q[0],a[1]-Q[1])>=D['uzakyol']
        if n=='IS_PED_SWIMMING': return D['yuz']
        if n=='IS_PED_SWIMMING_UNDER_WATER': return D['dal']
        if n=='GET_INTERIOR_FROM_ENTITY': return D['ic']
        if n=='GET_CLOCK_HOURS': return D['saat']
        if n=='IS_ENTITY_IN_AIR': return D['hava']
        if n=='_IS_LAW_ENFORCEMENT_VEHICLE': return a[0]==14 or (a[0]==12 and D['hpolis'])
        if n=='IS_VEHICLE_SEAT_FREE': return a[0]==14 and D['parac'] is None
        if n=='CANCEL_ALL_POLICE_REPORTS': return None
        raise Exception('bilinmeyen '+n)
    g.PC=call; l.execute(SRC); ev=[]; s=0; t=0; olay=sorted(olay,key=lambda x:x[0]); DUR=[]
    while t<sure:
        t+=1/30; g.NOW=t
        while olay and olay[0][0]<=t:
            d=olay.pop(0)[1]
            if d.get('tus'): g.KEY=True
            D.update({a:b for a,b in d.items() if a!='tus'})
        Q[0]+=D['vx']/30; Q[1]+=D['vy']/30; g.TICK(1/30); g.HUD()
        while s<len(g.SES): s+=1; ev.append((round(t,1),re.sub(r'^Joune_Telsiz/|\.\w+$','',g.SES[s].f))); DUR.append(dict(D))
    log=list(g.LOG.values()); g.UN(); return ev,log,st,DUR
H=0
def chk(ad,k):
    global H
    if not k: H+=1; print('   HATA:',ad)
def yaz(ad,r): print(f'\n## {ad}\n'+'\n'.join(f'  {t:5.0f}s {a.split("/")[0]:8s}{metin(a)}' for t,a in r[0]))
D_=lambda e,*d:[t for t,a in e if any(re.match(rf'\w+/{x}-\d+$',a) for x in d)]
SAKLAN=re.compile('saklandığı yer|[Gg]izlen|saklanı|ortaya çıktı|Çık oradan|meğer'); KAYIP=re.compile('kaybett|gözden kayb|Göz teması yok|[Kk]içi|izini|Temas kesildi|elimizden kaçtı|atlattı|Takip koptu')
AGIR=re.compile('[Aa]ğır silah(ı|ı var| var| doğ)|[Pp]atlay|araç imha'); TEMAS=re.compile('polise karşı|mukavemet|teslim olmuyor|uyarılara uymuyor|durmaya niyeti|polise zarar')
def senaryolar():
    A=dict(sev=2,kac=0,arac=None,vx=3,vy=0)
    return {'1 polis yokken basla':([(12,A),(22,dict(kac=3)),(95,dict(sev=0))],110,TEMAS),'2 polis varmadan':([(12,A),(16,dict(kac=2)),(20,dict(kac=3)),(100,dict(sev=0))],110,KAYIP),
     '3 tabanca':([(12,dict(A,vx=0,sev=3)),(14,dict(kac=1,polis=[20,25,30],parac=25)),(16,dict(ates=True)),(160,dict(ates=False))],170,AGIR),
     '4 ortada kosma':([(12,A),(20,dict(kac=3)),(60,dict(kac=1,polis=[30,40],parac=35)),(80,dict(kac=3,polis=[60],vx=5)),(120,dict(kac=1,polis=[20]))],150,SAKLAN)}
def YENI():
    B=dict(sev=2,kac=1,parac=40,polis=[60])
    return {'5 tas otopark':([(12,B),(25,dict(yol=False,uzakyol=35,vx=12))],140,re.compile('arazi|toprak|[Aa]sfalt')),'6 sig su':([(12,dict(B,arac=None,vx=1)),(20,dict(su=True)),(60,dict(yuz=True)),(75,dict(yuz=False))],110,re.compile('[Dd]algıç|bot yön|[Dd]aldı|altında, nefes')),
     '7 ayni araca binme':([(12,B),(40,dict(arac=None,vx=1)),(50,dict(arac='car',vx=20)),(80,dict(arac=None,vx=1)),(92,dict(arac='car',vx=20))],120,re.compile('araç değiştir|Yeni bir araca|artık farklı|ikinci bir araç|Araç değişikliği|Önceki araç|Bir araç daha'))}
if __name__=='__main__':
    for ad,(o,sr,d) in senaryolar().items():
        k=[(sd,round(t),metin(a)) for sd in range(60) for t,a in run(o,sr,sd)[0] if d.search(metin(a))]; print(ad,'hatali anons',len(k),k[:3]); chk(ad,not k)
    yaz('polis bekleme: tabanca, sonra polis gelir',run([(12,dict(sev=1,arac=None,vx=0,vy=0,ates=True)),(18,dict(sev=2,kac=3,ates=False)),(55,dict(polis=[60],parac=50)),(66,dict(kac=1,polis=[25,30,28],parac=20)),(72,dict(ates=True)),(90,dict(olen=1,polis=[30,28])),(130,dict(ates=False)),(150,dict(vx=5))],175,3))
    r=run([(12,dict(sev=2,arac='car',kac=0)),(20,dict(kac=1,parac=60)),(60,dict(vx=45)),(85,dict(vx=5)),(110,dict(kac=3,parac=None)),(135,dict(arac=None,vx=0,ic=55)),(170,dict(kac=1,polis=[15],parac=20)),(200,dict(yak=True)),(206,dict(sev=0,yak=False))],225,5); yaz('araba, hiz, kaza, kayip, binada saklanma, yakalanma',r); e=r[0]
    chk('ilktemas',D_(e,'ilktemas')); chk('hizli',D_(e,'hizli','hiz150')); chk('kaza',[t for t in D_(e,'kaza') if 85<t<92]); chk('kayip',[t for t in D_(e,'kayip','kayiparac') if 113<t<122]); chk('saklanma soylendi',D_(e,'bulundusaklan')); chk('yakalandi',D_(e,'yakalandi'))
    for sd in range(20):
        r=run([(12,dict(sev=3,kac=1,arac=None,vx=0,vy=0,heli=True,polis=[20,30,35],parac=25)),(20,dict(ates=True)),(120,dict(ates=False)),(200,dict(sev=0))],215,sd); e=r[0]
        chk(f'{sd} heli ates demez',not D_(e,'ates')); chk(f'{sd} yaya demez',not D_(e,'yaya','aractanindi','emiryaya[AL]')); chk(f'{sd} catisma',len([t for t in D_(e,'catisma','tabanca','catismauzun','emircatisma[AL]','kodcatisma') if 22<t<128])>=4); chk(f'{sd} sabit',[t for t in D_(e,'sabit','cember','emirsabit[AL]') if t>130]); chk(f'{sd} yarali yok',not D_(e,'yarali'))
    for sil,g in(('group_rifle','seri'),('group_shotgun','pompali'),('group_sniper','keskin'),('group_heavy','agir'),('group_x',None)):
        hep=[a for sd in range(8) for _,a in run([(12,dict(sev=4,kac=1,arac=None,vx=0,polis=[25,30],parac=25)),(18,dict(ates=True,silah=sil))],120,sd)[0]]; bas={x.split('/')[1].rsplit('-',1)[0] for x in hep}; tum={'tabanca','seri','pompali','keskin','agir'}; chk(f'{sil} -> {bas&tum}',bas&tum==({g} if g else set()))
    r=run([(12,dict(sev=3,kac=1,heli=True,polis=[40],parac=30)),(60,dict(ates=True)),(64,dict(can=900)),(100,dict(ates=False)),(140,dict(can=700))],170); h=D_(r[0],'ates'); chk('heli ates',any(64<t<74 for t in h) and not [t for t in h if t>110])
    r=run([(12,dict(sev=1,kac=0)),(60,dict(sev=0))],80); chk('temassiz bitis',D_(r[0],'bittitemassiz')); r=run([(12,dict(sev=1,kac=1,parac=30)),(40,dict(olu=True)),(52,dict(sev=0)),(54,dict(olu=False))],70); chk('oldu',D_(r[0],'oldu')); chk('olunce susar',not [t for t,_ in r[0] if 47<t<52])
    r=run([(12,dict(sev=5,kac=1,parac=30)),(30,dict(tus=1)),(60,dict(tus=1))],80); chk('kapali susar',not [t for t,_ in r[0] if 30.1<t<60]); r=run([(12,dict(sev=2,kac=1,parac=30))],40,dosyasiz=True); chk('dosyasiz',r[2]['CANCEL_ALL_POLICE_REPORTS']<32)
    for ad,kw in(('libsiz',dict(libsiz=True)),('kopsuz',dict(kopsuz=True))): r=run([(12,dict(sev=3,kac=1,parac=30))],100,**kw); (D_(r[0],'ilktemas') and len(r[0])>=6) or yaz(ad,r); chk(ad,D_(r[0],'ilktemas') and len(r[0])>=6)
    for sd in range(20):
        for b in (dict(kac=1,parac=30),dict(kac=0)):
            e=run([(12,dict(sev=1,**b)),(20,dict(kac=1,parac=30)),(50,dict(sev=2)),(90,dict(kac=3,parac=None)),(110,dict(kac=1,parac=40))],130,sd)[0]; chk(f'{sd} aracta baslayinca bindi/indi demez',not D_(e,'aracabindi','aracdegisti','aractanindi','yaya'))
    r=run([(12,dict(sev=1,kac=1,arac=None,vx=4,polis=[20],parac=30)),(40,dict(arac='car',vx=20)),(70,dict(arac='car2')),(100,dict(arac=None,vx=4))],125); chk('bindi/degisti/indi dogru anda',[t for t in D_(r[0],'aracabindi') if 40<t<48] and [t for t in D_(r[0],'aracdegisti') if 70<t<78] and [t for t in D_(r[0],'aractanindi') if 100<t<108])
    for ad,(o,sr,d) in YENI().items():
        k=[(sd,round(t),metin(a)) for sd in range(40) for t,a in run(o,sr,sd)[0] if d.search(metin(a))]; print(ad,'hatali anons',len(k),k[:3]); chk(ad,not k)
    hep=[a for sd in range(12) for _,a in run([(12,dict(sev=2,kac=1,parac=40)),(30,dict(yol=False,uzakyol=None))],150,sd)[0]]; chk('gercek arazide arazi der',any('/arazi-' in a for a in hep)); chk('yol disi der',any('/yoldisi-' in a for a in hep))
    hep=[a for sd in range(12) for _,a in run([(12,dict(sev=2,kac=1,arac=None,vx=1,parac=40,polis=[30])),(20,dict(su=True,yuz=True)),(80,dict(dal=True))],130,sd)[0]]; chk('yuzunce suda der',any('/suda-' in a for a in hep)); chk('dalinca dalis der',any('/dalis-' in a for a in hep)); chk('uzun yuzme',any('/sudauzun-' in a for a in hep))
    r=run([(5,dict(ates=True))],60); chk('aranma yok sessiz',not r[0])
    for pr in(dict(hpolis=False),dict(hava=False)): r=run([(0.1,dict(heli=True,**pr)),(12,dict(sev=4,kac=1,parac=40))],80); chk('sivil/park heli',not [a for _,a in r[0] if a.startswith('hasim')])
    A={m[1]:dict((x,int(y)) for x,y in re.findall(r'(\w+) = (\d+)',m[2])) for m in re.finditer(r'^    (merkez|ekip|heli) = \{ (\w+ = \d.*) \},$',SRC,re.M)}; eks=[(s_,d,i) for s_,r_ in ROL.items() for d,n in A[r_].items() for i in range(1,n+1) if not os.path.exists(f'{KOK}Joune_Telsiz/{s_}/{d}-{i:02d}.opus')]; top=sum(len(f) for _,_,f in os.walk(KOK+'Joune_Telsiz')); bek=sum(sum(A[r_].values()) for r_ in ROL.values()); chk(f'dosyalar {top} {bek} {eks[:3]}',top==bek and not eks)
    hep=collections.Counter(); say=[]; tek=[]; cev=0
    for sd in range(40):
        R=random.Random(sd); t=12; ol=[(t,dict(sev=1,kac=0,arac=R.choice(['car','car','bike','boat',None]),saat=R.choice([2,12,23])))]; sv=1
        while t<260:
            t+=R.uniform(4,20); c=R.random(); pol=[R.uniform(8,140) for _ in range(R.randint(0,5))]
            ol.append((t,dict(sev=(sv:=min(5,sv+1))) if c<.14 else dict(kac=1,polis=pol or [30],parac=R.choice([12,40,90])) if c<.42 else dict(kac=3,polis=pol,parac=R.choice([None,130])) if c<.55 else dict(arac=R.choice(['car','car2','bike',None]),ic=R.choice([0,0,9])) if c<.67 else dict(heli=R.random()<.6) if c<.75 else dict(ates=R.random()<.5,silah=R.choice(['group_pistol','group_rifle','group_shotgun','group_sniper'])) if c<.87 else dict(vx=R.choice([-45,-20,0,5,20,45]),vy=R.choice([-20,0,20]),yol=R.random()<.7,uzakyol=R.choice([None,30]),yuz=R.random()<.15)))
        ol.append((t+5,dict(sev=0))); r=run(ol,t+25,sd); e=r[0]; chk(f'{sd} hata',not [x for x in r[1] if 'başarısız' in x]); chk(f'{sd} ustuste',all(b[0]-a[0]>=2.6 for a,b in zip(e,e[1:]))); chk(f'{sd} tek merkez',len({a.split('/')[0] for _,a in e}&{'gamze','guzin'})<=1)
        for i,(tt,a) in enumerate(e):
            ad=a.split('/')[1]
            if ad.startswith('cevapemir'): chk(f'{sd} emir karsiligi {a}',re.search('emir.*'+('A' if a.startswith('berke') else 'L')+'-',e[i-1][1]))
            elif ad.startswith('cevapheli'): chk(f'{sd} heli karsiligi',e[i-1][1].startswith('hasim'))
            elif ad.startswith('cevap'): chk(f'{sd} ekip karsiligi',ROL[e[i-1][1].split('/')[0]]=='ekip')
        c=[ROL[a.split('/')[0]]+a.split('/')[1] for _,a in e]; say.append(len(c)); tek.append(len(set(c))/len(c)); hep.update(c)
    yok=[f'{r_}/{d}' for r_ in A for d in A[r_] if not any(re.match(rf'{r_}{d}-\d+$',x) for x in hep)]
    print(f'\n40 rastgele kovalamaca: ortalama {sum(say)/40:.0f} anons, tekrarsiz %{100*sum(tek)/40:.1f}, kullanilan farkli cumle {len(hep)}; hic secilmeyen durumlar',yok); print('HATA SAYISI',H); sys.exit(1 if H else 0)
