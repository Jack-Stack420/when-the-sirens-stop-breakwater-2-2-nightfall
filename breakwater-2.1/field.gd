extends Node3D
const W=Vector2(-68,-25)
const E=Vector2(67,-23)
const N=Vector2(0,-71)
const S=Vector2(29,66)
const C=Vector2(0,20)
const start=Vector2(0,43)
const places=[W,E,N,S,C]
const names=["COUNTY HORN","EAST PUMP","PIER LIGHT","LANDING FIELD","WARDEN CABIN"]
var p=start
var yaw=0.
var pitch=0.
var velocity=Vector2.ZERO
var clock=0.
var breath=6.
var tired=false
var stride=0.
var quiet=false
var running=false
var lamp_on=false
var solids=[]
var trees=[]
var water_call=false
var air_call=false
var supply=true
var flares=3
var dressing=true
var hurt=false
var outcome=0
var caption=""
var line_time=0.
var pattern=""
var key_time=-1.
var beam=0.
var sound_level=0.
var boot=0.
var cooldown=0.
var heal=0.
var flash=0.
var aim=Vector2.UP
var lights=[]
var hazard=""
var receiver=""
func v(a,h=0.):return Vector3(a.x,h,a.y)
func creek(a):return abs(a.x-43.-sin(a.y*.085)*7.)<5.4 and abs(a.y-24)>3.3 and abs(a.y+44)>3.3
func obstacle(x,z,w,d):
 solids.append(Rect2(x-w*.5,z-d*.5,w,d))
func layout():
 obstacle(0,12,13.4,9.8)
 for a in [[-24,29,9,4],[-42,7,5,11],[-16,-9,11,5],[-52,-32,13,5],[-76,-1,6,7],[-30,-45,6,10],[-9,-59,9,4],[19,-33,6,11],[27,4,9,4],[59,-8,6,6],[78,18,9,5],[47,48,7,5],[7,58,5,8],[-42,59,5,11],[-70,35,10,6]]:
  obstacle(a[0],a[1],a[2],a[3])
 var rng=RandomNumberGenerator.new()
 rng.seed=947
 for i in 820:
  var a=Vector2(rng.randf_range(-114,114),rng.randf_range(-79,106))
  if creek(a) or abs(a.y-24)<3.3 or abs(a.y+44)<3.3 or abs(a.x)<4 or abs(a.x-28)<3 or abs(a.x+68)<3:continue
  var ok=true
  for q in places:
   if a.distance_to(q)<(15 if q==S else 10):ok=false
  for r in solids:
   if r.grow(2).has_point(a):ok=false
  if ok and not (a.distance_to(W)<21 and abs(a.x-W.x)<7):trees.append(a)
 for a in [W,E,N,C]:obstacle(a.x,a.y,1.25,.65)
 obstacle(67,-26,5.4,2.2)
 build_grid()
func slide(a,delta):
 for axis in [0,1]:
  var b=a
  b[axis]+=delta[axis]
  for r in solids:
   if r.grow(.36).has_point(b):b=a
  a=b
 for t in trees:
  if a.distance_squared_to(t)<.46:a=t+(a-t).normalized()*.68
 return a.clamp(Vector2(-91,-75),Vector2(91,82))
func event(_id,_place=null,_vol=0.,_pitch=1.):pass
func say(s,t=4.):
 caption=s
 line_time=t
func zone():
 for i in 5:
  if p.distance_to(places[i])<(10 if i==3 else 4.2):return i
 return -1
