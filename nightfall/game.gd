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
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 world()
 load_options()
 setup()
 for i in 5:rows.append(label(panel,Vector2(73,291+i*53),24))
 panel.color=Color("03090bbc")
 var fade=ColorRect.new()
 fade.size=Vector2(1280,720)
 fade.color=Color.BLACK
 fade.mouse_filter=Control.MOUSE_FILTER_IGNORE
 add_child(fade)
 var tween=create_tween()
 tween.tween_interval(.13)
 tween.tween_property(fade,"modulate:a",0.,.54)
 tween.tween_callback(fade.queue_free)
func _input(e):
 if closing:return
 if (title or paused) and menu_input(e):return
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
 if k in [KEY_C,KEY_B,KEY_M,KEY_BRACKETLEFT,KEY_BRACKETRIGHT]:save_options()
 if paused:return
 if title:
  if k==KEY_ENTER:
   title=false
   event("intro")
  return
 if outcome:
  if k==KEY_R:finish(true)
  return
 if k==KEY_J and dialogue<=0:transmission(last_call)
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
  cam.position=v(p,lerpf(cam.position.y-ground(p),1.14 if quiet else 1.73,dt*9)+sin(stride)*.004)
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
const SCRIPT={
 "intro":["••  ELI    /    Six, it’s Eli. Flood took the dock.\nI’m on the roof of the stranded launch with two kids.","••  ELI    /    Send a boat from the west horn, or call Flight from the east pump."],
 "boat":["••  LAUNCH    /    Copy the horn. We’re coming upriver.\nSweep the pier light over us so we can reach Eli."],
 "flight":["••  FLIGHT    /    Flight here. We see the strip lights.\nPut a flare in the south circle and we’ll lift all three."],
 "home":["••  ELI    /    Six, it’s Eli. Both kids are safe. Come on home."],
 "call":["Hey. Hey, I… I see you. Down by the water."]}
var spoken=""
var dialogue=0.
var recorder=-1.
var last_call="intro"
var station=""
var voice
func transmission(id,where=null):
 if is_instance_valid(voice):voice.queue_free()
 spoken=id
 if id!="call":last_call=id
 station="CABIN LOG   01:12   /   ELI     " if where==null else "OUTSIDE   /   NO RADIO KEY     "
 dialogue=sounds[id].get_length()+.45
 if where==null:play("key",null,-4.)
 voice=play(id,where,0.,1.,45)
func speech(dt):
 if is_instance_valid(voice) and voice.playing:
  dialogue=maxf(.45,sounds[spoken].get_length()+.45-voice.get_playback_position())
 else:dialogue=maxf(0.,minf(.45,dialogue)-dt)
 if outcome or title or dialogue>0:return
 if recorder<0 and clock>12. and (p.distance_to(C)<14 or inside(p) or clock>16.):
  recorder=clock
  transmission("call")
 elif recorder>0. and clock-recorder>7.5 and not echo_played:
  echo_played=true
  transmission("call",watcher.at)
func words():
 if dialogue<=0:return ""
 if spoken=="call":return station+SCRIPT["call"][0]
 return SCRIPT[spoken][1 if spoken=="intro" and dialogue<4.4 else 0]
func event(id,at=null,vol=0.,rate=1.):
 if id in SCRIPT:
  transmission(id,at)
  return
 if id in ["pump","rotor","flare","long","short"]:vol-=6.
 if dialogue>0:vol-=4.
 if aid and at!=null and id in ["cry","thud","snap","rattle"] and p.distance_to(at)<31 and (clock>priority or id in ["cry","snap"]):
  var local=(at-p).rotated(-yaw)
  var side="behind" if local.y>abs(local.x) else ("left" if local.x<0 else "right")
  if -local.y>abs(local.x):side="ahead"
  ear="["+{"cry":"a throat opens","thud":"heavy step","rattle":"suckers peeling","snap":"jet shriek"}[id]+" • "+side+"]"
  ear_until=clock+1.12
  if id in ["cry","snap"]:priority=clock+.92
 play(id,at,vol,rate,32 if id in ["call","short","long"] else 16)
