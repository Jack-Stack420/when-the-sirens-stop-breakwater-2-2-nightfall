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
 await wait_normal(2.)
 await shot("start22")
 press(KEY_TAB)
 await wait_normal(12)
 await shot("chart22")
 press(KEY_TAB,false)
 tap(KEY_L)
 await wait_normal(4.)
 await shot("dark22")
 tap(KEY_L)
 press(KEY_W)
 await wait_normal(4.2)
 press(KEY_W,false)
 await wait_normal(8.)
 await shot("porch22")
 press(KEY_W)
 await wait_normal(2.94)
 press(KEY_W,false)
 await wait_normal(3.)
 look(PI*.5,-.16)
 await wait_normal(3.)
 await shot("room22")
 look(PI)
 await wait_normal(6.)
 press(KEY_W)
 await wait_normal(.72)
 press(KEY_W,false)
 await wait_normal(.9)
 tap(KEY_E)
 await wait_normal(7.)
 await shot("shut22")
 tap(KEY_E)
 await wait_normal(1.6)
 press(KEY_W)
 await wait_normal(2.2)
 press(KEY_W,false)
 await wait_normal(7.)
 look(-PI*.5,-.04)
 await wait_normal(4.)
 await shot("fork22")
 press(KEY_W)
 await wait_normal(4.5)
 press(KEY_W,false)
 await wait_normal(4.)
 await shot("rock22")
 look(PI*.5)
 press(KEY_W)
 await wait_normal(3.6)
 press(KEY_W,false)
 look(0.)
 await wait_normal(3.)
 press(KEY_W)
 await wait_normal(2.36)
 press(KEY_W,false)
 await wait_normal(1.)
 look(-1.5)
 await shot("return22")
 await wait_normal(121.-g.clock)
 logit("end indoors="+str(g.inside(g.p))+" hunts="+str(g.pursuits))
 g.finish()
