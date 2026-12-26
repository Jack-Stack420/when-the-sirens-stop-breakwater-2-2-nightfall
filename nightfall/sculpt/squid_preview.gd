# Optional rig review from project root with godot --script sculpt/squid_preview.gd
extends SceneTree
func _initialize():call_deferred("run")
func run():
 var g=load("res://anatomy.gd").new()
 root.add_child(g)
 g.layout()
 g.monster()
 g.creature.visible=false
 var cam=Camera3D.new()
 g.add_child(cam)
 cam.fov=67
 cam.current=true
 var env=Environment.new()
 env.background_mode=Environment.BG_COLOR
 env.background_color=Color("070b12")
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("9194ad")
 env.ambient_light_energy=.22
 cam.environment=env
 var floor_node=MeshInstance3D.new()
 floor_node.mesh=BoxMesh.new()
 floor_node.scale=Vector3(28,1,20)
 floor_node.position=Vector3.DOWN*.5
 var soil=StandardMaterial3D.new()
 soil.albedo_color=Color("242730")
 floor_node.material_override=soil
 g.add_child(floor_node)
 var key=OmniLight3D.new()
 key.light_color=Color("ffe7d0")
 key.light_energy=4.
 key.position=Vector3(-2.,3.,3.)
 key.omni_range=10.
 key.shadow_enabled=true
 g.add_child(key)
 var rim=OmniLight3D.new()
 rim.light_color=Color("6ea4ef")
 rim.light_energy=7.
 rim.position=Vector3(1.,3.,-2.)
 rim.omni_range=12.
 g.add_child(rim)
 for i in 8:
  var h=g.hound
  h.state=["ROAM","LISTEN","TRACK","TRACK","STRIKE","STRIKE","ROAM","TRACK"][i]
  h.wind=.49 if i==4 else .21
  h.gait=i*.471
  h.pace=0. if i in [0,1,4,6] else 5.
  for j in 18:g.pose_squid(i*.34,.016)
  cam.position=[Vector3(0,1.7,5),Vector3(1.5,1.7,5),Vector3(3.6,1.7,4.5),Vector3(5,1.7,2.5),Vector3(.17,1.7,3.9),Vector3(0.,1.7,2.62),Vector3(-3,1.8,-4.),Vector3(0.,1.7,8.)][i]
  cam.look_at(Vector3(0,1.32,.28))
  if i==6:key.light_energy=.2
  if i==7:key.light_energy=.05
  for j in 3:await process_frame
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://.godot/squid_%d.png"%i))
  print("shot ",i)
 quit()
