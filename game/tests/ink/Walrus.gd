extends RefCounted

## Trzy osobne sylwetki zwrócone w stronę nadlatującego kurczaka.
## Jednostki odpowiadają planszy 260 × 320 przed wypaleniem tekstury.
const WAS = 7
const BARON = 8
const KROL = 9

static func draw(id:int) -> String:
	var body: String
	match id:
		WAS: body = _pan_was()
		BARON: body = _baron()
		KROL: body = _king()
		_: return ""
	return '<g stroke="#382731" stroke-width="6" stroke-linecap="round" stroke-linejoin="round" fill="none">'+body+'</g>'

static func _pan_was() -> String:
	return """
	<!-- Rudzielec opiera ciężar na prawej płetwie. -->
	<path d="M75 220Q35 223 11 283Q3 299 18 299L52 287L86 253Z" fill="#844130"/>
	<path d="M20 287L39 265M32 287L52 264" stroke-width="3"/>
	<path d="M44 130Q39 69 98 50Q164 30 198 92C218 129 195 157 226 198C254 238 241 287 207 296C161 310 94 310 56 283Q16 257 36 198Q50 159 44 130Z" fill="#b85c35"/>
	<path d="M49 138Q41 81 110 67L165 62Q188 71 199 112Q212 154 172 142Q152 153 126 146L57 177Z" stroke="none" fill="#dd8244"/>
	<path d="M40 232C65 281 155 284 191 235L215 287Q97 321 49 271Q36 254 40 232" fill="#853f31" stroke="none"/>
	<path d="M41 220Q65 243 116 239M84 257Q111 260 128 252M171 122L184 117" stroke-width="4" stroke="#7e3e32"/>
	<path d="M45 178Q126 201 201 142Q216 144 217 169Q164 220 36 204Z" fill="#286467"/>
	<path d="M212 161L244 145L242 168L251 175L217 184L242 205L223 215L198 184Z" fill="#377f7a" stroke-width="5"/>
	<path d="M131 181L133 200M150 177L155 197" stroke="#efd695" stroke-width="7"/>
	<path d="M195 189C155 196 150 248 145 277Q143 311 160 305Q167 318 180 309Q199 319 211 300Q241 255 214 210" fill="#b85c35"/>
	<path d="M205 198Q221 243 198 279L178 303Q202 318 217 276Q233 230 205 198" fill="#864331" stroke="none"/>
	<path d="M160 304L173 273M181 308L192 278M163 240Q165 222 176 215" stroke-width="4"/>
	<!-- Wełniana czapka z wywiniętym brzegiem -->
	<path d="M48 75Q42 35 88 20Q125 5 148 15Q171 11 180 29Q202 29 198 64L123 61Z" fill="#bc3833"/>
	<path d="M54 60Q65 19 131 15L103 27L86 48Z" fill="#ed6042" stroke="none"/>
	<path d="M145 18L155 31M182 29L175 46M88 25L82 39" stroke-width="4" stroke="#823237"/>
	<path d="M35 69Q110 18 201 50Q213 57 208 81Q206 87 198 86Q121 60 41 102Q26 94 35 69Z" fill="#de4333"/>
	<path d="M42 73Q101 38 165 47" stroke="#ff9662" stroke-width="5"/>
	<path d="M49 93L45 82M63 87L59 74M79 81L76 68M96 77L94 63M116 75L115 60M137 73L138 58M157 74L160 59M178 78L181 63M197 81L200 67" stroke="#9e3335" stroke-width="4"/>
	<path d="M137 45L165 48L162 71L134 68Z" fill="#e1ae6d" stroke-width="3"/>
	<path d="M141 63L146 52M151 64L156 53" stroke-width="3"/>
	<!-- Kły i niskie, rozchodzące się na boki wąsy -->
	<path d="M39 156Q26 190 44 222Q47 226 49 220L70 158Z" fill="#f2d89e" stroke-width="5"/>
	<path d="M87 169Q76 206 103 236Q108 239 109 229Q109 193 128 163Z" fill="#fff1cd" stroke-width="5"/>
	<path d="M89 182L109 180L99 221Q88 206 89 182" fill="#e3c18c" stroke="none"/>
	<path d="M104 108Q119 97 136 101M46 118L55 111" stroke-width="4"/>
	<ellipse cx="118" cy="111" rx="8" ry="9" stroke="none" fill="#382731"/>
	<circle cx="115" cy="108" r="2.5" stroke="none" fill="#fff1cd"/>
	<path d="M65 136C33 121 18 147 10 171L23 168L16 181Q40 189 69 166C92 193 146 181 174 148L159 149L166 134Q142 146 123 135Q92 118 65 136Z" fill="#e49844" stroke-width="5"/>
	<path d="M73 144Q85 173 148 154Q109 180 85 168ZM50 143L26 165L37 146Z" fill="#f7be60" stroke="none"/>
	<path d="M49 149L29 168M58 156L47 169M85 150Q104 163 134 153M81 158Q93 172 114 172" stroke="#844335" stroke-width="3.5"/>
	<path d="M43 136Q41 126 53 124L75 123Q92 125 82 138L70 148Q64 153 54 146Z" fill="#49333a" stroke-width="4"/>
	<path d="M51 131L65 129" stroke="#aa7660" stroke-width="4"/>
	"""

