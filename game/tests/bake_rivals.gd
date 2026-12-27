extends SceneTree

## Budowanie rysunków bez uruchamiania gry. Domyślnie tylko testuje pliki,
## z argumentem --write odświeża tekstury. Eksport korzysta z gotowych WebP.
const LAND = preload("res://tests/ink/FarmRivals.gd")
const SEA = preload("res://tests/ink/SouthRivals.gd")
const ICE = preload("res://tests/ink/Walrus.gd")
const POLAR = preload("res://tests/ink/PolarRivals.gd")
const PAGE = '<svg xmlns="http://www.w3.org/2000/svg" width="260" height="320" viewBox="0 0 260 320"><g fill="none" stroke="#211935" stroke-width="6" stroke-linejoin="round" stroke-linecap="round">%s</g></svg>'

func _initialize():
	var rebuild = "--write" in OS.get_cmdline_user_args()
	var images = []
	for i in 16:
		var shape = LAND.draw(i) if i<4 else (SEA.draw(i) if i<7 else (ICE.draw(i) if i<10 else POLAR.draw(i)))
		var image = Image.new()
		if shape.is_empty() or image.load_svg_from_string(PAGE % shape,3.0)!=OK:
			push_error("Brak rysunku %d"%i)
			quit(1)
			return
		var used = image.get_used_rect()
		if used.size.x<600 or used.size.y<800 or not Rect2i(1,1,778,958).encloses(used):
			push_error("Postać %d poza ramką lub niepełny rysunek %s"%[i,used])
			quit(1)
			return
		images.append(image)
	for i in images.size():
		var path = "res://art/foe%d.webp"%i
		if rebuild and images[i].save_webp(path,false)!=OK:
			push_error("Nie można zapisać "+path)
			quit(1)
			return
		var actual = Image.new()
		if actual.load_webp_from_buffer(FileAccess.get_file_as_bytes(path))!=OK or actual.get_size()!=Vector2i(780,960) or actual.get_used_rect()!=images[i].get_used_rect():
			push_error("Sprawdź obraz "+path)
			quit(1)
			return
	print("PASS  •  16 rysunków, przezroczyste marginesy, pełne sylwetki 780 × 960")
	quit()
