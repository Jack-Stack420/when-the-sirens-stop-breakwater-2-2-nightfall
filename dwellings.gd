extends RefCounted

# Mill houses and the warden station share weathered timber frames.
# Batch each static shell and moving door leaf separately.
var g
var batch
var wood
var o
var rng=RandomNumberGenerator.new()
var tint
var house
const pitch=.399
const zero=Vector3.ZERO
const up=Vector3.UP
const x=Vector3.RIGHT
const z=Vector3.BACK
func begin():
 batch=SurfaceTool.new()
 batch.begin(Mesh.PRIMITIVE_TRIANGLES)
func timber(at,size,c,tilt=0.,axis=Vector3.BACK):
 var basis=Basis(axis,tilt)
 var tone=Color(c)*rng.randf_range(.84,1.12)
 tone.a=1
 batch.set_color(tone)
 var start=Vector2(rng.randf()*23,rng.randf()*23)
 for i in 3:
  var j=(i+1)%3
  var k=(i+2)%3
  var u=basis[j]*size[j]*.5
  var v=basis[k]*size[k]*.5
  for side in [-1,1]:
   var center=at+basis[i]*side*size[i]*.5
   batch.set_normal(basis[i]*side)
   for pt in [Vector2(-1,1),Vector2(1,1),Vector2(-1,-1),Vector2(-1,-1),Vector2(1,1),Vector2(1,-1)]:
    var a=pt.x*size[j]*.5
    var d=pt.y*size[k]*.5
    batch.set_uv(start+(Vector2(a,d) if size[j]>size[k] else Vector2(d,a)))
    batch.add_vertex(center+u*pt.x+v*pt.y*side)
func finish(parent,base):
 var n=MeshInstance3D.new()
 n.mesh=batch.commit()
 n.material_override=wood
 n.position=base
 parent.add_child(n)
func homes(game):
 g=game
 wood=ShaderMaterial.new()
 wood.shader=load("res://pine.gdshader")
 rng.seed=304
 for id in 3:
  house=id
  o=g.v(g.homesites[id])
  tint=["985232","784238","3f6866"][id]
  begin()
  frame()
  for side in [1,-1]:
   facade(side)
  inside()
  fittings()
  if house==0:homecoming()
  finish(g,o)
  for side in [1,-1]:
   var left=leaf(side,-1)
   var right=leaf(side,1)
   g.register_door_visual(left,right)
func frame():
 # Broad rain-darkened porch, honey pine floors and exposed trusses.
 for i in 42:
  var d=-6.9+i*.36
  timber(Vector3(0,.03,d),Vector3(14,.09,.356),"825638" if abs(d)<5 else "664532")
 for j in [-1,1]:
  for i in 22:
   timber(Vector3(j*7,.12+i*.24,0),Vector3(.32,.24,10.04),tint)
  timber(Vector3(j*6.76,.32,0),Vector3(.21,.41,10.),"573a2a")
  timber(Vector3(j*6.78,4.41,0),Vector3(.34,.25,10.),"573222")
  timber(Vector3(j*3.93,6.71,0),Vector3(8.64,.26,12.25),"292924",-pitch*j)
  for i in 22:
   timber(Vector3(j*3.94,6.87,-6.05+i*.574),Vector3(8.68,.044,.063),"444743",-pitch*j)
  for side in [-1,1]:
   for a in [2.53,6.63]:
    timber(Vector3(j*a,2.23,side*6.75),Vector3(.25,4.47,.25),"78553c")
    timber(Vector3(j*a,1.67,side*6.75),Vector3(.265,.15,.265),"cd8540")
    timber(Vector3(j*a,3.93,side*6.24),Vector3(.15,.16,1.5),"4b3629",side*.63,x)
   timber(Vector3(j*3.93,6.71,side*6.15),Vector3(8.65,.29,.21),"956e47",-pitch*j)
  for k in range(-4,5,2):
   timber(Vector3(j*6.28,4.97,k),Vector3(2.18,.23,.24),"76452c",-j*.7)
   timber(Vector3(j*3.76,6.57,k),Vector3(8.13,.24,.24),"6c432c",-j*pitch)
 for k in range(-4,5,2):
  timber(Vector3(0,5.02,k),Vector3(14.35,.29,.24),"54321f")
  timber(Vector3(0,6.61,k),Vector3(.16,3.18,.16),"633b24")
 timber(Vector3(0,8.37,0),Vector3(.35,.39,12.4),"413930")
 # Flue.
 g.rod(o+Vector3(5.99,1.17,-2.23),o+Vector3(5.99,7.9,-2.23),.212,"282525")
 g.rod(o+Vector3(5.99,7.84,-2.23),o+Vector3(5.99,8.06,-2.23),.39,"4b443f",g,.07)
