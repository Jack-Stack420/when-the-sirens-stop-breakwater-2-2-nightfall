extends SceneTree
var g
var t0
var keys={}
var mode
func _initialize():call_deferred("run")
func press(k,b=true):
 if keys.get(k,false)==b:return
 keys[k]=b
 var e=InputEventKey.new()
 e.keycode=k
 e.pressed=b
 Input.parse_input_event(e)
 Input.flush_buffered_events()
func tap(k):
 press(k)
 press(k,false)
func look(yaw,pitch=0.):
 var e=InputEventMouseMotion.new()
 e.relative=Vector2(wrapf(yaw-g.yaw,-PI,PI),g.pitch-pitch)/g.sens
 e.screen_relative=e.relative
 Input.parse_input_event(e)
 Input.flush_buffered_events()
func logit(note):
 print(note," game ",snapped(g.clock,.1)," wall ",snapped((Time.get_ticks_msec()-t0)*.001,.1)," ",g.p," w ",g.watcher.state," h ",g.hound.state," hits ",g.strikes," fire ",g.flares," fps ",Engine.get_frames_per_second())
func wait_normal(t):
 var end=g.clock+t
 while g.clock<end and g.outcome==0:await physics_frame
func shot(label):
 logit(label)
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../"+label+".png"))
func run():
 change_scene_to_file("res://main.tscn")
 await scene_changed
 g=current_scene
 for i in 3:await process_frame
 t0=Time.get_ticks_msec()
 tap(KEY_C)
 tap(KEY_ENTER)
 await wait_normal(1.3)
 await shot("six")
 press(KEY_W)
 while g.p.y>12.4:await physics_frame
 press(KEY_W,false)
 look(PI)
 await wait_normal(1.3)
 press(KEY_W)
 while g.p.y<15.25:await physics_frame
 press(KEY_W,false)
 await wait_normal(.3)
 tap(KEY_E)
 await wait_normal(1.)
 await shot("door2")
 print(g.ajar," inside ",g.inside(g.p))
 look(0.)
 press(KEY_W)
 while g.p.y>8.7:await physics_frame
 press(KEY_W,false)
 await wait_normal(1.2)
 await shot("archive")
 tap(KEY_E)
 await wait_normal(.85)
 press(KEY_W)
 await wait_normal(2.6)
 press(KEY_W,false)
 print(g.ajar," outside ",not g.inside(g.p))
 await wait_normal(2.)
 await shot("after")
 await wait_normal(4.)
 await shot("after2")
 tap(KEY_J)
 await wait_normal(1.)
 print("replay ",g.words())
 press(KEY_TAB)
 await wait_normal(.45)
 await shot("chart2")
 g.finish()
