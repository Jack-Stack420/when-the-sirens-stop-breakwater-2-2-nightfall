extends "res://terrain.gd"
const W=Vector2(-68,-25)
const E=Vector2(67,-23)
const N=Vector2(0,-71)
const S=Vector2(29,66)
const C=Vector2(3,19)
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
var lamp_on=true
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
func v(a,h=0.):return Vector3(a.x,h+ground(a),a.y)
func creek(a):return abs(a.x-43.-sin(a.y*.085)*7.)<5.4 and abs(a.y-24)>3.3 and abs(a.y+44)>3.3
func obstacle(x,z,w,d):
 solids.append(Rect2(x-w*.5,z-d*.5,w,d))
const homesites=[Vector2(0,12),Vector2(-42,14),Vector2(66,6)]
var windows=[]
var doors=[]
var gates=[]
var ajar=[]
var rocks=[]
func inside(a):
 for c in homesites:
  if abs(a.x-c.x)<7 and abs(a.y-c.y)<5:return true
 return false
func entrance():
 for i in doors.size():
  if abs(p.x-doors[i].x)<2.16 and abs(p.y-doors[i].y)<2.43:return i
 return -1
func toggle(i):
 if ajar[i]:
  for at in [watcher.at,hound.at,p]:
   if gates[i].grow(.48).has_point(at):
    say("Doorway blocked",1.4)
    return
  solids.append(gates[i])
 else:solids.erase(gates[i])
 ajar[i]=not ajar[i]
 rebuild()
 event("slide",doors[i])
 disturbance(doors[i],10.)
func layout():
 for a in [[-24,29,9,4],[-48,1,5,8],[-16,-9,11,5],[-52,-32,13,5],[-76,-1,6,7],[-30,-45,6,10],[-9,-59,9,4],[19,-33,6,11],[27,4,9,4],[59,-8,6,6],[78,18,9,5],[47,48,7,5],[7,58,5,8],[-42,59,5,11],[-70,35,10,6]]:
  obstacle(a[0],a[1],a[2],a[3])
 for a in [[-12,27,5,5],[-13,17,6,5],[12,30,5,6],[34,14,6,9],[33,-3,4,7],[-58,-13,6,5],[-62,-37,4,5],[60,-16,5,6],[20,-49,6,6],[-25,5,6,4],[54,34,6,5],[4,-20,8,5]]:
  obstacle(a[0],a[1],a[2],a[3])
  rocks.append(solids[-1])
 for c in homesites:
  for j in [1,-1]:
   obstacle(c.x+j*7,c.y,.32,10)
   obstacle(c.x+j*5.95,c.y,1.9,6.4)
   var z=c.y+5*j
   for k in [-1,1]:
    obstacle(c.x+2.425*k,z,1.25,.32)
    obstacle(c.x+6.275*k,z,1.45,.32)
    obstacle(c.x+4.3*k,z,2.5,.32)
    windows.append(solids[-1])
   doors.append(Vector2(c.x,z))
   gates.append(Rect2(c.x-1.8,z-.16,3.6,.32))
   ajar.append(j>0)
   if j<0:solids.append(gates[-1])
 var rng=RandomNumberGenerator.new()
 rng.seed=947
 for i in 820:
  var a=Vector2(rng.randf_range(-114,114),rng.randf_range(-79,106))
  if creek(a) or abs(a.y-24)<3.3 or abs(a.y+44)<3.3 or abs(a.x)<4 or abs(a.x-28)<3 or abs(a.x+68)<3:continue
  var ok=true
  for c in homesites:
   if (abs(a.x-c.x)<9 and abs(a.y-c.y)<8) or (abs(a.x-c.x)<3.5 and abs(a.y-c.y)<15):ok=false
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
  if i==3 and creek(p):continue
  if p.distance_to(places[i])<(6.5 if i==3 else (2.35 if i==4 else 3.6)):return i
 return -1
func interact(down):
 if down and entrance()>=0:
  toggle(entrance())
  return
 if not down:
  if key_time>=0:
   pattern+=("L" if key_time>=.62 else "S")
   key_time=-1
   if pattern=="SSL":
    water_call=true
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
   if AABB(Vector3(r.position.x,0,r.position.y),Vector3(r.size.x,3,r.size.y)).intersects_segment(Vector3(land.x,1,land.y),Vector3(b.x,1,b.y))!=null:clear=false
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
  sound_level=(28 if running else (2.5 if quiet else 8))+(13 if wet else 0)
  if boot<=0:
   event("splash" if wet else "step",null,-17 if quiet else (-6 if running else -12),randf_range(.85,1.15))
   disturbance(p,sound_level)
   boot=.26 if running else (.59 if quiet else .39)
 for f in lights.duplicate():
  f[1]-=dt
  if f[1]<=0:lights.erase(f)
 if not outcome:dangers(dt)

