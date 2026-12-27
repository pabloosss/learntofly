extends Control

const Accessories = preload("res://render/PolarAccessories.gd")
const Island = preload("res://render/IslandParts.gd")
const Gear = preload("res://progression/PolarGear.gd")
const TROPICAL = ["plank","napkin","cola","cornbag"]
var polar_state = {}
var mounts = {}
const Vehicles = preload("res://render/VehicleMotion.gd")
const Catalog = preload("res://progression/Catalog.gd")
## Część w katalogu i na planie lotu. W powietrzu FlightView korzysta
## z tej samej funkcji paint() we współrzędnych obracanej postaci.
const ATLASES = [
	preload("res://models/vehicles.svg"),
	preload("res://models/wings.svg"),
	preload("res://models/engines.svg"),
	preload("res://models/loads.svg")
]
const CELL = Vector2(440,260)
const INK = Color("#25313b")
const ENDS = {
	"mill":Color("#ef443d"), "rotor":Color("#2da593"), "gyro":Color("#ffb83b"),
	"mixer":Color("#ef8033"), "dragon":Color("#75f3e5"), "heli":Color("#ee4534")
}
const FOOT_Y = {
	"plank":165, "box":111, "scoot":181, "cart":104, "ski":161,
	"race":111, "mower":161, "sled":110, "tractor":147, "rail":91,
	"drag":154, "express":143, "omega_car":161,
	"barrel":92, "kettle":96, "reaper":104
}
static var cells = {}
var model_id=""
var spin=0.0
var animate=false

static func prepare():
	if not cells.is_empty():return
	for slot in Catalog.KIT.size():
		for i in Catalog.KIT[slot].size():
			cells[Catalog.KIT[slot][i].id]=Vector2i(slot,i)
	cells["parasol_folded"]=Vector2i(3,Catalog.KIT[3].size())

static func region(index:int)->Rect2:
	# Import SVG ma podwójną gęstość. Model zachowuje skalę świata i punkty mocowania.
	var cell_px = CELL * (ATLASES[0].get_width() / (4.0 * CELL.x))
	return Rect2(Vector2(index%4,floori(index/4.0))*cell_px,cell_px)

# Kąt łopaty w płaszczyźnie wirnika. Obrót w rzucie eliptycznym
# pozostaje połączony z osią bez względu na fazę i pochylenie dzioba.
static func _rotor(c,id,r,phase,flight):
	var scale_x=r.size.x/CELL.x
	var hub=r.position+Vector2(220,49)*scale_x
	var tip=ENDS[id]
	var count=4 if id in ["dragon","heli","rotor"] else 3
	var width=maxf(.9,scale_x*9.5)
	var reach=200.0*scale_x
	for pass_id in 2:
		for i in count:
			var a=phase+TAU*i/count
			if (sin(a)>=0)!=(pass_id==1):continue
			var axis=Vector2(cos(a),.128*sin(a))*reach
			var end=hub+axis
			c.draw_line(hub,end,INK,width*1.72,true)
			c.draw_line(hub+axis*.044,end,Color("#b8cbd1") if pass_id else Color("#72909e"),width,true)
			c.draw_line(hub+axis*.78,end,tip,width,true)
			c.draw_line(hub+axis*.69,hub+axis*.74,Color("#fff4d2"),width,true)
	if flight:
		c.draw_line(hub-Vector2(reach,0),hub+Vector2(reach,0),Color(1,1,1,.21),width*.65,true)
	c.draw_circle(hub,scale_x*16.0,INK,true,-1,true)
	c.draw_circle(hub,scale_x*10.0,tip,true,-1,true)
	c.draw_circle(hub-Vector2(2,3)*scale_x,scale_x*3.5,Color.WHITE,true,-1,true)

static func vehicle(c,id:String,r:Rect2,t:float,travel:float,speed:float,spring:float,frame:Transform2D,kick:float,parts:Dictionary):
	if not parts.is_empty() and id=="plank":
		c.draw_set_transform_matrix(frame)
		Island.paint(c,id,r,t)
	else:
		Vehicles.paint(c,id,r,t,travel,speed,spring,frame,kick)
	r.position.y+=spring*r.size.y/CELL.y
	Island.hardware(c,0,r,parts.get(id,0),t)

static func paint(c,id:String,r:Rect2,phase=0.0,flight=false,parts={},time=-1.0):
	if id in Accessories.IDS:
		Accessories.paint(c,id,r,time)
		Island.hardware(c,3,r,parts.get(id,0),time)
		return
	prepare()
	if not cells.has(id):return
	var cell=cells[id]
	if cell.x == 0:
		vehicle(c,id,r,time,time*180.0,.38,0,Transform2D.IDENTITY,0,parts)
		return
	if not parts.is_empty() and id in TROPICAL:
		Island.paint(c,id,r,time)
	else:
		c.draw_texture_rect_region(ATLASES[cell.x],r,region(cell.y))
	if ENDS.has(id):_rotor(c,id,r,phase,flight)
	Island.hardware(c,cell.x,r,parts.get("parasol" if id=="parasol_folded" else id,0),time)

func choose(id:String):
	model_id=id
	spin=0
	if not polar_state.is_empty():mounts[id]=Gear.mask(polar_state,id)
	set_process(animate and (ENDS.has(id) or FOOT_Y.has(id) or not mounts.is_empty()))
	queue_redraw()

func _process(dt):
	spin+=dt
	queue_redraw()

func _draw():
	var dim=CELL*minf(size.x/CELL.x,size.y/CELL.y)
	var frame=Rect2((size-dim)*.5,dim)
	paint(self,model_id,frame,spin*4.4,false,mounts,spin if animate else -1.0)
