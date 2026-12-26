extends Node3D
const BASE=Vector2(0,20)
const WEST=Vector2(-145,-110)
const EAST=Vector2(150,-90)
var p=Vector2(0,180)
var yaw=0.0
var pitch=0.0
var cam=Camera3D.new()
var phase=0
var clock=0.0
var tape=0.0
var breath=10.0
var stride=0.0
var paused=false
var trees=[]
var status=Label.new()
var sites=[BASE,BASE,WEST,EAST]
var tasks=["Find Eli at the warden’s cabin","Listen to the logger","Pair test horn  •  West","Restore evacuation  •  East levee"]
func v(a,h=0.0):
 return Vector3(a.x,h,a.y)
func _ready():
 get_tree().auto_accept_quit=false
 seed(152)
 add_child(cam)
 cam.current=true
 cam.fov=76
 add_child(status)
 status.position=Vector2(40,50)
 status.add_theme_font_size_override("font_size",22)
 for i in 1700:
  var a=Vector2(randf_range(-220,220),randf_range(-200,205))
  if min(a.distance_to(BASE),a.distance_to(EAST),a.distance_to(WEST))<19 or water(a) or abs(a.x)<4 or abs(a.x-150)<7: continue
  trees.append(a)
 world()
 setup()
 Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
func water(a):
 return abs(a.x-150)>5 and abs(a.y+48-10*sin(a.x*0.036))<9
func _input(e):
 if closing:return
 if e is InputEventKey and e.pressed and not e.echo:
  if e.keycode==KEY_B:bright=!bright
  if e.keycode==KEY_M:AudioServer.set_bus_mute(0,not AudioServer.is_bus_mute(0))
  if e.keycode==KEY_F11:DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
  if e.keycode==KEY_BRACKETLEFT:sensitivity=max(.0006,sensitivity-.00025)
  if e.keycode==KEY_BRACKETRIGHT:sensitivity=min(.006,sensitivity+.00025)
  if paused and e.keycode==KEY_X:finish()
  if title and e.keycode==KEY_ENTER:
   title=false
   return
  if title and e.keycode==KEY_ESCAPE:finish()
  if title:return
  if e.keycode==KEY_ESCAPE:
   menu.get_child(3).text="W A S D    move       Mouse    look       E    use       Shift    sprint       Ctrl    tread softly       Q    lure\nB    brightness       [   ]    sensitivity       M    mute       F11    fullscreen"
   menu.get_child(4).text="ESC     Resume                 X     Quit"
   paused=!paused
   for node in get_children():
    if node is AudioStreamPlayer or node is AudioStreamPlayer3D:node.stream_paused=paused
   for item in [status,info,near,radio]:item.visible=not paused
   Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED
  if paused:return
  if e.keycode==KEY_E:use()
  if e.keycode==KEY_Q:ping()
  if e.keycode==KEY_R and phase>=4:finish(true)
 if e is InputEventMouseMotion and not paused and not title:
  yaw+=e.relative.x*sensitivity
  pitch=clamp(pitch-e.relative.y*sensitivity,-1.4,1.4)
func use():
 if phase>=4 or p.distance_to(sites[phase])>4:return
 if phase==0:
  phase=1
  beast=Vector2(-8,31)
 elif phase==2:
  phase=3
  route=0
  ping()
 elif phase==3:phase=4
func key(k):return int(Input.is_key_pressed(k))
func _physics_process(dt):
 if closing:return
 if title or paused:
  menu.visible=true
  return
 menu.visible=false
 if phase<4:
  yaw+=(key(KEY_RIGHT)-key(KEY_LEFT))*dt*1.7
  var move=Vector2(key(KEY_D)-key(KEY_A),key(KEY_S)-key(KEY_W)).normalized().rotated(yaw)
  step(dt,move,key(KEY_SHIFT)>0,key(KEY_CTRL)>0)
  status.text=tasks[phase]+"   "+str(roundi(p.distance_to(sites[phase])))+" m" if phase<4 else ""
 else:status.text=("Ferry clear" if phase==4 else "Missing")+"    R • Retry"
 presentation(dt)
 cam.position=v(p,1.68+sin(stride)*0.024)
 cam.rotation=Vector3(pitch,-yaw,0)