func facade(side):
 var f=z*side
 var h=f*5
 for j in [-1,1]:
  for i in 22:
   var y=.12+i*.24
   var gap=i>=5 and i<12
   if gap:
    for u in [2.425,6.275]:
     timber(h+Vector3(j*u,y,0),Vector3(1.25,.24,.32),tint)
   else:
    timber(h+Vector3(4.35*j,y,0),Vector3(5.1,.24,.32),tint)
  timber(h+Vector3(j*6.92,2.6,0),Vector3(.37,5.25,.43),"523d2f")
  timber(h+Vector3(j*1.875,2.12,0),Vector3(.19,4.24,.43),"432f21")
  var w=h+x*j*4.30
  for k in [-1,1]:
   timber(w+Vector3(k*1.25,2.04,0),Vector3(.115,1.8,.4),"bb9765")
   timber(w+Vector3(k*.405,2.04,0),Vector3(.046,1.75,.094),"956446")
  for y in [1.22,2.87]:
   timber(w+up*y,Vector3(2.74,.138,.45),"995838")
  timber(w+up*2.12,Vector3(2.51,.058,.098),"8d613d")
  var pane=g.box(o+w+up*2.04,Vector3(2.51,1.67,.019),"8aacc1")
  var glass=g.mat("627e8b").duplicate()
  glass.albedo_color=Color("879daa19")
  glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  pane.material_override=glass
  pane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  # Gathered curtains clear the pane.
  for i in 6:
   timber(w+Vector3(j*(1.29-i*.069),2.01,-side*(.28+.05*sin(i*3.6))),Vector3(.089,2.17,.09),"694239" if house!=2 else "355153",.07*j)
  g.rod(o+w+Vector3(-1.43,3.11,-side*.31),o+w+Vector3(1.43,3.11,-side*.31),.03)
 for i in 4:
  timber(h+up*(4.41+i*.24),Vector3(3.6,.24,.32),tint)
 for i in 13:
  timber(h+up*(5.37+i*.22),Vector3(13.85-1.071*i,.22,.34),tint)
 timber(h+up*4.33,Vector3(8.08,.18,.48),"392c20")
 timber(h+up*4.28+f*.39,Vector3(8.04,.088,.12),"685747")
 timber(f*6.01+up*4.48,Vector3(14.7,.17,3.73),"4a4037",-side*.13,x)
 timber(f*7.81+up*4.24,Vector3(14.75,.26,.19),"846443")
 for j in [-1,1]:
  var pt=o+f*7.08+up*3.53+x*2.13*j
  g.rod(pt+up*.88,pt,.027,"1d2023")
  g.rod(pt,pt+up*.23,.38,"554634",g,.097)
  g.oval(g,pt-up*.061,Vector3(.195,.263,.195),"ffb962",2.8)
  g.lamp(pt-up*.19,"ffaf61",2.9 if side==1 else 1.9,7.9)
 if side==1:
  timber(f*7.94+up*4.16,Vector3(3.42,.61,.074),"492d20")
  g.board(o+f*8.+up*4.15,["WARDEN    /    06","FERRY    /    04","LINE   CREW    /    08"][house],.0083)
