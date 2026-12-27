extends RefCounted

## Sześć przeszkód z trasy Aktu II, od plaży po lodowiec. Same obiekty, bez twarzy i oczu.
## Plansza 260 × 320, światło z lewej góry.
const ZAMEK = 10
const WRAK = 11
const PLATFORMA = 12
const GORA = 13
const STACJA = 14
const TWIERDZA = 15

const WAVE = """
	<path d="M8 306L4 274Q24 276 40 292L46 278Q68 282 82 295L110 284L128 297L158 281L172 295L202 279L214 293L252 274L254 306L200 314L70 314Z" fill="#66bfc3"/>
	<path d="M11 281Q28 285 40 300L48 286Q62 291 74 302L48 306L18 301ZM118 302L156 288L168 301L200 287L210 300L246 282L234 297L196 308L140 308Z" fill="#e1fff2" stroke="none"/>
	"""

static func draw(id:int) -> String:
	var body: String
	match id:
		ZAMEK: body = _castle()
		WRAK: body = _wreck()
		PLATFORMA: body = _rig()
		GORA: body = _iceberg()
		STACJA: body = _station()
		TWIERDZA: body = _fortress()
		_: return ""
	return '<g stroke="#382731" stroke-width="6" stroke-linecap="round" stroke-linejoin="round" fill="none">'+body+'</g>'

static func _castle() -> String:
	return """
	<!-- Chorągiewka i wieża główna -->
	<path d="M128 62L128 8" stroke="#382731" stroke-width="9"/><path d="M128 60L128 10" stroke="#c98543" stroke-width="3"/>
	<path d="M131 10L180 18L164 30L178 44L131 40Z" fill="#dc4b3c" stroke-width="5"/>
	<path d="M135 15L166 20L154 27L135 25Z" fill="#f9845a" stroke="none"/>
	<path d="M82 214L88 98L80 92L80 62L98 62L98 74L116 74L116 60L140 60L140 74L158 74L158 62L176 62L176 92L168 98L176 214Z" fill="#e9b962"/>
	<path d="M86 68L94 68L94 80L120 80L120 66L132 66L132 88L112 94L104 208L88 208L94 96L86 90Z" fill="#ffdf94" stroke="none"/>
	<path d="M150 80L170 80L170 90L162 96L170 208L146 208Z" fill="#bf8443" stroke="none"/>
	<path d="M88 98L168 98" stroke-width="5"/>
	<path d="M116 146L116 128Q128 112 140 128L140 146Z" fill="#6b4034" stroke-width="5"/>
	<path d="M100 118L108 118M150 112L158 112M152 160L161 160" stroke="#93602f" stroke-width="4"/>
	<!-- Boczne baszty -->
	<path d="M18 292L26 170L16 162L16 134L32 134L32 146L46 146L46 132L64 132L64 146L78 146L78 134L94 134L94 162L84 170L92 292Z" fill="#e9b962"/>
	<path d="M22 140L28 140L28 152L50 152L50 138L58 138L58 160L46 168L42 286L24 286L32 168L22 160Z" fill="#ffdf94" stroke="none"/>
	<path d="M74 152L88 152L88 160L78 168L86 286L66 286Z" fill="#bf8443" stroke="none"/>
	<path d="M26 170L84 170" stroke-width="5"/>
	<path d="M168 292L176 170L166 162L166 134L182 134L182 146L196 146L196 132L214 132L214 146L228 146L228 134L244 134L244 162L234 170L242 292Z" fill="#dba753"/>
	<path d="M172 140L178 140L178 152L200 152L200 138L208 138L208 160L196 168L192 286L174 286L182 168L172 160Z" fill="#ffdf94" stroke="none"/>
	<path d="M222 152L238 152L238 160L228 168L236 286L212 286Z" fill="#b1763b" stroke="none"/>
	<path d="M176 170L234 170" stroke-width="5"/>
	<path d="M48 214L48 194Q55 184 62 194L62 214Z" fill="#6b4034" stroke-width="4.5"/>
	<!-- Mur z bramą i muszlą -->
	<path d="M80 298L80 206L98 206L98 218L118 218L118 206L142 206L142 218L162 218L162 206L180 206L180 298Z" fill="#e9b962"/>
	<path d="M86 212L93 212L93 224L124 224L124 212L134 212L134 226L100 232L94 292L86 292Z" fill="#ffdf94" stroke="none"/>
	<path d="M168 212L174 212L174 292L158 292L158 226Z" fill="#bf8443" stroke="none"/>
	<path d="M104 300L104 270Q108 246 130 244Q152 246 156 270L156 300Z" fill="#6b4034"/>
	<path d="M114 300L114 272Q118 258 130 256Q144 258 148 272L148 300Z" fill="#4a2b2c" stroke="none"/>
	<path d="M194 238L204 214L214 208L224 214L230 238L212 246Z" fill="#fff1cd" stroke-width="4.5"/>
	<path d="M212 242L207 218M212 242L214 214M212 242L222 219" stroke="#d98a72" stroke-width="3.5"/>
	<!-- Kopiec, wiaderko i łopatka -->
	<path d="M6 312L16 290L48 280L92 292L112 300L154 298L188 284L232 282L254 312Z" fill="#dba753"/>
	<path d="M16 306L24 295L48 287L82 297L60 300L44 307Z" fill="#ffdf94" stroke="none"/>
	<path d="M182 262Q204 236 228 262" stroke="#382731" stroke-width="8"/><path d="M182 262Q204 236 228 262" stroke="#fff1cd" stroke-width="3"/>
	<path d="M176 262L234 262L226 308L184 308Z" fill="#348f96" stroke-width="5"/>
	<path d="M182 267L198 267L198 303L188 303Z" fill="#76cbbd" stroke="none"/><path d="M178 276L232 276" stroke="#fff1cd" stroke-width="5"/>
	<path d="M50 238L62 288" stroke="#382731" stroke-width="13"/><path d="M50 238L62 288" stroke="#f28a42" stroke-width="5"/>
	<path d="M38 238L62 232" stroke="#382731" stroke-width="13"/><path d="M39 238L61 232" stroke="#f28a42" stroke-width="5"/>
	<path d="M48 284L74 278L82 304L66 311L54 307Z" fill="#dc4b3c" stroke-width="5"/><path d="M54 288L64 286L66 302L60 303Z" fill="#f9845a" stroke="none"/>
	"""

