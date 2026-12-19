extends "res://field.gd"
# +Z faces forward. The Warden retains its own rig. The squid plants its arms independently.
var creature=Node3D.new()
var dog=Node3D.new()
var torso
var mask
var coat
var hood
var siphon
var arms=[]
var fins=[]
var wet_skin
var mantle_push=0.
var listen=0.
var sleeves=[]
var hips=[]
var chase=0.
var lope=0.
var strain=0.
var startle=0.
var cloth={}
var last_move=""
func joint(root,a):
 var n=Node3D.new()
 root.add_child(n)
 n.position=a
 return n
func tissue(color,wet):
 if not cloth.has(color):
  var m=ShaderMaterial.new()
  m.shader=load("res://skin.gdshader")
  m.set_shader_parameter("base",Color(color))
  m.set_shader_parameter("sheen",wet)
  cloth[color]=m
 return cloth[color]
func carve(root,id,a,color,wet=.54):
 var n=MeshInstance3D.new()
 n.mesh=load("res://meshes/"+id+".res")
 n.material_override=tissue(color,wet)
 n.position=a
 root.add_child(n)
 return n
func bead(root,pos,size,color,glow=0.):
 var m=SphereMesh.new()
 m.radial_segments=12
 m.rings=7
 var n=MeshInstance3D.new()
 n.mesh=m
 var s=StandardMaterial3D.new()
 s.albedo_color=Color(color)
 s.roughness=.4
 if glow:
  s.emission_enabled=true
  s.emission=Color(color)
  s.emission_energy_multiplier=glow
 n.material_override=s
 n.position=pos
 n.scale=size
 root.add_child(n)
 return n
# Curved tapered meshes for wet hair, seams, teeth and rushes.
func strand(root,points,radii,color,wet=.48):
 var s=SurfaceTool.new()
 s.begin(Mesh.PRIMITIVE_TRIANGLES)
 var prev=[]
 var side=Vector3.RIGHT
 for i in points.size():
  var axis=points[min(i+1,points.size()-1)].direction_to(points[max(i-1,0)])
  if abs(axis.dot(side))>.98:side=Vector3.UP
  side=axis.cross(side).cross(axis).normalized()
  var ring=[]
  for j in 7:ring.append(points[i]+side.rotated(axis,j*TAU/7)*radii[i])
  if i>0:
   for j in 7:
    var k=(j+1)%7
    for pt in [prev[j],prev[k],ring[j],ring[j],prev[k],ring[k]]:s.add_vertex(pt)
  prev=ring
 s.generate_normals()
 var n=MeshInstance3D.new()
 n.mesh=s.commit()
 n.material_override=tissue(color,wet)
 root.add_child(n)
 return n
func apron(root):
 var m=SurfaceTool.new()
 m.begin(Mesh.PRIMITIVE_TRIANGLES)
 var prior=[]
 for i in 18:
  var ring=[]
  for j in 81:
   var a=lerpf(.20,6.1,float(j)/80)
   var t=float(i)/17
   var l=1.44+.15*sin(a*5)+.13*cos(a*12)+.21*sin(a*31)+.17*sin(a*51)
   var folds=.034*sin(a*17+t*2)+.028*sin(a*11-t*3)
   var r=.405+t*.245+folds
   ring.append(Vector3(sin(a)*r,.66-l*t,cos(a)*(r*.82)-.1-t*t*.21))
  if i>0:
   for j in 80:
    if i>13 and j%11==0:continue
    for x in [prior[j],ring[j],prior[j+1],prior[j+1],ring[j],ring[j+1]]:m.add_vertex(x)
  prior=ring
 m.generate_normals()
 var n=MeshInstance3D.new()
 n.mesh=m.commit()
 n.material_override=tissue("493b2b",.49)
 root.add_child(n)
 return n
