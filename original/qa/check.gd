extends SceneTree
func _initialize():call_deferred("run")
func press(k):
 var e=InputEventKey.new()
 e.keycode=k
 e.pressed=true
 Input.parse_input_event(e)
 Input.flush_buffered_events()
 e=e.duplicate()
 e.pressed=false
 Input.parse_input_event(e)
 Input.flush_buffered_events()
func run():
 change_scene_to_file("res://main.tscn")
 await scene_changed
 for route in [2,1]:
  var g=current_scene
  assert(g.sounds.size()==10)
  # Accelerated simulation cannot mix hundreds of footsteps in one frame.
  g.sounds.clear()
  print("Entry ",g.title," ",g.phase)
  press(KEY_ENTER)
  press(KEY_ESCAPE)
  print("pause ",g.paused)
  press(KEY_ESCAPE)
  press(KEY_E)
  if g.phase!=0 or g.title or g.paused:quit(1);return
  for dest in [g.BASE,Vector2(-36,30),g.WEST,Vector2(0,-25),g.EAST]:
   var steps=0
   while g.phase<4 and g.p.distance_to(dest)>3 and steps<4000:
    var d=g.p.direction_to(dest)
    g.step(0.1,d.rotated(1.45 if steps%120>100 else 0.0),route==2,route!=2 and (g.beast.distance_to(g.p)<31 or g.water(g.p)))
    g.presentation(.1)
    if route!=2 and g.beast.distance_to(g.p)<35 and g.cooldown<=0:press(KEY_Q)
    steps+=1
   press(KEY_E)
   print("E ",g.p," phase ",g.phase," time ",g.clock)
   if g.phase==1:
    for i in 180:
     g.step(0.1,Vector2.ZERO,false,false)
     g.presentation(.1)
     if i in [11,72,122]:print(g.radio.text)
   if g.phase>=4:break
  for i in 75:g.presentation(.1)
  print(g.radio.text)
  if route==2:
   press(KEY_R)
   await scene_changed
 current_scene.finish()