static func _wreck() -> String:
	return """
	<!-- Dalszy maszt z reją -->
	<path d="M196 200L214 74" stroke="#382731" stroke-width="16"/><path d="M196 200L214 76" stroke="#80513b" stroke-width="6"/>
	<path d="M178 96L246 106" stroke="#382731" stroke-width="13"/><path d="M180 96L244 105" stroke="#a66b43" stroke-width="4"/>
	<path d="M184 104L240 112L234 138L240 162L222 154L212 172L200 156L186 160L192 134Z" fill="#dcc59c" stroke-width="5"/>
	<path d="M222 113L236 114L229 138L233 154L220 148Z" fill="#b89a75" stroke="none"/>
	<!-- Maszt główny, bocianie gniazdo i podarty żagiel -->
	<path d="M118 208L136 14" stroke="#382731" stroke-width="20"/><path d="M118 208L136 16" stroke="#80513b" stroke-width="9"/><path d="M114 206L132 18" stroke="#c0824f" stroke-width="3"/>
	<path d="M139 8L186 16L170 26L182 38L137 32Z" fill="#35405a" stroke-width="5"/><path d="M144 14L168 18L158 24L143 23Z" fill="#5d708c" stroke="none"/>
	<path d="M108 42L160 47L152 68L112 64Z" fill="#a66b43" stroke-width="5"/><path d="M116 47L130 48L126 61L118 60Z" fill="#d99c5e" stroke="none"/>
	<path d="M50 76L204 90" stroke="#382731" stroke-width="16"/><path d="M52 75L202 89" stroke="#a66b43" stroke-width="6"/>
	<path d="M62 84L188 95Q178 128 188 162L172 156L164 180L148 160L132 186L118 168L100 188L90 162L66 172Q76 126 62 84Z" fill="#fff1cd"/>
	<path d="M84 87L108 89Q116 130 104 180L100 186L91 163L84 165Q92 126 84 87ZM134 91L158 93Q152 130 160 174L148 160L136 178Q142 130 134 91Z" fill="#dc4b3c" stroke="none"/>
	<path d="M168 95L184 97Q174 128 183 156L172 152L165 170Q160 130 168 95Z" fill="#d3b98d" stroke="none"/>
	<path d="M112 116L134 124L128 146L116 138Z" fill="#6d97a6" stroke-width="4.5"/>
	<path d="M62 84L188 95Q178 128 188 162L172 156L164 180L148 160L132 186L118 168L100 188L90 162L66 172Q76 126 62 84Z"/>
	<path d="M34 158L128 50M210 82L156 52" stroke-width="3.5"/>
	<!-- Bukszpryt i kadłub przechylony na rufę -->
	<path d="M54 178L16 146" stroke="#382731" stroke-width="17"/><path d="M54 178L18 148" stroke="#a66b43" stroke-width="7"/>
	<path d="M24 164L62 176L112 200L176 208L182 190L240 196L246 226L236 304L60 304Q46 232 24 164Z" fill="#8c5638"/>
	<path d="M32 170L60 180L108 204L112 224L58 204L74 298L62 298Q50 232 32 170Z" fill="#c0824f" stroke="none"/>
	<path d="M186 196L234 201L240 226L232 298L188 298Z" fill="#633a34" stroke="none"/>
	<path d="M34 188L108 224L182 230L242 224M46 220L104 246M190 252L240 250M54 252L90 268M180 276L236 274" stroke-width="4.5"/>
	<path d="M24 164L62 176L112 200L176 208L182 190L240 196L242 210L190 208L182 222L108 216L58 192L30 182Z" fill="#d99c5e" stroke-width="5"/>
	<!-- Wyrwa z żebrami i załatane deski -->
	<path d="M100 238L122 246L134 234L148 248L172 242L166 262L178 276L160 288L128 290L112 280L94 284L104 262Z" fill="#33212e" stroke-width="5"/>
	<path d="M122 250L118 282M144 252L146 286M162 250L160 284" stroke="#80513b" stroke-width="6"/>
	<path d="M198 226L232 238L228 248L194 236Z" fill="#d99c5e" stroke-width="4.5"/>
	<circle cx="202" cy="232" r="2" fill="#382731" stroke="none"/><circle cx="224" cy="240" r="2" fill="#382731" stroke="none"/>
	<!-- Kotwica -->
	<path d="M62 206L68 226" stroke-width="5"/>
	<path d="M70 230L78 268M60 242L84 236M56 262Q70 280 78 268Q90 268 92 252" stroke="#382731" stroke-width="13"/>
	<path d="M70 230L78 268M60 242L84 236M56 262Q70 280 78 268Q90 268 92 252" stroke="#93aeb8" stroke-width="5"/>
	"""+WAVE