func monster():
 add_child(creature)
 add_child(dog)
 var zero=Vector3.ZERO
 torso=carve(creature,"mantle",Vector3.UP*1.87,"54422d",.47)
 coat=apron(torso)
 mask=carve(torso,"lament",Vector3(0,1.74,.52),"cfc4a9",.5)
 # Recessed black throat behind the cut lips, tongue and glints inside the eye sockets.
 bead(mask,Vector3(0,-.29,.199),Vector3(.245,.317,.115),"150c13")
 bead(mask,Vector3(0,-.36,.232),Vector3(.139,.09,.05),"53262b")
 for j in [-1,1]:
  bead(mask,Vector3(j*.13,.021,.227),Vector3(.198,.135,.076),"0c0e11")
  bead(mask,Vector3(j*.127,.015,.267),Vector3(.029,.035,.021),"ffdfad",1.9)
  for i in 4:
   var q=Vector3(j*(.014+.026*i),-.171-.004*i,.287-.007*i)
   strand(mask,[q,q+Vector3(0,-.02,0),q+Vector3(-j*.006,-.036-.025*(i%2),-.006)],[.016,.012,.001],"d1b68a")
  for i in 15:
   var a=i*.154+.29
   var z=.26*cos(a)
   var u=sin(a)*.26+.045
   var end=-.46-.6*abs(sin(8.37*i+j))
   strand(mask,[Vector3(j*u*.52,.32,z*.58),Vector3(j*u,.17,z),Vector3(j*(u+.025),-.13,z),Vector3(j*(u+.12),end*.7,z-.08),Vector3(j*(u+.15+sin(i)*.06),end,z-.14)],[.022,.035,.021,.015,.001],"201a18" if i%3 else "403629")
  # Cable harness and remnants of reflective tape.
  strand(torso,[Vector3(j*.48,1.53,-.01),Vector3(j*.34,1.33,.352),Vector3(j*.28,1,.337),Vector3(j*.24,.72,.235),Vector3(j*.31,.33,.22)],[.065,.067,.053,.062,.045],"302624")
  strand(torso,[Vector3(j*.355,1.38,.364),Vector3(j*.34,1.31,.396),Vector3(j*.32,1.21,.39)],[.038,.039,.039],"b59757",.21)
  var a=carve(torso,"sleeve",Vector3(j*.58,1.32,.016),"483c2b",.5)
  var b=carve(a,"wrist",Vector3.DOWN*.96,"766559")
  var hand=carve(b,"hand",Vector3.DOWN*1.12,"958476")
  hand.scale.x=j
  sleeves.append([a,b,hand])
  var hip=carve(creature,"thigh",Vector3(.201*j,1.83,0),"2b2624")
  var calf=carve(hip,"shin",Vector3.DOWN*.87,"40332c")
  var foot=carve(calf,"hoof",Vector3.DOWN*.96,"292222")
  hips.append([hip,calf,foot])
 build_squid()

# A thin mottled fin runs up each side of a scalloped, tapering mantle.
# Cross sections are [height, backwards sweep, horizontal and sagittal radii].
func mantle_shell():
 var rings=[
  [-.37,.22,.02,.02],[-.31,.18,.32,.34],[-.23,.14,.53,.44],
  [-.05,.06,.594,.50],[.12,.02,.55,.49],[.22,.02,.49,.45],
  [.26,0,.66,.6],[.313,0,.65,.58],[.39,-.025,.56,.49],
  [.52,-.078,.59,.55],[.76,-.18,.57,.508],[1.,-.30,.495,.44],
  [1.26,-.46,.39,.39],[1.52,-.65,.285,.28],[1.83,-.84,.18,.17],
  [2.077,-1.043,.076,.083],[2.34,-1.264,.004,.01]]
 var surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var last=[]
 for k in rings.size():
  var r=rings[k]
  var verts=[]
  for j in 48:
   var a=TAU*j/48
   var ripples=1.+.027*sin(a*8+.71*k)+.019*sin(a*11-.34*k)
   verts.append(Vector3(sin(a)*r[2]*ripples,r[0]+(.03*sin(a*7) if k in [6,7] else 0.),r[1]+cos(a)*r[3]*ripples))
  if k:
   for j in 48:
    var m=(j+1)%48
    for q in [last[j],verts[j],last[m],last[m],verts[j],verts[m]]:surface.add_vertex(q)
  last=verts
 surface.index()
 surface.generate_normals()
 squid_surface(hood,surface.commit(),wet_skin)

func squid_surface(parent,geometry,matl):
 var piece=MeshInstance3D.new()
 piece.mesh=geometry
 piece.material_override=matl
 parent.add_child(piece)
 return piece

