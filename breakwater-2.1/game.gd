extends "res://art.gd"
var title=true
var paused=false
var ending=0.
var brightness=false
var sens=.002
func _ready():
 get_tree().auto_accept_quit=false
 layout()
 add_child(cam)
 cam.current=true
 cam.fov=80
 cam.position=v(p,1.7)
 Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
 world()
 setup()
func _input(e):
 if closing:return
 if e is InputEventMouseMotion and not title and not paused and not outcome:
  var delta_mouse=e.screen_relative if e.screen_relative!=Vector2.ZERO else e.relative
  yaw+=delta_mouse.x*sens
  pitch=clamp(pitch-delta_mouse.y*sens,-1.25,1.25)
 if not e is InputEventKey or e.echo:return
 var k=e.keycode
 if not e.pressed:
  if k==KEY_E and not title and not outcome:interact(false)
  return
 if k==KEY_ESCAPE:
  if title:finish()
  else:
   paused=!paused
   for node in get_children():
    if node is AudioStreamPlayer or node is AudioStreamPlayer3D:node.stream_paused=paused
   Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED
 if paused and k==KEY_X:finish()
 if k==KEY_F11:DisplayServer.window_set_mode(0 if DisplayServer.window_get_mode()==3 else 3)
 if k==KEY_C:
  aid=!aid
  say("Sound captions on" if aid else "Sound captions off",1.6)
 if k==KEY_B:brightness=!brightness
 if k==KEY_M:AudioServer.set_bus_mute(0,not AudioServer.is_bus_mute(0))
 if k==KEY_BRACKETLEFT:sens=max(.0005,sens-.00025)
 if k==KEY_BRACKETRIGHT:sens=min(.005,sens+.00025)
 if paused:return
 if title:
  if k==KEY_ENTER:
   title=false
   say("••  ELI    /    Roof of the launch. Two kids with me. Signal a boat or call Flight!",6)
   event("intro")
  return
 if outcome:
  if k==KEY_R:finish(true)
  return
 if k==KEY_E:interact(true)
 if k==KEY_F:toss()
 if k==KEY_L:lamp_on=!lamp_on
func key(k):return int(Input.is_key_pressed(k))
func _physics_process(dt):
 if closing:return
 if not (title or paused or outcome):
  yaw+=(key(KEY_RIGHT)-key(KEY_LEFT))*dt*1.95
  var move=Vector2(key(KEY_D)-key(KEY_A),key(KEY_S)-key(KEY_W)).normalized().rotated(yaw)
  step(dt,move,key(KEY_SHIFT)>0,key(KEY_CTRL)>0,key(KEY_E)>0,key(KEY_H)>0)
  cam.position=v(p,lerpf(cam.position.y,1.14 if quiet else 1.73,dt*9)+sin(stride)*.004)
  cam.rotation=Vector3(pitch,-yaw,0)
 if outcome and not paused:ending+=dt
 present(dt)
var sounds={}
var veil=ColorRect.new()
var chart=preload("res://chart.gd").new()
var sub
var prompt
var line
var alert
var panel
var ui
var card
var headline
var legend
var controls
var lower
var closing=false
var aid=false
var ear=""
var ear_until=0.
var priority=0.
func play(id,place=null,db=0,rate=1.0,radius=18):
 if not sounds.has(id):return
 var node
 if place==null:
  node=AudioStreamPlayer.new()
 else:
  node=AudioStreamPlayer3D.new()
  node.position=v(place,2.5)
  node.unit_size=radius
  node.max_distance=radius*4
  node.attenuation_filter_cutoff_hz=5000
 node.stream=sounds[id]
 node.volume_db=db
 node.pitch_scale=rate
 add_child(node)
 node.finished.connect(node.queue_free)
 node.play()
 return node
func label(parent,pos,size_px,center=false):
 var l=Label.new()
 l.position=pos
 l.add_theme_font_size_override("font_size",size_px)
 l.add_theme_color_override("font_color",Color("ece6d7"))
 l.add_theme_constant_override("outline_size",5)
 l.add_theme_color_override("font_outline_color",Color("03090ad0"))
 if center:
  l.size.x=1280
  l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 parent.add_child(l)
 return l
func event(id,at=null,vol=0.,rate=1.):
 if aid and at!=null and id in ["cry","thud","snap","rattle"] and p.distance_to(at)<31 and (clock>priority or id in ["cry","snap"]):
  var local=(at-p).rotated(-yaw)
  var side="behind" if local.y>abs(local.x) else ("left" if local.x<0 else "right")
  if -local.y>abs(local.x):side="ahead"
  ear="["+{"cry":"a throat opens","thud":"heavy step","rattle":"dry rattling","snap":"teeth snap"}[id]+" • "+side+"]"
  ear_until=clock+1.12
  if id in ["cry","snap"]:priority=clock+.92
 play(id,at,vol,rate,32 if id in ["call","short","long"] else 16)