func interact(down):
 if not down:
  if key_time>=0:
   pattern+=("L" if key_time>=.62 else "S")
   key_time=-1
   if pattern=="SSL":
    water_call=true
    say("••  LAUNCH    /    Code received. Sweep the pier light over us. We’ll follow it to Eli.",6)
    event("boat")
   elif not "SSL".begins_with(pattern):
    pattern=""
    say("No answer. Try again.   •   •   ━",2)
  return
 match zone():
  0:
   if not water_call and key_time<0:
    key_time=0.
    event("short",W)
    disturbance(W,120.)
  1:
   if not air_call:
    air_call=true
    event("pump",E)
    disturbance(E,110.)
    say("••  FLIGHT    /    Got your lights. Mark the south circle with a flare. We’ll lift all three.",6)
    event("flight")
  2:
   if not water_call:say("No boat. Sound the distress code at the west horn.")
  3:
   if not air_call:say("Strip dark. Start the east pump generator first.")
   elif flares>0:
    flares-=1
    event("flare",p,-9)
    outcome=2
   else:say("No flare. Check cabin supplies or use the west horn.")
  4:
   if supply:
    supply=false
    flares+=2
    dressing=true
    say("Eli’s locker   /   +2 flares   •   dressing stocked")
    event("pack")
   else:say("Locker empty.")


func toss():
 if flares==0 or cooldown>0:return
 flares-=1
 cooldown=.55
 var land=p
 for j in range(1,15):
  var b=p+Vector2.UP.rotated(yaw)*j*clamp(1.+pitch,.14,1.)
  var clear=true
  for r in solids:
   if r.grow(.15).has_point(b):clear=false
  if not clear:break
  land=b
 lights.append([land,12.,p])
 event("flare",land)
 disturbance(land,85.)
func step(dt,direction,fast,soft,use,bandage):
 if outcome:return
 clock+=dt
 line_time=max(0.,line_time-dt)
 cooldown=max(0.,cooldown-dt)
 flash=max(0.,flash-dt)
 if key_time>=0:
  if key_time<.62 and key_time+dt>=.62:event("long",W)
  key_time+=dt
  if zone()!=0:key_time=-1
 if zone()==2 and water_call and use:
  var a=Vector2.UP.rotated(yaw).dot(p.direction_to(Vector2(0,-99)))
  beam=clamp(beam+dt*(1. if a>.98 else -.4),0.,2.)
  if beam>=2:outcome=1
 if bandage and hurt and dressing and direction==Vector2.ZERO:
  heal+=dt
  if heal>1.8:
   hurt=false
   dressing=false
   event("pack")
   heal=0.
   say("Bleeding stopped.",1.6)
 else:heal=0.
 quiet=soft
 running=fast and not tired and not quiet and direction!=Vector2.ZERO
 breath=clamp(breath+dt*(-1 if running else 1.15),0.,4. if hurt else 6.)
 if breath==0:tired=true
 if breath>=2.3:tired=false
 var wet=creek(p)
 var speed=(7.2 if running else (2.25 if quiet else 4.15))*(.80 if wet else 1.)
 velocity=velocity.move_toward(direction*speed,dt*33.)
 p=slide(p,velocity*dt)
 stride+=velocity.length()*dt*2.65
 sound_level=0
 boot-=dt
 if direction!=Vector2.ZERO:
  sound_level=(54 if running else (3 if quiet else 19))+(22 if wet else 0)
  if boot<=0:
   event("splash" if wet else "step",null,-17 if quiet else (-6 if running else -12),randf_range(.85,1.15))
   disturbance(p,sound_level)
   boot=.26 if running else (.59 if quiet else .39)
 for f in lights:
  f[1]-=dt
  if f[1]<=0:lights.erase(f)
 if not outcome:dangers(dt)

# Navigation includes tree trunks. Sight uses exact trunk and structure geometry.
var grid=AStarGrid2D.new()
var watcher
var hound
var immunity=0.
var strikes=0
var fire_delay=0.
var echo_played=false
var pursuits=0
var escapes=0
class Hunter:
 var at:Vector2
 var wish:Vector2
 var last:Vector2
 var face=Vector2.DOWN
 var path=[]
 var seek=0.
 var gait=0.
 var state="ROAM"
 var charge=0.
 var wind=0.
 var rest=0.
 var sound=0.
 var anger=0.
 var index=0
 var stop=0.
 var aim_at=Vector2.ZERO
 var pace=0.
 var nav=0.
 var trail=[]
 func _init(origin,points):
  at=origin
  last=origin
  wish=origin
  trail=points
