extends RefCounted

## Trzy sylwetki z południowej trasy. Wspólny kontur ma kolor tuszu
## przekazany przez widok. Wszystkie współrzędne są w skali 260 × 320.
static func draw(id:int) -> String:
	match id:
		4: return _kraken()
		5: return _baron()
		6: return _pharaoh()
	return ""

# Dwa bliki zostają czytelne także na małym portrecie.
static func _pupil(x:int, y:int, r:int) -> String:
	return '''<g transform="translate(%d %d) scale(%s)" stroke="none">
		<ellipse rx="15" ry="19" fill="#211935"/>
		<path d="M-11 8Q0 15 11 7Q2 24 -11 8" fill="#6850c9"/>
		<circle cx="-5" cy="-7" r="6" fill="white"/>
		<circle cx="7" cy="3" r="3" fill="white"/>
	</g>'''%[x,y,float(r)/15]

# Widoczna od spodu para ramion. Szeroki łuk przyssawek ma się
# odróżniać od cienia również w ruchu.
static func _arm() -> String:
	return '''
	<path d="M71 244C31 247 2 225 9 182C13 159 32 148 21 128C7 103 3 73 22 58Q31 51 30 65Q30 77 41 93C50 119 66 116 60 163L55 187Q52 204 84 190Z" fill="#9630ee" stroke-width="8"/>
	<path d="M14 178Q18 164 30 157Q16 204 59 213L62 238Q6 232 14 178Z" fill="#6220b8" stroke="none"/>
	<path d="M24 64C7 90 18 105 34 130C51 156 14 177 40 195Q35 162 56 152C57 112 25 103 24 64Z" fill="#ff70b6" stroke="none"/>
	<g stroke="none" fill="#ffefd1">
	<circle cx="39" cy="125" r="4"/>
	<circle cx="46" cy="139" r="6"/>
	<circle cx="42" cy="155" r="5"/>
	</g>'''

static func _kraken() -> String:
	var arm=_arm()
	return arm+'<g transform="translate(260 4) scale(-1 1)">'+arm+'</g>'+'''
	<!-- Dwie tylne macki tworzą stabilną podstawę. -->
	<path d="M40 232C30 272 53 302 84 283C99 273 87 259 80 265Q67 274 74 245L182 242C188 266 201 275 211 261C227 241 242 267 227 285C208 310 160 296 151 270L123 247L84 249Z" fill="#7b23d1" stroke-width="8"/>
	<path d="M81 225Q56 302 109 311C136 316 147 287 130 282C117 278 119 298 110 288Q100 278 124 240L151 236Q174 248 163 275C147 296 178 316 195 296Q201 287 189 286Q182 286 184 269L182 225Z" fill="#a637f5" stroke-width="8"/>
	<path d="M99 254Q80 286 110 308Q73 304 83 255ZM173 251Q158 284 174 297Q164 283 177 281Z" fill="#6321bb" stroke="none"/>
	<!-- Głowa i dwie spiralne macki z przodu. -->
	<path d="M66 189C27 154 12 95 43 50C68 12 123 -4 172 19C216 39 240 86 220 145Q209 174 197 190Q237 175 249 215C266 274 194 286 188 249C182 221 213 214 215 231Q217 238 208 242C215 253 231 233 218 221C208 211 186 215 166 248Q146 279 119 263C90 247 68 209 48 222C30 234 51 252 54 238C44 224 66 219 73 233C86 263 34 290 15 250C-5 212 26 179 66 189Z" fill="#af40f9" stroke-width="8"/>
	<path d="M160 19C211 38 216 85 191 130Q180 152 184 165Q157 213 106 207L57 196Q95 215 109 243C128 267 147 267 164 241Q174 223 194 216L177 210C174 185 202 186 217 142C235 83 216 40 160 19Z" fill="#7820d0" stroke="none"/>
	<path d="M57 212Q72 211 103 240Q80 210 63 209C37 201 12 231 32 253C50 274 78 250 65 235Q67 257 48 253Q20 243 45 221Z" fill="#ff79b2" stroke="none"/>
	<path d="M189 209Q210 198 224 220Q239 243 218 253Q200 261 196 240C187 270 231 272 238 242C244 213 221 192 189 209Z" fill="#ff79b2" stroke="none"/>
	<path d="M118 221Q147 229 166 211Q145 256 118 241Q135 241 141 234Q132 234 118 221Z" fill="#ff79b2" stroke="none"/>
	<path d="M57 63Q81 22 137 26Q83 40 73 62Q64 72 57 63" fill="#ef99ff" stroke="none"/>
	<circle cx="48" cy="77" r="5" fill="#f3b4ff" stroke="none"/>
	<g fill="#e690ff" stroke="none">
	<ellipse cx="176" cy="65" rx="8" ry="10"/><circle cx="192" cy="74" r="5"/>
	</g>
	<!-- Oczy z uniesioną jedną brwią. -->
	<path d="M44 97Q36 153 94 139Q103 155 140 142C170 132 183 94 157 85Q146 77 103 104Q75 89 44 97Z" fill="#fffdf3" stroke-width="6"/>
	<path d="M47 102L52 114L89 120Q105 126 116 117L161 96Q159 83 144 87L101 107L66 95Z" fill="#c6bcf0" stroke="none"/>
	'''+_pupil(62,121,13)+_pupil(120,119,16)+'''
	<path d="M28 87Q44 110 82 109L102 117Q148 89 178 88L153 74Q123 79 101 104L81 93Q47 100 28 87Z" fill="#211935" stroke-width="3"/>
	<!-- Szeroki śmiech i dwa kły. -->
	<path d="M58 156Q106 171 163 142C158 166 141 202 114 203Q85 207 58 156Z" fill="#3f174e" stroke-width="6"/>
	<path d="M88 188Q114 168 139 188Q110 214 88 188Z" fill="#ff5683" stroke="none"/>
	<path d="M67 158L83 183L90 161Q112 160 124 155L140 176L151 148Q112 166 67 158Z" fill="#fffdf7" stroke-width="3"/>
	<path d="M154 139Q166 137 168 147M53 160Q52 155 59 152" stroke-width="5"/>'''

