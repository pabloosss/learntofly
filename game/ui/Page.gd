extends RefCounted

## Wspólna paleta menu. Wielkość liter zmienia się o pełne punkty, tak jak
## w dotychczasowych przyciskach, katalogu i dzienniku wyzwań.
const INK = "#30363b"
const BLUE = "#32566d"
const TEAL = "#285c52"
const RED = "#a23f32"
const GREY = "#606c70"

static func fit_size(font: Font, value: String, size: int, width: float, minimum: int) -> int:
	while size > minimum and font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > width:
		size -= 1
	return size
