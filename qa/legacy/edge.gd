extends SceneTree
func _initialize():call_deferred("run")
func run():
 var g=load("res://field.gd").new()
 root.add_child(g)
 g.layout()
 g.p=g.S
 g.interact(true)
 print("dark landing ",g.outcome)
 g.flares=0
 g.p=g.E+Vector2.DOWN*2
 g.interact(true)
 g.p=g.S
 g.interact(true)
 print("depleted ",g.outcome," active ",g.air_call)
 g.p=g.W+Vector2.DOWN*2
 for t in [.9,.3,.2,.8]:
  g.interact(true)
  g.key_time=t
  g.interact(false)
  print("pattern ",g.pattern," horn ",g.water_call)
 g.p=g.N+Vector2.RIGHT*2
 for i in 140:g.step(1./60,Vector2.ZERO,false,false,true,false)
 print("both calls, no flares, horn victory ",g.outcome)
 g.p=Vector2(2,43)
 g.watcher.at=Vector2(2,18)
 g.watcher.face=Vector2.DOWN
 g.lamp_on=false
 print("dark 25 m ",g.visible_to_watcher())
 g.lamp_on=true
 print("lit 25 m ",g.visible_to_watcher())
 quit()