static func _baron() -> String:
	return """
	<!-- Oficer w profilu, wysoki kołnierz i ciężka czapka z daszkiem -->
	<path d="M75 199Q47 205 23 260Q7 294 24 294Q29 304 49 296L93 258Z" fill="#435972"/>
	<path d="M24 294L44 267M40 293L59 269" stroke-width="4"/>
	<path d="M45 115Q54 66 119 51Q188 41 211 115L213 162Q248 215 240 264Q232 308 129 303Q62 302 46 259L36 190Z" fill="#5b7f96"/>
	<path d="M141 75Q205 73 206 148L178 163Q198 121 141 75M59 199Q70 267 168 274L192 293Q41 314 48 198" fill="#39556c" stroke="none"/>
	<path d="M118 165L224 119L218 174L240 197L235 250L185 283L136 265L98 224Z" fill="#293d56"/>
	<path d="M117 195L214 133L189 177L201 183L137 225L116 248L101 222Z" fill="#3c596f" stroke-width="4"/>
	<path d="M137 191L210 137" stroke="#e8b05e" stroke-width="4"/>
	<path d="M184 186C152 202 152 240 137 270C122 302 130 315 143 308Q149 318 162 310Q178 320 198 295Q242 257 222 205Z" fill="#567d96"/>
	<path d="M166 300Q214 253 205 207L222 226Q231 268 182 302L169 310Z" fill="#344b66" stroke="none"/>
	<path d="M142 308L164 276M162 310L184 279M188 236L197 224" stroke-width="4"/>
	<path d="M168 194Q192 164 220 168L240 179L249 207L235 211L234 219L214 217L211 225L192 217L188 223L166 212Z" fill="#c98543" stroke-width="5"/>
	<path d="M178 194L172 210M191 198L186 214M205 199L202 215M220 198L224 213M234 195L240 206" stroke-width="3"/>
	<path d="M165 192Q204 212 241 188L237 176Q207 164 165 181Z" fill="#efbb65" stroke-width="4"/>
	<path d="M51 68L29 37L74 17L127 9L189 17L228 36L201 82L140 79Z" fill="#29405a"/>
	<path d="M39 39L78 21L127 13L182 20L130 22L83 33L59 54Z" fill="#4a687d" stroke="none"/>
	<path d="M47 58Q114 36 201 59L196 85Q128 69 44 87Z" fill="#253043" stroke-width="4"/>
	<path d="M49 73Q113 50 193 73" stroke="#e8b758" stroke-width="6"/>
	<path d="M149 72L103 96L70 102L20 99L9 89Q74 65 149 72Z" fill="#40313a" stroke-width="5"/>
	<path d="M22 89L56 80L90 78L68 88Z" fill="#70616a" stroke="none"/>
	<path d="M72 39L97 29L125 34L123 57L104 74L80 66Z" fill="#e2aa52" stroke-width="4"/>
	<path d="M97 40L102 61M90 48L108 44M89 57Q101 69 113 52" stroke-width="3.5"/>
	<circle cx="181" cy="71" r="8" fill="#c68b44" stroke-width="4"/>
	<!-- Blizna, podcięty kieł i grube szczeciny -->
	<path d="M118 124L137 111L153 110M69 118L80 118" stroke-width="4"/>
	<path d="M150 91L163 131M149 104L159 101M154 117L164 114" stroke="#344b66" stroke-width="3"/>
	<ellipse cx="130" cy="123" rx="8" ry="7" stroke="none" fill="#382731"/>
	<circle cx="127" cy="122" r="2" fill="#fff1cd" stroke="none"/>
	<path d="M45 175L31 222L40 218L48 224L63 211L76 174Z" fill="#e0bf8e" stroke-width="5"/>
	<path d="M82 183Q65 236 84 273Q88 279 92 268Q105 222 125 179Z" fill="#fff1cf"/>
	<path d="M86 192L104 196Q91 209 84 259Q74 236 86 192" fill="#dabb89" stroke="none"/>
	<path d="M116 142Q91 127 63 139Q14 128 12 171L20 168L18 186Q37 194 59 184L76 196L80 188L105 201L108 194L133 202L133 194L162 191Q155 157 116 142Z" fill="#b59172" stroke-width="5"/>
	<path d="M54 157L29 180M68 162L62 181M83 164L95 185M102 164L119 187M122 164L147 182" stroke="#7d5845" stroke-width="3.5"/>
	<path d="M28 148Q29 136 50 132Q83 127 88 140L78 156L54 163L35 158Z" fill="#322831" stroke-width="4"/>
	<path d="M39 143L57 139" stroke="#785958" stroke-width="4"/>
	"""

