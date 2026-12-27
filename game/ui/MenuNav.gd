extends RefCounted

## Klawiatura i pad obsługują każdy ekran tak samo. Kursor sam znajduje najbliższy
## widoczny przycisk, więc nowe strony nie potrzebują własnej listy połączeń.
const UI = preload("res://ui/FarmUI.gd")
const FIRST_REPEAT = .38
const NEXT_REPEAT = .13
const DEADZONE = .55
var u
var pad := false
var shown := false
var current: Control
var ring: Control
var _page := ""
var _name := ""
var _at := Vector2.INF
var _held := Vector2.ZERO
var _wait := 0.
var _triggers := [false,false]

const MOVES = {KEY_UP:Vector2.UP, KEY_W:Vector2.UP, KEY_DOWN:Vector2.DOWN, KEY_S:Vector2.DOWN,
	KEY_LEFT:Vector2.LEFT, KEY_A:Vector2.LEFT, KEY_RIGHT:Vector2.RIGHT, KEY_D:Vector2.RIGHT}
const KEYS = {KEY_ENTER:"accept", KEY_KP_ENTER:"accept", KEY_SPACE:"fly", KEY_ESCAPE:"back", KEY_TAB:"team",
	KEY_R:"alt", KEY_F:"search", KEY_F1:"help", KEY_F10:"settings", KEY_Q:"sub-", KEY_E:"sub+"}
const BUTTONS = {JOY_BUTTON_A:"accept", JOY_BUTTON_B:"back", JOY_BUTTON_X:"alt", JOY_BUTTON_Y:"fly",
	JOY_BUTTON_BACK:"team", JOY_BUTTON_START:"settings", JOY_BUTTON_LEFT_SHOULDER:"tab-", JOY_BUTTON_RIGHT_SHOULDER:"tab+"}

func _init(game) -> void:
	u = game

func device(ev: InputEvent) -> void:
	var before = pad
	if ev is InputEventJoypadButton or (ev is InputEventJoypadMotion and absf(ev.axis_value)>DEADZONE):pad = true
	elif ev is InputEventKey and ev.pressed:pad = false
	elif ev is InputEventMouseMotion and ev.relative.length_squared()>4 or ev is InputEventMouseButton:
		pad = false
		hide()
	if before!=pad:
		u.controls.pad = pad
		if is_instance_valid(u.shell):u.shell.device_changed()

func key(ev: InputEventKey) -> bool:
	if MOVES.has(ev.keycode):
		move(MOVES[ev.keycode])
		return true
	if ev.echo:return false
	if ev.keycode>=KEY_1 and ev.keycode<=KEY_5:
		u.router.act(u,"tab",ev.keycode-KEY_1)
		return true
	if not KEYS.has(ev.keycode):return false
	u.router.act(u,KEYS[ev.keycode])
	return true

func button(ev: InputEventJoypadButton) -> void:
	if ev.pressed and BUTTONS.has(ev.button_index):u.router.act(u,BUTTONS[ev.button_index])

# Gałka i krzyżak powtarzają ruch po przytrzymaniu. Spusty zmieniają podzakładki.
func poll(dt: float) -> void:
	if u.page=="flight" and modal()==null:return
	if shown and (not is_instance_valid(current) or (modal()!=null and _page!=_place())):_restore()
	var dir = Vector2.ZERO
	var pulls = [false,false]
	for id in Input.get_connected_joypads():
		var stick = Vector2(Input.get_joy_axis(id,JOY_AXIS_LEFT_X),Input.get_joy_axis(id,JOY_AXIS_LEFT_Y))
		if stick.length()>DEADZONE:
			dir = Vector2(signf(stick.x),0) if absf(stick.x)>absf(stick.y) else Vector2(0,signf(stick.y))
		for pair in [[JOY_BUTTON_DPAD_UP,Vector2.UP],[JOY_BUTTON_DPAD_DOWN,Vector2.DOWN],[JOY_BUTTON_DPAD_LEFT,Vector2.LEFT],[JOY_BUTTON_DPAD_RIGHT,Vector2.RIGHT]]:
			if Input.is_joy_button_pressed(id,pair[0]):dir = pair[1]
		for i in 2:
			if Input.get_joy_axis(id,[JOY_AXIS_TRIGGER_LEFT,JOY_AXIS_TRIGGER_RIGHT][i])>DEADZONE:pulls[i] = true
	for i in 2:
		if pulls[i] and not _triggers[i]:u.router.act(u,["sub-","sub+"][i])
	_triggers = pulls
	if dir==Vector2.ZERO:
		_held = dir
		return
	_wait -= dt
	if dir!=_held or _wait<=0:
		_wait = NEXT_REPEAT if dir==_held else FIRST_REPEAT
		_held = dir
		move(dir)

func hide() -> void:
	shown = false
	if is_instance_valid(ring):ring.queue_redraw()

func scope() -> Node:
	var top = modal()
	if top!=null:return top
	return u.screen if is_instance_valid(u.screen) else u

func modal() -> Node:
	if not u.is_inside_tree():return null
	var open = u.get_tree().get_nodes_in_group("menu_modal").filter(func(node):return u.is_ancestor_of(node) and node.is_visible_in_tree() and not node.is_queued_for_deletion())
	return null if open.is_empty() else open[-1]

