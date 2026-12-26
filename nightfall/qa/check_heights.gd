extends SceneTree
func _initialize():
 var site=load("res://terrain.gd").new()
 var start=Time.get_ticks_usec()
 site.ground(Vector2.ZERO)
 print("Lattice ms ",(Time.get_ticks_usec()-start)*.001)
 site.build_terrain(null)
 print("Mesh ms ",(Time.get_ticks_usec()-start)*.001)
 var highest=-100.
 var lowest=100.
 var steep=0.
 var delta=0.
 var count=0
 var where=Vector3.ZERO
 var where_steep=Vector3.ZERO
 for patch in site.get_children():
  var arrays=patch.mesh.surface_get_arrays(0)
  var verts=arrays[Mesh.ARRAY_VERTEX]
  var idx=arrays[Mesh.ARRAY_INDEX]
  for i in range(0,idx.size(),3):
   var a=verts[idx[i]]
   var b=verts[idx[i+1]]
   var c=verts[idx[i+2]]
   if a.x < -95 or a.x>95 or a.z< -72 or a.z>83: continue
   var norm=(a-b).cross(a-c).normalized()
   var slope=rad_to_deg(acos(clamp(abs(norm.y),0.,1.)))
   if slope>steep:
    steep=slope
    where_steep=a
   if a.y>highest:
    highest=a.y
    where=a
   lowest=min(lowest,a.y)
   var q=a*.27+b*.54+c*.19
   delta=max(delta,abs(site.ground(Vector2(q.x,q.z))-q.y))
   count+=1
 print("Triangles ",count," difference ",delta," steep ",steep," at ",where_steep," elevation ",lowest," to ",highest," at ",where)
 for x in [-54.,-49.,-48.,-47.,-46.,-45.,-43.,-35.,-24.,-20.]:
  var z=-12.-3.6*sin((x+31.)*.089)
  var a=Vector2(x,z+11.)
  var b=Vector2(x,z-11.)
  print(a," to ",b," crest ",site.ground((a+b)/2.)," base ",site.ground(a), " end ",site.ground(b)," standing ",site.terrain_blocks(a,b,3.25,1.68)," crouched ",site.terrain_blocks(a,b,3.25,1.05))
 var pads=0.
 for pos in [Vector2(0,12),Vector2(-42,14),Vector2(66,6)]:
  for i in range(-9,10):
   for j in range(-7,8):
    pads=max(pads,abs(site.ground(pos+Vector2(i,j))))
 print("Pads max ",pads," porch blocked ",site.terrain_blocks(Vector2(0,43),Vector2(0,17),1.73,1.73))
 var us=Time.get_ticks_usec()
 for i in 10000:
  site.ground(Vector2(17.1,13.5))
 print("ground us ",(Time.get_ticks_usec()-us)*.0001)
 assert(steep<31. and delta<.00001 and pads==0.)
 for eye in [1.68,1.05]:
  assert(site.terrain_blocks(Vector2(-47.,2.56),Vector2(-47.,-19.44),3.25,eye))
  assert(not site.terrain_blocks(Vector2(-35.,.25),Vector2(-35.,-21.75),3.25,eye))
 assert(not site.terrain_blocks(Vector2(0,43),Vector2(0,17),1.68,1.68))
 if OS.get_cmdline_user_args().has("lamp"):
  site.free()
  call_deferred("render_check")
 else:
  site.free()
  quit()

# Optional in-engine inspection of the lit heightfield alone.
func render_check():
 var site=load("res://terrain.gd").new()
 root.add_child(site)
 var sm=ShaderMaterial.new()
 sm.shader=load("res://silt.gdshader")
 sm.set_shader_parameter("duff",load("res://duff.png"))
 site.build_terrain(sm)
 var eye=Camera3D.new()
 site.add_child(eye)
 eye.current=true
 eye.rotation.x=-.19
 eye.environment=Environment.new()
 eye.environment.background_mode=Environment.BG_COLOR
 eye.environment.background_color=Color.BLACK
 eye.environment.ambient_light_source=Environment.AMBIENT_SOURCE_DISABLED
 var spot=SpotLight3D.new()
 eye.add_child(spot)
 spot.spot_angle=34
 spot.spot_range=24
 spot.light_energy=5.
 spot.light_color=Color("ffe9c5")
 for a in [Vector2(-47.,2.56),Vector2(-35.,.25),Vector2(36.,4.)]:
  eye.position=Vector3(a.x,site.ground(a)+1.68,a.y)
  await process_frame
  await RenderingServer.frame_post_draw
  var path="user://terrain-%d.png"%int(a.x)
  root.get_texture().get_image().save_png(path)
  print(ProjectSettings.globalize_path(path))
 quit()
