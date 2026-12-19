extends "res://anatomy.gd"
var cam=Camera3D.new()


var ring=[]
var flamelights=[]
var flaresprites=[]
var rotor=Node3D.new()
var blades_node=Node3D.new()
var boat_node=Node3D.new()
var spotlight
var flood
var lampposts=[]
var env=Environment.new()
var light=SpotLight3D.new()
var red=[]


var mat_cache={}
func mat(c,glow=0.0):
 var k=str(c)+str(glow)
 if not mat_cache.has(k):
  var m=StandardMaterial3D.new()
  m.albedo_color=Color(c)
  m.roughness=0.86
  if glow:
   m.emission_enabled=true
   m.emission=Color(c)
   m.emission_energy_multiplier=glow
  mat_cache[k]=m
 return mat_cache[k]
func shape(parent,mesh,pos,c,glow=0.0):
 var m=MeshInstance3D.new()
 if parent==radio_body:m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 m.mesh=mesh
 m.material_override=mat(c,glow)
 m.position=pos
 parent.add_child(m)
 return m
func box(pos,size,c="342e29",glow=0.0,parent=self):
 var b=BoxMesh.new()
 b.size=size
 return shape(parent,b,pos,c,glow)
func rod(a,b,r,c="302724",parent=self,end=-1.0):
 var m=CylinderMesh.new()
 m.height=a.distance_to(b)
 m.radial_segments=8
 m.top_radius=end if end>=0 else r
 m.bottom_radius=r
 var node=shape(parent,m,(a+b)/2,c)
 node.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
 return node
func lamp(pos,c,power,r):
 var l=OmniLight3D.new()
 l.light_color=Color(c)
 l.light_energy=power
 l.omni_range=r
 l.position=pos
 add_child(l)
 return l
func world():
 var w=WorldEnvironment.new()
 add_child(w)
 w.environment=env
 env.background_mode=Environment.BG_COLOR
 env.background_color=Color("010203")
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("9bb3cc")
 env.ambient_light_energy=0.48
 env.fog_enabled=true
 env.fog_light_color=Color("010203")
 env.fog_mode=Environment.FOG_MODE_DEPTH
 env.fog_depth_begin=12.
 env.fog_depth_end=37.
 env.fog_depth_curve=1.18
 env.fog_sky_affect=1.
 var sun=DirectionalLight3D.new()
 sun.rotation_degrees=Vector3(-24,155,0)
 sun.light_color=Color("a9ccef")
 sun.light_energy=.175
 sun.shadow_enabled=true
 sun.directional_shadow_max_distance=32
 add_child(sun)
 cam.add_child(light)
 light.light_color=Color("ffe9c5")
 light.spot_range=26
 light.shadow_enabled=true
 light.spot_angle=32
 light.spot_angle_attenuation=2.8
 light.light_energy=5
 light.position=Vector3(-.11,-.10,0)
 light.rotation.x=-.095
 light.shadow_bias=.045

 var sm=ShaderMaterial.new()
 sm.shader=load("res://silt.gdshader")
 sm.set_shader_parameter("duff",load("res://duff.png"))
 build_terrain(sm)
 forest()
 cabin()
 tower(W,-.14)
 monster()
 decorate()
 detail()
 shoreline()
 undertow()
 cam.far=51
func cluster(mesh,transforms):
 var m=MultiMesh.new()
 m.transform_format=MultiMesh.TRANSFORM_3D
 m.mesh=mesh
 m.instance_count=transforms.size()
 for i in transforms.size():m.set_instance_transform(i,transforms[i])
 var n=MultiMeshInstance3D.new()
 n.multimesh=m
 add_child(n)
func tri(s,a,b,c,col):
 s.set_color(Color(col))
 s.add_vertex(a)
 s.add_vertex(b)
 s.add_vertex(c)
func plane_leaf(s,a,b,wing):
 var pts=[a-wing,a+wing,b+wing,b-wing]
 var tex=[Vector2.ZERO,Vector2.DOWN,Vector2.ONE,Vector2.RIGHT]
 for i in [0,1,2,0,2,3]:
  s.set_uv(tex[i])
  s.add_vertex(pts[i])
func leaves(tex):
 var m=StandardMaterial3D.new()
 m.albedo_texture=load(tex)
 m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
 m.alpha_scissor_threshold=.29
 m.cull_mode=BaseMaterial3D.CULL_DISABLED
 m.backlight_enabled=true
 m.backlight=Color("363729")
 m.roughness=1.
 return m
