"""Breakwater. Local +Z is forward. Blender-free field sculpt, metres."""
import numpy as n, struct, os
from skimage.measure import marching_cubes
from scipy.ndimage import gaussian_filter
os.chdir(os.path.dirname(os.path.abspath(__file__)))
def begin(step=.021):
 global shapes,h
 shapes=[];h=step
def ball(x,y,z,w,d=None,l=None,k=.035,cut=False,tilt=0):
 shapes.append((n.array((x,y,z)),n.array((w,d or w,l or w)),k,cut,tilt))
def limb(a,b,r,s,k=.028):
 for u in n.linspace(0,1,int(n.linalg.norm(n.subtract(b,a))/(.65*min(r,s)))+2):
  ball(*(n.array(a)*(1-u)+n.array(b)*u),r*(1-u)+s*u,k=k)
def save(name,rough=.004):
 limits=[(p-r.max()-k-.06,p+r.max()+k+.06) for p,r,k,_,_ in shapes]
 lo=n.min([a for a,b in limits],0);hi=n.max([b for a,b in limits],0)
 field=n.full(n.ceil((hi-lo)/h).astype(int)+1,3.,n.float32)
 for p,r,k,cut,t in shapes:
  width=r.max()+k+.04
  sl=tuple(slice(max(0,int((x-width)/h)),int((x+width)/h)+2) for x in p-lo)
  x,y,z=[a*h+o for a,o in zip(n.ogrid[sl],lo-p)]
  u=y*n.cos(t)+z*n.sin(t);v=z*n.cos(t)-y*n.sin(t)
  b=(n.sqrt((x/r[0])**2+(u/r[1])**2+(v/r[2])**2)-1)*r.min()
  a=field[sl]
  if cut:a=-a
  val=n.minimum(a,b)-n.maximum(k-n.abs(a-b),0)**2/(4*k)
  field[sl]=-val if cut else val
 for i in range(len(field)):
  x,y,z=n.ogrid[i:i+1,:field.shape[1],:field.shape[2]]
  x=x[0]*h;y=y[0]*h;z=z[0]*h
  field[i]+=rough*(n.sin(x*31+y*6+n.sin(z*10))*n.cos(z*22+y*11)+.42*n.sin(x*67-y*24+z*51)+.26*n.sin(x*106+z*63))
 v,f,ns,_=marching_cubes(gaussian_filter(field,.58),0,spacing=(h,h,h),allow_degenerate=False)
 v+=lo
 ns=-ns
 a,b,c=v[f[0]]
 if n.dot(n.cross(b-a,c-a),ns[f[0,0]])>0:f=f[:,::-1]
 with open(name+'.raw','wb') as out:
  out.write(struct.pack('<ii',len(v),f.size))
  for buf in [v.astype('<f4'),ns.astype('<f4'),f.astype('<i4')]:out.write(buf.tobytes())
 print(name,len(v))
# Upper body. Bent spine, projecting scapulae, collapsed gut, split collar
begin(.026)
ball(0,.32,-.08,.36,.57,.27)
ball(0,.96,.0,.47,.58,.36,tilt=-.2)
ball(0,1.37,-.05,.53,.37,.38)
ball(0,1.63,.18,.27,.32,.39,tilt=-.63)
for j in [-1,1]:
 ball(.45*j,1.31,.04,.36,.275,.31)
 ball(.3*j,1.39,-.19,.24,.42,.21,tilt=.35)
 limb((.5*j,1.26,.18),(.16*j,1.4,.29),.102,.071)
 for i in range(6):
  ball(j*(.276-.014*i),1.17-i*.102,.196-i*.017,.201,.052,.117,k=.017,tilt=.4)
for i in range(11):ball(0,.66+i*.099,-.346,.065,.075,.093)
save('mantle',.013)
# Distressed drowned face carved from one continuous mass.
begin(.008)
ball(0,.09,0,.305,.37,.325)
ball(0,-.13,.068,.247,.34,.246)
ball(0,-.36,.13,.156,.155,.164)
for j in [-1,1]:
 ball(.181*j,-.039,.214,.105,.134,.102)
 ball(.129*j,.12,.245,.159,.089,.09,tilt=.18)
 limb((j*.23,-.054,.124),(j*.113,-.413,.185),.065,.047,.017)
 ball(.136*j,.033,.30,.112,.081,.11,.019,True)
 ball(.116*j,.005,.249,.101,.074,.073,.012,True)
