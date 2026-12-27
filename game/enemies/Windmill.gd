extends RefCounted

# Małe wiatraki na polach. Wersja na trasie ma niezależne warstwy poniżej.
const TOWER="""
	<path d="M12 193L34 43L97 42L121 193Q73 203 12 193Z" fill="#fff1c9" stroke="#563940" stroke-width="4.6"/>
	<path d="M35 44L68 45L48 106L45 147L50 196L14 192Z" fill="#e4b580" stroke="none"/>
	<path d="M34 52L100 50L104 66L30 71ZM22 134L111 128L115 161L19 170Z" fill="#956660" opacity=".52" stroke="none"/>
	<path d="M76 11L75 4L96 8L81 12L77 10V25" fill="#d83f32" stroke="#a8392b"/>
	<path d="M21 53Q22 28 56 13L66 6L80 13Q102 21 112 50Z" fill="#c52e31" stroke="#612f3b" stroke-width="4.6"/>
	<path d="M52 47L66 9Q93 18 107 45L82 43L85 49Z" fill="#ff5729" stroke="none"/>
	<path d="M68 13Q93 20 105 44M100 58L107 107M112 149L118 189" stroke="#ffcd82" stroke-width="4"/>
	<path d="M27 40L57 38M27 53L110 50" stroke="#714042" stroke-width="4"/>
	<path d="M54 112V88Q65 76 77 88V112ZM96 107V92L100 91L103 105Z" fill="#507284" stroke="#945238" stroke-width="3"/>
	<path d="M65 85V112M53 98H78M50 113H82" stroke="#fff1cd" stroke-width="3"/>
	<path d="M37 80L43 79M83 69H90M79 118H87M86 114H92M95 171H104M26 178H35M34 174H41M28 105H32" stroke="#af7453" stroke-width="3.5"/>
	<path d="M11 118L11 137L122 132L121 113M26 137V119M43 137V118M63 136V117M84 135V116M102 134V115M7 117L124 112M22 138L29 157M110 132L106 152" stroke="#7b4b37" stroke-width="3.6"/>
	<path d="M6 132Q65 139 126 128V138Q71 147 6 141Z" fill="#996342" stroke="#52313c" stroke-width="4.6"/>
	<path d="M8 133Q69 139 125 129" stroke="#e8aa66" stroke-width="3"/>
	<path d="M48 197V165Q64 143 82 164V197Z" fill="#84452c" stroke="#5d2f3c" stroke-width="4.6"/>
	<path d="M58 163V195M72 164V195M75 186H80M15 189L43 190" stroke="#c4864c" stroke-width="3"/>
	<path d="M4 197L23 190L34 195L37 189L50 200L16 201ZM86 199L99 194L103 186L108 192L117 189L130 198Z" fill="#8ca345" stroke="none"/>
	"""
const SAIL="""
	<path d="M24 174L23 9" stroke="#653e2b" stroke-width="7"/>
	<path d="M23 139L24 5L3 6L4 44L7 71L3 108L6 131Z" fill="#fff8d8" stroke="#573145" stroke-width="3.65"/>
	<path d="M5 10L21 6L22 133L13 128L14 74Z" fill="#ffe9af" stroke="none"/>
	<path d="M4 18L22 16M5 116L22 119" stroke="#f5432a" stroke-width="10"/>
	<path d="M27 131L43 117V3L26 7Z" fill="#e7c696" stroke="#573145" stroke-width="3.65"/>
	<path d="M27 28L42 23M27 50L42 45M27 73L42 68M27 95L42 90M27 118L42 113" stroke="#93573d" stroke-width="4"/>
	<path d="M25 168L24 12" stroke="#ffc470" stroke-width="2"/>
	"""