func forest():
 var rng=RandomNumberGenerator.new()
 rng.seed=817
 var evergreen=leaves("res://needles.png")
 for variant in 6:
  var crown=SurfaceTool.new()
  crown.begin(Mesh.PRIMITIVE_TRIANGLES)
  var s=SurfaceTool.new()
  s.begin(Mesh.PRIMITIVE_TRIANGLES)
  var bark="493e35"
  for j in 7:
   var a=Vector3(.31,0,0).rotated(Vector3.UP,j*TAU/7)
   var b=a.rotated(Vector3.UP,TAU/7)
   var h=Vector3.UP*15
   tri(s,a,b,h+a*.17,bark)
   tri(s,h+a*.17,b,h+b*.17,bark)
  for i in range(0,55,2):
   var y=3.82+i*.206
   var a=Vector3.UP*y
   var axis=Vector3.RIGHT.rotated(Vector3.UP,i*2.4+rng.randf()*.5)
   var side=axis.cross(Vector3.UP)
   var b=a+axis*rng.randf_range(.6,1.1)*(16-y)*.32+Vector3.UP*rng.randf_range(-.55,.65)
   tri(s,a-Vector3.UP*.12,b,a+Vector3.UP*.075,bark)
   if i<variant*3 or variant==5:continue
   var reach=clampf((16-y)*.098,.33,1.05)
   var tip=b-Vector3.UP*.47
   plane_leaf(crown,a,tip,side*reach)
   plane_leaf(crown,a,tip,(side*.23+Vector3.UP*.81)*reach)
  s.generate_normals()
  var mesh=s.commit()
  var m=ShaderMaterial.new()
  m.shader=load("res://bark.gdshader")
  mesh.surface_set_material(0,m)
  var boughs
  if variant!=5:
   crown.generate_normals()
   boughs=crown.commit()
   boughs.surface_set_material(0,evergreen)
  var chunks={}
  for i in range(variant,trees.size(),6):
   var a=trees[i]
   var key2=Vector2i((a/48).floor())
   if not chunks.has(key2):chunks[key2]=[]
   chunks[key2].append(Transform3D(Basis(Vector3.UP,i*1.7).scaled(Vector3(1,rng.randf_range(.6,1.7),1)),v(a)))
  for tr in chunks.values():
   cluster(mesh,tr)
   get_child(-1).visibility_range_end=96
   if boughs:
    cluster(boughs,tr)
    get_child(-1).visibility_range_end=92
 var grass=SurfaceTool.new()
 grass.begin(Mesh.PRIMITIVE_TRIANGLES)
 for j in 3:
  var h=Vector3.RIGHT.rotated(Vector3.UP,j*PI/3)*.57
  plane_leaf(grass,Vector3.UP*.27-h,Vector3.UP*.27+h,Vector3.DOWN*.32)
 grass.generate_normals()
 var blades=grass.commit()
 var gm=leaves("res://sedge.png")
 blades.surface_set_material(0,gm)
 for x in range(-105,106,35):
  for z in range(-70,105,35):
   var tr=[]
   for i in 370:
    var a=Vector2(x+rng.randf()*35,z+rng.randf()*35)
    if inside(a) or creek(a) or abs(a.y-24)<2.8 or abs(a.y+44)<2.8 or abs(a.x)<2 or a.distance_to(S)<12:continue
    var scale2=.74+.29*sin(i*3.4+x)+.21*cos(i*.63+z)
    tr.append(Transform3D(Basis(Vector3.UP,i*.73).scaled(Vector3(1.,scale2,1.)),v(a)))
   cluster(blades,tr)
   get_child(-1).visibility_range_end=67
func board(pos,t,size=.014):
 var n=Label3D.new()
 n.text=t
 n.pixel_size=size
 n.font_size=38
 n.position=pos
 n.modulate=Color("cfb785")
 n.outline_size=6
 add_child(n)
func unit(a,t):
 box(v(a,1),Vector3(.32,2,.32))
 box(v(a,1.46),Vector3(1.2,1.13,.43),"a96023")
 box(v(a,1.48)+Vector3.BACK*.23,Vector3(1.06,.88,.04),"131e20")
 board(v(a,1.66)+Vector3.BACK*.258,t,.006)
 for j in 6:box(v(a,1.25)+Vector3(j*.13-.34,0,.26),Vector3(.09,.09,.07),"fd8e32" if j<2 else "606661",1)
 lamp(v(a,2.3)+Vector3.BACK*.8,"ffa657",2,5)
