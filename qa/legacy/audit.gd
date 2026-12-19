extends SceneTree
func _initialize():
 for delay in [0,2,8,20,60]:
  var g=load("res://field.gd").new()
  root.add_child(g)
  g.layout()
  var old=""
  print("delay ",delay)
  for i in 7200:
   var go=g.clock>delay and g.p.y>21
   g.step(1./60,Vector2.UP if go else Vector2.ZERO,false,false,false,false)
   if old!=g.watcher.state:
    old=g.watcher.state
    print(snapped(g.clock,.01)," ",old," ",g.p," ",g.watcher.at," seek ",snapped(g.watcher.seek,.1)," hits ",g.strikes)
   if g.outcome:break
  print("result ",g.outcome," t=",g.clock)
  g.free()
 quit()