func setup():
 for id in "wind key call cry thud kill step splash boat flight intro home pump rotor pack flare short long rattle snap slide".split(" "):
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
 chart.visible=page==0 and key(KEY_TAB) and not paused and not outcome
 if chart.visible:panel.visible=false
 if chart.visible:chart.queue_redraw()
 ui.visible=not show and not chart.visible
 if show:
  draw_menu()
  if outcome and not paused:
   headline.text=["","FOLLOW THE LIGHT","ABOVE THE PINES","SIGNAL LOST"][outcome]
   legend.text=["","The boat follows your beam past the submerged trees.\nThree survivors aboard. Two clean tones. Then Eli.","Your flare cuts through the mist. Flight lowers the basket.\nTwo children rise through the spray. Eli goes up last.","The "+receiver.to_lower()+" caught you twice."][outcome]
   controls.text=("••   ELI    /    Six, it’s Eli. Both kids are safe. Come on home." if outcome<3 else ("Break sight behind stone. Aim F at your feet, sprint sideways, then cut the lamp." if receiver=="WARDEN" else "Keep to dry ground. Throw fire away from your escape and sidestep the squid."))
   lower.text="R     New shift                ESC     Menu"
 var danger=.3 if hurt else 0.
 veil.material.set_shader_parameter("danger",maxf(danger,flash*2.6))
 if paused:return
 speech(dt)
 if not outcome and not title:instruments()
 if outcome and ending<=dt*1.01:
  if outcome<3:event("home")
  if outcome==2:event("rotor",null,-10)
 if outcome:
  line.text=words() if outcome<3 else ""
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
  cam.rotation=Vector3(.86 if tall else .03,-dir.angle()-PI/2,0)
  cam.position=v(p,2.61 if tall else 1.21)
  light.light_energy=2.2
  light.light_color=Color("ffad7c")
  finish_pose(tall,ending)
func instruments():
 sub.text=""
 if hurt:sub.text="Bleeding   ·   Hold H while still" if dressing else ("No dressing   ·   Check porch locker" if supply else "No dressing   ·   One more hit is fatal")
 elif tired:sub.text="Out of breath"
 line.text=words() if dialogue>0 else (caption if line_time>0 else "")
 if dialogue>0 and line_time>0 and not hurt:sub.text=caption
 alert.text=ear if aid and clock<ear_until else ""
 prompt.text=""
 if abs(p.x)>88 or p.y>79 or p.y< -73:prompt.text="Deep water"
 match zone():
  0:prompt.text="Launch answering   /   Go to north pier" if water_call else "E    •    Tap twice, hold 0.7 s, release     /     "+pattern+(" ━" if key_time>=.62 else "")
  1:prompt.text="Strip powered    /    Signal at south circle" if air_call else "E    /    Power the landing strip    •    Loud"
  2:prompt.text="E    /    Hold and face the boat light   "+str(int(beam*50))+"%" if water_call else "Pier    /    Call a boat at the west horn"
  3:prompt.text="E    /    Fire rescue flare" if air_call else "Landing field    /    East pump supplies power"
  4:prompt.text="E    /    Take flares and field dressing" if supply else "Empty locker"
 if entrance()>=0:
  var k=entrance()
  var behind=(doors[k]-p).dot(Vector2.UP.rotated(yaw))<0
  prompt.text="E    /    "+("Close" if ajar[k] else "Open")+(" door behind you" if behind else " storm door")
 if heal>0:prompt.text="Dressing wound   %d%%"%int(heal*55)
func animate(dt):
 move_doors(dt)
 rain.visible=not inside(p)
 radio_body.visible=not title and not outcome
 radio_body.rotation=Vector3(-.23,-.44,-.17+sin(stride*.5)*.027)
 radio_body.position.y=(-.376+sin(stride)*.009+sin(clock*2)*.004-.064*int(running))*.32
 for i in leds.size():leds[i].visible=i<flares
 arc.rotation.y=-yaw if spotlight.visible else 0
 env.ambient_light_energy=(.48 if brightness else .148)+pow(max(0.,cos(clock*.29+2)),105)*.22
 env.fog_light_energy=1.26 if brightness else .95
 light.light_energy=(10 if brightness else 7.25) if lamp_on else 0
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
 var fwd=hound.face
 var sideways=Vector2(fwd.y,-fwd.x)
 dog.rotation.x=-atan((ground(hound.at+fwd)-ground(hound.at-fwd))*.5)
 dog.rotation.z=atan((ground(hound.at+sideways)-ground(hound.at-sideways))*.5)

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

var page=0
var selected=0
var volume=80
var rows=[]
const PREFS="user://nightfall_menu.cfg"
func load_options():
 var cfg=ConfigFile.new()
 cfg.load(PREFS)
 volume=clampi(cfg.get_value("options","volume",80),0,100)
 sens=clampf(cfg.get_value("options","sens",.002),.0005,.005)
 brightness=cfg.get_value("options","brightness",false)
 aid=cfg.get_value("options","captions",false)
 AudioServer.set_bus_volume_db(0,linear_to_db(maxi(1,volume)*.01))
 AudioServer.set_bus_mute(0,volume==0 or cfg.get_value("options","mute",false))
