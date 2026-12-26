extends SceneTree
func _initialize():call_deferred("run")
func run():
 var g=load("res://field.gd").new()
 root.add_child(g)
 g.layout()
 g.p=Vector2(0,43)
 g.watcher.at=Vector2(0,35)
 for i in 780:
  if i==60:
   g.pitch=-1.1
   g.toss()
  if i==61:g.lamp_on=false
  g.step(1./60,Vector2.LEFT if i in range(61,356) else Vector2.ZERO,true,false,false,false)
  if i%120==0:print("t ",i/60," ",g.watcher.state," d ",g.p.distance_to(g.watcher.at)," hits ",g.strikes)
 print("hunts ",g.pursuits," escapes ",g.escapes)
 g.hurt=true
 g.outcome=0
 for i in 120:g.step(1./60,Vector2.ZERO,false,false,false,true)
 print("wound ",g.hurt," bandage ",g.dressing)
 quit()