func build_squid():
 wet_skin=ShaderMaterial.new()
 wet_skin.shader=load("res://squid.gdshader")
 hood=joint(dog,Vector3.UP*.82)
 mantle_shell()
 for side in [-1,1]:
  var fin=joint(hood,Vector3(0,1.22,-.38))
  fins.append(fin)
  var skin=SurfaceTool.new()
  skin.begin(Mesh.PRIMITIVE_TRIANGLES)
  var last=[]
  for i in 31:
   var t=i/30.
   var row=[]
   var span=pow(maxf(0,sin(t*PI)),1.4)*(.49+.24*t)
   var y=-.56+t*1.367
   var w=.51-.44*t
   for j in 7:
    var r=j/6.
    var rib=.05*sin(45*t+r*.4)
    row.append(Vector3(side*(w*.8+r*(span+.076)),y+r*(rib+.21*span),.26-.94*t-r*r*(span*.62+.12*cos(14*t))))
   if i:
    for j in 6:
     for q in [last[j],row[j],row[j+1],last[j],row[j+1],last[j+1]]:skin.add_vertex(q)
   last=row
  skin.index()
  skin.generate_normals()
  squid_surface(fin,skin.commit(),wet_skin)
  # Soft eye socket, smoky cornea and cataract with a broken horizontal pupil.
  var eye=joint(hood,Vector3(.435*side,.049,.363))
  eye.rotation.y=side*.72
  bead(eye,Vector3.ZERO,Vector3(.408,.412,.286),"40293a")
  bead(eye,Vector3(0,0,.086),Vector3(.38,.34,.216),"170f1a")
  bead(eye,Vector3(0,0,.149),Vector3(.26,.17,.124),"6bb69b",.54)
  bead(eye,Vector3(0,0,.199),Vector3(.21,.062,.056),"102324")
  bead(eye,Vector3(-.045,.04,.225),Vector3(.028,.019,.021),"ddfff2",1.2)
  for lip in [-1,1]:
   var fold=[]
   for k in 7:
    var x=(k-3.)/3.
    var y=lip*(.039+.031*cos(x*PI*.51))+.035*x*side
    fold.append(Vector3(.169*x,y,.195-.082*x*x))
   strand(eye,fold,[.011,.029,.035,.034,.037,.03,.015],"692e28",.71)

  for i in 7:
   var z=.371-.119*i
   var x=side*(.626*sqrt(1.-pow(z/.591,2)))
   var y=.283+.013*cos(i)
   bead(hood,Vector3(x,y,z),Vector3(.033,.039,.047),"ec8750",.52)
 siphon=joint(hood,Vector3(0,-.205,.501))
 bead(siphon,Vector3.ZERO,Vector3(.474,.484,.336),"170f18")
 for i in 16:
  var a=i*TAU/16.
  var d=Vector3(sin(a),cos(a),0)
  strand(siphon,[d*.17,d*.159+Vector3.BACK*.124,d*(.081+.027*sin(i*2.4))+Vector3.BACK*(.174+.033*(i%2))],[.037,.021,.004],"ccbda5",.79)
 # A shared cylinder topology is swept through ten changing control polygons.
 var tube=SurfaceTool.new()
 tube.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in 48:
  for j in 16:
   for q in [Vector2(0,0),Vector2(1,0),Vector2(0,1),Vector2(0,1),Vector2(1,0),Vector2(1,1)]:
    var uv=(Vector2(i,j)+q)/Vector2(48,16)
    tube.set_uv(uv)
    tube.set_normal(Vector3.UP)
    tube.add_vertex(Vector3(uv.x,cos(uv.y*TAU),sin(uv.y*TAU)))
 tube.index()
 var mesh=tube.commit()
 for i in 10:
  var matl=wet_skin.duplicate()
  matl.set_shader_parameter("arm",true)
  matl.set_shader_parameter("feeler",i<2)
  matl.set_shader_parameter("sign_x",-1. if i%2==0 else 1.)
  arms.append(matl)
  var limb=squid_surface(dog,mesh,matl)
  limb.custom_aabb=AABB(Vector3(-4,-1,-4),Vector3(8,5,9))
 pose_squid(0.,0.)

