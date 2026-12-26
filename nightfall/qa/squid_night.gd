extends SceneTree
func _initialize():call_deferred("run")
func run():
 change_scene_to_file("res://main.tscn")
 await scene_changed
 var g=current_scene
 g.set_physics_process(false)
 g.title=false
 g.p=Vector2(46.7,10.)
 g.hound.at=Vector2(44.4,1.)
 g.hound.face=Vector2.DOWN
 g.hound.wish=g.hound.at
 g.clock=2.2
 g.aim=Vector2.UP
 g.aid=true
 g.disturbance(g.p,40.)
 g.cam.position=g.v(g.p,1.72)
 g.yaw=-.23
 g.pitch=-.105
 g.cam.rotation=Vector3(g.pitch,-g.yaw,0)
 for i in 9:
  if i==2:g.lamp_on=true
  if i==7:g.pitch=-.16
  for n in 21:
   g.step(1./60,Vector2.ZERO,false,false,false,false)
   g.present(1./60)
  for j in 2:await process_frame
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://.godot/squid_f%d.png"%i))
  print(i," ",g.hound.state," ",g.hound.at," ",g.hound.wind," ",g.strikes)
 g.finish()