func step(dt,move,fast,soft):
 clock+=dt
 if phase==1:
  tape+=dt
  if tape>6:beast=Vector2(-8,31).lerp(Vector2(-24,44),minf(1,(tape-6)/11))
  if tape>=17:phase=2
 var run=fast and not exhausted and breath>0 and not soft and move!=Vector2.ZERO
 breath=clamp(breath+dt*(-1 if run else 0.42),-0.1,10)
 if breath<=0:exhausted=true
 if breath>=4:exhausted=false
 var speed=(4.9 if run else (1.05 if soft else 1.95))*(0.75 if water(p) else 1.0)
 var q=p+move*speed*dt
 for a in trees:
  if q.distance_squared_to(a)<0.49:q=a+(q-a).normalized()*0.7
 if abs(q.x)<7 and q.y<17 and q.y>7:
  if abs(p.x)>=7:q.x=p.x
  else:q.y=p.y
 p=q.clamp(Vector2(-195,-177),Vector2(195,192))
 stride+=speed*dt*move.length()*4
 stalk(dt,run,soft,move!=Vector2.ZERO)

var exhausted=false
var beast=Vector2(-24,44)
var target=Vector2.ZERO
var hunt=0.0
var heard=0.0
var notice=0.0
var sight_delay=0.0
var sound_delay=0.0
var lure=0.0
var cooldown=0.0
var exposure=0.0
var hunts=0
var losses=0
var route=0
var noise=0
var patrol=[Vector2(-56,-17),Vector2(-105,-60),WEST,Vector2(-82,-142),Vector2(-45,-41)]
var sweep=[Vector2(-25,-95),Vector2(60,-45),Vector2(117,-110),Vector2(170,-70),Vector2(64,-150),Vector2(-60,-95),WEST]
func clear_view():
 if Geometry2D.segment_intersects_segment(p,beast,Vector2(-7,17),Vector2(7,17))!=null:return false
 for a in trees:
  if a.distance_squared_to(p)<900 and Geometry2D.get_closest_point_to_segment(a,p,beast).distance_squared_to(a)<0.20:return false
 return true
func ping():
 if phase==3 and cooldown<=0:
  play("horn",WEST,0,1.0,120)
  lure=15
  cooldown=65
  heard=0
  if hunt>0:losses+=1
  hunt=0
  notice=0
func stalk(dt,run,soft,moving):
 noise=0 if not moving else (53 if run else (4 if soft else 15))
 if moving:noise+= (30 if water(p) else (8 if abs(p.x-150)<6 else 0))
 sound_delay-=dt
 var foot=moving and sound_delay<=0
 if foot:
  play("splash" if water(p) else "step",null,-18 if soft else (-6 if run else -12),randf_range(.84,1.13))
  sound_delay=0.33 if run else (0.84 if soft else 0.53)
 if phase<2:return
 var d=p.distance_to(beast)
 cooldown=max(0,cooldown-dt)
 lure=max(0,lure-dt)
 sight_delay-=dt
 var seen=false
 if sight_delay<=0:
  sight_delay=0.2
  seen=d<(5 if soft else 17) and clear_view()
 var listen=foot and noise>d and (d<9 or clear_view() or noise*0.38>d)
 if lure>0 and d>6:
  target=WEST
  notice=0
 elif listen or seen or d<3:
  if seen or hunt<=0 or beast.distance_to(target)<6 or d<6:target=p if seen or d<6 else p.move_toward(beast,6.0)
  heard=5.5
  notice+=0.65 if listen else 0.43
  if notice>=1.5 or d<4:
   if hunt<=0:
    play("cry",beast,1,1,45)
    hunts+=1
    exposure=min(1.25,exposure+0.22)
   hunt=4.5
   lure=0
 else:notice=max(0,notice-dt*0.32)
 if hunt>0 and hunt<=dt:losses+=1
 hunt=max(0,hunt-dt)
 heard=max(0,heard-dt)
 if lure<=0 and hunt<=0 and heard<=0:
  var path=patrol if phase==2 else sweep
  target=path[route%path.size()]
  if beast.distance_to(target)<2:route+=1
 var pace=3.84+exposure if hunt>0 else (3.75 if lure>0 or heard>0 else 2.85)
 beast=beast.move_toward(target,pace*dt)
 if beast.distance_to(p)<1.7:phase=5

