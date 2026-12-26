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
func run():
 mode=OS.get_cmdline_user_args()[0]
 change_scene_to_file("res://main.tscn")
 await scene_changed
 g=current_scene
 for i in 3:await process_frame
 t0=Time.get_ticks_msec()
 tap(KEY_ENTER)
 press(KEY_TAB)
 await wait_normal(.6)
 press(KEY_TAB,false)
 logit("start")
 var west=mode=="west"
 var path=[Vector2(-12,24),Vector2(-68,24),g.W,Vector2(-68,-44),Vector2(-41,-58),g.N] if west else [Vector2(0,22),Vector2(10,24),Vector2(71,24),g.E,Vector2(75,30),g.S]
 if mode in ["hit","escape"]:path=[Vector2(0,24)]
 var old=""
 for dest in path:
  var i=0
  while not g.outcome and g.p.distance_to(dest)>2 and i<2250:
   var status=g.watcher.state+g.hound.state
   if status!=old:
    logit("tell")
    old=status
   if g.flares>1 and g.watcher.at.distance_to(g.p)<10 and g.cooldown<=0 and g.watcher.state=="HUNT" and mode!="hit":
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
  if mode=="escape":
   while not g.outcome and not g.hurt and g.clock<16:await physics_frame
   logit("wounded")
   look(g.p.direction_to(g.watcher.at).angle()+PI/2,-1.1)
   tap(KEY_F)
   look(-PI/2)
   press(KEY_W)
   press(KEY_SHIFT)
   await wait_normal(4.5)
   press(KEY_W,false)
   press(KEY_SHIFT,false)
   press(KEY_H)
   await wait_normal(2.3)
   press(KEY_H,false)
   logit("escape hurt="+str(g.hurt)+" dressing="+str(g.dressing))
   break
  if mode=="hit":
   await wait_normal(16)
   break
  if dest==g.W:
   for t in [.16,.16,.85]:
    press(KEY_E)
    await wait_normal(t)
    press(KEY_E,false)
    await wait_normal(.35)
  if dest in [Vector2(0,22),g.E,g.S]:tap(KEY_E)
  if dest==g.E:
   look(1.57)
   tap(KEY_F)
   await wait_normal(.38)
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
