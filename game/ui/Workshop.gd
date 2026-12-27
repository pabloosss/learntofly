extends RefCounted

## Nazwy i kolejność części wspólne dla warsztatu, konstruktora i raportów.
const Equipment = preload("res://progression/Equipment.gd")
const SLOTS = ["Pojazd", "Skrzydła", "Dopalacz", "Gadżet"]
# Układ listy jest niezależny od indeksów w zapisie i atlasie grafik.
const WING_ORDER = [
	"napkin", "bag", "kite", "cloth",
	"duck", "dune", "sail", "alba",
	"ray", "stork", "condor", "bat",
	"mill", "rotor", "gyro", "mixer",
	"dragon", "omega_wing", "heli"
]
const WING_GROUPS = ["Szybowce", "Wirniki", "Specjalne"]
const SPECIAL = ["dragon", "omega_wing", "heli"]

func _name(u, item) -> String:
	var power = int(u.s.ench.get(item.id, 0)) if u.s.act==2 else 0
	return item.name + (" +%d" % power if power > 0 else "")

# Opis ma zostać czytelny także obok długich nazw i podczas podglądu modelu.
func _description(label, value, size, height) -> void:
	var font=label.get_theme_font("font")
	var fitted=size
	while fitted>14:
		var block=font.get_multiline_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, label.size.x-3, fitted)
		if block.y<=height+3:break
		fitted-=1
	label.add_theme_font_size_override("font_size", fitted)
	label.text=value
	label.size.y=height

static func group(slot: int, item: Dictionary) -> int:
	if slot==1:return 2 if item.id in SPECIAL else 1 if item.type=="wirnik" else 0
	return Equipment.category(item) if slot==3 else 0

static func group_name(slot: int, item: Dictionary) -> String:
	if slot==1:return WING_GROUPS[group(slot,item)]
	return Equipment.GROUPS[group(slot,item)] if slot==3 else ""

# Grupy leżą jedna pod drugą. W każdej części rosną z ceną.
static func order(items: Array, slot: int) -> Array:
	var list = Equipment.part_order(slot,items)
	if slot==1:
		list.sort_custom(func(a,b):
			var ga = group(1,items[a])
			var gb = group(1,items[b])
			return ga<gb if ga!=gb else items[a].price<items[b].price
		)
	return list

func _open_catalog(u, slot: int) -> void:
	if u.s.act==2:u.open_tree(slot,u.s.gear[slot])
	else:u.go("catalog",slot)