var env=Environment.new()
var light=SpotLight3D.new()
var red=[]
var creature=Node3D.new()
var mouth
var limbs=[]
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
 env.background_mode=Environment.BG_SKY
 env.sky=Sky.new()
 var sky=ProceduralSkyMaterial.new()
 sky.sky_top_color=Color("061122")
 sky.sky_horizon_color=Color("74939c")
 sky.sky_curve=0.38
 sky.ground_horizon_color=sky.sky_horizon_color
 env.sky.sky_material=sky
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("9bb3cc")
 env.ambient_light_energy=0.48
 env.fog_enabled=true
 env.fog_light_color=Color("405e72")
 env.fog_density=0.017
 env.fog_sky_affect=0.28
 var sun=DirectionalLight3D.new()
 sun.rotation_degrees=Vector3(-24,155,0)
 sun.light_color=Color("a9ccef")
 sun.light_energy=0.58
 sun.shadow_enabled=true
 sun.directional_shadow_max_distance=48
 add_child(sun)
 cam.add_child(light)
 light.light_color=Color("ffe9c5")
 light.spot_range=32
 light.spot_angle=32
 light.spot_angle_attenuation=2.8
 light.light_energy=5
 light.position=Vector3(0.23,-0.19,0)
 var floor_node=box(Vector3(0,-0.1,0),Vector3(550,0.2,550))
 var sm=ShaderMaterial.new()
 sm.shader=load("res://silt.gdshader")
 floor_node.material_override=sm
 forest()
 cabin()
 tower(WEST,-0.14)
 tower(EAST,0.0)
 for i in range(-195,196,13):
  var z=-48+10*sin(i*0.036)
  for j in [-1,1]:
   var a=Vector3(i,0,z+9*j)
   rod(a,a+Vector3.UP*2.4,0.085,"b0aaa0")
   for h in 4:box(a+Vector3.UP*(1.2+h*0.29),Vector3(.19,.14,.19),"be3516",0.24)
 for i in range(30,190,15):
  var a=Vector3(2.9*sin(i),0,i)
  rod(a,a+Vector3.UP*1.45,.047)
  for j in 5:
   box(a+Vector3(j*.098,1.32-j*.037,.025*sin(j)),Vector3(.11,.16,.035),"ff5108",.52).rotation.z=-.35
 for i in range(-170,193,9):
  box(Vector3(150,.012,i),Vector3(.15,.021,3),"b3a273")
  for j in [-1,1]:
   box(Vector3(150+j*5,.5,i),Vector3(.12,1,.12))
   box(Vector3(150+j*5,.9,i),Vector3(.14,.1,.14),"efdba7",.65)
 monster()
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
func forest():
 var rng=RandomNumberGenerator.new()
 rng.seed=817
 for variant in 6:
  var s=SurfaceTool.new()
  s.begin(Mesh.PRIMITIVE_TRIANGLES)
  var bark="493e35"
  for j in 7:
   var a=Vector3(.31,0,0).rotated(Vector3.UP,j*TAU/7)
   var b=a.rotated(Vector3.UP,TAU/7)
   var h=Vector3.UP*15
   tri(s,a,b,h+a*.17,bark)
   tri(s,h+a*.17,b,h+b*.17,bark)
  for i in 55:
   var y=2.5+i*.23
   var a=Vector3.UP*y
   var axis=Vector3.RIGHT.rotated(Vector3.UP,i*2.4+rng.randf()*.5)
   var side=axis.cross(Vector3.UP)
   var b=a+axis*rng.randf_range(.6,1.1)*(16-y)*.32+Vector3.UP*rng.randf_range(-.55,.65)
   tri(s,a-Vector3.UP*.12,b,a+Vector3.UP*.075,bark)
   if i<variant*3 or variant==5:continue
   var color=["243b34","172f2c","1d3329","39483b"][i%4]
   for j in 6:
    var f=a.lerp(b,j/6.0)
    var edge=f+side*(1-j*.12)*(.92 if j%2 else -.92)
    tri(s,f+Vector3.UP*.42,edge-Vector3.UP*.63,b,color)
    tri(s,f+Vector3.UP*.42,edge-Vector3.UP*.63,a,color)
  s.generate_normals()
  var mesh=s.commit()
  var m=StandardMaterial3D.new()
  m.vertex_color_use_as_albedo=true
  m.cull_mode=BaseMaterial3D.CULL_DISABLED
  mesh.surface_set_material(0,m)
  var chunks={}
  for i in range(variant,trees.size(),6):
   var a=trees[i]
   var key2=Vector2i((a/48).floor())
   if not chunks.has(key2):chunks[key2]=[]
   chunks[key2].append(Transform3D(Basis(Vector3.UP,i*1.7).scaled(Vector3(1,rng.randf_range(.6,1.7),1)),v(a)))
  for tr in chunks.values():
   cluster(mesh,tr)
   get_child(-1).visibility_range_end=148
 var grass=SurfaceTool.new()
 grass.begin(Mesh.PRIMITIVE_TRIANGLES)
 for j in 14:
  var a=Vector3(rng.randf_range(-.52,.52),0,rng.randf_range(-.52,.52))
  tri(grass,a,a+Vector3(.09,0,.03),a+Vector3(rng.randf_range(-.2,.2),rng.randf_range(.21,.74),.05),"6c683e")
 grass.generate_normals()
 var blades=grass.commit()
 var gm=mat("777350")
 gm.cull_mode=BaseMaterial3D.CULL_DISABLED
 blades.surface_set_material(0,gm)
 for x in range(-210,200,35):
  for z in range(-180,195,35):
   var tr=[]
   for i in 340:
    var a=Vector2(x+rng.randf()*35,z+rng.randf()*35)
    if water(a) or abs(a.x-150)<5 or abs(a.x)<2:continue
    tr.append(Transform3D(Basis(Vector3.UP,i*.73),v(a)))
   cluster(blades,tr)
   get_child(-1).visibility_range_end=50
