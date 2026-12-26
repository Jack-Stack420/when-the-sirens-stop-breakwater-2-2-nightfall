extends SceneTree
func _initialize():call_deferred("run")
func run():
 var g=load("res://field.gd").new()
 root.add_child(g)
 g.layout()
 for west in [false]:
  g.lamp_on=false
  g.build_grid()
  g.lights.clear()
  g.velocity=Vector2.ZERO
  g.breath=6.
  g.tired=false
  g.water_call=false
  g.hurt=false
  g.flares=3
  g.strikes=0
  g.p=g.start
  g.clock=0
  g.outcome=0
  for goal in ([Vector2(-12,24),Vector2(-68,24),g.W,Vector2(-68,-44),Vector2(-41,-58),g.N] if west else [Vector2(7,23),Vector2(39,24),Vector2(77,24),Vector2(76,-18),g.E,Vector2(77,-18),Vector2(75,30),g.S]):
   for i in 2200:
    if g.p.distance_to(goal)<2:break
    if g.watcher.at.distance_to(g.p)<11 and g.cooldown<=0 and g.watcher.state=="HUNT":
     g.pitch=-.6
     g.yaw=g.p.direction_to(g.watcher.at).angle()+PI/2
     g.toss()
    if g.outcome:break
    g.step(1./60,g.p.direction_to(goal).rotated(1.35 if i%170>137 else 0.),g.hound.at.distance_to(g.p)<13 and g.hound.seek>0,false,false,false)
   print(goal,g.p," ",g.clock," ",g.flares," hits ",g.strikes," ",g.watcher.at," ",g.hound.at)
   if goal==g.W:
    for t in [8,8,54]:
     g.interact(true)
     for j in t:g.step(1./60,Vector2.ZERO,false,false,true,false)
     g.interact(false)
   if goal==g.N:
    g.yaw=0
    for j in 130:g.step(1./60,Vector2.ZERO,false,false,true,false)
   if goal==Vector2(39,24):
    g.yaw=0
    g.toss()
   if goal in [g.S,g.E]:g.interact(true)
   if goal==g.E:
    g.yaw=-1.9
    g.pitch=0
    g.toss()
    for j in 23:g.step(1./60,Vector2.ZERO,false,false,false,false)
  print("result ",g.outcome," ",g.clock)
 quit()
