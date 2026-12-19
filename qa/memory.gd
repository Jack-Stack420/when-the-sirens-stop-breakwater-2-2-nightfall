extends SceneTree
var g
var old=""
var failed=0
func init():
 if g:g.free()
 g=load("res://field.gd").new()
 root.add_child(g)
 g.layout()
 old=""
func test(yes,label):
 if not yes:failed+=1
 print("PASS " if yes else "FAIL ",label)
func run(t,dir=Vector2.ZERO,fast=false,soft=false):
 for i in roundi(t*60):
  g.step(1./60,dir,fast,soft,false,false)
  var h=g.watcher
  var s=g.hound
  var tag=h.state+"/"+s.state
  if old!=tag:
   print(snapped(g.clock,.01)," ",tag," P",g.p.snapped(Vector2(.1,.1))," W",h.at.snapped(Vector2(.1,.1))," memory",h.last," route",h.wish," cone ",snapped(h.face.dot(h.at.direction_to(g.p)),.01)," charge ",snapped(h.charge,.01)," seek ",snapped(h.seek,.1)," squid ",s.at," goal ",s.last)
   old=tag
func _initialize():
 for soft in [false,true]:
  init()
  g.watcher.at=Vector2(0,35)
  g.watcher.face=Vector2.DOWN
  run(.95,Vector2.ZERO,false,soft)
  test(g.watcher.state=="SEEN" and not g.hurt,"tell holds")
  run(11,Vector2.ZERO,false,soft)
  test(g.outcome==3 and g.strikes==2,"open exposure crouch="+str(soft))
 init()
 g.watcher.at=Vector2(0,35)
 test(not g.visible_to_watcher(),"rear invisible")
 g.watcher.face=Vector2.DOWN
 g.watcher.at=Vector2(0,25)
 g.lamp_on=false
 test(not g.visible_to_watcher(),"18m dark")
 g.lamp_on=true
 test(g.visible_to_watcher(),"18m lit")
 g.watcher.at=Vector2(0,1)
 g.p=Vector2(0,12)
 test(not g.visible_to_watcher(),"shut door")
 g.toggle(1)
 test(g.visible_to_watcher(),"open door")
 g.watcher.at=Vector2(-12,21)
 g.p=Vector2(-12,33)
 test(not g.visible_to_watcher(),"split stone")
 init()
 g.watcher.at=Vector2(0,25)
 g.watcher.face=Vector2.UP
 g.p=Vector2(0,14)
 run(1.95)
 g.toggle(0)
 run(.5)
 var last=g.watcher.last
 run(.7,Vector2.LEFT)
 run(.2)
 run(1.1,Vector2.RIGHT)
 run(6)
 test(g.watcher.last==last and g.watcher.state=="ROAM" and g.escapes==1,"reversal behind door, 8s search expired")
 init()
 g.hound.at=Vector2(0,35)
 run(.5)
 test(g.hound.state=="ROAM","squid ignores flashlight")
 g.disturbance(g.p,3.)
 test(g.hound.seek==0,"dry crouch ignored")
 g.disturbance(Vector2(0,24),22.)
 run(.5)
 test(g.hound.state=="LISTEN","squid warns")
 run(1.)
 g.disturbance(Vector2(12,24),85.)
 run(1.3)
 g.disturbance(g.p,28.)
 test(g.hound.last==Vector2(12,24),"flare overrides competing step")
 run(7.)
 test(g.hound.state=="ROAM","squid releases stale event")
 init()
 g.hound.at=Vector2(0,41)
 g.disturbance(g.p,20.)
 run(1.2)
 var dir=g.hound.bearing
 run(.75,Vector2.RIGHT,true)
 run(.32)
 test(g.hound.bearing==dir and not g.hurt and g.hound.rest>0,"sidestepped locked jet")
 init()
 g.hound.at=Vector2(0,37)
 g.watcher.at=Vector2(0,33)
 g.watcher.face=Vector2.DOWN
 g.disturbance(g.p,23.)
 run(1.66)
 test(g.watcher.track and g.hound.seek>0,"overlap")
 g.pitch=-1.
 g.toss()
 run(2.,Vector2.RIGHT,true)
 test(g.watcher.state=="RECOIL" and not g.hurt,"low flare split and escape")
 print("failures ",failed)
 g.free()
 quit(failed)
