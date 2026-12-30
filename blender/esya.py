"""Dünyadaki dev eşyalar: düğme, para, kibrit ve arı kovanı. Her biri kendi dosyasına çıkar."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from ortak import *

cikis = sys.argv[sys.argv.index("--") + 1]


def cikar(ad, olcek, kayma=(0, 0, 0)):
    """Sahnedeki bütün parçaları tek nesnede toplar, son boyuna getirir ve kaydeder."""
    o = birlestir(ad, [o for o in bpy.context.scene.objects if o.type == "MESH"])
    donustur(o, Matrix.Scale(olcek, 4) @ Matrix.Translation(kayma)); disa(os.path.join(cikis, ad + ".glb"))


cember=lambda r,n,cx=0,cy=0,ters=False:[(cx+r*math.cos((-1 if ters else 1)*2*math.pi*i/n),cy+r*math.sin((-1 if ters else 1)*2*math.pi*i/n)) for i in range(n)]
# --- düğme: çapı 1,84
sifirla()
egri("dugme_g",cember(.80,72),[cember(.115,20,x*.21,y*.21,True) for x in(-1,1) for y in(-1,1)],kalin=.10,pah=.035,mat="dugme")
yumusat_aci(bpy.context.scene.objects["dugme_g"],50)
boru("dugme_k",[(.875*math.cos(q*math.pi/36),.875*math.sin(q*math.pi/36),.015) for q in range(73)],[(.125,.105)]*73,20,"dugme")
boru("dugme_ip1",catmull([(-.21,-.21,-.05),(-.20,-.20,.11),(0,0,.145),(.20,.20,.11),(.21,.21,-.05)],20),[.045]*21,12,"kirmizi_ip")
boru("dugme_ip2",catmull([(-.21,.21,-.05),(-.20,.20,.115),(0,0,.20),(.20,-.20,.115),(.21,-.21,-.05)],20),[.045]*21,12,"kirmizi_ip")
cikar("dugme", .92)

# --- para: çapı 2,4; petek kabartmalı, tırtıklı kenarlı
sifirla(); random.seed(8)
v=[];uv=[];f=[]; S=360; prof=[(0,.055),(.80,.055),(.83,.058),(.86,.095),(.965,.098),(.992,.082),(1.0,.05),(1.0,-.05),(.992,-.082),(.965,-.098),(.86,-.095),(.83,-.058),(0,-.055)]
for i,(r,z) in enumerate(prof):
    for j in range(S+1):
        a=2*math.pi*j/S; q=r-(.010 if (j//2)%2 and r>.995 else 0); v.append((q*math.cos(a),q*math.sin(a),z)); uv.append((.5+r*.5*math.cos(a),.5+r*.5*math.sin(a)))
for i in range(len(prof)-1):
    for j in range(S): k=i*(S+1)+j; f.append((k,k+1,k+S+2,k+S+1))
yumusat_aci(nesne("para_g",v,f,uv,mat="para"),28)
for yuz in (1,-1):
    for a in range(6):
        c=(.40*math.cos(a*math.pi/3+math.pi/6),.40*math.sin(a*math.pi/3+math.pi/6)); 
        six=lambda R:[(c[0]+R*math.cos(k*math.pi/3),c[1]+R*math.sin(k*math.pi/3)) for k in range(6)]
        e=egri(f"kab{yuz}{a}",six(.205),[six(.145)[::-1]],kalin=.03,pah=.012,mat="para"); donustur(e,Matrix.Translation((0,0,.055*yuz)))
    six=lambda R:[(R*math.cos(k*math.pi/3),R*math.sin(k*math.pi/3)) for k in range(6)]
    e=egri(f"kabm{yuz}",six(.205),kalin=.05,pah=.02,mat="para"); donustur(e,Matrix.Translation((0,0,.055*yuz)))
    for a in range(40):
        t=2*math.pi*a/40; e=elips(f"nk{yuz}{a}",(.745*math.cos(t),.745*math.sin(t),.058*yuz),(.020,.020,.014),mat="para",seg=10,hal=6,eksen="Z")
cikar("para", 1.2)

# --- kibrit: boyu 7,9; merkezi ortasında, başı +X'te
sifirla(); n=60; v=[];uv=[];f=[]
for i in range(n+1):
    x=8*i/n
    for j,(y,z) in enumerate([(-.24,-.24),(.24,-.24),(.24,.24),(-.24,.24)]):
        d=noise.noise(Vector((x*2.2,y*9,z*9)))*.022; v.append((x,y*(1+d*2),z*(1+d*2))); uv.append((x/2,j/4))
for i in range(n):
    for j in range(4): a=i*4+j; b=i*4+(j+1)%4; f.append((a,b,b+4,a+4))
f+= [(3,2,1,0),(n*4,n*4+1,n*4+2,n*4+3)]
o=nesne("kibrit_g",v,f,uv,mat="kibrit"); m=o.modifiers.new("b","BEVEL"); m.width=.03; m.segments=2; m.angle_limit=.9
boru("kibrit_bas",catmull([(7.45,0,0),(7.6,0,0),(8.05,0,.01),(8.45,0,0),(8.62,0,0)],24),[ara([.25,.37,.44,.38,.05],i/24)*(1+.03*math.sin(i*2.1)) for i in range(25)],36,"kibrit_bas",sekil=lambda t,a:1+.035*math.sin(3*a+t*7)+.02*math.sin(7*a-t*13))
cikar("kibrit", .92, (-4.31, 0, 0))

# --- dev kovan: üst üste halkalar, kâğıt ve saman dokulu; tabanı 0'da, tepesi 43'te
sifirla(); random.seed(8)
prof=[(17.0,0),(18.2,4),(18.6,9),(18.2,14),(17.2,19),(15.6,24),(13.4,29),(10.8,33.5),(7.6,37.5),(4.2,40.5),(1.6,42.3),(.05,43)]
S=220; R=360; H=19; v=[];uv=[];f=[];col=[]
def P(t):
    x=t*(len(prof)-1); k=min(int(x),len(prof)-2); a=[Vector((*prof[max(0,min(len(prof)-1,k+d))],0)) for d in(-1,0,1,2)]; u=x-k
    q=.5*((2*a[1])+(a[2]-a[0])*u+(2*a[0]-5*a[1]+4*a[2]-a[3])*u*u+(3*a[1]-a[0]-3*a[2]+a[3])*u**3); return max(.02,q.x),q.y
KAPI=[(-90,4.6,4.9,4.4),(-58,17.5,2.0,1.9),(-118,23,1.7,1.6),(-84,30.5,1.9,1.8),(-146,12,2.1,2.0),(-34,9,1.8,1.7),(-30,27,1.4,1.4),(-70,37.4,1.0,1.0)]
for i in range(R+1):
    t=i/R; r,z=P(t); fr=(t*H)%1; bomb=math.sin(math.pi*fr)**.55
    for j in range(S+1):
        a=2*math.pi*j/S; d=Vector((math.cos(a),math.sin(a),0)); q=Vector((d.x*r,d.y*r,z))
        n1=noise.noise(q*.16)*1.1+noise.noise(q*.55)*.35+noise.noise(Vector((a*9,z*4.5,1)))*.16
        rr=r*(1+.012*math.sin(3*a+z*.2))+1.25*bomb*min(1,r/6)+n1*min(1,r/5); ic=0
        for (ka,kz,kr,kh) in KAPI:
            da=((a-math.radians(ka)+math.pi)%(2*math.pi)-math.pi)*r; e=math.sqrt((da/kr)**2+((z-kz)/kh)**2)
            if e<1.45:
                g=max(0,min(1,(1.22-e)/.34)); g=g*g*(3-2*g); dudak=math.exp(-((e-1.18)/.15)**2); rr+=.65*dudak*min(1,kr/2)-g*min(5.5,kr*1.7); ic=max(ic,g)
        v.append((d.x*rr,d.y*rr,z+.25*noise.noise(q*.4))); uv.append((j/S,t)); col.append((bomb,ic,.5+.5*noise.noise(q*.35),1))
for i in range(R):
    for j in range(S): k=i*(S+1)+j; f.append((k,k+1,k+S+2,k+S+1))
nesne("kovan",v,f,uv,col,mat="kovan")
# kapılardan akan bal
for (ka,kz,kr,kh) in KAPI:
    for q in range(3 if kr>1.6 else 2):
        a0=math.radians(ka)+random.uniform(-.55,.55)*kr/17; z0=kz-kh*.92; L=random.uniform(2.2,6.2)*min(1.4,kr/2)
        pts=[];ra=[]; n=26
        for i in range(n+1):
            zz=z0-L*i/n; 
            tt=min(range(0,R+1,3),key=lambda w:abs(P(w/R)[1]-zz)); r,_=P(tt/R); fr=(tt/R*H)%1; rr=r+1.25*math.sin(math.pi*fr)**.55+.42
            aa=a0+.012*math.sin(i*.5); pts.append((math.cos(aa)*rr,math.sin(aa)*rr,zz)); ra.append(ara([.55,.42,.34,.33,.52,.34],i/n)*min(1.35,kr/2.0)*(1 if i<n else .2))
        if zz>0.2: boru(f"bal{ka}{q}",pts,ra,16,"bal")
l=[o for o in bpy.context.scene.objects if o.name.startswith("bal")]; birlestir("ballar",l)
disa(os.path.join(cikis,"kovan.glb"))
