extends "res://field.gd"
# +Z faces forward. The shoulders, pelvis, jaw and hocks pivot independently.
var creature=Node3D.new()
var dog=Node3D.new()
var torso
var mask
var coat
var muzzle
var jaw
var chest
var tailroot
var sleeves=[]
var hips=[]
var hocks=[]
var pinnae=[]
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
 chest=carve(dog,"barrel",Vector3.UP*.89,"58352c",.6)
 muzzle=carve(chest,"snout",Vector3(0,.17,1.),"855b48",.63)
 jaw=carve(muzzle,"jaw",Vector3(0,-.085,.06),"643833")
 bead(muzzle,Vector3(0,-.114,.24),Vector3(.49,.18,.46),"210e14")
 bead(jaw,Vector3(0,-.027,.32),Vector3(.307,.114,.411),"873539")
 bead(muzzle,Vector3(0,.077,.639),Vector3(.254,.134,.109),"201a1b")
 tailroot=joint(chest,Vector3(0,.04,-.82))
 strand(tailroot,[zero,Vector3(0,.22,-.42),Vector3(.04,.21,-.81),Vector3(.24,.06,-1.06),Vector3(.27,.19,-1.32)],[.099,.074,.047,.029,.004],"503125")
 for j in [-1,1]:
  var ear=carve(muzzle,"fin",Vector3(.244*j,.151,-.032),"825345")
  pinnae.append(ear)
  for i in 9:
   var x=j*(.209-.013*i)
   var t=Vector3(x,-.067,.202+.052*i)
   var l=.088+.033*sin(i*1.7)+(.13 if i==6 else 0.)
   strand(muzzle,[t,t+Vector3(.02*j,-l*.55,.012),t+Vector3(-.01*j,-l,.026)],[.031,.019,.001],"efd095")
   var u=t-Vector3(0,.06,.067)
   strand(jaw,[u,u+Vector3(0,.081,.019),u+Vector3(-.011*j,.12,.041)],[.028,.018,.001],"d1b68a")
  for i in 13:
   var z=.8-.096*i
   var u=Vector3(j*(.158+.06*sin(i)),.54-i*.022,z)
   strand(chest,[u,u+Vector3(.072*j,.18,-.11),u+Vector3(.162*j,.225,-.27),u+Vector3(.19*j,.28+.105*sin(i*1.3),-.53)],[.135,.119,.067,.002],"352423" if i%2 else "51342b")
  for front in [true,false]:
   var a=carve(dog,"haunch",Vector3(.337*j,.921,.46 if front else -.57),"693d30")
   var b=carve(a,"pad",Vector3.DOWN*.51,"462e2a")
   hocks.append([a,b])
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
 var h=hound
 lope=move_toward(lope,1. if h.pace>4 else 0.,dt*5)
 startle=move_toward(startle,1. if h.state=="STRIKE" else 0.,dt*12)
 var spring=startle*(-1. if h.wind>.21 else 1.)
 var u=h.gait*2.82
 var speed=clampf(h.pace/3.,0,1)
 chest.position=Vector3(0,.9+.071*sin(u*2)*speed+.13*spring+.023*sin(t*4),.21*spring)
 chest.rotation=Vector3(.16*lope-.22*spring+.106*sin(u)*speed,.076*sin(u),.08*cos(u)*speed)
 tailroot.rotation.y=.55*sin(u+.86)
 muzzle.rotation=Vector3(.23+.34*sin(t*2.2)*(1-lope)-.35*startle,.3*sin(3.3*t)*(1.-lope),.063*cos(u))
 jaw.rotation.x=.19+.33*lope+.52*startle+.067*sin(t*9)
 for i in 2:
  pinnae[i].rotation=Vector3(-.3+.19*sin(4*t+i),.51*sin(t*4+i),(-1 if i else 1)*(.63+.51*lope+.26*sin(t*7+i)))
 for i in 4:
  var foot=hocks[i]
  var phase=u+([0.,PI,PI,0.][i] if lope<.5 else [0.,2.36,.5,2.86][i])
  var lift=maxf(0.,cos(phase))*speed
  var angle=(.48 if i%2==0 else -.56)
  foot[0].rotation=Vector3(angle-.59*sin(phase)*speed+sign(angle)*.37*lift,0,(-1 if i<2 else 1)*.125)
  foot[1].rotation.x=-2*angle-sign(angle)*.51*lift
func finish_pose(tall,t):
 if tall:
  torso.position=Vector3(0,1.94,0)
  torso.rotation=Vector3.ZERO
  mask.rotation=Vector3(.57,0,.49*sin(t*4))
 else:
  chest.position=Vector3.UP*.89
  chest.rotation=Vector3.ZERO
  muzzle.rotation=Vector3(-.12,0,.13)
  jaw.rotation.x=.84+.12*sin(t*9)
