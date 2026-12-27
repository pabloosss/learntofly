extends RefCounted

## Osobne wycinanki kurczaka z warsztatu. Współrzędne są wspólne dla
## wszystkich warstw. Przezroczyste marginesy pomija viewBox każdej z nich.
const INK = "#241631"
const REAR_FOOT = """
	<path d="M197 264Q210 255 227 260Q248 261 253 276Q255 284 238 283L204 285Q182 286 184 277Q183 270 197 264Z" fill="#ffac0a"/>
	<path d="M242 282Q244 275 232 270M228 283Q227 274 219 272" stroke-width="3.3"/>
	<path d="M203 266L213 264" stroke="#ffe76c" stroke-width="3.3"/>
"""
const FRONT_FOOT = """
	<path d="M80 264Q89 258 104 262C133 253 166 271 159 280Q157 284 146 283Q137 287 126 285Q114 289 99 285Q73 289 66 284Q57 276 80 264Z" fill="#ffbd07"/>
	<path d="M146 282Q145 274 135 272M126 283Q126 277 117 273M100 284Q97 274 89 274" stroke-width="3.6"/>
	<path d="M112 265L125 265" stroke="#ffe76c" stroke-width="3.3"/>
"""
const TAIL = """
	<path d="M100 182Q66 184 37 177C10 173 24 154 44 159Q60 160 72 169C17 124 56 105 85 155C70 117 104 119 100 149Z" fill="#241631"/>
	<path d="M43 136Q56 130 71 148Q56 137 43 136Z" fill="#53415e" stroke="none"/>
"""
const BODY = """
	<path d="M70 181Q82 146 131 148Q143 148 157 162L158 173Q148 185 130 189Q100 198 88 189L72 194L78 184Z" fill="$feathers"/>
	<path d="M82 170Q95 151 121 150L110 161L116 165Z" fill="#d2cfcf" stroke="none"/>
	<path d="M100 167Q119 160 139 164M87 176L97 173" stroke-width="3.5"/>
"""
const WATTLE = """
	<path d="M267 96Q263 107 255 116C226 149 264 149 268 133C277 136 287 124 280 109L276 97Z" fill="#f3232a"/>
	<path d="M259 126L265 117" stroke="#ff7855" stroke-width="3.5"/>
"""
const HIGH = """
	<path d="M279 80Q240 10 151 34C117 43 117 14 147 9Q236 -6 290 72Z" fill="#fa2830"/>
	<path d="M147 17Q166 11 189 15" stroke="#ff8767" stroke-width="4"/>
"""
const MID = """
	<path d="M278 81Q240 38 166 44C145 47 108 34 85 49C63 64 79 82 103 77C192 60 196 102 274 95Z" fill="#fa2933"/>
	<path d="M92 54Q103 49 118 51" stroke="#ff8767" stroke-width="4"/>
"""
const LOW = """
	<path d="M278 91C234 66 184 67 132 102C104 122 122 138 147 126C216 94 233 137 282 104Z" fill="#fc262e"/>
	<path d="M132 123C205 79 217 118 264 101C219 130 198 98 132 123ZM107 73Q175 56 213 86Q152 70 107 73Z" fill="#ce1432" stroke="none"/>
"""
const JAW = """
	<path d="M254 98Q287 94 322 89Q312 105 273 111Q258 111 254 98Z" fill="#961e38"/>
	<path d="M264 103Q278 95 295 102L274 109Z" fill="#ff6551" stroke="none"/>
	<path d="M252 99Q263 113 312 97L328 94Q301 112 277 116Q257 117 252 99Z" fill="#ffad00" stroke-width="4"/>
"""
const BEAK = """
	<path d="M270 89Q248 82 245 96C243 108 265 126 298 113Q359 84 380 106C384 64 354 65 321 85Q288 99 270 89Z" fill="#ffbe08"/>
	<path d="M252 102Q267 122 304 105L331 94Q269 109 252 102Z" stroke="none" fill="#fa840b"/>
	<path d="M256 96Q263 108 289 102M254 101L258 95" stroke-width="3.3"/>
	<path d="M342 81Q355 74 365 79" stroke="#fff18b" stroke-width="4"/>
"""
const FAR = """
	<ellipse cx="311" cy="72" rx="21" ry="24" fill="#fffcf2" transform="rotate(-16 311 72)"/>
"""
const NEAR = """
	<ellipse cx="280" cy="79" rx="24" ry="26" fill="#fffdf4" transform="rotate(-13 280 79)"/>
"""
const PUPIL = """
	<ellipse cx="294" cy="82" rx="3.6" ry="5.6" fill="#1c1225" stroke="none"/>
"""
const BLINK = """
	<path d="M263 79Q278 92 298 79" stroke-width="4.3"/>
"""
const FOLDED = """
	<path d="M146 173Q116 142 90 155Q105 156 108 161Q80 157 73 171L86 170Q74 174 76 181Q83 193 111 188L136 179Z" fill="$feathers"/>
	<path d="M87 176Q104 167 133 171M104 180L112 178" stroke-width="3"/>
"""
const BACK_WING = """
	<path d="M144 168C135 146 117 143 111 146L120 153C96 143 87 154 102 161L133 173Z" fill="$feathers"/>
"""
const GOGGLES = """
	<path d="M236 89L247 67Q270 27 310 36L318 49Q265 44 251 94Z" fill="#a95427"/>
	<g transform="translate(287 42) rotate(-23)">
		<path d="M-23 4Q0 -7 24 6" stroke-width="15"/>
		<path d="M-23 4Q0 -7 24 6" stroke="#ffc330" stroke-width="6"/>
		<g transform="translate(18 0)">
			<ellipse rx="18" ry="15" fill="#ffb629"/>
			<ellipse rx="11" ry="9" stroke-width="2.8" fill="#4392b8"/>
			<path d="M-8 1L0 -6" stroke="#cdffff" stroke-width="3.8"/>
		</g>
		<g transform="translate(-23 0)">
			<ellipse rx="21" ry="16.5" fill="#ffb629"/>
			<ellipse rx="13" ry="10" stroke-width="2.8" fill="#459fcb"/>
			<path d="M-9 2L1 -8M-2 6L6 -2" stroke="#dbffff" stroke-width="3.5"/>
		</g>
	</g>
"""
const SCARF = """
	<path d="M211 126C159 168 144 129 93 141C72 147 68 142 84 130C59 107 95 122 113 123C162 125 149 149 202 117Z" fill="#21c9ef"/>
	<path d="M86 134C132 124 161 159 200 130Q180 152 139 140C106 131 82 145 86 134Z" fill="#2a82cd" stroke="none"/>
"""
const KNOT = """
	<path d="M193 117Q198 108 206 112L224 136Q221 145 210 143Z" fill="#28c4e7"/>
	<path d="M196 117L211 140" stroke="#4595c9" stroke-width="3"/>
"""
const SLEEVE = """
	<path d="M98 177Q120 139 155 164L223 215L216 227L141 179L117 188L118 180Q110 186 103 184L106 177Z" fill="$feathers"/>
	<path d="M103 182L131 170L120 180L143 174L217 222L216 224L142 176L119 185L122 176L113 182Z" stroke="none" fill="#8f7888" opacity=".23"/>
"""
const BAR = """
	<path d="M197 225H348" stroke-width="20"/>
	<path d="M197 225H348" stroke="#7d8695" stroke-width="10"/>
	<path d="M198 222H346" stroke="#d6e5eb" stroke-width="3"/>
"""
const HAND = """
	<path d="M216 223Q204 217 214 210C222 204 245 205 252 220C256 234 249 241 242 237Q238 244 230 238Q224 243 218 237Q213 235 216 223Z" fill="$feathers"/>
	<path d="M231 237Q232 226 227 221M243 235Q245 225 238 220" stroke-width="3.3"/>
"""
const BACK_HAND = """
	<path d="M284 223Q272 217 282 210C290 204 313 205 320 220C324 234 317 241 310 237Q306 244 298 238Q292 243 286 237Q281 235 284 223Z" fill="$feathers"/>
	<path d="M299 237Q300 226 295 221M311 235Q313 225 306 220" stroke-width="3.3"/>
"""

# Wyłącznie aktualny wariant barwny jest trzymany w pamięci.
static var _palette = {}
static var _cache = {}

static func layer(parent: Node2D, id: String, paths: String, box: Rect2i, shade: String = "#fffdf4") -> Sprite2D:
	if _palette.get(id) != shade:
		var document = '<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="%d %d %d %d" fill="none" stroke="%s" stroke-width="4.8" stroke-linejoin="round" stroke-linecap="round">%s</svg>' % [
			box.size.x, box.size.y, box.position.x, box.position.y, box.size.x, box.size.y,
			INK, paths.replace("$feathers", shade)]
		var img = Image.new()
		if img.load_svg_from_string(document, 3.0) != OK:
			push_error("Nie można narysować warstwy pilota: " + id)
			return null
		img.fix_alpha_edges()
		img.generate_mipmaps()
		_cache[id] = ImageTexture.create_from_image(img)
		_palette[id] = shade
	var part = Sprite2D.new()
	part.texture = _cache[id]
	part.centered = false
	part.position = Vector2(box.position)
	part.scale = Vector2.ONE / 3.0
	parent.add_child(part)
	return part
