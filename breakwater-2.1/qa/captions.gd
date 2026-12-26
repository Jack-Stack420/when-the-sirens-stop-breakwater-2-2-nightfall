extends SceneTree
func _initialize():call_deferred("run")
func run():
 change_scene_to_file("res://main.tscn")
 await scene_changed
 var g=current_scene
 g.set_physics_process(false)
 g.clock=1.
 g.event("cry",g.p+Vector2(0,5))
 g.instruments()
 print("default hidden ",g.alert.text=="")
 var e=InputEventKey.new()
 e.keycode=KEY_C
 e.pressed=true
 g._input(e)
 g.event("snap",g.p+Vector2(40,0))
 g.instruments()
 print("far hidden ",g.alert.text=="")
 g.event("snap",g.p+Vector2(6,0))
 g.instruments()
 print("near ",g.alert.text)
 g.clock+=1.2
 g.instruments()
 print("expired ",g.alert.text=="")
 g.finish()