# Navigation includes tree trunks. Sight uses exact trunk and structure geometry.
var grid=AStarGrid2D.new()
var watcher
var hound
var immunity=0.
var strikes=0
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
 var track=false
 var grace=0.
 var alert=0.
 var target_age=0.
 var patrol_time=0.
 var bearing=Vector2.UP
 var swing=false
 var last_alert=-20.
 var bait=false
 func _init(origin,points):
  at=origin
  last=origin
  wish=origin
  trail=points
func build_grid():
 watcher=Hunter.new(Vector2(-19,19),[Vector2(-35,24),Vector2(-53,22),Vector2(-62,-5),Vector2(-71,-23),Vector2(-45,-42),Vector2(-23,-25),Vector2(-29,2)])
 watcher.face=Vector2.LEFT
 hound=Hunter.new(Vector2(45,-7),[Vector2(44,14),Vector2(49,27),Vector2(55,14),Vector2(46,-17),Vector2(64,-33),Vector2(42,-41)])
 rebuild()
func rebuild():
 watcher.nav=0
 hound.nav=0
 grid.clear()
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
func clear(a,b,sight=false):
 for r in solids:
  if AABB(Vector3(r.position.x,0,r.position.y),Vector3(r.size.x,4,r.size.y)).intersects_segment(Vector3(a.x,1,a.y),Vector3(b.x,1,b.y))!=null:
   if sight and windows.has(r):
    var t=clampf((r.get_center().y-a.y)/(b.y-a.y+.000001),0.,1.)
    var ray=lerpf(ground(a)+3.25,ground(b)+(1.05 if quiet else 1.68),t)
    if ray>1.26 and ray<2.85:continue
   return false
 for t in trees:
  if t.distance_squared_to(a)<1600 and Geometry2D.get_closest_point_to_segment(t,a,b).distance_squared_to(t)<.086:return false
 return not terrain_blocks(a,b,3.25 if sight else 1.25,(1.05 if quiet else 1.68) if sight else 1.25)
func visible_to_watcher():
 var d=watcher.at.distance_to(p)
 var lit=lamp_on or inside(p) or p.distance_to(C)<6 or (air_call and p.distance_to(S)<13)
 var range_m=(21 if lit else (17 if running else (10 if quiet else 14)))+(3 if water_call or air_call else 0)
 if d>range_m:return false
 if d>1.65 and watcher.face.dot(watcher.at.direction_to(p))<(.39 if watcher.track else .555):return false
 return clear(watcher.at,p,true)
func disturbance(at,volume):
 if at==W:
  if not watcher.track:
   watcher.last=W
   watcher.seek=8.
   watcher.wish=W
  watcher.index=3
  return
 var h=hound
 if h.wind>0 or h.rest>0 or (h.stop>0 and volume<80):return
 var dist=at.distance_to(h.at)
 if dist>volume:return
 if volume<45 and not clear(h.at,at) and dist>volume*.36:return
 if h.grace>0 and volume<24 and dist>3:return
 if volume<45 and h.target_age<.85 and h.seek>0:return
 if volume>=80 and h.bait and h.last.distance_to(at)<1 and h.at.distance_to(at)<4:return
 if h.seek<=0 or volume>=80:
  h.alert=1.12 if volume<45 else .86
  event("rattle",h.at)
 h.last=at
 h.target_age=0
 h.seek=7.8 if volume>21 else 5.
 h.anger=1 if volume>21 else .4
 h.bait=volume>=80
 if h.bait:h.stop=4.3
func free_cell(a):
 var q=Vector2i(a.round())
 if grid.is_in_boundsv(q) and not grid.is_point_solid(q):return q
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
 if h.at.distance_to(h.wish)<3.5 and clear(h.at,h.wish):to=h.wish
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
  receiver="WARDEN" if h==watcher else "LAND SQUID"
 else:
  hurt=true
  say("Wounded    /    Get clear. Stand still and hold H to dress the bite." if dressing else "No dressing left. Another hit will kill you.",4)
func investigate(h,eye):
 var age=(8. if eye else (7.8 if h.anger>.8 else 5.))-h.seek
 h.state="SEARCH" if eye or age>3.7 else "TRACK"
 h.wish=h.last
 if age>4.1:
  var offset=Vector2(3,1) if age<6.2 else Vector2(-2,-2)
  h.wish=Vector2(free_cell(h.last+offset))
 if h.at.distance_to(h.wish)<1.4:
  h.face=h.face.rotated(.98/60.)
  return 0.
 return (3.8 if age<1.5 else 1.86) if eye else ((6.25 if h.anger>.8 else 4.2) if age<4.15 else 1.7)