static func _rig() -> String:
	return """
	<!-- Nogi i stężenia -->
	<path d="M58 214L214 288M206 214L48 288" stroke="#382731" stroke-width="15"/><path d="M58 214L214 288M206 214L48 288" stroke="#a9772f" stroke-width="5"/>
	<path d="M44 208L74 208L66 306L34 306ZM190 208L220 208L230 306L196 306Z" fill="#e8a33b"/>
	<path d="M49 212L58 212L49 300L40 300ZM195 212L204 212L208 300L201 300Z" fill="#ffd063" stroke="none"/>
	<path d="M42 236L72 236M39 264L69 264M192 236L223 236M194 264L226 264" stroke-width="5"/>
	<path d="M120 208L144 208L144 306L120 306Z" fill="#59717e"/><path d="M125 212L132 212L132 300L125 300Z" fill="#93b0b7" stroke="none"/>
	<!-- Pochodnia gazowa -->
	<path d="M204 178L238 86" stroke="#382731" stroke-width="15"/><path d="M204 178L238 88" stroke="#93aeb8" stroke-width="5"/>
	<path d="M238 86Q214 68 226 44Q232 50 234 54Q234 30 248 16Q246 34 253 48Q258 72 238 86Z" fill="#f06b38" stroke-width="5"/>
	<path d="M238 80Q226 68 234 58L238 62Q240 52 245 46Q250 68 238 80Z" fill="#ffd663" stroke="none"/>
	<!-- Wieża wiertnicza -->
	<path d="M84 168L118 36L146 36L180 168Z" fill="#5a4250" fill-opacity=".34" stroke="none"/>
	<path d="M90 164L166 128L100 122L158 92L110 84L150 60M174 164L98 128M164 122L106 92M154 84L114 60" stroke="#382731" stroke-width="11"/>
	<path d="M90 164L166 128L100 122L158 92L110 84L150 60M174 164L98 128M164 122L106 92M154 84L114 60" stroke="#dc4b3c" stroke-width="4"/>
	<path d="M84 170L118 36M180 170L146 36" stroke="#382731" stroke-width="18"/>
	<path d="M84 168L118 38" stroke="#f0664a" stroke-width="8"/><path d="M180 168L146 38" stroke="#b7373a" stroke-width="8"/>
	<path d="M98 126L166 126M108 88L156 88" stroke="#382731" stroke-width="14"/><path d="M100 126L164 126M110 88L154 88" stroke="#fff1cd" stroke-width="5"/>
	<path d="M132 40L132 168" stroke="#382731" stroke-width="12"/><path d="M132 40L132 168" stroke="#93aeb8" stroke-width="4"/>
	<path d="M104 24L160 24L156 42L108 42Z" fill="#e8b758" stroke-width="5"/><path d="M111 28L128 28L128 38L113 38Z" fill="#ffe397" stroke="none"/>
	<path d="M132 22L132 8" stroke-width="5"/><circle cx="132" cy="9" r="5" fill="#dc4b3c" stroke-width="4"/>
	<!-- Żuraw -->
	<path d="M46 150L14 84" stroke="#382731" stroke-width="16"/><path d="M46 150L15 86" stroke="#e8a33b" stroke-width="7"/>
	<path d="M14 86L14 134" stroke-width="4"/><path d="M6 136L24 136L24 154L6 154Z" fill="#c98543" stroke-width="5"/>
	<path d="M32 144L64 144L64 176L32 176Z" fill="#e8a33b"/><path d="M38 149L48 149L48 171L38 171Z" fill="#ffd063" stroke="none"/>
	<!-- Kontenery i budynek załogi -->
	<path d="M68 150L122 150L122 180L68 180Z" fill="#348f96"/><path d="M73 155L88 155L88 176L73 176Z" fill="#76cbbd" stroke="none"/>
	<path d="M98 155L98 176M110 155L110 176" stroke="#216974" stroke-width="4"/>
	<path d="M146 138L214 138L214 180L146 180Z" fill="#fff1cd"/><path d="M192 142L209 142L209 176L192 176Z" fill="#d3bd98" stroke="none"/>
	<path d="M154 150L204 150L204 161L154 161Z" fill="#4d8ba0" stroke-width="4"/><path d="M158 153L174 153L168 158L158 158Z" fill="#b8e6e8" stroke="none"/>
	<path d="M140 138L220 138" stroke-width="8"/>
	<!-- Pokład -->
	<path d="M14 178L244 178L236 214L24 214Z" fill="#59717e"/><path d="M22 183L120 183L112 193L25 193Z" fill="#93b0b7" stroke="none"/>
	<path d="M26 198L236 198L233 210L29 210Z" fill="#efbb65" stroke="none"/>
	<path d="M40 198L54 198L46 210L32 210ZM72 198L86 198L78 210L64 210ZM104 198L118 198L110 210L96 210ZM136 198L150 198L142 210L128 210ZM168 198L182 198L174 210L160 210ZM200 198L214 198L206 210L192 210Z" fill="#382731" stroke="none"/>
	<path d="M14 178L244 178L236 214L24 214Z"/>
	"""+WAVE

