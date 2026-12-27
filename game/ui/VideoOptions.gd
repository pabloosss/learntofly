extends RefCounted

## Ustawienia komputera są niezależne od wszystkich trzech zapisów.
## W oknie i na pełnym ekranie używamy tej samej proporcji 16:9.
const PATH = "user://ekran.cfg"
const CAPS = [0, 60, 75, 90, 100, 120, 144, 165, 180, 240]
const HD = Vector2i(1920,1080)
var config = ConfigFile.new()
var resolution := 0
var fps := 0
var sync := true
var fullscreen := true
var persist := false
var previous := -1

func read_settings(u):
	persist = u.saving
	if persist and config.load(PATH) == OK:
		var render = config.get_value("video","height",0)
		var limit = config.get_value("video","fps",0)
		resolution = render if render in [0,1080,2160] else 0
		fps = limit if limit in CAPS else 0
		sync = config.get_value("video","vsync",true) != false
		fullscreen = config.get_value("video","fullscreen",true) != false
		var last = config.get_value("game","slot",-1)
		if last is int and last in range(3): previous = last
	apply_game(u)
	apply(u)

func apply_game(u):
	for key in ["motion","audio"]:
		if config.has_section_key("game",key):
			u.s[key] = config.get_value("game",key,true) != false

func save(u):
	if not persist: return
	config.set_value("video","height",resolution)
	config.set_value("video","fps",fps)
	config.set_value("video","vsync",sync)
	config.set_value("video","fullscreen",fullscreen)
	config.set_value("game","slot",previous)
	if config.save(PATH) != OK: u.note("Nie udało się zapisać ustawień na dysku.")

func change(u, key:String, value):
	if get(key) == value: return
	set(key,value)
	apply(u)
	save(u)

func desktop() -> bool:
	return not OS.has_feature("web") and DisplayServer.get_name() != "headless"

func refresh(w: Window) -> int:
	if not desktop(): return 0
	return maxi(0, roundi(DisplayServer.screen_get_refresh_rate(w.current_screen)))

func apply(u):
	if OS.has_feature("web"): return
	var w: Window = u.get_window()
	if desktop() and fullscreen and w.mode != Window.MODE_FULLSCREEN:
		w.mode = Window.MODE_FULLSCREEN
	elif desktop() and not fullscreen and w.mode == Window.MODE_FULLSCREEN:
		var rect = DisplayServer.screen_get_usable_rect(w.current_screen)
		var unit = maxi(1,mini(240,floori(.90*minf(rect.size.x/16.0,rect.size.y/9.0))))
		w.mode = Window.MODE_WINDOWED
		w.size = Vector2i(16,9)*unit
		w.position = rect.position + (rect.size - w.size)/2
	# Tryb Auto rysuje w pikselach okna. Wymuszony tryb ustala rzeczywisty
	# bufor 2D i skaluje go raz na wyjściu, bez zmieniania pulpitu Windows.
	var factor = 2 if resolution == 2160 else 1
	w.content_scale_size = HD * factor
	w.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS if resolution == 0 else Window.CONTENT_SCALE_MODE_VIEWPORT
	u.scale = Vector2.ONE * (1.35 * factor)
	u.position = Vector2(96 * factor, 0)
	u._text_resolution()
	var vsync = DisplayServer.VSYNC_ENABLED if sync else DisplayServer.VSYNC_DISABLED
	if desktop() and DisplayServer.window_get_vsync_mode() != vsync:
		DisplayServer.window_set_vsync_mode(vsync)
	# Bez podwójnego oczekiwania, jeżeli ekran już nadaje docelowy rytm.
	var hz = refresh(w)
	Engine.max_fps = 0 if sync and hz > 0 and fps == hz and DisplayServer.window_get_vsync_mode() == vsync else fps
