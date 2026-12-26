extends Node3D

# Each rendered metre square is split across its NW-facing triangle's
# hypotenuse. All contact and sight queries use those same triangles.
const EDGE_M := 144
const ROW_M := 2*EDGE_M + 1
const PATCH_M := 24
var _heights := PackedFloat32Array()

func _earth(x: float,z: float) -> float:
 var edge := minf(91.0-absf(x),minf(z+65.0,82.0-z))
 if edge<=0.0:return 0.0
 var dry := smoothstep(0.,8.,edge)
 # Cut level pads for the cabins, ferry, landing beacon and utilities.
 dry*=smoothstep(0.,8.,maxf(absf(x)-9.,absf(z-12.)-8.))
 dry*=smoothstep(0.,8.,maxf(absf(x+42.)-9.,absf(z-14.)-8.))
 dry*=smoothstep(0.,8.,maxf(absf(x-66.)-9.,absf(z-6.)-8.))
 dry*=smoothstep(0.,10.,maxf(absf(x+68.)-6.,absf(z+28.)-8.))
 dry*=smoothstep(0.,9.,maxf(absf(x-67.)-7.,absf(z+24.)-7.))
 dry*=smoothstep(14.,23.,Vector2(x-29.,z-66.).length())
 if dry==0.:return 0.
 # A scarp across the west fork, separated into two crowns by a low pass.
 var ridge_z := z+12.0+3.6*sin((x+31.)*.089)
 var crown := 1.-smoothstep(0.,13.5,absf(ridge_z))
 var ridge := 4.35*crown*smoothstep(-69.,-47.,x)*(1.-smoothstep(-21.,-3.,x))
 ridge*=.17+.83*smoothstep(0.,12.,absf(x+35.))
 # Down-slope of the split rocks, northern shelf and eastern bluff.
 var spur := 2.94*(1.-smoothstep(0.,1.,Vector2((x+24.+.26*(z-35.))/15.,(z-35.)/13.).length()))
 var shelf := 2.32*(1.-smoothstep(0.,1.,Vector2((x+14.)/30.,(z+48.-.18*x)/13.).length()))
 var bluff := 3.37*(1.-smoothstep(0.,1.,Vector2((x-20.+.19*z)/14.,(z+17.)/24.).length()))
 var sand := 1.56*(1.-smoothstep(0.,1.,Vector2((x-13.)/16.,(z-37.)/12.).length()))
 var folds := .31*sin(.134*x+.071*z)*cos(.19*z)+.22*cos(.09*x-.28*z)+.083*sin(.39*x+.32*z)
 var h := ridge+spur+shelf+bluff+sand+folds
 # Creek is cut into a pair of silt levees. The ford approaches taper
 # down to the two level timber crossings, including their outer boards.
 var bank := absf(x-43.-7.*sin(z*.085))
 var ford := maxf(absf(x-42.5)-13.,minf(absf(z-24.),absf(z+44.))-4.)
 h*=smoothstep(6.5,17.5,bank)
 h+=(1.37+.23*sin(z*.17))*smoothstep(6.5,11.6,bank)*(1.-smoothstep(11.6,20.,bank))
 return h*dry*smoothstep(0.,8.,ford)

func _fill_heights():
 _heights.resize(ROW_M*ROW_M)
 for z in range(-65,83):
  for x in range(-91,92):
   _heights[(z+EDGE_M)*ROW_M+x+EDGE_M]=_earth(x,z)

 # Shave oversteep edges where two slopes meet. Cardinal differences
 # no higher than .417 m per metre keep even diagonal grades below 31°.
 for j in [1,-1]:
  for z in range(-66,84) if j==1 else range(83,-67,-1):
   var base: int=(z+EDGE_M)*ROW_M+EDGE_M
   for x in range(-92,93):
    var k:int=base+x*j
    _heights[k]=minf(_heights[k],minf(_heights[k-j],_heights[k-j*ROW_M])+.417)

func ground(a:Vector2)->float:
 if _heights.is_empty():_fill_heights()
 if absf(a.x)>=91.0 or a.y<=-65.0 or a.y>=82.0:return 0.
 var x:=floori(a.x)
 var z:=floori(a.y)
 var i:=(z+EDGE_M)*ROW_M+x+EDGE_M
 var u:=a.x-x
 var w:=a.y-z
 if u+w<=1.:
  return (1.-u-w)*_heights[i]+u*_heights[i+1]+w*_heights[i+ROW_M]
 return (u+w-1.)*_heights[i+ROW_M+1]+(1.-w)*_heights[i+1]+(1.-u)*_heights[i+ROW_M]

func terrain_blocks(a:Vector2,b:Vector2,eye_height:float,target_height:float)->bool:
 var base:=ground(a)+eye_height
 var end:=ground(b)+target_height
 # Difference between ray and ground is linear inside each triangle.
 # Check every edge crossing, including x+z=k, for exact visibility.
 for axis in 3:
  var lo:float=a[axis] if axis<2 else a.x+a.y
  var hi:float=b[axis] if axis<2 else b.x+b.y
  if absf(hi-lo)<.00001:continue
  var span:=1./(hi-lo)
  for k in range(floori(minf(lo,hi))+1,ceili(maxf(lo,hi))):
   var t:=(k-lo)*span
   if ground(a.lerp(b,t))>=lerpf(base,end,t):return true
 return false

func build_terrain(sm):
 if _heights.is_empty():_fill_heights()
 var ids:=PackedInt32Array()
 var width:=PATCH_M+1
 for z in PATCH_M:
  for x in PATCH_M:
   var a:=z*width+x
   ids.append_array(PackedInt32Array([a,a+1,a+width,a+width,a+1,a+width+1]))
 for z0 in range(-EDGE_M,EDGE_M,PATCH_M):
  for x0 in range(-EDGE_M,EDGE_M,PATCH_M):
   var verts:=PackedVector3Array()
   var normals:=PackedVector3Array()
   for z in range(z0,z0+width):
    for x in range(x0,x0+width):
     var i:=(z+EDGE_M)*ROW_M+x+EDGE_M
     verts.append(Vector3(x,_heights[i],z))
     if absi(x)>92 or absi(z)>84:
      normals.append(Vector3.UP)
     else:
      normals.append(Vector3(_heights[i-1]-_heights[i+1],2.,_heights[i-ROW_M]-_heights[i+ROW_M]).normalized())
   var layers:=[]
   layers.resize(Mesh.ARRAY_MAX)
   layers[Mesh.ARRAY_VERTEX]=verts
   layers[Mesh.ARRAY_NORMAL]=normals
   layers[Mesh.ARRAY_INDEX]=ids
   var geo:=ArrayMesh.new()
   geo.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,layers)
   var patch:=MeshInstance3D.new()
   patch.mesh=geo
   patch.material_override=sm
   add_child(patch)