var leaves3=[]
var rain=CPUParticles3D.new()
func register_door_visual(left,right):
 leaves3.append([left,right,left.position.x,right.position.x])
func move_doors(dt):
 for i in leaves3.size():
  var a=leaves3[i]
  for j in 2:
   a[j].position.x=move_toward(a[j].position.x,a[j+2]+((j*2-1)*1.8 if ajar[i] else 0.),dt*6.5)
func cabin():
 preload("res://dwellings.gd").new().homes(self)
 move_doors(1.)
 unit(C,"MED   +   FIRE")
 box(v(C,2.29),Vector3(1.17,.44,.32),"192829")
 board(v(C,2.3)+Vector3.BACK*.18,"LOG     01:12",.0047)
 for j in 2:oval(self,v(C,2.17)+Vector3(-.38+j*.09,0,.17),Vector3(.055,.055,.05),"83ffcb",1.5)
 granite()
func tower(a,lean):
 var center=v(a)+Vector3.FORWARD*5
 for j in [-1,1]:
  for k in [-1,1]:
   var foot=center+Vector3(j*2,0,k*2)
   var tip=center+Vector3(lean*23+j*.65,23,k*.65)
   rod(foot,tip,.15)
   for i in 7:
    var b=foot.lerp(tip,i/7.)
    var c=foot.lerp(tip,(i+1)/7.)
    rod(b,c-Vector3(j*(4-(i+1)*.386),0,0),.065)
    rod(b,c-Vector3(0,0,k*(4-(i+1)*.386)),.065)
 var h=center+Vector3(lean*23,23,0)
 box(h,Vector3(3,.42,3))
 rod(h,h+Vector3.UP*4,.26)
 for j in 8:
  var b=h+Vector3.UP*(1+j%2*1.4)
  rod(b,b+Vector3.BACK.rotated(Vector3.UP,j*PI*.25)*2.6,.25,"776647",self,.94)
 var c="ff2810" if lean else "60eafb"
 red.append(shape(self,SphereMesh.new(),h+Vector3.UP*4,c,3))
 red.append(lamp(h+Vector3.UP*4,c,8,14))
 lamp(center+Vector3(0,5,1),c,6,17)
 unit(a,"•   •   ━")
func oval(parent,pos,size,c,lit=0.):
 var s=SphereMesh.new()
 s.radial_segments=12
 s.rings=7
 var n=shape(parent,s,pos,c,lit)
 n.scale=size
 return n
