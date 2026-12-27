extends RefCounted

## Położenie partnera leci w metrach trasy, bez jego mnożnika wyprawy.
## Zachowujemy układ 17 bajtów. Wartość 101 oznacza brak napędu.
const World = preload("res://world/World.gd")
const POSITION = 4
const SIZE = 17
const NO_ENGINE = 101

static func encode(f: Dictionary) -> PackedByteArray:
	var packet = PackedByteArray([75, 67, 1, POSITION])
	packet.resize(SIZE)
	packet.encode_float(4, World.track_m(f.x, f.scale_dist))
	packet.encode_float(8, f.y)
	packet.encode_float(12, f.angle)
	packet[16] = clampi(roundi(f.fuel * 100), 0, 100) if f.mode != 0 else NO_ENGINE
	return packet


static func decode(packet: PackedByteArray) -> Dictionary:
	if packet.size() != SIZE or packet[3] != POSITION:
		return {}
	var m = packet.decode_float(4)
	var y = packet.decode_float(8)
	var angle = packet.decode_float(12)
	if not is_finite(m) or not is_finite(y) or not is_finite(angle):
		return {}
	if absf(m) > 10000000 or y < -50 or y > 200000 or absf(angle) > TAU or packet[16] > NO_ENGINE:
		return {}
	return {"m":m, "y":maxf(0.0, y), "angle":angle, "fuel":int(packet[16])}


# Wygładzanie w fizycznych metrach jest ciągłe na granicy oazy.
# Nie zmieniaj poprzedniej próbki w miejscu, kamera może jej jeszcze używać.
static func follow(last: Dictionary, target: Dictionary, rate: float, dt: float) -> Dictionary:
	var origin = target if last.is_empty() else last
	var factor = 1.0 - exp(-32.0 * dt)
	var m = lerpf(origin.m, target.m, factor)
	return {
		"m":m, "x":World.map_m(m, rate),
		"y":lerpf(origin.y, target.y, factor),
		"angle":lerp_angle(origin.angle, target.angle, factor),
		"name":"Partner"
	}