static func _baron() -> String:
	return '''
	<!-- Kamienne stopy i pięści. -->
	<path d="M56 207L204 215L204 279L224 294L208 311H138L122 277L105 310L39 312L23 293L49 275Z" fill="#94605c" stroke-width="8"/>
	<path d="M33 292L47 282L87 289L86 297L42 303ZM143 295L169 284L201 282L214 294L188 292L161 302Z" fill="#d39865" stroke="none"/>
	<path d="M64 158L24 171L9 207L13 251L37 264L71 247L76 192Z" fill="#c98658" stroke-width="8"/>
	<path d="M12 208L41 202L55 256M16 232L39 231" stroke-width="5"/>
	<path d="M13 203L28 174L46 178L24 202Z" fill="#ffcc7b" stroke="none"/>
	<!-- Głowa z odłupanym narożnikiem. -->
	<path d="M42 77L94 39L174 33L204 58L195 77L218 73L242 123L224 169L232 214L188 267L72 275L43 252L23 203L32 167L22 121Z" fill="#d1976c" stroke-width="8"/>
	<path d="M172 40L198 61L188 82L214 77L238 123L216 164L182 185L195 215L177 239L63 246L79 269L182 262L226 213L220 168L238 123L218 88L211 103L174 90L179 67Z" fill="#975f60" stroke="none"/>
	<path d="M28 119L46 80L99 43L167 38L137 65L74 79L48 122L39 167Z" fill="#ffd385" stroke="none"/>
	<path d="M63 81L91 53L121 52L91 67Z" fill="#fff2b6" stroke="none"/>
	<path d="M36 208L43 199L53 208L42 219Z" fill="#b57a59" stroke="none"/>
	<path d="M215 79L183 91L195 107L188 117M34 166L53 174L41 183" stroke-width="4"/>
	<!-- Na głowie Barona rośnie małe drzewko. -->
	<path d="M128 50Q132 36 111 22Q129 20 139 33Q149 12 172 9Q157 18 153 38Z" fill="#a0dc35" stroke-width="7"/>
	<path d="M52 77Q35 66 64 54Q72 32 91 40Q102 19 124 39Q151 23 162 47Q183 45 183 60Q200 67 191 80Q180 91 165 78Q160 92 141 75Q111 86 103 66L79 74L68 93L60 79Z" fill="#8cde33" stroke-width="7"/>
	<path d="M119 60Q141 74 152 58Q156 73 172 64Q182 81 190 70Q194 81 181 82L164 74Q157 88 142 71Q115 83 106 64Z" fill="#399c47" stroke="none"/>
	<path d="M76 57Q83 40 95 50Q103 30 117 44L103 51Q101 62 76 57Z" fill="#dcfb69" stroke="none"/>
	<!-- Szczęka i wystający skalny ząb. -->
	<path d="M50 198L89 177L141 184L159 208Q121 224 66 217Z" fill="#302038" stroke-width="6"/>
	<path d="M53 205L77 188Q102 180 134 194L182 213L162 246L67 253L46 229Z" fill="#db9e6d" stroke-width="5"/>
	<path d="M53 217L79 193L91 194L72 229L138 243L70 250L51 227Z" fill="#ffcf83" stroke="none"/>
	<path d="M50 205Q79 176 161 207" stroke-width="7"/>
	<path d="M68 196L71 176L91 177L97 188Z" fill="#fff8d8" stroke-width="5"/>
	<path d="M155 199L165 211" stroke-width="6"/>
	<!-- Brwi tworzą daszek nad lewym okiem. -->
	<path d="M32 137L59 101L92 127L151 104L175 124Q182 169 139 171Q111 173 97 155Q68 180 43 159Z" fill="#fffdf3" stroke-width="6"/>
	<path d="M41 128L57 103L94 130L150 107L170 124L146 119L103 150L60 121Z" fill="#edd0ad" stroke="none"/>
	'''+_pupil(61,142,14)+_pupil(127,143,17)+'''
	<path d="M26 133Q57 77 69 95L94 123L157 96L179 112L137 120L94 135L59 111Z" fill="#211935" stroke-width="4"/>
	<path d="M78 158L90 142L104 148L113 161L95 170Z" fill="#f3b77b" stroke-width="5"/>
	<path d="M88 162L103 151L110 160L95 167Z" fill="#ac6558" stroke="none"/>
	<!-- Bliższa pięść jest większa. -->
	<path d="M203 176L232 181L252 209L246 256L210 276L175 267L161 229L178 196Z" fill="#cb8357" stroke-width="8"/>
	<path d="M168 230L183 200L203 183L233 188L221 198L189 209Z" fill="#ffd184" stroke="none"/>
	<path d="M207 271L220 249L219 217L247 211L242 254Z" fill="#965a58" stroke="none"/>
	<path d="M165 228L216 219L249 209M176 246L210 238M181 261L214 254M211 220L201 200L213 188M217 221L223 252L209 274" stroke-width="5"/>
	'''

