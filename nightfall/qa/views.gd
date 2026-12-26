extends SceneTree
func _initialize():call_deferred("run")
func run():
 change_scene_to_file("res://main.tscn")
 await scene_changed
 var g=current_scene
 g.set_physics_process(false)
 g.title=false
 g.clock=3.48
 g.watcher.at=Vector2(-16,22)
 g.watcher.face=Vector2.RIGHT
 var locations=[[0,31,0,.08],[-1,11,-1.57,-.12],[0,25,-1.5,-.06],[-9.138,25.5,-1.57,0],[-3,24,-1.64,.02],[-3,24,-1.64,.02],[-42,23,.06,.08],[66,14,.03,.08],[-35,1,-.58,.12],[-45,-5,-.3,.02],[0,43,0,0],[0,50,0,0],[0,57,0,0],[0,65,0,0],[0,13,3.14,-.1]]
 for i in locations.size():
  var a=locations[i]
  g.p=Vector2(a[0],a[1])
  g.yaw=a[2]
  g.pitch=a[3]
  g.lamp_on=i!=5
  if i==14:g.toggle(0)
  g.cam.position=g.v(g.p,1.71)
  g.cam.rotation=Vector3(g.pitch,-g.yaw,0)
  g.present(.65)
  g.present(.016)
  for j in 3:await process_frame
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../night%d.png"%i))
  print(i)
 g.finish()