func leaf(side,j):
 var pivot=Node3D.new()
 pivot.position=o+Vector3(.90*j,0,5.31*side)
 g.add_child(pivot)
 begin()
 for k in 8:
  timber(Vector3(k*.222-.777,2.15,0),Vector3(.214,4.18,.148),"644734")
 for d in [-1,1]:
  for h in [.31,2.06,3.99]:
   timber(Vector3(0,h,d*.10),Vector3(1.78,.16,.053),"8a6240")
  for i in [-1,1]:
   timber(Vector3(0,2.065+i*.91,d*.099),Vector3(2.16,.135,.057),"956746",j*i*.775)
  var a=Vector3(-.65*j,1.52,d*.152)
  g.rod(a-up*.20,a+up*.20,.034,"b68a54",pivot)
  for k in [-1,1]:
   g.rod(a+up*k*.20,a+up*k*.20-z*d*.15,.035,"8f613a",pivot)
  g.box(a+up*.37-z*d*.071,Vector3(.123,.201,.021),"e09a47",.42,pivot)
 finish(pivot,zero)
 return pivot
func inside():
 var cloth_color=["7e3b2d","344a52","726340"][house]
 # The runners are frayed and dirty from a hurried departure.
 timber(Vector3(0,.084,0),Vector3(3.24,.014,8.33),cloth_color)
 for j in [-1,1]:
  for q in range(3):
   timber(Vector3(j*(1.27+.132*q),.096,0),Vector3(.052,.009,8.32),"b59163")
  for q in range(37):
   timber(Vector3(q*.087-1.57,.084,4.23*j),Vector3(.057,.009,rng.randf_range(.11,.21)),"aa8e6f")
 for step in range(13):
  var j=1 if step%2 else -1
  var a=Vector3(.35*j-.85*step/13.,.104,-3.99+step*.65)
  timber(a,Vector3(.113,.004,.164),"362e25",j*.21,up)
  timber(a+z*.169,Vector3(.079,.004,.079),"422f23",j*.21,up)
 # Pendant lights are well above eye and enemy height.
 for j in [-1,1]:
  var cord=o+z*j*2.
  g.rod(cord+up*4.92,cord+up*4.59,.033)
  g.rod(cord+up*4.45,cord+up*4.69,.47,"364539",g,.11)
  g.oval(g,cord+up*4.34,Vector3(.26,.31,.26),"ffc87d",2.)
  g.lamp(cord+up*4.03,["ffd092","b2b1a6","b4d4cc"][house],2.12,8.1)
 # Cast iron stove with ash lip and slotted ember grate.
 var stove=Vector3(5.99,0,-2.23)
 timber(stove+up*.17,Vector3(1.82,.20,1.85),"464041")
 timber(stove+up*.78,Vector3(1.18,1.25,1.41),"322f2c")
 timber(stove+up*1.44,Vector3(1.35,.11,1.56),"494443")
 timber(stove+Vector3(-.61,.82,0),Vector3(.12,.76,1.17),"605449")
 var glow=stove+Vector3(-.71,.73,0)
 g.box(o+glow,Vector3(.057,.4,.83),"ff590b",1.3)
 for i in range(9):timber(glow+Vector3(-.04,0,-.41+i*.103),Vector3(.042,.47,.048),"24201f")
 g.lamp(o+glow-x*.37,"ff640f",1.63,4.28)
 # Cot with blanket, pillow and a travel case.
 var bunk=Vector3(5.93,.37,.45)
 timber(bunk,Vector3(1.76,.39,3.15),"523924")
 timber(bunk+up*.34,Vector3(1.59,.34,3.03),"c6b999")
 timber(bunk+Vector3(0,.47,.49),Vector3(1.64,.18,2.02),cloth_color)
 g.oval(g,o+bunk+Vector3(0,.61,-.99),Vector3(1.39,.28,.69),"d2c8ae")
 for i in range(6):
  timber(bunk+Vector3(0,.57,i*.111-.42),Vector3(1.66,.029,.045),"b88e63" if i%2 else "69472f")
 var case_pos=Vector3(5.87,.47,2.61)
 timber(case_pos,Vector3(1.79,.75,.94),"553820")
 for i in [-1,1]:
  timber(case_pos+x*i*.55,Vector3(.11,.78,.984),"978968")
 timber(case_pos+z*.49,Vector3(.29,.16,.066),"b19965")
 # Side wall chart rail, station desk and pigeonholes.
 var desk=Vector3(-5.89,1.01,.12)
 timber(desk,Vector3(1.82,.139,3.92),"986138")
 for j in [-1,1]:
  timber(desk+Vector3(0,-.51,j*1.58),Vector3(1.51,.947,.62),"593620")
  for k in range(3):
   var drawer=desk+Vector3(.79,-.87+.3*k,j*1.58)
   timber(drawer,Vector3(.06,.248,.557),"885232")
   timber(drawer+Vector3(.04,0,0),Vector3(.05,.067,.17),"ae9859")
 for j in range(16):
  var a=desk+Vector3(.093,.093+.006*j,-.7+rng.randf()*1.66)
  timber(a,Vector3(.52,.004,.388),"d8c29e" if j%2 else "b9a37e",rng.randf_range(-.44,.72),up)
 var console=desk+Vector3(-.38,.41,.27)
 timber(console,Vector3(.66,.59,1.21),"262922")
 for j in range(8):
  timber(console+Vector3(.35,.016,j*.07-.52),Vector3(.052,.41,.036),"7a7257")
 g.box(o+console+Vector3(.347,.131,.275),Vector3(.018,.14,.42),"f2af43",1.23)
 for j in range(3):
  var a=o+console+Vector3(.34,-.118,j*.15+.135)
  g.rod(a,a+x*.103,.063,"795e4d")
 g.rod(o+console+up*.15,o+console+Vector3(-.21,1.48,.17),.016,"857a63")
 # Bent lamp, pinboard, posted telegrams.
 var base=o+desk+Vector3(.22,.085,1.33)
 g.rod(base,base+up*.12,.21,"44503e")
 g.rod(base,base+Vector3(-.22,.76,0),.044,"384538")
 g.rod(base+Vector3(-.22,.76,0),base+Vector3(.24,1.,0),.042,"384538")
 g.rod(base+Vector3(.24,.79,0),base+Vector3(.24,1.,0),.263,"31493a",g,.11)
 g.oval(g,base+Vector3(.24,.76,0),Vector3(.14,.14,.14),"ffb555",2.3)
 g.lamp(base+Vector3(.31,.59,0),"ffe7bc",2.3,4.44)
 var panel=Vector3(-6.77,2.82,.12)
 timber(panel,Vector3(.113,1.77,3.68),"382d20")
 timber(panel+x*.08,Vector3(.082,1.55,3.48),"ab754e")
 for i in 13 if house==0 else 4:
  var spot=panel+Vector3(.133+.004*i,rng.randf_range(-.39,.42),rng.randf_range(-1.33,1.31))
  timber(spot,Vector3(.004,.51,.367),"d7bf96" if i%2==0 else "a79b85",rng.randf_range(-.19,.23),x)
  timber(spot+Vector3(.003,.181,0),Vector3(.024,.048,.037),"8d211f")
 # Spare lines and rescue gear identify the building.
 for j in [-1,1]:
  var a=Vector3(-5.84,0,2.76*j)
  timber(a+up*.46,Vector3(1.84,.77,.84),"5d412c")
  for i in range(5):
   timber(a+Vector3(.92,.21+.132*i,0),Vector3(.05,.107,.91),"926143")
  if house==1:
   for i in range(3):
    var hoop=TorusMesh.new()
    hoop.inner_radius=.26
    hoop.outer_radius=.48
    g.shape(g,hoop,o+a+up*(1.01+i*.23),"ca592c" if i%2 else "9e7742")
  elif house==2:
   for i in range(8):
    var cap=o+a+Vector3(-.79+.21*i,.91,.03*sin(i*3.))
    g.rod(cap,cap+up*.72,.12,"4e6152")
    g.rod(cap+up*.72,cap+up*.81,.11,"aa843e",g,.045)
  else:
   jacket(a+Vector3(-.63,1.88,0),.67 if j<0 else .92)
