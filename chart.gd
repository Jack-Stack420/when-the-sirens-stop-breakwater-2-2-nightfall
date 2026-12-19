extends Control
var g
func point(a):return Vector2(358,353)+a*3.05
func write(a,t,size=17,col="efe4cd"):
 draw_string(ThemeDB.fallback_font,a,t,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(col))
func _draw():
 if not g:return
 draw_rect(Rect2(0,0,1280,720),Color("061017d9"))
 draw_rect(Rect2(62,91,586,528),Color("213031"))
 for i in range(1,10):
  draw_line(Vector2(62+58*i,91),Vector2(62+58*i,619),Color("344545"))
  draw_line(Vector2(62,91+52*i),Vector2(648,91+52*i),Color("344545"))
 for y in range(-74,81,2):
  var a=Vector2(43+7*sin(y*.085),y)
  if g.creek(a):draw_circle(point(a),16,Color("365d69"))
 for r in g.solids:
  draw_rect(Rect2(point(r.position),r.size*3.05),Color("798477"))
 for z in [24,-44]:draw_line(point(Vector2(-88,z)),point(Vector2(88,z)),Color("a59873"),2)
 for c in g.homesites:
  draw_rect(Rect2(point(c)-Vector2(21,15),Vector2(42,30)),Color("965941"),false,2)
 for i in 5:
  var q=point(g.places[i])
  draw_arc(q,11,0,TAU,20,Color("b4ac87"),1.2)
  write(q+Vector2(-44,-17),g.names[i],16)
 draw_circle(point(g.p),7,Color.WHITE)
 draw_line(point(g.p),point(g.p)+Vector2.UP.rotated(g.yaw)*26,Color.WHITE,4)
 write(Vector2(62,62),"N  ↑      LOWER KETTLE     /     06",23)
 var y=93
 for line in ["RESCUE   /   PICK EITHER","", "01    BOAT     •     no gear needed","West horn   /   tap E twice, then hold and release.","North pier   /   hold E and face the boat light.","","02    FLIGHT     •     save one flare","East pump   /   start the generator with E.","South landing circle   /   E to fire a flare.","","FIELD NOTES","Warden watches the light. Break sight behind rocks.","Throw fire low to drive it back. L cuts your light.","The blind squid runs at splashes and burning flares.","Walk softly on dry ground. Run after it commits.","E slides storm doors. Porch locker holds first aid."]:
  write(Vector2(693,y),line,22 if y==93 else 18,"feb779" if y in [93,157,285,413] else "ece6d7")
  y+=32
 if g.air_call or g.water_call:
  var memo=[]
  if g.water_call:memo.append("Launch answering   •   Guide at pier")
  if g.air_call:memo.append("Flight waiting   •   Mark south strip" if g.flares else "Flight needs fire   •   Check locker or call boat")
  write(Vector2(693,633),"    /    ".join(memo),15,"ffcd92")
 write(Vector2(693,676),"Radio lights = flares     •     Dressing "+("ready" if g.dressing else "spent")+"     •     J   Replay",17)
 write(Vector2(62,670),"TAB    /    Release to return      •      Live during play",18)