func build_grid():
 grid.region=Rect2i(-92,-76,185,160)
 grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
 grid.update()
 for r in solids:
  for x in range(floori(r.position.x)-1,ceili(r.end.x)+2):
   for y in range(floori(r.position.y)-1,ceili(r.end.y)+2):
    if r.grow(.8).has_point(Vector2(x,y)):grid.set_point_solid(Vector2i(x,y))
 for a in trees:
  var i=Vector2i(a.round())
  if grid.is_in_boundsv(i):grid.set_point_solid(i)
 watcher=Hunter.new(Vector2(14,20),[Vector2(-12,24),Vector2(-52,21),Vector2(-65,-20),Vector2(-39,-54),Vector2(-5,-69),Vector2(-20,-18),Vector2(14,23),Vector2(15,57)])
 hound=Hunter.new(Vector2(55,10),[Vector2(45,24),Vector2(48,-24),Vector2(69,-31),Vector2(75,34),Vector2(37,58)])
func clear(a,b):
 for r in solids:
  if AABB(v(r.position),v(r.size,4.)).intersects_segment(v(a,1.),v(b,1.))!=null:return false
 for t in trees:
  if t.distance_squared_to(a)<2800 and Geometry2D.get_closest_point_to_segment(t,a,b).distance_squared_to(t)<.078:return false
 return true
func visible_to_watcher():
 var d=watcher.at.distance_to(p)
 var bright=lamp_on or p.distance_to(C)<9 or (air_call and p.distance_to(S)<13)
 if d>(38 if bright else (29 if running else 22)):return false
 if d>14 and watcher.face.dot(watcher.at.direction_to(p))<.23:return false
 return clear(watcher.at,p)
func disturbance(at,volume):
 if at==W:
  watcher.index=2
  watcher.last=W
  watcher.seek=10
  return
 if at.distance_to(hound.at)>volume:return
 if hound.stop>0 and at.distance_to(hound.at)>3:return
 hound.last=at
 hound.seek=6. if volume<45 else 9.
 hound.anger=1 if volume>26 else .55
 if volume>=80:hound.stop=3.4
func free_cell(a):
 var q=Vector2i(a.round())
 if not grid.is_point_solid(q):return q
 for r in range(1,7):
  for j in range(-r,r+1):
   for k in range(-r,r+1):
    var i=q+Vector2i(j,k)
    if grid.is_in_boundsv(i) and not grid.is_point_solid(i):return i
 return q
func travel(h,dt,speed):
 h.nav-=dt
 if h.nav<=0 or h.wish.distance_to(h.aim_at)>4:
  h.nav=.4
  h.aim_at=h.wish
  h.path=Array(grid.get_point_path(free_cell(h.at),free_cell(h.wish),true))
  if h.path.size()>1:h.path.pop_front()
 while h.path.size()>1 and h.at.distance_to(h.path[0])<.74:h.path.pop_front()
 var to=h.wish
 if h.path.size()>0:to=h.path[0]
 if h.at.distance_to(h.wish)<2.6 and clear(h.at,h.wish):to=h.wish
 var old=h.at
 if h.at.distance_to(to)>.08 and speed>0:
  var dir=h.at.direction_to(to)
  h.face=h.face.rotated(clampf(h.face.angle_to(dir),-dt*6.,dt*6.))
  h.at=slide(h.at,dir*min(speed*dt,h.at.distance_to(to)))
 h.pace=old.distance_to(h.at)/dt
 h.gait+=h.pace*dt
func damage(h):
 if immunity>0:return
 strikes+=1
 immunity=3.5
 flash=.75
 heal=0
 breath=max(breath,3.5)
 tired=false
 event("kill",null,-4)
 if hurt:
  outcome=3
  receiver="WARDEN" if h==watcher else "REED HOUND"
 else:
  hurt=true
  say("Wounded    /    Get clear. Stand still and hold H to dress the bite.",4)