func jacket(a,k):
 timber(a,Vector3(.28,1.26,.83)*k,"d7570d")
 timber(a+up*.09,Vector3(.296,.154,.85)*k,"ffcd6b")
 timber(a+x*.159*k,Vector3(.064,1.23,.056)*k,"463625")
 for j in [-1,1]:
  timber(a+Vector3(.03,.04,.48*j)*k,Vector3(.31,1.03,.24)*k,"d56315",j*.19,x)
  timber(a+Vector3(.03,.08,.48*j)*k,Vector3(.319,.126,.26)*k,"ffcd6b",j*.19,x)
func fittings():
 # Depth gauge and stranded life ring marked in the colour of the field team.
 var face=o+Vector3(-6.62,1.3,6.91)
 timber(Vector3(-6.62,1.66,6.91),Vector3(.34,2.99,.092),"c49c6b")
 for i in 24:
  var a=face+Vector3(-.04,.12*i-1.05,.048)
  g.box(a,Vector3(.25 if i%4==0 else .129,.032,.017),"623f24")
 timber(Vector3(-6.62,2.13,6.97),Vector3(.42,.068,.022),"cf5a2e")
 var frame_color=["bf5227","a84d43","31564e"][house]
 var rim=o+Vector3(-6.21,1.84,5.303)
 if house!=2:
  var ring=TorusMesh.new()
  ring.inner_radius=.392
  ring.outer_radius=.616
  ring.ring_segments=44
  ring.rings=15
  g.shape(g,ring,rim,frame_color).rotation.x=PI/2
  for i in range(4):
   var angle=PI*.5*i+.21
   g.box(rim+(up*.50).rotated(z,angle),Vector3(.144,.24,.233),"ebe0a8",.056).rotation.z=angle
 if house==0:
  # Pegs, wooden coat hangers and oilskins.
  for j in [-1,1]:
   var k=.67 if j<0 else .92
   var a=Vector3(-6.47,1.88,2.76*j)
   timber(a+up*.78-x*.20,Vector3(.16,.21,1.45),"523725")
   g.rod(o+a+up*.78-x*.21,o+a+up*.78+x*.11,.047,"b9834e")
   g.rod(o+a+up*.78,o+a+up*.65*k,.017,"958469")
   for side in [-1,1]:
    g.rod(o+a+up*.65*k,o+a+Vector3(0,.442,.47*side)*k,.039,"ba944f")
  # A pair of children's shoes by the stove.
  for j in [-1,1]:
   var foot=o+Vector3(5.79+j*.16,.91,2.57)
   g.oval(g,foot,Vector3(.216,.139,.36),"89432d")
   g.rod(foot+z*.08,foot+up*.23+z*.08,.096,"9b562a")
   g.rod(foot+up*.23+z*.08,foot+up*.259+z*.08,.103,"b3a479")
 if house==1:
  # Ferry master's oars above bunks, a second life buoy, hanging rope.
  for k in [-1,1]:
   var a=Vector3(6.58,2.54,.78)
   var direction=z.rotated(x,.38*k)
   g.rod(o+a-direction*1.79,o+a+direction*1.48,.046,"ad7951")
   timber(a+direction*1.53,Vector3(.074,.241,.86),"d2a471",.38*k,x)
   timber(a+direction*1.69,Vector3(.084,.26,.071),"b3482b",.38*k,x)
   var loop=TorusMesh.new()
   loop.inner_radius=.33
   loop.outer_radius=.384
   for i in range(4):
    var base=o+Vector3(-6.54+i*.043,2.72,k*.92)
    g.shape(g,loop,base,"9c7140").rotation.z=PI*.5
   var rope=o+Vector3(-6.34,2.55,k*.92)
   g.rod(rope,rope-up*.78+z*.216,.022,"ab7953")
 if house==2:
  # Line crew have stacked bunks, tool bins and replacement fuses.
  var shelf=Vector3(5.95,1.98,.57)
  timber(shelf,Vector3(1.79,.21,3.25),"47342b")
  timber(shelf+up*.194,Vector3(1.62,.19,3.11),"b8b698")
  timber(shelf+up*.31+z*.44,Vector3(1.71,.11,2.23),"665b3d")
  for j in [-1,1]:
   var upright=shelf+x*(-.81)+z*j*1.56
   timber(upright-up*.63,Vector3(.12,2.62,.13),"835436")
  for i in range(7):
   timber(shelf+Vector3(-.92,-1.67+i*.31,1.14),Vector3(.074,.077,.68),"a37742")
  for j in [-1,1]:
   timber(shelf+Vector3(-.92,-.73,1.14+j*.31),Vector3(.059,2.11,.08),"835436")
  for q in range(5):
   var base=Vector3(-6.53,2.68,-1.14+q*.59)
   timber(base,Vector3(.16,1.26,.41),"425254")
   for k in range(7):
    timber(base+Vector3(.09,.08*k-.22,0),Vector3(.045,.048,.295),"816e4a")
   g.box(o+base+Vector3(.093,.427,0),Vector3(.046,.12,.211),"d58b33" if q==3 else "1a281c",.27)