# Strona i otwarte na niej okno mają osobne położenie kursora.
func _place() -> String:
	return u.page+("#" if modal()!=null else "")

func _targets() -> Array:
	var found = []
	for kind in ["BaseButton","HSlider"]:
		for node in scope().find_children("*",kind,true,false):
			if not node.is_visible_in_tree() or node.is_queued_for_deletion() or node.has_meta("nav_skip"):continue
			if node is BaseButton and (node.disabled or node.mouse_filter==Control.MOUSE_FILTER_IGNORE):continue
			if _clipped(node):continue
			found.append(node)
	return found

# Pozycje przewinięte poza ramkę listy są osiągalne tylko z tej samej listy.
func _clipped(node: Control) -> bool:
	var list = _list(node)
	if list==null or (is_instance_valid(current) and _list(current)==list):return false
	return not _box(list).grow(-4).intersects(_box(node))

static func _list(node: Node):
	var parent = node.get_parent()
	while parent!=null and not parent is ScrollContainer:parent = parent.get_parent()
	return parent

static func _box(node: Control) -> Rect2:
	return node.get_global_transform()*Rect2(Vector2.ZERO,node.size)

func _restore() -> void:
	# Po zakupie strona powstaje od nowa. Kursor wraca na ten sam przycisk.
	current = null
	var list = _targets()
	if list.is_empty():return
	var best = null
	if _page==_place():
		for node in list:
			if _name!="" and str(node.name)==_name:best = node
		if best==null and _at!=Vector2.INF:
			var near = INF
			for node in list:
				var d = _box(node).get_center().distance_squared_to(_at)
				if d<near:
					near = d
					best = node
	else:
		best = _start(list)
	_land(best,_page!=_place())

func _start(list: Array):
	for node in list:
		if node.has_meta("nav_start"):return node
	var first = list[0]
	for node in list:
		var a = _box(node).get_center()
		var b = _box(first).get_center()
		if a.y*1.6+a.x<b.y*1.6+b.x:first = node
	return first

func _land(node, act := true) -> void:
	if node==null:return
	if is_instance_valid(current) and current!=node:current.mouse_exited.emit()
	current = node
	shown = true
	var list = _list(node)
	if list!=null:list.ensure_control_visible(node)
	_page = _place()
	_name = "" if str(node.name).begins_with("@") else str(node.name)
	_at = _box(node).get_center()
	_ring()
	node.mouse_entered.emit()
	# Kafelki wyboru reagują od razu, dzięki czemu Enter od razu kupuje lub zakłada.
	if act and node.has_meta("pick"):
		node.get_meta("pick").call()
		if not is_instance_valid(current) or current.is_queued_for_deletion() or not current.is_inside_tree():_restore()

func _ring() -> void:
	if not is_instance_valid(ring):
		ring = Control.new()
		ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ring.z_index = 45
		u.add_child(ring)
		ring.draw.connect(func():
			if not shown or not is_instance_valid(current) or not current.is_visible_in_tree():return
			var box = u.get_global_transform().affine_inverse()*_box(current)
			ring.draw_style_box(UI.plate(Color.TRANSPARENT,17,7,0,UI.INK),box.grow(8))
			ring.draw_style_box(UI.plate(Color.TRANSPARENT,16,4,0,UI.HONEY),box.grow(6.5))
		)
	ring.queue_redraw()

func move(dir: Vector2) -> void:
	if shown and not is_instance_valid(current):_restore()
	var list = _targets()
	if list.is_empty():return
	if not shown or not current in list:
		# Okno zawsze zaczyna od bezpiecznego przycisku, nigdy od miejsca sprzed otwarcia.
		var fresh = _page!=_place() or (not shown and modal()!=null)
		shown = true
		if fresh:
			_page = _place()
			_land(_start(list))
		else:_restore()
		return
	if current is HSlider and dir.x!=0:
		current.value += dir.x*maxf(current.step,(current.max_value-current.min_value)*.05)
		current.drag_ended.emit(true)
		return
	var best = _next(current,dir,list)
	if best!=null:_land(best)

# Najbliższy cel w danym kierunku. Wolimy ten w tym samym wierszu lub kolumnie.
static func _next(start: Control, dir: Vector2, list: Array):
	var from = _box(start)
	var best = null
	var score = INF
	for node in list:
		if node==start:continue
		var to = _box(node)
		var delta = to.get_center()-from.get_center()
		var along = delta.dot(dir)
		if along<3:continue
		var side = absf(delta.dot(dir.orthogonal()))
		var reach = (from.size+to.size)*.5
		var gap = maxf(0,along-absf(reach.dot(dir)))
		var miss = maxf(0,side-absf(reach.dot(dir.orthogonal())))
		var value = gap+along*.2+miss*3.2+side*.35
		if miss>0 and along<side*.45:continue
		if value<score:
			score = value
			best = node
	return best

func press() -> bool:
	if not shown or not is_instance_valid(current) or not current in _targets():return false
	if current.has_meta("accept"):current.get_meta("accept").call()
	elif current is BaseButton:current.pressed.emit()
	return true