func decorate():
 seed(119)
 # Reflective steel drums and timber stockpiles double as sight breaks.
 for i in range(15):
  var r=solids[i]
  var a=v(r.get_center())
  var footing=0.
  for j in [r.position,r.end,Vector2(r.end.x,r.position.y),Vector2(r.position.x,r.end.y)]:footing=max(footing,a.y-ground(j))
  if footing>.02:box(a-Vector3.UP*footing*.5,vflat(r.size)+Vector3.UP*(footing+.17),"282824")
  var size=Vector3(r.size.x,0,r.size.y)
  var xaxis=size.x>size.z
  var axis=Vector3.RIGHT if xaxis else Vector3.BACK
  var width=max(size.x,size.z)
  var depth=min(size.x,size.z)
  if (i+1)%3==0:
   box(a+Vector3.UP*1.69,size+Vector3.UP*3.38,"374443")
   for j in range(0,int(width)*3):
    box(a+Vector3.UP*1.72+axis*(j*.333-width/2),Vector3(.11,3.18,.11)+axis.cross(Vector3.UP).abs()*(depth+.06),"526263")
   box(a+Vector3.UP*2.88,size+Vector3(.17,.2,.17),"c4782b",.26)
  elif (i+1)%3==1:
   box(a+Vector3.UP*1.36,size+Vector3.UP*2.72,"382c21")
   for j in 6:
    for k in 6:
     var b=a+axis.cross(Vector3.UP)*depth*(j-2.5)/6+Vector3.UP*(.29+k*.51)
     var off=axis*(width*.5+randf_range(.01,.36))
     rod(b-off,b+off,.294,"5c4330")
     for sign2 in [-1,1]:rod(b+off*sign2,b+(off+axis*.03)*sign2,.22,"b18153")
  else:
   box(a+Vector3.UP*1.36,size+Vector3.UP*2.72,"334043")
   for j in 8:
    oval(self,a+axis*(randf()-.5)*width*.67+Vector3.UP*1.9,Vector3(4.2,randf_range(2.9,4.3),4.2),"444f4b")
 for z in [-44,24]:
  for i in range(-84,90,21):
   var a=v(Vector2(i,z+3.34))
   if abs(i)<3:continue
   rod(a,a+Vector3.UP*1.26,.073)
   box(a+Vector3.UP*1.16,Vector3(.18,.12,.17),"ffbd61",.6)
  for i in 22:box(Vector3(30+i*1.13,.027,z),Vector3(1.08,.05,6.6),"564538")
 for i in range(-68,80,10):
  if abs(i-24)<4 or abs(i+44)<4:continue
  var a=v(Vector2(43+7*sin(i*.085)+4.9,i))
  rod(a,a+Vector3.UP*2.2,.1,"c9bfa2")
  for j in 4:box(a+Vector3.UP*(1.+j*.32),Vector3(.22,.17,.22),"ca4715",.48)
 unit(E,"AUX   POWER")
 unit(N,"ARC   LIGHT")
 for j in [-1,1]:
  var a=v(E)+Vector3(j*3,0,-3)
  rod(a,a+Vector3.UP*8,.46,"476365")
  for h in [1,3,6,7.8]:rod(a+Vector3.UP*h,a+Vector3.UP*(h+.19),.55,"a88650")
  rod(a+Vector3.UP*6,a+Vector3.UP*6+Vector3.LEFT*j*3,.36,"456568")
  for z in [-1,1]:box(a+Vector3.UP*7.4+Vector3.BACK*.5*z,Vector3(.66,.33,.1),"7dffed",2.)
 flood=lamp(v(E,6),"69efee",5,21)
 box(v(E,1.7)+Vector3.FORWARD*3,Vector3(5,3.4,2),"28575b")
 for j in 10:box(v(E,.6+j*.22)+Vector3.FORWARD*1.95,Vector3(4,.11,.12),"141d27")
 for i in 36:
  var a=v(S)+Vector3.RIGHT.rotated(Vector3.UP,i*TAU/36)*10.
  box(a+Vector3.UP*.02,Vector3(.29,.04,1.74),"d8c894",.26).rotation.y=i*TAU/36
  if i%3==0:
   ring.append(oval(self,a+Vector3.UP*.31,Vector3(.4,.47,.4),"57ffe2",2))
   if i%9==0:lampposts.append(lamp(a+Vector3.UP*1.4,"78fff0",4,10))
 for j in [-1,1]:
  box(v(S,.02)+Vector3.RIGHT*2*j,Vector3(1,.04,8),"d8c894",.22)
  var a=v(N)+Vector3.RIGHT*j*4
  rod(a,a+Vector3.UP*5,.17,"513827")
  oval(self,a+Vector3.UP*5,Vector3(.56,.72,.56),"ffad54",2)
 box(v(S,.021),Vector3(4,.04,1),"d8c894",.2)
 lamp(v(N,4),"ffac53",4,15)
 spotlight=SpotLight3D.new()
 add_child(spotlight)
 spotlight.spot_range=55
 spotlight.spot_angle=16
 spotlight.light_color=Color("ffe5a6")
 spotlight.light_energy=24
 spotlight.position=v(N,3)
 add_child(boat_node)
 boat_node.position=Vector3(0,0,-99)
 box(Vector3.ZERO,Vector3(9,1.9,3),"ca511c",0.,boat_node)
 box(Vector3(0,1.46,0),Vector3(4,2,2.6),"b7b4ab",0.,boat_node)
 for i in 4:box(Vector3(i-.5,1.83,1.36),Vector3(.89,.75,.09),"ffe3a8",1.6,boat_node)
 oval(boat_node,Vector3(0,2.7,0),Vector3(.36,.36,.36),"ff280d",2.)
 add_child(rotor)
 rotor.add_child(blades_node)
 blades_node.position.y=2
 oval(rotor,Vector3.ZERO,Vector3(3,2.9,6),"202732")
 oval(rotor,Vector3(0,.19,1.49),Vector3(2.92,2.15,3.44),"748692")
 rod(Vector3.ZERO,Vector3(0,.84,-7),.75,"24303a",rotor,.27)
 rod(Vector3(0,.83,-6.8),Vector3(0,2.35,-7.4),.34,"a84221",rotor)
 rod(Vector3.UP,Vector3.UP*2,.15,"192027",rotor)
 for j in [-1,1]:
  rod(Vector3(j,.2,0),Vector3(j*1.49,-2,0),.09,"192027",rotor)
  rod(Vector3(j*1.49,-2,-2),Vector3(j*1.49,-2,2),.09,"192027",rotor)
  oval(rotor,Vector3(j*1.43,0,.32),Vector3(.26,.28,.29),"ff2209" if j<0 else "55ffc3",3)
 for i in 2:box(Vector3.ZERO,Vector3(13,.06,.26),"192027",0.,blades_node).rotation.y=i*PI*.5
 for i in 5:
  flamelights.append(lamp(Vector3.ZERO,"ff330d",9,15))
  flaresprites.append(oval(self,Vector3.ZERO,Vector3(.19,.47,.19),"ffa24c",3))