func patrol(h,dt):
 h.state="ROAM"
 h.wish=h.trail[h.index%h.trail.size()]
 h.patrol_time+=dt
 if h.at.distance_to(h.wish)<2.1 or h.patrol_time>24:
  h.index+=1
  h.patrol_time=0
 return (2.64 if water_call or air_call else 1.91) if h==watcher else 2.34

func lose(h):
 if h.track:escapes+=1
 h.track=false
 h.charge=0.
 h.grace=3.35
 h.seek=8.
 h.nav=0

func dangers(dt):
 immunity=max(0.,immunity-dt)
 for h in [watcher,hound]:
  var eye=h==watcher
  var d=h.at.distance_to(p)
  var contact=d<(2.22 if eye else 2.54) and clear(h.at,p)
  var before=h.state
  h.rest=max(0.,h.rest-dt)
  h.stop=max(0.,h.stop-dt)
  h.grace=max(0.,h.grace-dt)
  h.target_age+=dt
  if not eye and h.seek>0 and h.seek<=dt:h.grace=2.5
  h.seek=max(0.,h.seek-dt)
  h.sound-=dt
  var flame=null
  if eye:
   for f in lights:
    if f[1]<11.65 and h.at.distance_to(f[0])<10 and clear(h.at,f[0]):flame=f[0]
  var pace=0.
  if flame!=null:
   if h.state!="RECOIL":
    lose(h)
    h.wish=Vector2(free_cell((h.at+flame.direction_to(h.at)*13).clamp(Vector2(-89,-73),Vector2(89,79))))
   h.stop=3.15
  if eye and h.stop>0:
   h.state="RECOIL"
   h.wind=0
   h.charge=0
   h.seek=0
   pace=4.55 if h.at.distance_to(h.wish)>1 else 0.
  elif h.rest>0:
   h.state="RECOVER"
  elif h.wind>0:
   h.state="STRIKE"
   h.wind-=dt
   if h.wind<.25 and not h.swing:
    var old=h.at
    h.at=slide(h.at,h.bearing*dt*(6.5 if eye else 8.8))
    h.gait+=old.distance_to(h.at)
    var rel=p-h.at
    if not h.swing and rel.length()<(1.48 if eye else 1.44) and rel.dot(h.bearing)>-.65 and clear(h.at,p):
     damage(h)
     h.swing=true
   if h.wind<=0:
    h.rest=1.85
    h.seek=4.8
    h.grace=2.1
    h.nav=0
    h.track=false
    h.alert=0
    h.charge=0
  elif contact and immunity<=0 and (h.track if eye else (h.alert<=0 and (h.seek>0 or d<1.24))):
   h.bearing=h.at.direction_to(p) if eye or d<1.24 else h.at.direction_to(h.last)
   if h.bearing.length()<.1:h.bearing=h.face
   h.face=h.bearing
   h.wind=.78 if eye else .84
   h.swing=false
   h.state="STRIKE"
   event("snap" if not eye else "cry",h.at)
  elif eye:
   if visible_to_watcher():
    if not h.track:
     if before!="SEEN" and clock-h.last_alert>3.:
      event("thud",h.at,-1,.62)
      h.last_alert=clock
     var delay=1.0 if d<5 else (1.55 if d<12 else 2.28)
     if h.grace>0 and d>4:delay*=2.25
     h.charge=min(1.,h.charge+dt/delay)
     h.face=h.face.rotated(clampf(h.face.angle_to(h.at.direction_to(p)),-dt*2,dt*2))
     h.state="SEEN"
     if h.charge>=1.:
      h.track=true
      event("cry",h.at)
      pursuits+=1
      h.nav=0
    if h.track:
     h.last=p
     h.wish=h.last
     h.state="HUNT"
     pace=4.9 if not (air_call or water_call) else 5.35
   else:
    if h.track:lose(h)
    h.charge=max(0.,h.charge-dt*2.)
    if h.seek>0:pace=investigate(h,true)
    else:pace=patrol(h,dt)
  elif h.alert>0:
   h.alert-=dt
   h.state="LISTEN"
   h.face=h.face.rotated(clampf(h.face.angle_to(h.at.direction_to(h.last)),-dt*3.,dt*3.))
  elif h.seek>0:pace=investigate(h,false)
  else:pace=patrol(h,dt)
  if h.sound<=0 and d<40 and pace>0:
   event("thud" if eye else "rattle",h.at,-4,randf_range(.84,1.12))
   h.sound=(.86 if pace<4 else .41) if eye else (1.29 if pace<4 else .52)
  if pace>0:travel(h,dt,pace)
  else:h.pace=0.