static func _king() -> String:
	return """
	<!-- Stary mors, siwa sierść, niska korona z wyszczerbionym rantem -->
	<path d="M56 185Q30 201 27 245L8 291L48 303L109 280L183 301L249 286Q228 239 241 219L223 162L178 139Z" fill="#792f41"/>
	<path d="M58 226Q29 233 16 283L55 256M206 168Q230 201 226 261L245 284L211 287Z" fill="#b14b49" stroke="none"/>
	<path d="M46 111Q57 48 123 49Q185 50 211 115L221 182L195 252L174 290Q120 308 65 286L34 217Z" fill="#839294"/>
	<path d="M65 85Q101 49 142 59L159 87L118 98L89 118L50 132Z" fill="#afbcbb" stroke="none"/>
	<path d="M133 56L173 69Q224 114 205 195L167 179Q193 88 133 56M90 253L176 229L157 294L98 290Z" fill="#536976" stroke="none"/>
	<path d="M72 252L44 244L20 271Q3 299 15 303Q24 313 38 308Q50 317 68 310L99 277" fill="#617783"/>
	<path d="M15 303L34 282M37 308L49 287M60 309L72 288" stroke-width="4"/>
	<path d="M180 222Q179 239 160 273Q144 299 162 306Q172 317 185 310Q196 316 209 307Q226 310 233 292L223 244Z" fill="#708592"/>
	<path d="M214 250Q217 279 197 304Q224 307 230 290L221 259Z" fill="#405769" stroke="none"/>
	<path d="M163 306L179 278M184 309L198 283M208 307L216 286" stroke-width="4"/>
	<path d="M146 201L217 157L237 169L239 213L227 242L210 269L193 251L158 249Z" fill="#953944" stroke-width="5"/>
	<path d="M200 205L178 247L214 233L227 201Z" fill="#692c40" stroke="none"/>
	<path d="M164 178Q190 171 206 148Q216 135 229 144L244 153L233 168L239 180L222 189L224 199L207 200L201 214L173 215L160 231L135 206Z" fill="#d5cdaf" stroke-width="5"/>
	<path d="M203 176L199 184M222 155L218 164M183 192L180 202" stroke-width="5"/>
	<path d="M54 74L28 21L74 43L97 11L109 27L116 24L129 43L182 13L168 70Q97 55 54 74Z" fill="#bc7e39" stroke-width="5.5"/>
	<path d="M39 31L74 50L97 19L85 52L71 58L48 52M138 46L174 23L160 50Z" fill="#edb85d" stroke="none"/>
	<path d="M49 60Q107 41 172 54L171 78Q103 65 50 85Z" fill="#d89e4a" stroke-width="5"/>
	<path d="M56 65Q75 57 94 58M127 56L165 59" stroke="#f8d185" stroke-width="3"/>
	<path d="M89 64L104 45L122 59L108 78Z" fill="#335b62" stroke-width="4"/>
	<path d="M70 69L75 68M141 63L148 65" stroke-width="4"/>
	<!-- Siwe wąsy i dwa długie, zakrzywione kły -->
	<path d="M48 113L61 122M115 113Q136 97 158 109" stroke-width="5"/>
	<path d="M76 99Q96 88 116 93M82 106L104 100M146 123L163 121" stroke="#546473" stroke-width="3.5"/>
	<circle cx="55" cy="123" r="6" fill="#382731" stroke="none"/>
	<circle cx="130" cy="120" r="8" fill="#382731" stroke="none"/>
	<circle cx="127" cy="118" r="2.3" fill="#fcf1d7" stroke="none"/>
	<path d="M125 204Q110 235 128 248Q146 254 163 217L143 224Z" fill="#526677" stroke-width="4"/>
	<path d="M47 176Q51 223 18 261Q15 270 27 267Q75 241 80 185Z" fill="#e2c99e"/>
	<path d="M111 181Q118 254 82 282Q76 292 88 289Q155 267 154 182Z" fill="#fff1cd"/>
	<path d="M116 195L132 211Q132 253 94 282Q121 250 116 195" stroke="none" fill="#dfbc8f"/>
	<path d="M81 148Q59 127 32 148Q19 158 10 198L24 191L21 204L49 199L46 206Q68 203 86 177L98 201L107 194L126 211L131 201L158 208L155 197L184 198L179 188L205 185Q172 170 166 157Q122 121 81 148Z" fill="#e1dcc6" stroke-width="5"/>
	<path d="M56 162L32 182M69 168L51 188M102 164Q114 183 122 187M119 163Q132 181 149 187M137 161L172 182" stroke="#9e9485" stroke-width="4"/>
	<path d="M47 146Q46 135 58 133Q88 122 109 137Q115 143 102 153L82 166L64 162Z" fill="#4a373a" stroke-width="4"/>
	<path d="M57 142L76 137" stroke="#a9806c" stroke-width="4"/>
	"""
