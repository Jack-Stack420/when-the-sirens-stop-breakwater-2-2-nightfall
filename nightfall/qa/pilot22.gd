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
 print(note," game ",snapped(g.clock,.1)," wall ",snapped((Time.get_ticks_msec()-t0)*.001,.1)," ",g.p," w ",g.watcher.state," h ",g.hound.state," hits ",g.strikes," fire ",g.flares," elev ",snapped(g.ground(g.p),.01)," fps ",Engine.get_frames_per_second())
func wait_normal(t):
 var end=g.clock+t
 while g.clock<end and g.outcome==0:await physics_frame
func run():
 mode=OS.get_cmdline_user_args()[0]
 change_scene_to_file("res://main.tscn")
 await scene_changed
 g=current_scene
 for i in 3:await process_frame
 t0=Time.get_ticks_msec()
 tap(KEY_C)
 tap(KEY_ENTER)
 press(KEY_TAB)
 await wait_normal(.6)
 press(KEY_TAB,false)
 logit("start")
 var west=mode=="west"
 var path=[Vector2(-12,24),Vector2(-68,24),g.W,Vector2(-68,-44),Vector2(-41,-58),g.N] if west else [Vector2(7,23),Vector2(39,24),Vector2(77,24),Vector2(76,-18),g.E,Vector2(77,-18),Vector2(75,30),g.S]
 if mode in ["hit","escape"]:path=[Vector2(-6,23),Vector2(-28,23),Vector2(-53,23),Vector2(-68,19),Vector2(-68,-5)]
 if mode=="ridge":path=[Vector2(-5,23),Vector2(-34,23),Vector2(-34,3),Vector2(-40,-9),Vector2(-52,-9),Vector2(-60,-6)]
 var saving=false
 var got=false
 var snap=0
 var mark=0.
 var frame=0
 var old=""
 for dest in path:
  var i=0
  while not g.outcome and g.p.distance_to(dest)>2 and i<2250:
   var status=g.watcher.state+g.hound.state
   if status!=old:
    logit("tell")
    old=status
   if mode in ["escape","hit"] and not saving and g.watcher.state=="HUNT":
    if not got:
     got=true
     snap=0
     mark=g.clock
    if g.clock>mark+.37*snap and snap<5:
     look(g.p.direction_to(g.watcher.at).angle()+PI/2)
     await RenderingServer.frame_post_draw
     root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../"+mode+str(snap)+".png"))
     snap+=1
    if mode=="hit":
     press(KEY_W,false)
     await wait_normal(14.)
     if g.outcome:break
    if g.watcher.at.distance_to(g.p)<7:
     saving=true
     break
   if mode=="ridge" and frame<7 and g.clock>12.+frame*2.65:
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../ridge"+str(frame)+".png"))
    frame+=1
   if mode=="east" and g.hound.state=="TRACK" and g.clock>mark+.6 and snap<7 and g.hound.at.distance_to(g.p)<17:
    look(g.p.direction_to(g.hound.at).angle()+PI/2,-.1)
    await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../swim"+str(snap)+".png"))
    snap+=1
    mark=g.clock
   if g.watcher.at.distance_to(g.p)<10 and g.cooldown<=0 and g.watcher.state=="HUNT" and mode not in ["escape","hit"]:
    look(g.p.direction_to(g.watcher.at).angle()+PI/2,-.84)
    tap(KEY_F)
   look(g.p.direction_to(dest).angle()+PI/2+(1.35 if i%170>137 else 0.))
   press(KEY_W)
   press(KEY_SHIFT,g.hound.at.distance_to(g.p)<14 and g.hound.state=="TRACK")
   i+=1
   await physics_frame
  press(KEY_W,false)
  press(KEY_SHIFT,false)
  logit("reach")
  if g.outcome:break
  if mode=="escape" and saving:
   while not g.outcome and not g.hurt and g.clock<mark+7:await physics_frame
   logit("injury check "+str(g.hurt))
   look(g.p.direction_to(g.watcher.at).angle()+PI/2,-1.1)
   tap(KEY_F)
   tap(KEY_L)
   look(PI)
   press(KEY_W)
   press(KEY_SHIFT)
   await wait_normal(4.5)
   press(KEY_W,false)
   press(KEY_SHIFT,false)
   press(KEY_H)
   await wait_normal(2.3)
   press(KEY_H,false)
   await wait_normal(9.)
   await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../escaped.png"))
   logit("escape hurt="+str(g.hurt)+" dressing="+str(g.dressing))
   break
  if mode=="east" and dest==Vector2(39,24):
   look(0.)
   tap(KEY_F)
  if dest==g.E:
   tap(KEY_E)
   await wait_normal(.6)
   look(-1.9)
   tap(KEY_F)
   await wait_normal(.35)
  if dest==g.W:
   for t in [.16,.16,.85]:
    press(KEY_E)
    await wait_normal(t)
    press(KEY_E,false)
    await wait_normal(.35)
  if dest in [g.E,g.S]:tap(KEY_E)
  if dest==g.N:
   look(g.p.direction_to(Vector2(0,-99)).angle()+PI/2)
   press(KEY_E)
   await wait_normal(2.3)
   press(KEY_E,false)
 logit("result "+str(g.outcome))
 await create_timer(2.).timeout
 if g.outcome:
  tap(KEY_R)
  await scene_changed
  print("retry title ",current_scene.title)
 current_scene.finish()