func setup():
 for id in "wind call cry thud kill step splash boat flight intro home pump rotor pack flare short long rattle snap".split(" "):
  sounds[id]=load("res://"+id+".wav")
 sounds.wind.loop_mode=AudioStreamWAV.LOOP_FORWARD
 sounds.wind.loop_end=int(sounds.wind.get_length()*sounds.wind.mix_rate)
 event("wind",null,-10)
 veil.size=Vector2(1280,720)
 veil.material=ShaderMaterial.new()
 veil.material.shader=load("res://vignette.gdshader")
 add_child(veil)
 ui=Control.new()
 add_child(ui)
 sub=label(ui,Vector2(39,655),19)
 line=label(ui,Vector2(0,560),21,true)
 alert=label(ui,Vector2(0,87),20,true)
 prompt=label(ui,Vector2(0,405),22,true)

 chart.g=self
 add_child(chart)
 panel=ColorRect.new()
 panel.color=Color("04101b95")
 panel.size=veil.size
 add_child(panel)
 card=label(panel,Vector2(68,66),20)
 card.add_theme_color_override("font_color",Color("ffc27e"))
 headline=label(panel,Vector2(65,116),68)
 legend=label(panel,Vector2(70,246),23)
 controls=label(panel,Vector2(70,354),20)
 lower=label(panel,Vector2(70,592),24)
 lower.add_theme_color_override("font_color",Color("ffc27e"))
func present(dt):
 var show=title or paused or (outcome>0 and ending>(1.45 if outcome==3 else 4.))
 panel.visible=show
 chart.visible=key(KEY_TAB) and not paused and not outcome
 if chart.visible:panel.visible=false
 if chart.visible:chart.queue_redraw()
 ui.visible=not show and not chart.visible
 if show:
  card.text="WHEN THE SIRENS STOP     /     02.1       •       LOWER KETTLE"
  headline.text="BREAKWATER" if not paused else "SHIFT PAUSED"
  legend.text="Eli and two kids are stranded upstream. Get a rescue crew to them.\nSound the west horn for a boat or light the east strip for Flight."
  controls.text="WASD    move      Mouse    look      Shift    sprint      Ctrl    quiet steps      E    operate      Tab    chart\nF    throw flare   ·   aim down for a close throw      L    lamp      H    hold still and dress wound\nB    brightness       [  ]    sensitivity       M    mute       F11    fullscreen      C    sound captions\n\nCrouching won’t hide you in plain sight. Fire repels the tall one and calls the blind one."
  controls.text+="\nSound captions   "+("on" if aid else "off")
  lower.text="ENTER     Start shift                 TAB     Scout the chart                 ESC     Quit" if title else "ESC     Resume                 X     Quit"
  if outcome and not paused:
   headline.text=["","FOLLOW THE LIGHT","ABOVE THE PINES","SIGNAL LOST"][outcome]
   legend.text=["","The boat follows your beam past the submerged trees.\nThree survivors aboard. Two clean tones. Then Eli.","Your flare cuts through the mist. Flight lowers the basket.\nTwo children rise through the spray. Eli goes up last.","The "+receiver.to_lower()+" caught you twice."][outcome]
   controls.text=("••   ELI    /    We’re clear. Both kids are safe. Come home." if outcome<3 else ("Use logs to break sight. Aim F at your feet, sprint sideways, then cut the lamp." if receiver=="WARDEN" else "Keep to dry ground. Throw fire away from your escape and let the hound commit."))
   lower.text="R     New shift                ESC     Menu"
 var danger=.3 if hurt else 0.
 veil.material.set_shader_parameter("danger",maxf(danger,flash*2.6))
 if paused:return
 if not outcome and not title:instruments()
 if outcome and ending<=dt*1.01:
  if outcome<3:event("home")
  if outcome==2:event("rotor",null,-10)
 if outcome:
  line.text=""
  alert.text=""
  prompt.text=""
  if outcome==3:
   var h=watcher if receiver=="WARDEN" else hound
   var dir=p.direction_to(h.at)
   cam.rotation=Vector3(.58 if h==watcher else -.37,-dir.angle()-PI/2,0.)
   cam.position=v(p,1.36)
  elif outcome==2:
   cam.rotation=Vector3(.99,0,0)
   cam.position=v(S,1.8)
 animate(dt)
 if outcome==3:
  var tall=receiver=="WARDEN"
  var actor=creature if tall else dog
  var dir=p.direction_to(watcher.at if tall else hound.at)
  if dir==Vector2.ZERO:dir=Vector2.UP
  var lunge=exp(-8.*ending)
  actor.position=v(p+dir*((1.61 if tall else 2.52)+lunge*1.05))
  actor.rotation=Vector3(0,-dir.angle()-PI/2,0)
  cam.rotation=Vector3(.86 if tall else -.34,-dir.angle()-PI/2,0)
  cam.position=v(p,2.61 if tall else 1.21)
  light.light_energy=2.2
  light.light_color=Color("ffad7c")
  finish_pose(tall,ending)
