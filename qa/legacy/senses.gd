extends SceneTree
func _initialize():call_deferred("run")
func run():
 var g=load("res://field.gd").new()
 root.add_child(g)
 g.layout()
 for soft in [true,false]:
  g.p=Vector2(0,43)
  g.watcher.at=Vector2(0,35)
  g.watcher.state="ROAM"
  g.strikes=0
  g.watcher.charge=0
  g.watcher.rest=0
  g.watcher.wind=0
  g.watcher.nav=0
  g.outcome=0
  g.immunity=0
  g.hurt=false
  for i in 420:
   g.step(1./60,Vector2.ZERO,false,soft,false,false)
   if i==40:print("ctrl ",soft," ",g.watcher.state)
  print("hits ",g.strikes," end ",g.outcome)
 g.p=Vector2(0,18)
 g.watcher.at=Vector2(0,6)
 print("cabin sees ",g.visible_to_watcher())
 g.p=Vector2(-24,33)
 g.watcher.at=Vector2(-24,25)
 print("rock sees ",g.visible_to_watcher())
 g.p=Vector2(0,43)
 g.hound.at=Vector2(0,35)
 g.hound.seek=0
 g.hound.stop=0
 g.disturbance(g.p,3.)
 print("soft hunt ",g.hound.seek)
 g.disturbance(g.p,19.)
 print("walk hunt ",g.hound.seek)
 g.toss()
 print("flare pulled ",g.hound.last," ",g.flares)
 g.flares=0
 g.p=g.W+Vector2.DOWN*2
 for t in [.2,.2,.9]:
  g.interact(true)
  g.key_time=t
  g.interact(false)
 print("empty horn ",g.water_call)
 quit()