static func _pharaoh() -> String:
	return '''
	<!-- Złoty kołnierz i skarabeusz. -->
	<path d="M66 209L178 211Q234 218 251 274Q227 313 117 312Q23 309 9 271Q21 229 66 209Z" fill="#ffb823" stroke-width="8"/>
	<path d="M16 273Q94 312 245 269Q203 314 95 306Q29 296 16 273Z" fill="#e97916" stroke="none"/>
	<path d="M31 258Q105 306 231 255L214 228L63 217Z" fill="#0778d5" stroke-width="5"/>
	<path d="M93 276L112 261L135 276L114 302Z" fill="#27ebe8" stroke-width="5"/>
	<path d="M114 266L115 296L130 276Z" fill="#107cca" stroke="none"/>
	<!-- Wzór na chuście nemes przechodzi w dwie szerokie fałdy. -->
	<path d="M30 90C25 38 66 11 123 12Q217 5 229 97L251 226L219 237L209 282L155 288L155 196L72 210L75 280L27 271L30 238L8 220Z" fill="#118bdd" stroke-width="8"/>
	<path d="M153 27Q194 48 203 111L219 214L192 223L183 282L207 278L216 234L246 223L225 98Q218 37 153 27Z" fill="#3043a7" stroke="none"/>
	<path d="M50 54Q72 26 111 27L79 40L46 74ZM19 201L35 115L45 113L31 188Z" fill="#52e5ff" stroke="none"/>
	<g fill="#ffc430" stroke-width="4">
	<path d="M35 55L63 80L56 97L28 79Z"/>
	<path d="M52 32L83 67L96 58L72 21Z"/>
	<path d="M85 17L99 70L118 66L113 13Z"/>
	<path d="M129 62L150 13L171 17L148 69Z"/>
	<path d="M153 71L197 31L215 51L169 91Z"/>
	<path d="M185 93L225 73L231 98L194 115Z"/>
	<path d="M23 118L50 115L48 137L19 140ZM16 169L42 165L45 185L12 191Z"/>
	<path d="M11 211L60 202L65 224L28 235L8 221Z"/>
	<path d="M31 242L74 252L75 279L27 271Z"/>
	<path d="M183 138L234 118L239 142L183 162ZM180 184L242 162L246 185L181 209Z"/>
	<path d="M155 229L248 206L251 226L217 237L156 252Z"/>
	<path d="M156 266L213 252L209 282L155 288Z"/>
	</g>
	<path d="M222 123L234 119L237 141L226 145ZM228 169L241 165L244 184L233 188ZM235 211L247 208L248 224L239 228L216 235L193 240L194 231L237 220ZM188 270L210 261L207 280L184 282Z" fill="#ee831b" stroke="none"/>
	<path d="M29 235L32 212M217 237L216 217M207 120L192 223L180 281M39 133L30 207" stroke-width="5"/>
	<!-- Maska odwrócona ku nadlatującemu kurczakowi. -->
	<path d="M48 87Q126 48 183 91L192 138C212 112 226 153 205 171L185 178L163 205L115 235L76 218L41 176L33 131Z" fill="#ffc825" stroke-width="7"/>
	<path d="M155 91Q205 133 161 188L114 221L71 204L81 218L115 232L161 201L185 174L201 167L198 134L188 143L179 94Z" fill="#ed831c" stroke="none"/>
	<path d="M42 146L55 161L75 197L48 176ZM42 107L52 90L72 95Z" fill="#fff492" stroke="none"/>
	<path d="M199 149L207 143M205 167L201 182" stroke-width="4"/>
	<circle cx="200" cy="187" r="13" fill="#ffca26" stroke-width="5"/>
	<circle cx="199" cy="185" r="6" fill="#28e9eb" stroke-width="3"/>
	<!-- Przymrużone oczy i zadarty kącik ust. -->
	<path d="M36 116L86 131L161 113L172 120Q168 176 115 159L91 143Q45 173 36 116Z" fill="#fffde8" stroke-width="6"/>
	<path d="M42 119L90 133L167 115L164 132L111 148L59 136Z" fill="#ffd690" stroke="none"/>
	'''+_pupil(61,131,12)+_pupil(123,137,15)+'''
	<path d="M29 105Q50 103 89 123L155 104Q171 101 187 118L161 114L91 136L48 117L31 118ZM158 143L184 137L162 154L147 153L153 161L148 166L136 160Z" fill="#211935" stroke-width="3"/>
	<path d="M89 144L75 170L104 164Z" fill="#ffea6a" stroke-width="5"/>
	<path d="M78 182Q116 192 147 174Q124 215 87 195Z" fill="#fff7d9" stroke-width="5"/>
	<path d="M142 171L151 177" stroke-width="5"/>
	<!-- Opaska, klejnot i sztuczna broda. -->
	<path d="M32 73Q110 45 188 76L184 96Q105 84 35 97Z" fill="#ffca25" stroke-width="6"/>
	<path d="M44 83L91 72L109 77L44 92ZM132 71L174 81L176 87L130 82Z" fill="#fff488" stroke="none"/>
	<path d="M92 95L70 35L107 8L143 36L122 95Z" fill="#ffcb23" stroke-width="7"/>
	<path d="M83 39L106 23L130 39L117 82L97 82Z" fill="#2ce8e7" stroke-width="5"/>
	<path d="M126 41L107 54L115 78Z" fill="#087cd7" stroke="none"/>
	<path d="M91 41L104 32L98 53Z" fill="white" stroke="none"/>
	<path d="M93 217Q111 207 134 216L127 254Q113 267 99 255Z" fill="#057bcf" stroke-width="6"/>
	<path d="M94 221Q111 216 132 222L130 233Q110 228 97 233ZM98 244Q115 239 128 244L126 254Q109 263 100 254Z" fill="#ffce36" stroke-width="4"/>
	'''