func homecoming():
 # Small framed silhouette above Eli's bed. Two spare orange vests at his desk.
 var a=Vector3(6.75,2.11,.49)
 timber(a,Vector3(.108,1.17,1.72),"3b2516")
 timber(a-x*.06,Vector3(.021,1.054,1.60),"ded0b6")
 timber(a-x*.08,Vector3(.025,.889,1.43),"af8262")
 timber(a-x*.10-up*.29,Vector3(.02,.31,1.43),"554b37")
 var sun=o+a+Vector3(-.115,.212,-.43)
 g.oval(g,sun,Vector3(.021,.24,.24),"efb968",.17)
 for j in [-1,0,1]:
  var k=1. if j==0 else .63+.05*j
  var color="342821" if j==0 else "733d24"
  var torso=a+Vector3(-.141,-.34+.279*k,.331*j)
  g.oval(g,o+torso,Vector3(.022,.48*k,.218*k),color)
  g.oval(g,o+torso+up*.301*k,Vector3(.021,.171*k,.15*k),color)
  for sign2 in [-1,1]:
   timber(torso+Vector3(0,.021,.13*sign2)*k,Vector3(.022,.287,.062)*k,color,.52*sign2,x)
 # Muddy boots, dark water rings and an untouched mug.
 for j in [-1,1]:
  var base=o+Vector3(-5.35,.888,2.76+j*.19)
  g.oval(g,base,Vector3(.562,.089,.232),"34251b")
  g.oval(g,base+up*.071,Vector3(.54,.19,.212),"5d4636")
  g.rod(base-x*.12,base+up*.49-x*.12,.133,"504237",g,.148)
  g.rod(base+up*.46-x*.12,base+up*.51-x*.12,.151,"bdb588")
  g.rod(base+up*.465-x*.12,base+up*.517-x*.12,.124,"282321")
 var cup=o+Vector3(-5.52,1.086,1.69)
 g.rod(cup,cup+up*.194,.081,"46605d",g,.097)
 g.rod(cup+up*.182,cup+up*.206,.098,"c4bf9f")
 g.rod(cup+up*.197,cup+up*.211,.085,"403526")
 var handle=TorusMesh.new()
 handle.inner_radius=.047
 handle.outer_radius=.067
 g.shape(g,handle,cup+Vector3(.09,.106,0),"486361").rotation.x=PI*.5