func dangers(dt):
 immunity=max(0.,immunity-dt)
 if clock>7 and not echo_played and watcher.at.distance_to(p)<45:
  echo_played=true
  event("call",watcher.at)
  say("NO RADIO KEY   /   “Hey. Hey, I– I see you. Down by the water.”",4)
 fire_delay-=dt
 if fire_delay<=0:
  fire_delay=1.2
  for f in lights:
   if hound.at.distance_to(f[0])<26:disturbance(f[0],85.)
 for h in [watcher,hound]:
  var eye=h==watcher
  var d=h.at.distance_to(p)
  var contact=d<2.35 and clear(h.at,p)
  h.rest=max(0.,h.rest-dt)
  h.stop=max(0.,h.stop-dt)
  h.seek=max(0.,h.seek-dt)
  h.sound-=dt
  var before=h.state
  var flame=null
  if eye:
   for f in lights:
    if f[1]<11.7 and h.at.distance_to(f[0])<11 and clear(h.at,f[0]):flame=f[0]
  var pace=3.3 if eye else 3.9
  if flame!=null:h.stop=4.5
  if eye and h.stop>0:
   h.state="RECOIL"
   if flame!=null:h.wish=(h.at+flame.direction_to(h.at)*16).clamp(Vector2(-90,-74),Vector2(90,81))
   h.wind=0
   h.charge=0
   h.seek=0
   pace=5. if h.at.distance_to(h.wish)>1 else 0.
  elif h.rest>0:
   h.state="RECOVER"
   pace=0
  elif h.wind>0:
   h.state="STRIKE"
   h.wind-=dt
   if h.wind<.22 and d>1.23:
    h.at=slide(h.at,h.face*dt*7.6)
    contact=h.at.distance_to(p)<2.35 and clear(h.at,p)
   pace=0
   if h.wind<=0:
    if contact:damage(h)
    h.rest=1.45
  elif contact and immunity>0:
   h.state="RECOVER"
   h.wish=h.at+p.direction_to(h.at)*4
   pace=2.
  elif contact and immunity<=0:
   h.face=h.at.direction_to(p)
   h.wind=.53 if eye else .43
   h.state="STRIKE"
   event("snap" if not eye else "cry",h.at)
   pace=0
  elif eye and visible_to_watcher():
   h.charge=min(1.,h.charge+dt*(2.2 if d<14 else .92))
   h.last=p
   h.seek=4.8
   h.wish=p
   h.state="SEEN" if h.charge<1 else "HUNT"
   pace=2.2 if h.charge<1 else 5.7
   if before!=h.state and h.state=="HUNT":
    event("cry",h.at)
    pursuits+=1
  elif h.seek>0:
   h.state="SEARCH" if eye else "TRACK"
   h.wish=h.last
   pace=(5.3 if h.charge>.3 else 4.5) if eye else (7.7 if h.anger>.8 else 5.1)
   if h.at.distance_to(h.last)<1.2:
    pace=0
    h.face=h.face.rotated(dt*2)
    if h.stop<=0:h.seek=min(h.seek,1.15)
  else:
   h.state="ROAM"
   h.wish=h.trail[h.index%h.trail.size()]
   if h.at.distance_to(h.wish)<2.2:h.index+=1
  if eye and h.state not in ["HUNT","SEEN"]:h.charge=max(0.,h.charge-dt*.48)
  if before=="HUNT" and h.state in ["SEARCH","RECOIL"]:escapes+=1
  if h.sound<=0 and d<43 and pace>0:
   event("thud" if eye else "rattle",h.at,-4,randf_range(.84,1.12))
   h.sound=(.65 if pace<5 else .35) if eye else (.95 if pace<5 else .43)
  travel(h,dt,pace)