func board(pos,t,size=.014):
 var n=Label3D.new()
 n.text=t
 n.pixel_size=size
 n.font_size=38
 n.position=pos
 n.modulate=Color("ffecb9")
 n.outline_size=6
 add_child(n)
func unit(a,t):
 box(v(a,1),Vector3(.32,2,.32))
 box(v(a,1.46),Vector3(1.2,1.13,.43),"a96023")
 box(v(a,1.48)+Vector3.BACK*.23,Vector3(1.06,.88,.04),"131e20")
 board(v(a,1.66)+Vector3.BACK*.258,t,.006)
 for j in 6:box(v(a,1.25)+Vector3(j*.13-.34,0,.26),Vector3(.09,.09,.07),"fd8e32" if j<2 else "606661",1)
 lamp(v(a,2.3)+Vector3.BACK*.8,"ffa657",2,5)
func cabin():
 box(Vector3(0,2.6,12),Vector3(13,5.2,9),"412c21")
 for j in 24:
  box(Vector3(0,.1+j*.217,16.53),Vector3(13.12,.20,.15),"643d28" if j%2 else "553728")
 for i in [-1,1]:
  box(Vector3(i*3.6,6.44,12),Vector3(8,.32,10.6),"1d2128").rotation.z=-i*.38
  for j in 12:box(Vector3(0,5.25+j*.215,16.48),Vector3(13-j*1.08,.2,.18),"452a1c")
  box(Vector3(i*3.9,2.76,16.65),Vector3(2.5,2.13,.18),"241f1c")
  for x in 4:
   for y in 3:box(Vector3(i*3.9-.85+x*.56,2.16+y*.59,16.76),Vector3(.49,.53,.04),"ff9237" if i<0 else "253537",.96 if i<0 else 0)
  for j in 2:
   var x=i*(2.4+3.6*j)
   box(Vector3(x,1.92,18.7),Vector3(.2,3.84,.2),"5c4536")
   box(Vector3(x,1.7,18.7),Vector3(.23,.16,.23),"e45c21",.65)
 box(Vector3(0,4.16,17.98),Vector3(13.9,.22,3.6),"25272a").rotation.x=.18
 box(Vector3(-4.9,5,11),Vector3(1,6,1),"494139")
 box(Vector3(0,1.64,16.77),Vector3(1.7,3.26,.25),"29251d")
 box(Vector3(0,3.48,17.35),Vector3(1.1,.11,.19),"ffcc75",2)
 lamp(Vector3(0,3.12,18),"ffb457",4,11)
 lamp(Vector3(-4,2.5,17.35),"ff8636",2,9)
 board(Vector3(0,2.85,16.94),"WARDEN   /   06",.006)
 unit(BASE,"VOX   01:46")
 box(Vector3(2.4,1.39,18.92),Vector3(.74,1.28,.33),"f05609",.35)
 box(Vector3(2.4,1.39,18.93),Vector3(.75,.14,.34),"ffe492",.6)
 board(Vector3(2.4,1.74,19.1),"ELI",.005)
 for j in [-1,1]:box(Vector3(2.4+.49*j,1.56,18.95),Vector3(.25,1,.32),"e8560a",.25).rotation.z=.31*j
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
 unit(a,"TEST   W" if lean else "EVAC   E")