static func _iceberg() -> String:
	return """
	<!-- Tylne szczyty -->
	<path d="M150 150L196 62L212 74L226 116L250 190L252 292L150 292Z" fill="#5fa3cb"/>
	<path d="M196 68L180 128L194 176L166 180L154 154Z" fill="#a4dcea" stroke="none"/>
	<path d="M212 80L222 118L246 194L246 286L206 286L216 186Z" fill="#417fae" stroke="none"/>
	<path d="M10 292L14 196L34 142L52 118L86 160L92 292Z" fill="#8ccbe3"/>
	<path d="M20 200L38 146L50 126L50 176L36 212L38 286L16 286Z" fill="#e2fbff" stroke="none"/>
	<!-- Szczyt główny -->
	<path d="M44 294L56 200L74 152L82 96L104 62L118 14L142 34L158 84L182 126L190 190L212 236L214 294Z" fill="#8ccbe3"/>
	<path d="M118 22L122 78L106 118L112 158L84 206L80 288L50 288L62 202L80 154L88 98L109 65Z" fill="#e2fbff" stroke="none"/>
	<path d="M138 38L153 86L176 128L184 192L206 238L208 288L156 288L168 226L148 176L156 134L134 92Z" fill="#5796c3" stroke="none"/>
	<path d="M118 14L126 78L110 118L116 158L88 206M126 78L156 134L148 176L168 226L158 288" stroke="#35719f" stroke-width="4.5"/>
	<path d="M84 98L104 62L118 14L142 34L156 78L142 72L136 92L122 76L112 98L102 88Z" fill="#fff"/>
	<path d="M138 38L150 70L142 66L134 80L128 62Z" fill="#bfe0ee" stroke="none"/>
	<path d="M36 142L52 118L72 142L60 140L54 152L46 142ZM182 90L196 62L212 74L220 98L208 92L200 102L192 90Z" fill="#fff" stroke-width="5"/>
	<path d="M70 174L82 162M66 240L74 222M178 160L170 148M190 244L182 228M128 118L136 128" stroke="#fff" stroke-width="5"/>
	<path d="M228 214L222 238L232 262M26 230L30 252" stroke="#35719f" stroke-width="4.5"/>
	<!-- Zamarznięta łódź w lodowej grocie -->
	<path d="M68 298L74 244L92 216L122 206L152 216L172 250L176 298Z" fill="#294f7c"/>
	<path d="M78 294L84 248L98 226L122 216L112 238L100 252L98 294Z" fill="#3c70a0" stroke="none"/>
	<path d="M134 266L144 200" stroke="#382731" stroke-width="13"/><path d="M134 266L144 202" stroke="#c98543" stroke-width="5"/>
	<path d="M148 202L176 210L166 220L174 232L144 228Z" fill="#dc4b3c" stroke-width="5"/><path d="M151 208L166 212L158 218L150 217Z" fill="#f9845a" stroke="none"/>
	<path d="M76 250L98 262L156 266L184 254L172 298L92 298Z" fill="#a9553a"/>
	<path d="M84 260L98 268L116 270L114 294L96 294Z" fill="#dd8650" stroke="none"/>
	<path d="M76 250L98 262L156 266L184 254L181 266L156 276L98 272L80 263Z" fill="#fff1cd" stroke-width="5"/>
	<path d="M104 268L108 286L114 270L120 280L126 272L132 292L138 273L146 284L150 272" fill="#d3f5fa" stroke-width="4"/>
	<!-- Śnieg i kry -->
	<path d="M4 312L12 288L42 280L74 292L104 286L142 296L178 284L216 280L248 290L256 312Z" fill="#c8e2ef"/>
	<path d="M14 306L20 294L42 287L68 298L46 302ZM112 304L142 301L178 291L206 288L186 300L160 307Z" fill="#fff" stroke="none"/>
	"""

