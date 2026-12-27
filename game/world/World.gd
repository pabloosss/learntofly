extends RefCounted

## m – fizyczny dystans trasy. x – wskazanie licznika. Oba w metrach.
## Oś wysokości rośnie w górę, oś pionowa ekranu w dół.
const TRACK_PIXELS = 38.0
const MAX_ELEVATION_SLOPE = 34.0
const PILOT_CENTER = 32.0
const SPACE_HEIGHT = 4000
const RAMP_TIME = 2.15
const OASIS = 6000
const SEA_START = 2120.0
const SEA_END = 3890.0
# W Akcie II zerowym kilometrem jest warsztat w oazie.
const SOUTH_SEA = 900
const ICE_SHORE = 4200
const FJORDS = 9000
const GLACIER = 15000
const POLAR_GOAL = 24000
const SOUTH_STOPS = [SOUTH_SEA, ICE_SHORE, FJORDS, GLACIER, POLAR_GOAL]
const SOUTH_NAMES = ["Ocean", "Kry lodowe", "Fiordy", "Lodowiec", "Biegun"]


# Stary format trasy obsługiwał mnożnik za oazą. Oba akty używają teraz skali 1.
static func track_m(x: float, rate: float) -> float:
	return x if rate <= 1.0 or x <= OASIS else OASIS + (x - OASIS) / rate


static func map_m(m: float, rate: float) -> float:
	return m if rate <= 1.0 or m <= OASIS else OASIS + (m - OASIS) * rate


static func distance_m(target_x: float, origin_x: float, rate: float) -> float:
	return track_m(target_x, rate) - track_m(origin_x, rate)


static func water_start(act: int) -> float:
	return SOUTH_SEA if act == 2 else SEA_START


static func water_end(act: int) -> float:
	return ICE_SHORE if act == 2 else SEA_END


static func over_water(act: int, x: float, rate: float) -> bool:
	var m = track_m(x, rate)
	return m > water_start(act) and m < water_end(act)


# Obie pozycje podajemy w fizycznych metrach trasy, także w Akcie II.
static func screen_x(m: float, camera_m: float, origin: float, scale_x: float) -> float:
	return origin + (m - camera_m) * scale_x


# Funkcja odwrotna do screen_x, także dla warstw paralaksy.
static func meter_at(px: float, camera_m: float, origin: float, scale_x: float) -> float:
	return camera_m + (px - origin) / scale_x


# Płynne przejście od 34 do 18 px/m utrzymuje ruch tła ponad chmurami.
static func elevation(h: float) -> float:
	var past = maxf(0.0, h - 10.0)
	return MAX_ELEVATION_SLOPE * minf(10.0, h) + 18.0 * past + 144.0 * (1.0 - exp(-past / 9.0))


# Wysokość środka kurczaka nad powierzchnią w pikselach.
static func pilot_height(h: float) -> float:
	return elevation(maxf(0.0, h)) + PILOT_CENTER - 12.0 * (1.0 - smoothstep(0.0, 1.8, h))