func monster():
 add_child(creature)
 var black="0b090b"
 rod(Vector3(0,1.75,0),Vector3(0,3.52,.15),.19,black,creature,.47)
 for j in [-1,1]:
  for k in [0,1]:
   var pivot=Node3D.new()
   pivot.position=Vector3(j*(.19+.32*k),1.9+k*1.52,.12)
   creature.add_child(pivot)
   limbs.append(pivot)
   var joint=Vector3(j*(.17+.23*k),-1.1-k*.4,.42-k*.94)
   var claw=Vector3(j*(.23+.28*k),-1.9-k*1.3,.16+k*.72)
   rod(Vector3.ZERO,joint,.15,black,pivot,.079)
   rod(joint,claw,.091,black,pivot,.045)
   if k:
    for i in 4:rod(claw,claw+Vector3(i*.057-.1,-.47,.16*i),.034,black,pivot,.009)
 rod(Vector3(0,3.34,.16),Vector3(0,3.83,.64),.17,black,creature)
 var head=shape(creature,SphereMesh.new(),Vector3(0,3.82,.72),"bbb399")
 head.scale=Vector3(.54,.44,.52)
 mouth=shape(creature,SphereMesh.new(),Vector3(0,3.76,.89),"0c0505")
 mouth.scale=Vector3(.36,.33,.28)
 for j in [-1,1]:box(Vector3(j*.114,3.955,.922),Vector3(.064,.024,.055),"ffdda2",2,creature)

var title=true
var bright=false
var sensitivity=.002
var menu=ColorRect.new()
var veil=ColorRect.new()
var radio
var info
var near
var endtime=0.0
var beat=0.0
var voice=0
var next_call=48.0
var echo=0.0
var sounds={}
var storm
var hush=false
func play(id,place=null,db=0,rate=1.0,radius=18):
 if not sounds.has(id):return
 var node
 if place==null:
  node=AudioStreamPlayer.new()
 else:
  node=AudioStreamPlayer3D.new()
  node.position=v(place,2.5)
  node.unit_size=radius
  node.max_distance=radius*4
  node.attenuation_filter_cutoff_hz=5000
 node.stream=sounds[id]
 node.volume_db=db
 node.pitch_scale=rate
 add_child(node)
 node.finished.connect(node.queue_free)
 node.play()
 return node