const AXLE = Vector2(130,124)
const REST = 32.0
# Młyn na 720 m. Obrys muru służy też do wyznaczania miejsca trafienia.
# Oś ma współrzędne (130,124) na planszy 260 × 320.
const HOUSING = """
<g fill="none" stroke="#382731" stroke-width="5" stroke-linejoin="round" stroke-linecap="round">
	<!-- Stożek z tynkowanej cegły i cień okapu -->
	<path d="M75 95L184 94L201 183L216 275L219 308Q133 318 39 310L48 255L56 190Z" fill="#f3d9a0"/>
	<path d="M76 105L116 104L94 156L90 181L82 200L75 266L71 305L42 309L58 187Z" fill="#cf9567" stroke="none"/>
	<path d="M161 112L181 109L199 199L209 266L179 268L171 196Z" fill="#ffebbc" stroke="none"/>
	<path d="M71 113L187 111L190 131L120 136L98 129L66 130Z" fill="#824339" stroke="none" opacity=".58"/>
	<path d="M58 197L201 191L206 230L168 233L154 242L98 235L82 243L50 234Z" fill="#a66445" opacity=".56" stroke="none"/>
	<path d="M152 159L167 157M172 156L179 155M162 150L174 149M68 145L75 145M69 152L83 151M63 249L72 249M178 256L193 255M189 246L201 246M61 272L68 271" stroke="#b86942" stroke-width="5"/>
	<path d="M76 250L81 250M179 263L191 262M76 156L82 155M171 164L182 162" stroke="#ffedc5" stroke-width="3"/>
	<!-- Flaga, dach kryty deskami i belka pod osią -->
	<path d="M126 68L129 29" stroke-width="6"/>
	<path d="M131 33Q148 29 159 37L175 33L167 43L175 49Q161 55 154 50L130 49Z" fill="#c44132" stroke-width="3.7"/>
	<path d="M131 36Q146 33 155 39L149 44L131 45Z" fill="#f46837" stroke="none"/>
	<path d="M53 109L69 89L96 71L124 55L145 59L177 83L194 90L209 107L196 117L70 122Z" fill="#84303a"/>
	<path d="M53 109L69 89L96 71L124 55L145 59L177 83L194 90L209 107L169 104L142 108L108 105L82 111Z" fill="#c44232"/>
	<path d="M121 61L143 62L176 86L191 92L201 103L171 99L152 102L148 93L110 94Z" fill="#ee6238" stroke="none"/>
	<path d="M121 61L100 105L84 108L92 91L75 89Z" fill="#95303a" stroke="none"/>
	<path d="M80 86L104 88M112 87L143 86L169 83M130 58L143 86L150 104M105 88L97 105M179 89L191 103" stroke="#722935" stroke-width="3.5"/>
	<path d="M132 61L144 64L165 80M155 90L172 88" stroke="#ffb356" stroke-width="3.2"/>
	<path d="M70 111L105 107L139 110L167 107L196 110L191 120L70 122Z" fill="#855035" stroke-width="4"/>
	<path d="M86 113L129 114M159 113L185 113" stroke="#cd8952" stroke-width="2.7"/>
	<!-- Jeden otwarty właz i okiennica -->
	<path d="M107 192L109 157Q120 139 142 154L143 193Z" fill="#634038" stroke-width="4.5"/>
	<path d="M115 189L116 160Q124 151 136 159V188Z" fill="#293843" stroke="none"/>
	<path d="M115 165L124 158L123 185L115 186Z" fill="#486069" stroke="none"/>
	<path d="M106 159L86 163L88 191L106 188Z" fill="#478681" stroke-width="4"/>
	<path d="M91 168L102 166M92 184L101 182" stroke="#2b4d50" stroke-width="3"/>
	<!-- Kamienna podmurówka -->
	<path d="M40 281L65 277L73 281L94 278L177 278L192 275L218 278L218 293L223 296L223 310L186 314L153 312L81 314L36 311L37 297L41 294Z" fill="#807677"/>
	<path d="M45 283L62 281L69 283L65 288L44 290ZM75 284L97 281L95 290L75 291ZM166 283L187 279L191 288L165 290ZM195 279L215 281L215 286L195 287ZM176 298L201 297L198 302L176 305Z" fill="#b9a694" stroke="none"/>
	<path d="M40 295L69 294L73 279M69 294L94 296M55 296L53 311M165 294L192 292L191 277M192 292L218 293M205 294L207 309M180 294L178 311" stroke-width="3.5"/>
	<!-- Szerokie wrota z desek -->
	<path d="M83 312L86 253Q97 231 130 231Q161 230 172 252L174 312Z" fill="#8a4930"/>
	<path d="M92 311L94 256Q104 240 129 240Q151 239 164 255L165 311Z" fill="#417878" stroke-width="4"/>
	<path d="M132 244L149 248L161 257L161 306L132 308Z" fill="#58918a" stroke="none"/>
	<path d="M105 252L104 305M118 245L117 306M143 246L144 305M155 252L155 303" stroke="#25484e" stroke-width="2.5"/>
	<path d="M97 267L124 298M160 265L134 298" stroke="#2b4b4d" stroke-width="8"/>
	<path d="M97 265L124 296M160 263L134 296" stroke="#7ab19b" stroke-width="4.2"/>
	<path d="M129 242L128 310M91 261L108 262M91 299L108 299M164 259L147 260M165 297L148 298" stroke-width="4.7"/>
	<path d="M118 273L138 272" stroke-width="6"/>
	<path d="M119 272L132 271" stroke="#e8b55e" stroke-width="2"/>
	<!-- Podpory, czoło i poręcz drewnianego pomostu -->
	<path d="M38 211L55 238L63 237L46 208M72 211L82 235L89 235L83 213M185 210L174 234L183 232L197 206M215 205L200 232L207 232L224 205" fill="#945732" stroke-width="4.3"/>
	<path d="M28 202L28 181M53 207L53 182M81 211L80 183M111 210L110 184M144 210L144 184M177 209L178 182M207 205L207 180M231 202L232 176" stroke-width="6"/>
	<path d="M26 179Q133 188 234 175L234 181Q126 193 26 185Z" fill="#bf7841" stroke-width="3.8"/>
	<path d="M26 200L77 204L133 204L191 202L234 197L233 210L186 216L120 219L69 218L26 214Z" fill="#9c5535"/>
	<path d="M30 204L94 209L147 208L192 207L229 202" stroke="#ebaa5f" stroke-width="3.4"/>
	<path d="M58 206L57 214M182 207L182 214M214 204L214 210" stroke-width="3"/>
	<!-- Jedyny szyld młyna: kłos malowany na deskach. -->
	<path d="M109 192L130 185L151 191L149 218L131 227L110 220Z" fill="#25585a" stroke-width="4"/>
	<path d="M130 219L130 199" stroke="#ffd574" stroke-width="2.4"/>
	<path d="M130 204Q122 198 130 191Q138 198 130 204M128 210Q118 209 117 199Q126 199 128 210M132 210Q132 201 143 198Q142 207 132 210M128 217Q118 216 118 209Q125 209 128 217M132 217Q135 209 142 208Q142 216 132 217" fill="#ffda75" stroke="none"/>
</g>
"""
# Płótno na lewej połowie, ażurowa rama na prawej. Zewnętrzne
# narożniki odpowiadają krawędziom używanym w corners().
const BLADE = """
<g fill="none" stroke="#382731" stroke-width="4" stroke-linecap="round" stroke-linejoin="round">
	<path d="M-5 -6L-5 -118L3 -119L6 -6Z" fill="#9b6039"/>
	<path d="M4 -117L16 -118L15 -36L3 -33M4 -102L15 -104M4 -86L15 -89M4 -71L15 -73M4 -54L15 -57" stroke-width="4.3"/>
	<path d="M13 -115L12 -39" stroke="#e1a15e" stroke-width="2.2"/>
	<path d="M-17 -118L0 -118L1 -32L-15 -29L-16 -46L-13 -50L-16 -53L-17 -78L-15 -97Z" fill="#fff1cd"/>
	<path d="M-14 -110L-3 -112L-2 -34L-13 -32L-14 -39L-7 -46L-11 -64L-7 -79Z" fill="#edc281" stroke="none"/>
	<path d="M-14 -110L-2 -113L-2 -98L-13 -93ZM-14 -84L-3 -88L-3 -82L-14 -78Z" fill="#c84532" stroke="none"/>
	<path d="M0 -116L1 -32" stroke-width="3.6"/>
	<path d="M-1 -26L1 -12" stroke="#e8aa61" stroke-width="3.3"/>
	<path d="M-5 -26L5 -27" stroke-width="4"/>
</g>
"""
const HUB = """
<g stroke="#35242c" stroke-width="4">
	<path d="M-16 -6L-7 -16L7 -15L16 -7L16 6L7 16L-6 16L-16 7Z" fill="#99512e"/>
	<path d="M-12 -6L-6 -12L5 -12L11 -7L0 -8L-11 0Z" fill="#dc9253" stroke="none"/>
	<path d="M-7 -4L0 -8L7 -4L7 4L0 8L-7 4Z" fill="#4a5560" stroke-width="3"/>
	<path d="M-4 -3L0 -5L4 -3" stroke="#a9b5b4" stroke-width="2.5"/>
</g>
"""
# Portret i podgląd w warsztacie składają się z tych samych części co animacja.
static func angle(t: float) -> float:
	return deg_to_rad(REST)+t*1.04