static func _station() -> String:
	return """
	<!-- Maszt radiowy i odciągi -->
	<path d="M204 150L204 14M204 40L168 148M204 40L246 200" stroke-width="3.5"/>
	<path d="M204 176L204 18" stroke="#382731" stroke-width="18"/><path d="M204 176L204 20" stroke="#fff1cd" stroke-width="7"/>
	<path d="M204 30L204 48M204 68L204 86M204 106L204 124" stroke="#dc4b3c" stroke-width="7" stroke-linecap="butt"/>
	<path d="M182 56L226 56M188 92L220 92" stroke-width="7"/><path d="M182 48L182 64M226 48L226 64M188 85L188 99M220 85L220 99" stroke-width="5"/>
	<circle cx="204" cy="13" r="7" fill="#dc4b3c" stroke-width="4.5"/>
	<!-- Kopuła radaru -->
	<path d="M60 146Q34 116 48 82Q62 48 102 46Q144 48 156 84Q166 118 142 146Z" fill="#e4f0ee"/>
	<path d="M66 140Q44 114 56 86Q68 58 100 53L84 76L74 108L82 140Z" fill="#fff" stroke="none"/>
	<path d="M126 56Q146 66 150 88Q158 116 138 140L118 140L134 110Z" fill="#9cbfca" stroke="none"/>
	<path d="M102 47L80 76L46 92M102 47L128 76L156 88M80 76L128 76L142 110L118 144M80 76L66 110L88 144M66 110L102 116L142 110M80 76L102 116L128 76M102 116L88 144M102 116L118 144M66 110L48 118M142 110L156 118" stroke="#527482" stroke-width="3.6"/>
	<path d="M60 146Q34 116 48 82Q62 48 102 46Q144 48 156 84Q166 118 142 146Z"/>
	<path d="M46 142L158 142L164 162L40 162Z" fill="#59717e"/><path d="M50 146L92 146L90 156L47 156Z" fill="#93b0b7" stroke="none"/>
	<!-- Podpory -->
	<path d="M58 238L46 300M58 238L84 300M148 238L130 300M148 238L170 300M222 238L210 300M222 238L240 300" stroke="#382731" stroke-width="15"/>
	<path d="M58 238L46 300M58 238L84 300M148 238L130 300M148 238L170 300M222 238L210 300M222 238L240 300" stroke="#93aeb8" stroke-width="5"/>
	<!-- Moduły stacji -->
	<path d="M30 160L128 160L128 244L30 244L14 226L14 178Z" fill="#e2622f"/>
	<path d="M34 166L122 166L122 178L38 178L28 190L28 226L20 222L20 181Z" fill="#ff9a52" stroke="none"/>
	<path d="M24 226L122 226L122 238L34 238Z" fill="#b2432d" stroke="none"/>
	<path d="M128 170L232 170L248 186L248 230L234 244L128 244Z" fill="#e2622f"/>
	<path d="M134 176L230 176L236 184L134 186Z" fill="#ff9a52" stroke="none"/>
	<path d="M134 228L242 226L232 238L134 238ZM226 186L242 190L242 226L226 228Z" fill="#b2432d" stroke="none"/>
	<path d="M118 156L140 156L140 248L118 248Z" fill="#59717e" stroke-width="5"/><path d="M122 160L129 160L129 243L122 243Z" fill="#93b0b7" stroke="none"/>
	<path d="M34 190L106 190L106 212L34 212Z" fill="#356c86" stroke-width="5"/><path d="M38 194L68 194L56 208L38 208Z" fill="#a9dfe5" stroke="none"/><path d="M70 190L70 212" stroke-width="4"/>
	<path d="M156 188L188 188L188 244L156 244Z" fill="#fff1cd" stroke-width="5"/><path d="M177 192L184 192L184 240L177 240Z" fill="#d3bd98" stroke="none"/>
	<path d="M163 196L175 196L175 210L163 210Z" fill="#356c86" stroke-width="3.5"/><path d="M176 220L181 220" stroke-width="5"/>
	<path d="M202 194L220 194L220 212L202 212Z" fill="#356c86" stroke-width="4.5"/><path d="M205 197L214 197L207 207L205 207Z" fill="#a9dfe5" stroke="none"/>
	<!-- Czapy śniegu, sople i schody -->
	<path d="M16 178L30 158L50 154L62 160L60 170L50 166L44 178L34 170L26 182ZM166 170L188 162L230 166L250 186L238 182L230 192L220 178L206 184L196 176L178 180Z" fill="#fff" stroke-width="5"/>
	<path d="M34 244L38 260L44 244M96 244L101 264L107 244M198 244L203 258L208 244" fill="#b7f0f6" stroke-width="4"/>
	<path d="M158 244L186 244L190 256L196 256L200 270L206 270L212 302L158 302Z" fill="#93aeb8" stroke-width="5"/><path d="M160 258L190 258M160 272L200 272M160 286L206 286" stroke-width="4.5"/>
	<!-- Zaspa i beczki -->
	<path d="M76 266L104 266L104 302L76 302Z" fill="#348f96" stroke-width="5"/><path d="M80 270L88 270L88 298L80 298Z" fill="#76cbbd" stroke="none"/><path d="M76 280L104 280" stroke-width="4"/>
	<path d="M4 312L14 294L46 284L78 298L118 292L152 300L194 290L228 288L248 296L256 312Z" fill="#c8e2ef"/>
	<path d="M16 306L22 298L46 291L70 302L44 304ZM124 304L154 305L194 296L222 294L200 303L172 308Z" fill="#fff" stroke="none"/>
	"""

