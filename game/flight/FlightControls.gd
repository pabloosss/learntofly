extends RefCounted

## Krótkie naciśnięcie czeka na najbliższy krok fizyki. Trzymane klawisze
## odczytujemy w każdym kroku, także gdy kilka kroków przypada na obraz.
var queued_press=false
var queued_kick=false
var queued_level=false
var quick_turn=0
var pointer_flight=false
var requested_pitch=null
var pointer_last=Vector2.ZERO

func reset() -> void:
	queued_press=false
	queued_kick=false
	queued_level=false
	quick_turn=0
	pointer_flight=false
	requested_pitch=null

func capture(ev: InputEvent, canvas: Control) -> void:
	if ev is InputEventMouseButton:
		if ev.button_index==MOUSE_BUTTON_LEFT:
			requested_pitch=null
			pointer_flight=ev.pressed and not Rect2(1156,0,124,85).has_point(canvas.get_local_mouse_position())
		elif ev.button_index==MOUSE_BUTTON_RIGHT and ev.pressed:
			queued_level=true
			pointer_flight=false
	elif ev is InputEventKey and ev.pressed and not ev.echo:
		match ev.keycode:
			KEY_S: queued_level=true
			KEY_LEFT,KEY_UP,KEY_A,KEY_W: quick_turn=1
			KEY_RIGHT,KEY_DOWN,KEY_D: quick_turn=-1
			_: return
		pointer_flight=false

func step(sim, dt: float, paused: bool, canvas: Control, actor: Vector2) -> void:
	var up=Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W)
	var down=Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_DOWN)
	var boost=Input.is_key_pressed(KEY_SPACE) and not paused
	var steer=float(up)-float(down)
	if not up and not down and quick_turn!=0:
		steer=quick_turn*1.0
	var level_now=queued_level or Input.is_key_pressed(KEY_S)
	sim.mouse_pitch=null
	if pointer_flight and not level_now and sim.f.ramp>=1.0 and not sim.submerged:
		# Nieruchomy kursor trzyma wybrany kąt, nawet gdy przesuwa się kamera.
		var cursor=canvas.get_local_mouse_position()
		if requested_pitch==null or cursor.distance_squared_to(pointer_last)>1:
			var offset=cursor-actor
			if offset.length_squared()>32.0*32.0:
				requested_pitch=atan2(-offset.y,offset.x)
				if absf(requested_pitch)<deg_to_rad(1.0):requested_pitch=0.0
			else:
				requested_pitch=null
			pointer_last=cursor
		sim.mouse_pitch=requested_pitch
	sim.f.pointer=sim.mouse_pitch
	sim.step(dt,steer,boost,queued_press,queued_kick,level_now)
	queued_level=false
	quick_turn=0
	queued_press=false
	queued_kick=false