var radio_body=Node3D.new()
var leds=[]
var bulbs=[]
var arc=Node3D.new()
var smoke=[]
func detail():
 # Handset, knurled dials and separate flare indicators.
 cam.add_child(radio_body)
 radio_body.position=Vector3(.35,-.29,-.465)*.32
 radio_body.scale=Vector3.ONE*.32
 box(Vector3.ZERO,Vector3(.168,.31,.09),"1e292c",.16,radio_body)
 box(Vector3(0,.024,.002),Vector3(.173,.208,.095),"76502c",.22,radio_body)
 box(Vector3(0,.025,.006),Vector3(.155,.202,.096),"213138",.36,radio_body)
 for i in 7:box(Vector3(0,-.048+.011*i,.057),Vector3(.117,.006,.006),"090f13",0.,radio_body)
 box(Vector3(0,.087,.055),Vector3(.118,.044,.004),"10312e",.75,radio_body)
 for i in 5:leds.append(box(Vector3(-.044+i*.022,.087,.059),Vector3(.014,.02,.004),"ffb34d",2.,radio_body))
 for i in [-1,1]:rod(Vector3(.046*i,.148,0),Vector3(.046*i,.18,0),.018,"141719",radio_body)
 rod(Vector3(.046,.17,0),Vector3(.046,.345,0),.008,"101618",radio_body,.005)
 rod(Vector3(.046,.338,0),Vector3(.046,.346,0),.008,"f79533",radio_body)
 for i in 3:oval(radio_body,Vector3(.077,-.054*i-.022,.018),Vector3(.068,.055,.111),"302b29")
 for child in radio_body.get_children():child.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 # Pier cleats, rope rails, raised pier lamp and driftwood.
 for i in 24:box(Vector3(0,.037,-76+i*.49),Vector3(9.5,.072,.455),"765641" if i%2 else "5d483a")
 for side in [-1,1]:
  for i in 5:
   var a=Vector3(side*4.5,1.21,-76+i*2.72)
   rod(a-Vector3.UP*1.49,a,.16,"584635")
   rod(a-Vector3.UP*.16,a-Vector3.UP*.04,.17,"e8cb93",self)
   if i<4:
    rod(a,a+Vector3(0,-.3,1.36),.036,"a89675")
    rod(a+Vector3(0,-.3,1.36),a+Vector3.BACK*2.72,.036,"a89675")
  for j in 9:
   var a=Vector3(side*randf_range(12,66),.02,randf_range(-86,-75))
   rod(a,a+Vector3(randf_range(-3,3),.07,4),randf_range(.1,.27))
 add_child(arc)
 arc.position=v(N,2.65)
 rod(v(N,1.8),v(N,2.65),.105)
 rod(Vector3.BACK*.31,Vector3.FORWARD*.35,.36,"444444",arc,.55)
 rod(Vector3.FORWARD*.34,Vector3.FORWARD*.38,.51,"cccaa0",arc)
 for h in range(0,14,2):
  var a=v(W)+Vector3(.14*-h,h,-3)
  box(a,Vector3(.6,.12,.14),"fa4928",1.)
 for i in 4:
  var a=v(Vector2(-72+i*2.8,-19),1)
  rod(a-Vector3.UP,a,.085,"78756a")
  box(a,Vector3(.18,.16,.18),"ff4f29",1.55)
 # Emergency beacons and sparks.
 for i in 5:
  var s=CPUParticles3D.new()
  add_child(s)
  var b=BoxMesh.new()
  b.size=Vector3(.02,.068,.02)
  b.material=mat("ff9919",2.5)
  s.mesh=b
  s.amount=45
  s.lifetime=1.25
  s.direction=Vector3.UP
  s.spread=29
  s.initial_velocity_min=1.2
  s.initial_velocity_max=4.2
  s.gravity=Vector3(1.1,-2.3,0)
  smoke.append(s)