func instruments():
 sub.text=""
 if hurt:sub.text="Bleeding   ·   Hold H while still" if dressing else "Bleeding"
 elif tired:sub.text="Out of breath"
 line.text=caption if line_time>0 else ""
 alert.text=ear if aid and clock<ear_until else ""
 prompt.text=""
 if abs(p.x)>88 or p.y>79 or p.y< -73:prompt.text="Deep water"
 match zone():
  0:prompt.text="Launch answering   /   Go to north pier" if water_call else "E    •    Tap twice, hold 0.7 s, release     /     "+pattern+(" ━" if key_time>=.62 else "")
  1:prompt.text="Strip powered    /    Signal at south circle" if air_call else "E    /    Power the landing strip    •    Loud"
  2:prompt.text="E    /    Hold and face the boat light   "+str(int(beam*50))+"%" if water_call else "Pier    /    Call a boat at the west horn"
  3:prompt.text="E    /    Fire rescue flare" if air_call else "Landing field    /    East pump supplies power"
  4:prompt.text="E    /    Take flares and field dressing" if supply else "Empty locker"
 if heal>0:prompt.text="Dressing wound   %d%%"%int(heal*55)
func animate(dt):
 radio_body.visible=not title and not outcome
 radio_body.rotation=Vector3(-.23,-.44,-.17+sin(stride*.5)*.027)
 radio_body.position.y=-.376+sin(stride)*.009+sin(clock*2)*.004-.064*int(running)
 for i in leds.size():leds[i].visible=i<flares
 arc.rotation.y=-yaw if spotlight.visible else 0
 env.ambient_light_energy=(.86 if brightness else .46)+pow(max(0.,cos(clock*.29+2)),105)*.8
 env.fog_light_energy=1.26 if brightness else .95
 light.light_energy=(7 if brightness else 4) if lamp_on else 0
 red[0].visible=sin(clock*3)>-.1
 red[1].light_energy=10 if red[0].visible else 0
 flood.light_energy=10 if air_call else 4
 for n in ring+lampposts:n.visible=air_call
 spotlight.visible=water_call and zone()==2 and key(KEY_E)
 spotlight.rotation=Vector3(-.088,-yaw,0)
 boat_node.visible=water_call
 boat_node.position.y=sin(clock*2)*.23
 if outcome==1:
  boat_node.position.x=min(16.,ending*4.)
  cam.rotation=Vector3(.06,-atan2(boat_node.position.x-p.x,p.y+99),0)
 rotor.visible=air_call
 if outcome==2:
  flaresprites[4].visible=true
  flaresprites[4].position=v(S,ending*10.)+Vector3(3,0,-9)
 rotor.position=v(S,27)+Vector3(17*cos(clock*.35),1,-18+7*sin(clock*.35)) if outcome!=2 else v(S,17)+Vector3(0,0,-10)
 rotor.rotation.y=clock*.35
 blades_node.rotation.y+=dt*18
 for i in 5:
  flamelights[i].visible=i<lights.size()
  smoke[i].emitting=i<lights.size()
  flaresprites[i].visible=i<lights.size()
  if i==4 and outcome==2:
   flaresprites[i].visible=true
   flaresprites[i].position=v(S,ending*10.)+Vector3(3,0,-9)
   smoke[i].emitting=true
   smoke[i].position=flaresprites[i].position
   continue
  if i>=lights.size():continue
  var f=lights[i]
  var t=clamp((12-f[1])/.37,0.,1.)
  flamelights[i].position=v(f[2].lerp(f[0],t),lerpf(1.3,.44,t)+sin(t*PI))
  flamelights[i].light_energy=(11+sin(clock*31)*1.6)*min(1.,f[1])
  flaresprites[i].position=flamelights[i].position
  smoke[i].position=flamelights[i].position
 pose_hunters(dt)
func _notification(what):
 if what==NOTIFICATION_WM_CLOSE_REQUEST:finish()
func finish(restart=false):
 if closing:return
 closing=true
 for node in get_children():
  if node is AudioStreamPlayer or node is AudioStreamPlayer3D:
   node.stream_paused=false
   node.stop()
   node.stream=null
 await get_tree().create_timer(.25,true,false,true).timeout
 if restart:get_tree().reload_current_scene()
 else:get_tree().quit()
