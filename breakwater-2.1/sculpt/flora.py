# Original stochastic fir branch and ground cover texture atlases.
from PIL import Image,ImageDraw
import random,math
random.seed(991)
r=random.uniform
def pt(p,a,d):return p[0]+math.cos(a)*d,p[1]+math.sin(a)*d
def draw(p,q,w,c):brush.line((p,q),c,int(w))
img=Image.new('RGBA',(512,256));brush=ImageDraw.Draw(img)
for j in range(2):
 p=(20,130);q=(470,132)
 draw(p,q,6,'#625142')
 for i in range(53):
  f=i/53; a=r(.41,1.43)*(1 if i%2 else -1)
  base=(32+437*f,128+r(-5,5)); length=r(73,133)*(1-.61*f)
  draw(base,pt(base,a,length),3,'#565039')
  for k in range(17):
   stem=pt(base,a,length*k/17); b=a+r(.31,.89)*(1 if k%2 else -1)
   tip=pt(stem,b,r(15,38))
   c=random.choice(['#2e453a','#22352f','#445343','#36483d','#192b28'])
   draw(stem,tip,4,c)
   for t in range(18):
    s=pt(stem,b,1.31*t)
    draw(s,pt(s,b+r(-.91,.91),r(7,22)),r(1,3),c)
img.save('../needles.png')
img=Image.new('RGBA',(256,160));brush=ImageDraw.Draw(img)
for i in range(97):
 x=r(35,224);dx=r(-61,61)+.26*(x-128);y=r(18,132)
 brush.polygon([(x,160),(x+dx*.29-2,y*.53+76),(x+dx,y),(x+dx*.29+2,y*.53+76),(x+5,160)],random.choice(['#73613a','#5b5c32','#928254','#434732','#586242','#434432']))
img.save('../sedge.png')
# Damp forest floor, 6 m repeat. Bark fragments, leaf ribs and fir needles.
img=Image.new('RGB',(1024,1024),(81,78,65));brush=ImageDraw.Draw(img)
for i in range(22000):
 x,y=r(0,1024),r(0,1024);a=r(0,6.29);w=r(1,10)
 p=(x,y)
 c=random.choice(['#322f22','#685844','#493822','#353528','#666237','#897954','#463e35'])
 if i%4:
  draw(p,pt(p,a,w*1.7),r(1,3),c)
 else:
  q=pt(p,a,w*2)
  brush.polygon([p,pt(p,a+.47,w),q,pt(p,a-.48,w*1.15)],c)
  draw(p,q,1,'#463b2e')
img.save('../duff.png')