ball(0,-.034,.293,.044,.131,.056)
ball(0,-.108,.331,.057,.059,.043)
for j in [-1,1]:ball(.027*j,-.125,.365,.015,.026,.028,.006,True)
ball(0,-.283,.289,.119,.152,.118,.009,True)
ball(0,-.217,.306,.167,.066,.101,.015,True)
save('lament',.005)
# arms, leg segments and extended hands
for name,l,r,s in [('sleeve',.98,.228,.117),('shin',.97,.131,.066),('thigh',.88,.195,.121),('wrist',1.14,.127,.069)]:
 begin(.018)
 limb((0,0,0),(0,-l,0),r,s)
 ball(.025,-l*.32,.018,r*1.11,l*.335,r*1.07)
 if name=='wrist':
  ball(.022,-.41,.032,.125,.39,.126)
  limb((-.073,-.23,.04),(-.038,-1.07,.049),.034,.022,.009)
 if name=='sleeve':
  for i in range(4):ball(0,-.58-i*.11,0,.19-i*.011,.073,.181-i*.009,tilt=.23)
 save(name,.008 if name=='sleeve' else .004)
begin(.011)
ball(0,-.128,0,.133,.21,.079)
for i in range(4):
 x=(i-1.5)*.062; L=[.48,.59,.55,.45][i]
 limb((x,-.18,0),(x*1.67,-L,-.061),.036,.029,.008)
 limb((x*1.67,-L,-.061),(x*1.46,-L-.117,.018),.03,.012,.006)
limb((.112,-.111,0),(.219,-.294,.104),.055,.028)
save('hand',.002)
begin()
limb((0,0,0),(0,-.083,.25),.091,.088)
ball(0,-.064,.18,.122,.088,.19)
save('hoof')
# Hound barrel chest and sloping back
begin(.023)
ball(0,0,.1,.36,.408,.9)
ball(0,.1,.47,.485,.575,.57)
ball(0,-.014,-.58,.39,.345,.44)
ball(0,.38,.662,.376,.346,.45)
for j in [-1,1]:
 ball(.332*j,.19,.42,.21,.511,.327,tilt=.48)
 ball(.279*j,-.045,-.56,.21,.322,.344)
 for i in range(6):
  ball(j*(.389-.017*i),.024,.236-.103*i,.071,.26,.067,tilt=-.44)
for i in range(12):ball(0,.64-i*.026,.49-i*.098,.068,.092,.102)
save('barrel',.01)
begin(.01)
ball(0,.1,0,.332,.309,.362)
ball(0,.037,.24,.242,.172,.371)
ball(0,.033,.542,.183,.136,.175)
for j in [-1,1]:
 ball(.23*j,.027,.141,.142,.158,.148)
 ball(.162*j,.126,.245,.137,.082,.127)
 ball(.162*j,.084,.348,.102,.015,.072,.006,True)
 ball(.077*j,.089,.684,.043,.03,.042,.01,True)
 for i in range(4):ball(j*(.19+.028*i),.22-i*.066,.05,.09,.046,.24,tilt=.3)
ball(0,-.195,.41,.45,.132,.42,.014,True)
save('snout',.005)
begin(.012)
ball(0,-.115,.261,.18,.095,.34)
for j in [-1,1]:limb((.19*j,0,0),(.11*j,-.123,.51),.095,.062)
save('jaw')
begin(.011)
ball(0,.246,0,.179,.35,.093,tilt=.14)
ball(0,.277,.083,.119,.23,.091,.015,True,.14)
save('fin')
begin(.018)
limb((0,0,0),(0,-.52,0),.15,.068)
ball(0,-.165,0,.162,.26,.145)
save('haunch')
begin(.012)
limb((0,0,0),(0,-.51,0),.078,.044)
ball(0,-.467,.074,.094,.079,.121)
for j in [-1,0,1]:ball(.061*j,-.514,.15,.043,.046,.082,k=.008)
save('pad')
