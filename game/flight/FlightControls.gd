extends RefCounted

## Krótkie naciśnięcie czeka na najbliższy krok fizyki. Trzymane klawisze
## odczytujemy w każdym kroku, także gdy kilka kroków przypada na obraz.
const DEFAULTS=[KEY_A,KEY_D,KEY_S,KEY_SPACE,KEY_E]
var keys=DEFAULTS.duplicate()

func allowed(k:int)->bool:
	return k==KEY_SPACE or (k>=KEY_0 and k<=KEY_9) or (k>=KEY_A and k<=KEY_Z and k!=KEY_W and k!=KEY_F)

func restore(saved):
	if saved is Array and saved.size()==5:
		for k in saved:
			if not k is int or not allowed(k) or saved.count(k)>1:return
		keys=saved.duplicate()

# Napisy na przyrządach i w pomocy pasują do urządzenia użytego jako ostatnie.
const PAD_CAPTIONS=["←","→","B","A","X"]
var pad=false

func caption(i:int)->String:
	if pad:return PAD_CAPTIONS[i]
	return key_caption(i)

func key_caption(i:int)->String:
	return TranslationServer.translate("Spacja") if keys[i]==KEY_SPACE else OS.get_keycode_string(keys[i])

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
		var key=ev.keycode
		if key==keys[2]:queued_level=true
		elif key==keys[0] or key in [KEY_LEFT,KEY_UP,KEY_W]:quick_turn=1
		elif key==keys[1] or key in [KEY_RIGHT,KEY_DOWN]:quick_turn=-1
		else:return
		pointer_flight=false
	elif ev is InputEventJoypadButton and ev.pressed:
		match ev.button_index:
			JOY_BUTTON_B:queued_level=true
			JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_UP:quick_turn=1
			JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_DOWN:quick_turn=-1
			_:return
		pointer_flight=false

# Gałka w lewo lub w górę podnosi dziób, tak samo jak strzałki. Wychylenie
# steruje siłą skrętu. A lub prawy spust trzyma dopalacz.
func _stick() -> float:
	var turn=0.
	for id in Input.get_connected_joypads():
		var x=Input.get_joy_axis(id,JOY_AXIS_LEFT_X)
		var y=Input.get_joy_axis(id,JOY_AXIS_LEFT_Y)
		var tilt=-x if absf(x)>absf(y) else -y
		if absf(tilt)>.22:turn=signf(tilt)*inverse_lerp(.22,.92,minf(absf(tilt),.92))
		if Input.is_joy_button_pressed(id,JOY_BUTTON_DPAD_LEFT) or Input.is_joy_button_pressed(id,JOY_BUTTON_DPAD_UP):turn=1.
		if Input.is_joy_button_pressed(id,JOY_BUTTON_DPAD_RIGHT) or Input.is_joy_button_pressed(id,JOY_BUTTON_DPAD_DOWN):turn=-1.
	return turn

func _pad_held(button:JoyButton,trigger:=-1)->bool:
	for id in Input.get_connected_joypads():
		if Input.is_joy_button_pressed(id,button):return true
		if trigger>=0 and Input.get_joy_axis(id,trigger)>.5:return true
	return false

func step(sim, dt: float, paused: bool, canvas: Control, actor: Vector2) -> void:
	var up=Input.is_key_pressed(keys[0]) or Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W)
	var down=Input.is_key_pressed(keys[1]) or Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_DOWN)
	var boost=(Input.is_key_pressed(keys[3]) or _pad_held(JOY_BUTTON_A,JOY_AXIS_TRIGGER_RIGHT)) and not paused
	var steer=float(up)-float(down)
	if not up and not down and quick_turn!=0:
		steer=quick_turn*1.0
	var stick=_stick()
	if stick!=0.:
		steer=stick
		pointer_flight=false
	var level_now=queued_level or Input.is_key_pressed(keys[2]) or _pad_held(JOY_BUTTON_B)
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