func pose_squid(t,dt):
 var h=hound
 lope=move_toward(lope,1. if h.pace>4 else 0.,dt*4)
 startle=move_toward(startle,1. if h.state=="STRIKE" else 0.,dt*8)
 listen=move_toward(listen,1. if h.state=="LISTEN" else 0.,dt*5)
 mantle_push=move_toward(mantle_push,1. if h.state=="STRIKE" and h.wind<.25 else 0.,dt*16)
 var loading=startle*(1.-mantle_push)
 var u=h.gait*2.59
 var speed=clampf(h.pace/2.,0,1)
 var pull=sin(u*2.)*speed
 var strain2=maxf(listen,startle)
 var lift=.84+.053*pull-.117*lope+.214*loading+.14*listen-.13*mantle_push+.036*sin(3.1*t)
 hood.position=Vector3(.086*sin(u)*speed,lift,-.106*pull-.25*loading+.29*mantle_push)
 hood.rotation=Vector3(-.075-.36*lope+.27*loading-.39*mantle_push+.071*pull,.19*sin(t*4.3)*listen,.091*sin(u+.8)*speed+.049*sin(2*t))
 hood.scale.x=1.+.035*cos(4.*t)+.085*loading
 hood.scale.z=1.+.053*cos(4.*t+.3)
 wet_skin.set_shader_parameter("flush",strain2+.22*lope)
 siphon.scale=Vector3.ONE*(.85+.48*startle+.07*cos(7.*t))
 for i in 2:
  fins[i].rotation.y=(1.-2.*i)*(.19+.22*sin(t*4+i)+.65*lope-.38*strain2)
 for i in 10:
  var pair=i>>1
  var side=1. if i%2 else -1.
  var phase=u+PI*(i%2)+pair*2.05+sin(i*1.9)*.25
  var wave=t*2.44+i*2.16+.6*sin(phase)
  var plant=clampf((cos(phase)+.18)*1.22,0.,1.)*speed
  var sweep=.586*sin(phase)*speed
  var start=hood.position+Vector3(side*(.123+.068*pair),-.246-.014*pair,.435-.157*pair)
  var x=[1.23,.56,1.61,1.98,1.22][pair]
  var z=[2.73,1.987,1.50,-.047,-1.87][pair]
  var curl=.275*sin(wave*.77)
  var end=Vector3(side*(x+.17*sin(wave)),.056+.36*plant,z+sweep+.11*cos(wave))
  var elbow=Vector3(side*(x*.85+curl),-.23+.47*plant,z*.69+sweep)
  var bend=Vector3(side*(.457+pair*.191),.57+.25*plant+.17*sin(wave),.92-.33*pair)
  if pair==0:
   var probe=.84+.39*sin(wave)+.23*side
   bend.y=lift-.344+.088*sin(wave)+loading*.31
   bend.x=side*(1.06+.24*cos(wave))
   elbow.y=.59+.42*plant+strain2*1.41
   elbow.x=side*(2.04+.26*sin(wave))
   end.y=lerpf(probe,.07+.51*plant,speed)+listen*.69+loading*.94+mantle_push*.84
   end.z+=mantle_push*.85-loading*1.2-listen*.69
   end.x+=side*(loading*.58-mantle_push*.81)
  elif pair==4:
   elbow.y=-.17
   end.y=.062
   end.z-=.76*lope
  var arm=arms[i]
  arm.set_shader_parameter("root",start)
  arm.set_shader_parameter("bend",bend)
  arm.set_shader_parameter("elbow",elbow)
  arm.set_shader_parameter("tip",end)
  arm.set_shader_parameter("wave",wave)
  arm.set_shader_parameter("flush",strain2)
func pose_hunters(dt):
 var t=clock
 for pair in [[creature,watcher],[dog,hound]]:
  var body=pair[0]
  var h=pair[1]
  body.position=v(h.at)
  body.rotation=Vector3(0,atan2(h.face.x,h.face.y),0)
 var w=watcher
 var glare=w.state=="SEEN"
 var back=w.state=="RECOIL"
 var bite=w.state=="STRIKE"
 chase=move_toward(chase,1. if w.pace>4 and not back else 0.,dt*3)
 strain=move_toward(strain,1. if bite else 0.,dt*8)
 var reach=strain*(1. if w.wind<.25 else -.55)
 var f=w.gait*1.98
 var weight=clamp(w.pace*.5,0.,1.)
 var twist=sin(f)*weight
 var dip=abs(twist)
 torso.position=Vector3(.087*twist,1.859-.105*dip-.21*chase+.028*sin(2.5*t),.095*reach)
 torso.rotation=Vector3(.13+.21*chase+.24*reach-(.32 if back else 0.),.23*twist,.086*twist)
 coat.rotation.x=.17+.14*chase+.081*sin(f+.32)*weight
 mask.rotation.x=-.05+.13*sin(t*2.2)-.17*chase+(.35 if glare else 0.)
 mask.rotation.y=-.27*twist+(.51*sin(t*2) if w.state=="SEARCH" else 0.)
 mask.rotation.z=lerpf(mask.rotation.z,1.07 if glare else (-.59 if back else .134*sin(t*1.7)),dt*9)
 for i in 2:
  var j=i*2-1
  var step=sin(f+i*PI)*weight
  var swing=cos(f+i*PI)*weight
  var lift=maxf(0.,swing)
  var leg=hips[i]
  leg[0].rotation=Vector3(-.31-step*.42-.41*lift,0,j*.125)
  leg[1].rotation.x=.59+.72*lift
  leg[2].rotation.x=-.22+step*.39
  var arm=sleeves[i]
  arm[0].rotation=Vector3(.184+step*(.26+chase*.39)-.68*reach,0,j*(.32+.11*swing+.13*chase))
  arm[1].rotation.x=-.29-.52*chase-.31*reach+.154*swing
  if back:arm[0].rotation.x=-1.55
  arm[2].rotation=Vector3(.32+.2*sin(f+.7)+.06*sin(t*4),j*.75,j*.11)
 pose_squid(t,dt)
func finish_pose(tall,t):
 if tall:
  torso.position=Vector3(0,1.94,0)
  torso.rotation=Vector3.ZERO
  mask.rotation=Vector3(.57,0,.49*sin(t*4))
 else:
  hood.rotation.x=.14+.08*sin(t*3.)
  hood.position=Vector3(0,1.21,.21)
  siphon.scale=Vector3.ONE*(1.45+.19*sin(t*9.))