func save_options():
 var cfg=ConfigFile.new()
 var opts={"volume":volume,"sens":sens,"brightness":brightness,"captions":aid,"mute":AudioServer.is_bus_mute(0)}
 for k in opts:cfg.set_value("options",k,opts[k])
 cfg.save(PREFS)
func menu_items():
 if page==1:
  return ["Master volume          ‹   "+("Muted" if AudioServer.is_bus_mute(0) else str(volume)+"%")+"   ›","Brightness                 ‹   "+("Lifted" if brightness else "Night")+"   ›","Mouse sensitivity     ‹   %d%%   ›"%roundi(sens*50000),"Sound captions        ‹   "+("On" if aid else "Off")+"   ›","Back"]
 if page==2:return ["Back"]
 return ["Resume" if paused else "Play","Settings","Controls","Main menu","Quit"] if paused else ["Play","Settings","Controls","Quit"]
func draw_menu():
 var result=outcome and not paused
 card.text="WHEN THE SIRENS STOP     /     LOWER KETTLE    +    06"
 headline.text=["SHIFT PAUSED" if paused else "BREAKWATER","Settings","Controls"][page]
 legend.text=["N I G H T F A L L      /      02.2","Changes save automatically.",""][page]
 legend.position.y=246 if result else 215
 controls.text=""
 if page==2:
  controls.text="WASD    Move       Mouse    Look       Shift    Sprint       Ctrl    Quiet steps\nE    Doors and gear       F    Throw flare       L    Lamp       H    Hold still to heal\nTab    Field chart       J    Replay       C    Captions       B    Brightness\nM    Mute       F11    Fullscreen       [  ]    Sensitivity       Esc    Pause\n\nAim low to throw close. Fire repels the tall one and draws the squid."
 lower.text="↑ ↓    Select      ← →    Adjust      Esc    Back" if page==1 else ("Esc    Back" if page else "↑ ↓    Select       Enter    Confirm"+("       Esc    Resume" if paused else "       Tab    Field chart"))
 var items=menu_items()
 for i in rows.size():
  rows[i].visible=not result and i<items.size()
  if rows[i].visible:
   rows[i].text=("▸    " if i==selected else "     ")+items[i]
   rows[i].modulate=Color("ffbb68") if i==selected else Color("ced6d4")
func resume_world():
 var starting=title
 title=false
 paused=false
 selected=0
 Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
 for n in get_children():
  if n is AudioStreamPlayer or n is AudioStreamPlayer3D:n.stream_paused=false
 if starting:event("intro")
func menu_input(e):
 if title and key(KEY_TAB):return true
 var count=menu_items().size()
 var change=1
 if e is InputEventMouse:
  var pos=panel.get_local_mouse_position()
  var index=floori((pos.y-281)/53.)
  if pos.x<65 or pos.x>560 or index<0 or index>=count:return true
  selected=index
  if not (e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT):return true
  if pos.x<380:change=-1
 elif e is InputEventKey and e.pressed and not e.echo:
  match e.keycode:
   KEY_UP,KEY_DOWN:
    selected=wrapi(selected+(1 if e.keycode==KEY_DOWN else -1),0,count)
    return true
   KEY_ESCAPE:
    if page:page=0
    elif paused:resume_world()
    else:finish()
    selected=0
    return true
   KEY_LEFT,KEY_RIGHT:
    if page!=1 or selected==4:return true
    change=-1 if e.keycode==KEY_LEFT else 1
   KEY_ENTER,KEY_KP_ENTER,KEY_SPACE:pass
   _:return false
 else:return false
 if page==2 or (page==1 and selected==4):
  page=0
  selected=0
 elif page==1:
  match selected:
   0:
    volume=clampi(volume+change*5,0,100)
    AudioServer.set_bus_volume_db(0,linear_to_db(maxi(volume,1)*.01))
    AudioServer.set_bus_mute(0,volume==0)
   1:brightness=!brightness
   2:sens=clampf(sens+change*.00025,.0005,.005)
   3:aid=!aid
  save_options()
 elif selected==0:resume_world()
 elif selected<=2:
  page=selected
  selected=0
 elif selected==3 and paused:finish(true)
 else:finish()
 return true