static func rotor(degrees):
	var art=""
	for i in 4:
		art+='<g transform="rotate(%s)">'%str(degrees+i*90)+BLADE+'</g>'
	return art+HUB

static func still(degrees=44.0):
	return HOUSING+'<g transform="translate(130 124)">'+rotor(degrees)+'</g>'

# Czworokąty płócien korzystają z tej samej osi i fazy co wirnik na ekranie.
const SAIL_CORNERS = [Vector2(-17,-118), Vector2(17,-119), Vector2(16,-36), Vector2(-15,-29)]

static func corners(t: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	pts.resize(16)
	var phase := angle(t)
	for i in 4:
		var a := phase + i * PI * .5
		for j in 4:
			pts[i * 4 + j] = SAIL_CORNERS[j].rotated(a)
	return pts

# Sprawdzamy każde płótno osobno, aby przerwa między nimi pozostała pusta.
static func edge(pts: PackedVector2Array, y: float, side: float, left: float, right: float) -> float:
	var distance := -INF
	if absf(y) > 122:
		return distance
	for base in range(0, 16, 4):
		var lo := INF
		var hi := -INF
		var a := pts[base + 3]
		for i in 4:
			var b := pts[base + i]
			if (a.y > y) != (b.y > y):
				var x := lerpf(a.x, b.x, (y - a.y) / (b.y - a.y))
				lo = minf(lo, x)
				hi = maxf(hi, x)
			a = b
		if lo <= right and hi >= left and hi >= lo:
			distance = maxf(distance, -lo if side > 0 else hi)
	return distance