func label(parent,pos,size_px,center=false):
 var l=Label.new()
 l.position=pos
 l.add_theme_font_size_override("font_size",size_px)
 l.add_theme_color_override("font_color",Color("ece6d7"))
 l.add_theme_constant_override("outline_size",5)
 l.add_theme_color_override("font_outline_color",Color("03090ad0"))
 if center:
  l.size.x=1280
  l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 parent.add_child(l)
 return l
func setup():
 for id in ["wind","horn","call","safe","dispatch","cry","kill","step","splash","thud"]:
  sounds[id]=load("res://"+id+".wav")
 sounds.wind.loop_mode=AudioStreamWAV.LOOP_FORWARD
 sounds.wind.loop_end=int(sounds.wind.get_length()*sounds.wind.mix_rate)
 storm=play("wind",null,-10)
 veil.size=Vector2(1280,720)
 veil.material=ShaderMaterial.new()
 veil.material.shader=load("res://vignette.gdshader")
 add_child(veil)
 status.queue_free()
 status=label(self,Vector2(40,30),20)
 radio=label(self,Vector2(0,590),24,true)
 info=label(self,Vector2(40,660),18)
 near=label(self,Vector2(0,420),23,true)
 add_child(menu)
 menu.color=Color("040b116a")
 menu.size=Vector2(1280,720)
 label(menu,Vector2(74,79),19).text="LOWER  KETTLE     /     FLOOD SERVICE                                  02 : 11"
 label(menu,Vector2(70,126),58).text="WHEN THE SIRENS STOP"
 label(menu,Vector2(75,244),24).text="The evacuation line went dead. Your partner Eli never checked in.\nFollow the orange trail to his cabin. Bring him back."
 label(menu,Vector2(75,368),20).text="W A S D    move       Mouse    look       E    use       Shift    sprint       Ctrl    tread softly\nB    brightness       [   ]    sensitivity       M    mute       F11    fullscreen"
 label(menu,Vector2(75,562),24).text="ENTER     Start shift                 ESC     Quit"
 cam.position=v(p,1.68)
 creature.visible=false
func bearing(a):
 var b=fposmod(rad_to_deg(a.angle())+90,360)
 return ["N","NE","E","SE","S","SW","W","NW"][roundi(b/45.0)%8]+"  %03d°"%(roundi(b)%360)