func shoreline():
 # Disabled launch with three life vests, across the drowned woods.
 var wreck=Node3D.new()
 add_child(wreck)
 wreck.position=Vector3(19,-.41,-96)
 wreck.rotation.z=-.12
 box(Vector3.ZERO,Vector3(15,2.3,4.6),"6a372a",.0,wreck)
 box(Vector3(0,.92,0),Vector3(15.2,.25,4.7),"e0a530",.4,wreck)
 box(Vector3(0,2,0),Vector3(9,2.7,4),"586570",0.,wreck)
 for i in 6:box(Vector3(i*1.4-3.5,2.28,2.03),Vector3(1.19,1.25,.07),"121f29",0.,wreck)
 box(Vector3(0,3.35,0),Vector3(10,.22,4.5),"bab2a1",0.,wreck)
 rod(Vector3(-5,0,0),Vector3(-6,8.5,0),.08,"b9a899",wreck)
 for i in 3:
  var a=Vector3(-1.3+i*1.13,3.4,1)
  var scale2=1. if i==0 else .68
  rod(a,a+Vector3.UP*.84*scale2,.17,"16212b",wreck)
  oval(wreck,a+Vector3.UP*1.11*scale2,Vector3(.55,.78,.42)*scale2,"ff630e",.7)
  oval(wreck,a+Vector3.UP*1.63*scale2,Vector3(.32,.38,.34)*scale2,"4c3224")
  if i==0:rod(a+Vector3.UP*1.31,a+Vector3(-.58,2.16,0),.1,"ff9b28",wreck)
 for i in 35:
  var a=Vector3(randf_range(-82,81),0,randf_range(-123,-82))
  if abs(a.x)<8 or abs(a.x-19)<9:continue
  rod(a,a+Vector3(randf_range(-2,2),randf_range(1,8),0),.28,"262122",self,.09)
 for i in 15:
  var q=Vector3(-142+i*20,-2,randf_range(-152,-133))
  rod(q,q+Vector3.UP*randf_range(12,38),32,"132735",self,5.)

 cam.add_child(rain)
 rain.local_coords=false
 rain.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
 rain.emission_box_extents=Vector3(9,.3,9)
 rain.position=Vector3(0,7,-4)
 rain.amount=620
 rain.direction=Vector3(-.16,-1,0)
 rain.spread=3.
 rain.initial_velocity_min=10
 rain.initial_velocity_max=14
 rain.lifetime=1.
 var b=BoxMesh.new()
 b.size=Vector3(.009,.21,.008)
 b.material=mat("70909e",.27)
 rain.mesh=b
 rain.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func undertow():
 # Incoming water has trapped the old cable ferry against the cypress roots.
 var rng=RandomNumberGenerator.new()
 rng.seed=332
 for side in [-1,1]:
  for z in range(-70,79,2):
   if abs(z-24)<5 or abs(z+44)<5:continue
   var a=v(Vector2(43+sin(z*.085)*7+side*5.22,z))
   if z%6==0:
    var b=a+Vector3(0,2.47,0)
    rod(a,b,.06,"735f42")
    rod(b,b+Vector3.UP*.28,.11,"bd4b1c")
   for j in 4:
    var b=a+Vector3(rng.randf_range(-.9,.9),0,rng.randf_range(-1,1))
    var c=b+Vector3(rng.randf_range(-.22,.22),rng.randf_range(.65,1.55),.17)
    rod(b,c,.018,"717248",self,.012)
    rod(c,c+Vector3.UP*.22,.041,"775332")
   if z%4==0:
    oval(self,a+Vector3(.4*side,-.16,0),Vector3(1.82,.86,2.71),"455349")
 var pole=v(Vector2(39.8,2))
 rod(pole,pole+Vector3(-.26,4.31,0),.158,"5a493a")
 strand(self,[pole+Vector3(-.26,4.1,0),Vector3(44,3.13,2),Vector3(49,3.93,2),Vector3(55,6,2)],[.037,.03,.03,.031],"34352f")
 for j in range(6):
  var q=Vector3(42+j*1.75,3.13+pow(j-1.32,2)*.12,2)
  rod(q,q+Vector3.DOWN*.42,.012)
  oval(self,q+Vector3.DOWN*.51,Vector3(.18,.24,.18),"ffae46",2)
 lamp(Vector3(48,2.21,2),"ff913b",5.,12)
 lamp(Vector3(41,2,5),"f8964f",4.3,11)
 # West grove. A line of drowned survey flags terminates at the fallen timber.
 for i in 12:
  var a=v(Vector2(-55+i*.38,-4-i*2.17))
  var b=a+Vector3(.4*sin(i*3),1.31+.25*cos(i*4),0)
  rod(a,b,.038,"655942")
  for k in 4:
   var q=b+Vector3(k*.087,-k*.032,.044*sin(k*2+i))
   box(q,Vector3(.115,.18,.029),"d95114",.24).rotation.z=-.34
 for i in 3:
  var a=v(Vector2(-57+i*1.15,-30),.39)
  box(a,Vector3(.47,.73,.45),"2e372e")
  box(a+Vector3.UP*.21,Vector3(.5,.19,.48),"d28c39",.23)
 lamp(Vector3(-56,1.49,-28),"ff7336",5.3,12)
 lamp(Vector3(-48,2.6,-21),"729caf",3.6,13)
 # Thin sheets of ground mist, depth faded where they meet trunks.
 var haze=ShaderMaterial.new()
 haze.shader=load("res://mist.gdshader")
 var quad=QuadMesh.new()
 quad.size=Vector2(27,2.2)
 for i in 125:
  var n=MeshInstance3D.new()
  n.mesh=quad
  n.material_override=haze
  n.position=Vector3(rng.randf_range(-89,89),.51,rng.randf_range(-75,75))
  n.visibility_range_end=58
  n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  add_child(n)