static func _fortress() -> String:
	return """
	<!-- Wysoka iglica w tle -->
	<path d="M94 190L98 84L128 8L162 84L168 190Z" fill="#6fb2d6"/>
	<path d="M126 22L128 92L118 184L100 184L104 86Z" fill="#d3f5fa" stroke="none"/><path d="M134 24L156 86L162 184L142 184L146 92Z" fill="#3f79ab" stroke="none"/>
	<path d="M98 84L128 94L162 84M128 14L128 94" stroke="#35628f" stroke-width="4.5"/>
	<path d="M120 142L120 114L129 102L139 114L139 142Z" fill="#253a66" stroke-width="5"/>
	<path d="M98 84L128 8L162 84"/>
	<!-- Lewa baszta -->
	<path d="M42 100L52 34L66 100Z" fill="#b7f0f6" stroke-width="5"/><path d="M54 48L62 97L54 97Z" fill="#5796c3" stroke="none"/>
	<path d="M16 296L24 142L12 132L12 96L30 96L30 110L46 110L46 94L66 94L66 110L82 110L82 96L100 96L100 132L88 142L96 296Z" fill="#8ccbe3"/>
	<path d="M18 102L25 102L25 116L50 116L50 100L58 100L58 126L42 140L38 290L22 290L30 140L18 130Z" fill="#e2fbff" stroke="none"/>
	<path d="M78 116L94 116L94 130L82 140L90 290L70 290Z" fill="#5796c3" stroke="none"/>
	<path d="M24 142L88 142" stroke-width="5"/>
	<!-- Prawa baszta -->
	<path d="M196 100L212 24L224 100Z" fill="#b7f0f6" stroke-width="5"/><path d="M212 40L219 97L210 97Z" fill="#5796c3" stroke="none"/>
	<path d="M164 296L172 142L160 132L160 96L178 96L178 110L194 110L194 94L214 94L214 110L230 110L230 96L248 96L248 132L236 142L244 296Z" fill="#7dbfdc"/>
	<path d="M166 102L173 102L173 116L198 116L198 100L206 100L206 126L190 140L186 290L170 290L178 140L166 130Z" fill="#d3f5fa" stroke="none"/>
	<path d="M224 116L242 116L242 130L230 140L238 290L214 290Z" fill="#417fae" stroke="none"/>
	<path d="M172 142L236 142" stroke-width="5"/>
	<!-- Sople pod blankami -->
	<path d="M24 142L29 166L36 142L42 158L48 142M70 142L76 162L84 142M174 142L180 160L188 142M208 142L214 168L221 142L227 157L234 142" fill="#e2fbff" stroke-width="4"/>
	<!-- Chorągwie ze śnieżynką -->
	<path d="M38 166L78 166L78 226L58 212L38 226Z" fill="#a53148" stroke-width="5"/><path d="M42 170L51 170L51 211L42 218Z" fill="#dc5358" stroke="none"/>
	<path d="M58 176L58 202M47 182L69 196M69 182L47 196" stroke="#fff1cd" stroke-width="4"/>
	<path d="M184 166L224 166L224 226L204 212L184 226Z" fill="#a53148" stroke-width="5"/><path d="M188 170L197 170L197 211L188 218Z" fill="#dc5358" stroke="none"/>
	<path d="M204 176L204 202M193 182L215 196M215 182L193 196" stroke="#fff1cd" stroke-width="4"/>
	<path d="M33 166L83 166M179 166L229 166" stroke="#382731" stroke-width="10"/><path d="M34 166L82 166M180 166L228 166" stroke="#e8b758" stroke-width="3.5"/>
	<!-- Mur i brama z kratą -->
	<path d="M82 300L82 182L98 182L98 194L118 194L118 180L142 180L142 194L162 194L162 182L178 182L178 300Z" fill="#8ccbe3"/>
	<path d="M88 188L93 188L93 200L123 200L123 186L132 186L132 204L102 214L98 294L88 294Z" fill="#e2fbff" stroke="none"/>
	<path d="M167 188L172 188L172 294L160 294L160 204Z" fill="#5796c3" stroke="none"/>
	<path d="M98 302L98 256Q102 220 130 216Q158 220 162 256L162 302Z" fill="#4d6b8d"/>
	<path d="M108 302L108 258Q112 232 130 228Q148 232 152 258L152 302Z" fill="#1f2c4f" stroke-width="5"/>
	<path d="M120 234L120 296M131 230L131 300M142 234L142 296M110 254L150 254M108 276L152 276" stroke="#93aeb8" stroke-width="4.5"/>
	<path d="M108 302L108 258Q112 232 130 228Q148 232 152 258L152 302" stroke-width="5"/>
	<path d="M122 214L138 214L142 230L130 238L118 230Z" fill="#efbb65" stroke-width="4.5"/>
	<path d="M42 246L60 242M34 270L50 268M72 262L84 264M188 248L202 244M212 268L230 266M194 278L206 280" stroke="#35628f" stroke-width="4.5"/>
	<!-- Zaspa i ostre bryły lodu -->
	<path d="M8 304L14 262L30 284L42 270L56 304ZM204 304L216 272L228 286L244 256L252 304Z" fill="#a4dcea"/>
	<path d="M16 274L26 290L22 300L13 300ZM217 281L224 290L220 300L211 300Z" fill="#fff" stroke="none"/>
	<path d="M4 313L14 298L52 292L90 302L130 300L172 302L210 292L246 297L256 313Z" fill="#c8e2ef"/>
	<path d="M20 307L52 298L78 306ZM150 307L210 298L232 301L206 307Z" fill="#fff" stroke="none"/>
	"""