func presentation(dt):
 var d=beast.distance_to(p)
 var danger=clamp(1-d/34.,0.,1.) if phase>=2 else 0.
 if phase==5:danger=1
 veil.material.set_shader_parameter("danger",danger)
 var flash=pow(max(0.,cos(clock*.255)),140.)
 env.ambient_light_energy=(.84 if bright else .40)+flash*1.1
 env.fog_light_energy=(1.35 if bright else .88)+flash*.68
 light.light_energy=8 if bright else 4
 for i in 2:
  var on=sin(clock*2.9+i*3)>.35
  red[i*2].visible=on
  red[i*2+1].light_energy=12 if on else 0
 creature.visible=phase>=2 or tape>=5.6
 creature.position=v(beast,abs(sin(clock*5))*.11)
 creature.rotation.y=atan2(p.x-beast.x,p.y-beast.y)
 for j in 4:limbs[j].rotation.x=.37*sin(clock*(8 if hunt>0 else 4)+[0,PI,PI,0][j])
 mouth.scale.y=.26+.11*sin(clock*6)
 if phase>=4:
  ending(dt)
  return
 var delta=sites[phase]-p
 var range_m=roundi(delta.length())
 status.text="06    /    "+bearing(Vector2.UP.rotated(yaw))+"      •      "+tasks[phase]
 if phase!=1:status.text+="     "+bearing(delta)+"    "+str(range_m)+" m"
 near.text=""
 if delta.length()<=4 and phase!=1:near.text=["E    /    Play field log","", "E    /    Link and sound west horn","E    /    Send evacuation"][phase]
 elif abs(p.x)>191 or p.y>188 or p.y< -173:near.text="Deep water   /   Turn inland"
 var surface="SHALLOWS" if water(p) else ("ASPHALT" if abs(p.x-150)<5 else "PINE")
 info.text=surface+"    /    Noise  "+"▮".repeat(ceili(noise/12.))+"       Breath  %d%%"%roundi(breath*10)
 if phase==3:info.text+="          Q   •   West lure   "+("READY" if cooldown<=0 else str(ceili(cooldown))+" s")
 radio.text=""
 if phase==0 and clock<11:radio.text="DISPATCH    /    Look for Eli’s orange markers.\nTwo tones before every live call. That’s how you know it’s us."
 if phase==1:
  if voice==0:
   play("call")
   voice=1
  if tape<5.5:radio.text="01:45   /   ELI   •   LOG     “Hey. Hey, I– I see you. Down by the water.”"
  elif tape<10.7:
   if voice==1:
    play("call",beast,0,1,48)
    voice=2
   radio.text="WOODS   "+bearing(beast-p)+"   /   NO TONES     “Hey. Hey, I– I see you. Down by the water.”\n01:46   /   LOG     Eli boarded rescue launch 2. Radio docked."
  else:
   if voice==2:
    play("dispatch")
    voice=3
   radio.text="••   DISPATCH     “Six, Eli’s on our boat. Get that thing away from the ferry.\nUse the west test horn.”"
 if phase>=2:
  next_call-=dt
  echo-=dt
  if next_call<=0 and d<80:
   play("call",beast,-2,1,34)
   echo=5
   next_call=randf_range(32,64)
  if echo>0:radio.text="NO TONES   /   "+bearing(beast-p)+"     “Hey. Hey, I– I see you. Down by the water.”"
  if tape>=17:
   tape=-10
  if tape<0:
   tape=minf(0,tape+dt)
   radio.text="It tracks footsteps. Water carries sound. Sprint to break away, then creep sideways."
   if tape>=0:tape=0
  if lure>8:radio.text="WEST   /   TEST ACTIVE      Live line released. Send EVAC from the east levee.\nQ calls it back west when the transmitter recharges."
  if d<45 or hunt>0 or heard>0:
   beat-=dt
   if beat<=0:
    play("thud",beast,-2,.78,13)
    beat=.37 if hunt>0 else .83
   var tell="PURSUIT" if hunt>0 else ("LISTENING" if heard>0 else "HEAVY STEPS")
   if lure>0:tell="FOLLOWING HORN"
   info.text+="          "+tell+"   /   "+bearing(beast-p)+"   %d m"%roundi(d)
func ending(dt):
 status.text=""
 info.text=""
 near.text=""
 if endtime==0:
  if phase==5:play("kill",null,-3)
  else:
   play("horn",EAST,-10)
   play("safe")
 endtime+=dt
 if phase==5:
  creature.position=cam.position+(-cam.global_basis.z*1.25)-Vector3.UP*3.72
  creature.rotation.y=-yaw
  pitch=0
  radio.text="YOUR RADIO IS STILL CALLING FOR HELP.\nR    /    New shift"
 else:
  radio.text="••   DISPATCH     “Signal received. Last boat clear. You got us out, Six.”"
  if endtime>6:
   if not hush:
    hush=true
    play("safe",p+Vector2(5,1),-4,.79)
   radio.text="02:26   /   ALL CREWS ACCOUNTED FOR\nAcross the river, it tries the two tones.     R    /    Replay"

var closing=false
func _notification(what):
 if what==NOTIFICATION_WM_CLOSE_REQUEST:finish()
func finish(restart=false):
 if closing:return
 closing=true
 for node in get_children():
  if node is AudioStreamPlayer or node is AudioStreamPlayer3D:
   node.stream_paused=false
   node.stop()
   node.stream=null
 await get_tree().create_timer(.25,true,false,true).timeout
 if restart:get_tree().reload_current_scene()
 else:get_tree().quit()