func vflat(a):return Vector3(a.x,0.,a.y)
func granite():
 var rng=RandomNumberGenerator.new()
 rng.seed=582
 var rock=ShaderMaterial.new()
 rock.shader=load("res://shale.gdshader")
 for r in rocks:
  var base=v(r.get_center())
  var h=rng.randf_range(3.8,5.3)
  for j in 5:
   var st=SurfaceTool.new()
   st.begin(Mesh.PRIMITIVE_TRIANGLES)
   var pts=PackedVector3Array()
   var small=j>0
   var side=Vector3(cos(PI*j*.5)*r.size.x*.30,0,sin(PI*j*.5)*r.size.y*.30) if small else Vector3.ZERO
   var width=.19 if small else .498
   var tall=h*(rng.randf_range(.31,.7) if small else 1.)
   for k in range(3):
    for i in 10:
     var ang=TAU*i/10+.15*k
     var t=Vector3(clampf(cos(ang)*1.33,-1.,1.)*r.size.x,0,clampf(sin(ang)*1.33,-1.,1.)*r.size.y)
     pts.append(side+t*width*[.94,1.,.71][k]*rng.randf_range(.94,1.016)+Vector3.UP*[-2.,tall*rng.randf_range(.43,.86),tall*rng.randf_range(.86,1.05)][k])
   for i in 10:
    var j2=(i+1)%10
    for o in [0,10]:
     for t in [i,j2,i+10,j2,j2+10,i+10]:st.add_vertex(pts[t+o])
    for t in [pts[20+i],pts[20+j2],side+Vector3.UP*tall]:st.add_vertex(t)
   st.generate_normals()
   var n=MeshInstance3D.new()
   n.mesh=st.commit()
   n.material_override=rock
   n.position=base
   add_child(n)
 for a in [Vector2(-9,22),Vector2(26,19),Vector2(-58,-5),Vector2(-39,-33)]:
  for j in 4:
   var d=1.-.17*j
   oval(self,v(a,.15+.29*j)+Vector3(.07*sin(j),0,0),Vector3(d,.36,d*.89),"797366" if j!=2 else "cc6b2a",.14 if j==2 else 0.)
 for i in range(23):
  var origin=Vector2(-3.2-.63*i,21.7+sin(i*.17)*1.4)
  var a=origin+Vector2(0,.14 if i%2 else -.14)
  box(v(a,.018),Vector3(.32,.024,.132),"291c10").rotation.y=cos(i*.51)*.25
