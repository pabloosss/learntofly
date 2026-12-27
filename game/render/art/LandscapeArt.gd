extends RefCounted

const Mill = preload("res://enemies/Windmill.gd")

# Elementy dużych sylwetek zachowują punkty mocowania poprzednich modeli.
# Ciepłe światło z prawej i chłodny cień od strony lewego stoku.
static func _landmarks(v):
	v._svg("poplar",110,220,"""
	<path d="M37 213L49 205L51 149H61L65 207L77 214Z" fill="#9e5537" stroke="#573345" stroke-width="5"/>
	<path d="M57 183L58 204L69 212L62 201L61 178Z" fill="#ffb562" stroke="none"/>
	<path d="M54 182C41 186 14 178 17 158Q3 148 11 128C1 113 8 87 18 82Q10 51 35 38C32 19 42 3 55 5Q79 6 79 39Q101 51 90 83Q109 92 100 118C111 143 96 159 88 159Q81 181 54 182Z" fill="#62bf3a" stroke="#245042" stroke-width="5"/>
	<g stroke="none">
	<path d="M40 23Q35 41 50 52C27 51 16 79 36 96Q14 109 40 127C54 139 68 120 67 114Q86 122 99 104Q99 121 89 128C97 142 91 151 80 153Q73 174 49 164Q34 174 22 157C11 158 8 141 17 128Q0 96 21 84Q14 52 38 40Z" fill="#3c9f49"/>
	<path d="M17 128Q20 145 38 139C42 165 73 154 78 146Q91 148 100 133Q99 150 86 157Q80 183 54 179C32 181 23 173 20 156Q6 146 17 128Z" fill="#278457"/>
	<path d="M40 42Q37 11 56 8Q78 10 76 41Q95 53 89 72L84 82Q100 88 100 102C93 89 80 92 73 102C65 105 57 98 57 88Q77 73 66 64Q78 45 63 39Q57 31 40 42Z" fill="#c1e738"/>
	<path d="M55 15Q69 12 70 30Q64 23 57 24Z" fill="#fff881"/>
	<ellipse cx="70" cy="50" rx="5" ry="7" fill="#fff881"/>
	</g>
	<path d="M55 181L54 100M54 139L32 120M55 150L79 129M54 119L68 105" stroke="#265b43" stroke-width="5"/>
	<path d="M31 74Q30 65 39 61M80 64L81 69M77 106L81 102" stroke="#95e14b" stroke-width="6"/>
	<path d="M16 215L29 207L37 211L35 205L46 212L60 214L79 208L75 214L96 213L88 217L27 217Z" fill="#34794a" stroke="none"/>
	""")
	v._svg("barn",213,154,"""
	<path d="M12 142V89L45 40L150 31L197 82L196 144L115 149Z" fill="#d33433" stroke="#512c39" stroke-width="4.2"/>
	<path d="M14 87L106 79L113 146L13 140Z" fill="#aa2c3c" stroke="none"/>
	<path d="M26 96V135M39 98V137M55 97V136M71 97V136M86 96V136M99 93V136" stroke="#c34e3b" stroke-width="3"/>
	<path d="M11 92L107 82L104 100L12 107Z" fill="#572e37" opacity=".65" stroke="none"/>
	<path d="M4 98L27 51L59 29L155 17L115 90Z" fill="#404976" stroke="#342f48" stroke-width="4.2"/>
	<path d="M7 95L29 52L114 42L103 84Z" fill="#333f64" stroke="none"/>
	<path d="M18 77L105 67M51 58L43 76M88 51L84 68M52 39L132 29M97 34L88 43M67 28L59 38" stroke="#62778a" stroke-width="2.5"/>
	<path d="M27 52L124 41M58 29L153 18" stroke="#a9b5b4" stroke-width="3"/>
	<path d="M66 31L65 15L86 13L88 28Z" fill="#efb964" stroke="#67483f" stroke-width="2.5"/>
	<path d="M63 16L74 4L91 14ZM70 20H80V27H70Z" fill="#4d4651" stroke="#63433a"/>
	<path d="M23 110L40 109V126L23 125ZM50 109L67 108V125L50 125ZM79 107L94 106V124L79 124Z" fill="#403546" stroke="#ffdea8" stroke-width="3"/>
	<path d="M24 111L37 110L25 121ZM52 110L64 109L52 120ZM80 108L92 107L80 118Z" fill="#92d7d2" stroke="none"/>
	<path d="M12 140L110 145M14 99L14 140M110 87L109 145" stroke="#de9a6f" stroke-width="5"/>
	<path d="M110 145V86L122 49L154 19L185 40L198 85V143Z" fill="#ff5331" stroke="#6b3037" stroke-width="4.2"/>
	<path d="M118 87L123 54L154 25L183 44L193 82L194 139L184 140L179 58L154 36L132 55L126 120L116 132Z" fill="#ff994c" stroke="none"/>
	<path d="M115 96L115 82L151 38L185 75L182 63L154 27L121 52Z" fill="#b33b31" stroke="none"/>
	<path d="M105 92L119 46L153 14L190 41L206 85L198 88L182 48L154 26L126 54L114 93Z" fill="#ffe7ad" stroke="#5a3541" stroke-width="4.2"/>
	<path d="M154 16L189 42L205 84" stroke="#fffacc" stroke-width="3"/>
	<path d="M116 88L193 85M113 144L196 141M194 87L195 142" stroke="#ffe2a3" stroke-width="5"/>
	<path d="M144 70V51H163V70ZM129 145V97L178 96V144Z" fill="#713137" stroke="#fff1c8" stroke-width="5"/>
	<path d="M135 141V103L172 102V140Z" fill="#a03932" stroke="none"/>
	<path d="M132 143L176 98M131 100L175 142M153 99V142" stroke="#ffe7b0" stroke-width="4"/>
	<path d="M146 67L148 61L153 64L161 60V68Z" fill="#ffc352" stroke="none"/>
	<path d="M4 147L17 141L27 144L31 139L44 146L61 144L102 149L121 146L123 151L53 150Z" fill="#666f3b" stroke="none"/>
	""")
	v._svg("mill",139,205,Mill.TOWER)
	v._svg("sail",46,177,Mill.SAIL)
	v._svg("lighthouse",116,202,"""
	<path d="M25 193L37 53H76L91 193Z" fill="#fffae7" stroke="#263a58" stroke-width="4.9"/>
	<path d="M35 81Q59 88 78 79L81 117Q59 125 32 118ZM29 152Q59 160 84 150L89 192L26 194Z" stroke="none" fill="#ff4131"/>
	<path d="M38 52L57 53L52 193L26 192Z" fill="#3c5071" opacity=".39" stroke="none"/>
	<path d="M72 54L85 187" stroke="#ffd99b" stroke-width="4"/>
	<path d="M34 59L77 57L78 63L35 73Z" fill="#49566a" stroke="none"/>
	<path d="M28 48H85V59H28ZM38 22H76V49H38Z" fill="#334760" stroke="#263a58" stroke-width="4.9"/>
	<path d="M34 24L57 6L81 24Z" fill="#dc4332" stroke="#453049" stroke-width="4.9"/>
	<path d="M59 8L78 23L67 21Z" fill="#ff9f4d" stroke="none"/>
	<path d="M44 29H71V44H44Z" fill="#fff391" stroke="#e99646"/>
	<path d="M28 49V37H37M76 37H86V48M23 51H91M52 27V45M63 27V45" stroke="#303e4d" stroke-width="3"/>
	<path d="M59 74V80M59 97V104M59 130V140M58 167V190" stroke="#354254" stroke-width="9"/>
	<path d="M3 196L13 176L29 168L47 179L57 195M58 195L79 181L95 184L106 196" fill="#596979" stroke="#465b6b"/>
	<path d="M14 178L29 169L47 180L32 181L31 190L24 177ZM73 185L93 183L102 193L89 188Z" fill="#b9b3a5" stroke="none"/>
	""")
	v._svg("yacht",162,177,"""
	<path d="M81 160L82 14" stroke="#4a2d48" stroke-width="4.8"/>
	<path d="M79 33Q31 74 14 134L76 127Z" fill="#ffdf94" stroke="#523949" stroke-width="4.8"/>
	<path d="M79 33Q40 77 30 128L45 120Z" fill="#fffbdf" stroke="none"/>
	<path d="M86 17Q129 63 148 132L87 134Z" fill="#fffce9" stroke="#523949" stroke-width="4.8"/>
	<path d="M87 31Q110 72 102 132H88Z" fill="#eadac2" stroke="none"/>
	<path d="M86 60L109 50L128 83L87 106ZM82 13L46 8L57 19L44 25L82 29Z" fill="#ff3d26" stroke="none"/>
	<path d="M16 130L77 126M84 135L149 131" stroke="#885b3c" stroke-width="4"/>
	<path d="M6 140Q82 148 155 132L134 161L116 165H32Z" fill="#984233" stroke="#4a2d48" stroke-width="4.8"/>
	<path d="M17 146Q79 154 144 142L139 151L24 154Z" fill="#ffce6b" stroke="none"/>
	<path d="M4 168L55 162L75 165L132 162L160 165L123 173H30Z" stroke="none" fill="#bcfff3"/>
	""")
	v._svg("ripples",344,132,"""
	<path d="M13 1L322 1L249 8L305 13L202 15L273 22L182 25L219 31L97 29L126 24L31 17L103 15L23 10L63 8Z" stroke="none" fill="#1c5269" opacity=".64"/>
	<path d="M114 31H227L192 37L246 40L150 45L107 41L152 37ZM136 51H232L171 55L210 62L134 64L166 59Z" fill="#1b6b86" stroke="none" opacity=".63"/>
	<path d="M131 29L205 29L186 36L214 38L162 41L152 45L129 43L166 39Z M161 66L196 67L167 71L199 77L136 76L152 71Z" fill="#b45445" stroke="none" opacity=".80"/>
	<path d="M154 45L199 45L182 48L214 51L149 55L169 50ZM159 78H200L175 82L186 87L143 87L174 82Z" fill="#e2ece4" stroke="none" opacity=".78"/>
	<path d="M7 6H68M75 26H156M193 17H321M239 34H288M160 63H203M151 94H176M189 115H197" stroke="#c1fcf5" stroke-width="2.4"/>
	""",1.0)
	v._svg("glimmer",410,240,"""
	<g stroke="none">
	<path d="M164 1H248L374 232L31 239Z" fill="#fffac4" opacity=".06"/>
	<path d="M133 1L262 1L237 7L276 12L189 16L72 12L151 8ZM95 22L304 20L277 26L220 24L136 29ZM141 36L245 32L255 37L302 39L195 43L167 40L87 43Z" fill="#fffad0" opacity=".76"/>
	<path d="M21 59L132 56L179 58L310 54L267 61L171 64L158 61L70 63ZM123 76L269 72L271 76L352 78L133 82ZM63 98L109 97L141 102L92 103ZM215 98L369 90L275 99L238 103ZM92 118L248 113L267 119L177 122Z" fill="#fff4b1" opacity=".6"/>
	<path d="M18 146L157 142L113 150L99 148ZM199 164L326 158L360 162L245 167ZM5 199L118 192L204 196L113 202ZM227 224L407 218L272 227Z" fill="#fff8d5" opacity=".47"/>
	</g>
	<path d="M74 29H123M209 33H249M314 49H364M53 74H92M121 93H166M202 123H271M281 195H354M59 216H116" stroke="#fff9cd" stroke-width="3"/>
	""",1.0)

static func prepare(v):
	_vistas(v)
	_southern_shore(v)
	_landmarks(v)
	# Elementy wielokrotnie wykorzystywane na stoku. Wektor jest
	# rasteryzowany tylko przy pierwszym załadowaniu widoku lotu.
	v._svg("contact_shadow",240,22,"""
	<path d="M1 13L27 7L51 7Q76 1 152 3L198 9L219 8L239 15L167 14L160 19L87 17L21 18L40 14Z" fill="#124f53" fill-opacity=".31" stroke="none"/>
	""",1.0)
	v._svg("cart_path",418,238,"""
	<path d="M212 0C232 22 367 19 356 44C342 76 129 55 130 82C130 101 283 91 284 129C284 176 135 151 107 238H4C87 130 205 156 219 130C228 116 84 108 95 78C108 45 317 53 329 42C339 31 224 26 205 0Z" fill="#efb95f" stroke="#ad7437" stroke-width="2.65"/>
	<path d="M212 1C232 22 367 19 356 44C342 76 129 55 130 82C130 101 283 91 284 129C284 176 135 151 107 238H45C100 136 261 153 261 128C261 102 104 111 108 79C112 49 344 59 346 42C347 25 218 26 210 1Z" fill="#ffe2a0" stroke="none"/>
	<path d="M322 34Q367 45 310 51M159 68C99 79 116 89 161 95M238 115Q289 135 191 152" stroke="#fff4b6" stroke-width="3"/>
	""",1.0)
	v._svg("orchard",324,149,"""
	<g transform="translate(324 0) scale(-1 1)">
	<path d="M10 132Q8 102 31 96Q27 64 58 67Q75 53 90 81Q123 102 103 141L24 143Z" fill="#3c9657" stroke="#2e624c" stroke-width="5.3"/>
	<path d="M10 127Q9 103 32 97Q28 64 58 69Q75 53 88 82Q56 74 61 95Q37 90 39 109Q18 103 10 127Z" fill="#b4e140" stroke="none"/>
	<path d="M84 125Q44 112 69 83Q55 37 110 43C118 -3 193 -5 200 44Q242 53 221 84Q229 110 182 127Z" fill="#60bd41" stroke="#325d48" stroke-width="5.3"/>
	<path d="M70 97Q56 78 79 78Q65 40 112 46Q132 -15 189 26Q146 14 149 42Q117 48 127 64Q99 59 107 81Q84 73 70 97Z" fill="#b1e645" stroke="none"/>
	<path d="M74 107Q112 113 113 85Q150 92 152 56Q185 73 198 47Q240 52 218 87Q230 116 180 127L99 127Z" fill="#31945e" stroke="none"/>
	<path d="M116 145L131 135L142 135L145 87L151 87L151 141L168 146Z" fill="#776946" stroke="#526941" stroke-width="3"/>
	<path d="M148 103L118 84M148 116L183 79" stroke="#466645" stroke-width="5"/>
	<path d="M176 136Q157 98 197 94Q197 69 227 75Q229 35 271 55Q312 57 294 96Q325 97 319 135Z" fill="#70c83f" stroke="#326244" stroke-width="5.3"/>
	<path d="M172 117Q178 96 200 95Q200 70 228 78Q232 50 259 54Q239 60 246 81Q226 86 230 103Q193 96 194 117Z" fill="#d4f055" stroke="none"/>
	<path d="M186 134Q238 128 242 105Q273 114 291 94Q321 99 318 134Z" fill="#378d51" stroke="none"/>
	<path d="M5 143L41 136L108 137L134 144ZM164 145L203 131L289 133L321 142Z" stroke="none" fill="#417855"/>
	<path d="M82 61L102 52M121 39Q139 14 156 16M208 93L221 88M44 84L52 79" stroke="#f2fa81" stroke-width="5"/>
	</g>
	""",1.25)
	v._svg("silo",104,186,"""
	<path d="M16 45Q14 5 54 7C91 6 96 35 91 48L89 179Q51 186 14 179Z" fill="#e1ae76" stroke="#583743" stroke-width="4.2"/>
	<path d="M39 48Q62 51 89 45L89 179L70 178L68 53L57 54L56 179L39 179Z" fill="#f3d9a1" stroke="none"/>
	<path d="M16 45L38 49L38 178L16 178Z" fill="#b27856" stroke="none"/>
	<path d="M7 43Q14 7 53 4Q91 5 98 43Q58 54 7 43Z" fill="#547587" stroke="#34405a" stroke-width="4.2"/>
	<path d="M49 6Q87 8 95 39L73 42Q70 14 49 6Z" fill="#a4bdc4" stroke="none"/>
	<path d="M18 84Q54 93 86 84M18 136Q54 145 86 136" stroke="#846953" stroke-width="5"/>
	<path d="M55 25V181M74 31V180M55 48L74 51M55 69L74 69M55 86L74 86M55 106L74 106M55 124L74 124M55 146L74 145M55 165L74 164" stroke="#566571" stroke-width="3"/>
	<path d="M3 178H98V184H3Z" fill="#996541" stroke="none"/>
	""",1.25)
	v._svg("hamlet",332,138,"""
	<g stroke="#618886" stroke-width="2">
	<path d="M9 115Q9 80 37 90Q60 57 89 85Q113 69 115 108H193Q219 54 237 84Q267 69 265 93Q314 70 322 118Z" fill="#599379"/>
	<path d="M116 127V72L138 35L208 83V128Z" fill="#ffe5ae"/>
	<path d="M133 77L155 50L216 60L239 86Z" fill="#dd7241"/>
	<path d="M111 105V56H153V105Z" fill="#fee2b2"/>
	<path d="M106 58L131 5L158 58Z" fill="#48778b"/>
	<path d="M125 86V74Q131 60 138 74V86Z" fill="#659398"/>
	<path d="M27 130V98L61 89L96 99V129ZM196 130V101L239 79L287 102V131ZM90 131V102L134 86L164 104V132Z" fill="#f5d399"/>
	<path d="M17 104L34 82L78 80L99 103ZM84 107L119 85L145 85L169 107ZM186 103L207 83L272 83L297 102Z" fill="#bb6652"/>
	<path d="M42 116H50M69 116H78M110 119H120M139 119H149M208 117H217M229 117H238M261 117H271" stroke="#53768a" stroke-width="9"/>
	<path d="M4 135Q20 114 43 128Q72 109 88 126L141 132Q165 103 179 131L239 134Q286 104 320 133Z" fill="#709e72"/>
	</g>
	""",1.0)
	v._svg("sheep",130,98,"""
	<path d="M33 59L31 84H41L46 58M76 58L79 84L87 83L87 59" stroke="#342e43" stroke-width="5" fill="#554460"/>
	<path d="M16 49C3 38 14 22 28 24Q35 4 54 15Q79 -2 89 20Q114 18 105 53Q111 71 87 70Q74 86 61 71Q38 81 31 65Q10 70 16 49Z" stroke="#503c48" stroke-width="5.6" fill="#fff9dc"/>
	<path d="M19 48Q40 56 48 45Q60 57 78 47L91 66Q85 63 80 69Q67 76 62 66Q41 81 32 61Q17 66 19 48Z" stroke="none" fill="#d7bb93"/>
	<path d="M92 25Q112 20 120 44Q127 63 103 63Q81 66 85 43Q66 39 75 29Q81 26 92 25Z" fill="#58425b" stroke="#382d43" stroke-width="5"/>
	<path d="M53 28Q66 13 77 25M27 37Q29 32 36 32" stroke="#ffffff" stroke-width="8"/>
	<ellipse cx="105" cy="38" rx="8" ry="9" fill="#fff7df" stroke="none"/>
	<circle cx="108" cy="39" r="4.3" fill="#2c253d" stroke="none"/>
	<path d="M103 56Q110 58 115 52" stroke="#fbb6a5" stroke-width="3"/>
	""",1.15)
	v._svg("isle",432,88,"""
	<path d="M3 83L69 63L121 57L146 36L173 36L213 15L237 6L298 40L323 44L349 67L411 75L429 83Z" fill="#699faa" stroke="#7ea7b0" stroke-width="2"/>
	<path d="M56 77L135 58L187 64L262 47L311 59L392 82H27Z" fill="#538697" stroke="none"/>
	<path d="M135 49L170 29L190 30L241 9L285 33L261 34L234 25L187 45L165 44L131 59Z" fill="#8cb39f" stroke="none"/>
	<path d="M17 83L395 82L424 83M84 87H163M224 87H342" stroke="#bbe2df" stroke-width="2"/>
	""",1.0)
	v._svg("wavelet",427,29,"""
	<path d="M2 14L74 10L119 12Q151 10 174 7Q198 2 225 6L304 12L380 9L424 14L307 17L246 16L161 22L83 15Z" fill="#83f9e6" fill-opacity=".72" stroke="none"/>
	<path d="M26 14L92 12M125 14C175 14 178 1 217 6L242 10M272 13L330 14M364 12H391" stroke="#faffde" stroke-width="2.1"/>
	<path d="M83 18H142M179 25L237 22L269 24M302 18L352 19" stroke="#1274a1" stroke-opacity=".63" stroke-width="3"/>
	""",1.1)
	v._svg("tussocks",339,63,"""
	<path d="M2 12Q85 13 146 5L200 11L276 6L337 14Q230 15 215 24L228 20L222 27L207 23L112 24L120 18Z" fill="#eff465" fill-opacity=".34" stroke="none"/>
	<path d="M4 28L48 25L74 26M99 35L177 32M247 43L319 38" stroke="#fff9ba" stroke-width="3" stroke-opacity=".54"/>
	<path d="M95 53L85 42L99 49L104 37L108 50L120 47L113 54ZM217 19L209 9L219 14L224 6L226 15L238 14L226 21Z" stroke="none" fill="#338445" fill-opacity=".8"/>
	<path d="M86 58H133M231 22L241 21" stroke="#407648" stroke-width="2"/>
	""",1.0)
	v._svg("pinecrest",381,66,"""
	<path d="M0 64L5 49L9 51L19 34L23 45L34 16L49 42L54 33L63 47L72 28L78 36L86 13L98 43L110 28L119 41L126 17L132 21L143 5L164 44L171 30L180 49L193 34L208 51L221 18L228 31L232 20L246 44L255 24L265 49L272 39L279 42L297 13L311 39L319 22L329 40L343 22L351 45L357 31L367 51L371 46L380 64Z" fill="#438976" stroke="none"/>
	<path d="M17 63L33 41L44 51L50 31L68 59L79 48L90 55L98 33L108 52L112 45L120 61L143 30L150 36L156 22L180 64L217 61L228 41L240 50L258 37L263 52L272 46L290 59L301 47L309 53L323 37L337 46L350 38L363 62Z" fill="#377569" stroke="none"/>
	""",1.0)

	v._svg("cottage",151,110,"""
	<path d="M9 49L45 16L98 31L141 43V100H9Z" fill="#eed8ac" stroke="#414050" stroke-width="4.05"/>
	<path d="M85 50L113 18L141 44V101H85Z" fill="#fff3cd" stroke="#414050" stroke-width="4.05"/>
	<path d="M23 27V7H35V32Z" fill="#c96546"/><path d="M20 6H38V12H20Z" fill="#cc8564"/>
	<path d="M2 50L32 16H114L84 51Z" fill="#308ea1" stroke="#37445a" stroke-width="4.05"/>
	<path d="M5 45L33 13H114L146 48" stroke="#ee6634" stroke-width="8"/>
	<path d="M14 37L89 38M24 25H100" stroke="#d2e0cd" stroke-width="2"/>
	<path d="M96 99V66H109V99ZM120 60H133V77H120ZM19 63H33V80H19ZM50 63H65V80H50Z" fill="#467584" stroke="#a67851" stroke-width="3"/>
	<path d="M6 97H86V103H6ZM84 97H144V103H84Z" fill="#97694c"/>
	<circle cx="113" cy="45" r="7" stroke="#414050" stroke-width="4.05" fill="#80b4c6"/>
	""")
	v._svg("summit",540,211,"""
	<path d="M3 210L71 136L86 137L147 59L177 83L222 43L238 46L280 4L322 43L369 108L410 75L471 150L487 145L537 211Z" fill="#91b5bd" stroke="#7ea7b0"/>
	<path d="M147 59L119 150L161 135L174 141L280 4L238 125L265 112L243 165L369 108L410 75L391 144L351 162L325 197L157 210L45 208Z" fill="#76a3b2" stroke="none"/>
	<path d="M101 117L147 59L177 83L222 43L238 46L280 4L321 43L350 84L308 59L315 89L286 69L264 81L276 41L226 101L216 80L187 106L146 86L126 112L127 97Z" fill="#e1f1ea" stroke="none"/>
	<path d="M242 48L280 4L239 78L229 64L209 72L221 46ZM373 109L410 75L443 116L411 99L394 118L398 101Z" fill="#c2dedc" stroke="none"/>
	<path d="M1 210L95 167L146 173L194 139L261 178L321 146L357 170L451 158L538 210Z" fill="#a8c9c7" stroke="none"/>
	""",1.0)
	# Te same świerki z różnych planów. Obrys najjaśniejszych gałęzi
	# łapie słońce od prawej. Trzy drzewa z przodu są jedną teksturą.
	var fir="""
	<path d="M29 149L44 144V92H57L56 143L69 148L48 150Z" fill="#613e34" stroke="#394a3e" stroke-width="3.5"/>
	<path d="M52 124L54 124V146L57 148L51 146Z" fill="#ecaa63" stroke="none"/>
	<path d="M50 4Q45 21 23 45L33 44Q28 61 13 75L24 74Q17 92 6 100L20 100Q14 118 3 126L24 125L21 130L42 128L48 135L57 129L78 132L75 124L97 127Q80 110 79 100L94 101Q75 79 74 71L86 74Q72 57 68 44L79 47Q55 18 50 4Z" fill="#288e61" stroke="#204c48" stroke-width="4"/>
	<g stroke="none">
	<path d="M48 18Q38 40 39 50L43 49L29 70L39 66L20 96L34 92L16 123L25 121L40 109L45 114L60 106L75 126L55 125L48 131L42 125L25 127L28 122L8 123Q20 106 23 97L12 97L28 71L18 72Q34 54 36 41L30 42Z" fill="#16715e"/>
	<path d="M51 12L74 43L63 40L80 70L69 65L86 96L73 93L91 123L70 115L59 96L68 99L55 72L65 78L52 47L60 50Z" fill="#6fc347"/>
	<path d="M51 14L62 30L55 27L57 42ZM64 52L71 64L62 59ZM70 76L79 90L68 85ZM76 103L86 118L74 114Z" fill="#b7ed57"/>
	</g>
	<path d="M32 44L42 39L48 44L58 41M24 74L40 68L46 74L58 69M20 100L34 93L43 98L54 93L64 97" stroke="#22614e" stroke-width="3"/>
	"""
	# Rozproszone światło redukuje kontrast lasu w głębi doliny.
	v._svg("fir",100,153,_mist(fir))
	var cluster='<g transform="translate(2 71) scale(1.13)">'+fir+'</g>'
	cluster+='<g transform="translate(194 37) scale(1.29 1.36)">'+fir+'</g>'
	cluster+='<g transform="translate(71 1) scale(1.64 1.58)">'+fir+'</g>'
	cluster+="""
	<path d="M17 244L23 237L35 240L37 230L49 238Q57 223 73 233L79 229Q96 233 112 243ZM171 244Q178 229 192 236Q190 224 207 227Q217 214 230 225Q242 219 250 235L262 238L273 230L270 236L285 230L296 242Z" fill="#336c47" stroke="#396243"/>
	<path d="M53 236Q61 224 71 234L67 239L63 234L57 240ZM201 230Q211 214 228 226Q241 219 247 232L234 230L229 235L222 226L211 235L211 228Z" fill="#9abc55" stroke="none"/>
	"""
	v._svg("pines",326,245,cluster,1.15)
	v._svg("pines_far",326,245,_mist(cluster),1.0)
	v._svg("hay",164,101,"""
	<g stroke="#975028" stroke-width="3.6">
	<path d="M99 35Q137 30 145 38Q166 55 156 85L145 96H82Z" fill="#f29526"/>
	<circle cx="95" cy="65" r="31" fill="#ffd14f"/>
	<path d="M109 73Q101 88 86 79Q69 61 85 51Q105 41 110 61Q107 76 94 72Q88 69 91 61" stroke="#bb813d"/>
	<path d="M41 8Q79 0 101 10Q132 38 114 76L95 95H42Z" fill="#ed8222"/>
	<path d="M56 8Q94 5 103 13L115 35L107 32L110 42L85 27Z" stroke="none" fill="#fcb944"/>
	<path d="M79 71L112 78L94 94L53 94Z" fill="#bb6532" stroke="none"/>
	<path d="M73 9L90 17L76 16M86 35L114 42M85 70L101 71" stroke="#f8c35d" stroke-width="4"/>
	<ellipse cx="46" cy="51" rx="43" ry="44" fill="#ffe85a"/>
	<path d="M50 86Q14 79 15 51Q19 15 52 16Q91 22 74 61Q60 82 35 70Q17 52 36 34Q53 23 62 45Q64 58 47 60L45 49"/>
	</g>
	<path d="M81 14Q96 29 96 54L93 78M113 79H129M32 13L29 6M66 81L69 91" stroke="#955631" stroke-width="3"/>
	<path d="M28 28L32 25M27 72L36 76M53 23L58 24M34 41L37 38M70 56L73 48" stroke="#fff897" stroke-width="4"/>
	<path d="M26 26L21 23M65 36L74 33M15 66L30 65M86 71L80 64" stroke="#fff1a7" stroke-width="4"/>
	""")
	v._svg("flowers",134,85,"""
	<g stroke="#31603e" stroke-width="3.45">
	<path d="M29 80L24 40M75 81L65 23M97 80L117 47"/>
	<path d="M69 62Q45 57 42 39Q65 44 69 62Q75 43 90 43Q87 62 69 62ZM102 70Q100 56 85 55Q86 68 102 70Q113 57 129 63Q115 74 102 70ZM29 68L8 54Q8 68 29 68L46 58Q43 69 29 68Z" fill="#7ea647" stroke-width="1.5"/>
	</g>
	<path d="M44 26L48 21L44 13L50 12L56 5L63 9L69 2L74 9L82 7L81 14L86 21L79 27L81 35L73 36L67 44L61 39L52 43L51 35L44 34Z" fill="#ffda3d" stroke="#98401e" stroke-width="3.45"/>
	<g fill="#ffba32" stroke="#94442d" stroke-width="3.45"><circle cx="23" cy="37" r="16"/><circle cx="115" cy="39" r="13"/></g>
	<g fill="#78442c" stroke="#ef7f29" stroke-width="4"><circle cx="23" cy="37" r="10"/><circle cx="64" cy="22" r="13"/><circle cx="115" cy="39" r="8"/></g>
	""")
	v._svg("stones",216,97,"""
	<path d="M1 89L18 62L69 56L87 77L55 96Z M64 94L57 49L72 26L114 15L162 46L165 89Z M152 93L166 65L192 63L214 76L208 95Z" fill="#b79973" stroke="#624e53" stroke-width="3.2"/>
	<path d="M74 26L114 15L161 46L102 52L57 49ZM4 88L18 62L67 57L42 76ZM154 90L166 65L193 63L184 76Z" fill="#ead2a0" stroke="none"/>
	<path d="M104 52L160 46L164 89L127 92ZM53 93L69 61L76 89L65 94ZM188 96L192 83L214 76L208 95Z" fill="#937562" stroke="none"/>
	<path d="M39 59L24 32L43 44L51 14L57 42L69 33L60 57Z" fill="#7d9d5a" stroke="#3f6a4b" stroke-width="3.2"/>
	""")
	v._svg("trawler",258,156,"""
	<path d="M28 117L10 97L101 102L247 82L218 129L173 145L52 144Z" fill="#e74635" stroke="#41374b" stroke-width="5"/>
	<path d="M32 117L204 108L235 98L243 89L100 105L20 102Z" fill="#fcf5cb" stroke="none"/>
	<path d="M22 96H59V51L129 48L145 94L95 100Z" fill="#efe9c7" stroke="#343e5c" stroke-width="5"/>
	<path d="M68 63H86V79H68ZM95 63H111V78H95ZM119 62H126L132 77H119Z M45 42H132V53L45 56Z" fill="#2d6c8c" stroke="#343e5c" stroke-width="5"/>
	<path d="M91 46L89 4L220 88M176 93L176 31L225 85M38 104V76L58 73" stroke="#373c5a" stroke-width="5"/>
	<path d="M88 7L61 12L88 18Z" fill="#d74e38" stroke="#9e5536"/>
	<circle cx="60" cy="113" r="12" stroke="#fff7db" stroke-width="5"/><circle cx="158" cy="110" r="12" stroke="#fff7db" stroke-width="5"/>
	<path d="M2 142L42 140L202 145L253 139M42 152H179" stroke="#edf9ef" stroke-width="5"/>
	""")
	v._svg("arch",650,220,"""
	<path d="M5 195L54 175L93 96L142 85L160 69L204 68L254 32L352 38L386 14L438 27L463 111L494 119L507 156L556 172L624 182L644 200L330 198L307 123L272 104L221 104L187 143L181 196Z" fill="#eed5af" stroke="#84766f" stroke-width="2.7"/>
	<path d="M108 194L126 109L152 88L132 173L158 132L163 91L215 81L226 107L194 140L178 193ZM244 83L283 80L301 94L334 84L319 105L350 161L396 159L373 143L385 101L395 124L395 54L436 30L463 112L495 119L503 157L559 174L588 193L331 197L309 122L268 106L225 104Z" fill="#b29d87" stroke="none"/>
	<path d="M94 93L144 84L161 63L205 65L254 26L351 34L384 9L439 24L412 50L359 55L326 48L292 54L245 49L204 82L151 91L121 102L88 110Z" fill="#97ad70" stroke="#6b8757"/>
	<path d="M57 168L95 158L103 122M242 69L284 56L319 66M360 60L363 93L356 98L353 119M373 153L414 173L495 165" stroke="#fff1d2" stroke-width="6"/>
	<path d="M24 201L183 198M304 199L645 202M361 214L459 210M95 211L164 209" stroke="#e8faf0" stroke-width="4"/>
	""",1.0)
	v._svg("chalk",650,220,"""
	<path d="M5 203L46 176L119 166L125 129L186 99L199 61L257 44L277 24L403 8L462 39L471 98L512 108L532 145L581 148L605 172L643 204Z" fill="#f3d9ac" stroke="#ab9077" stroke-width="2.6"/>
	<path d="M61 203L128 175L161 170L177 122L190 133L194 101L236 57L253 59L234 84L226 136L192 156L217 179L237 141L298 135L312 158L286 203Z M309 132L359 27L404 19L425 66L396 55L401 110L458 113L453 171L385 194L364 118L342 91L336 132Z" fill="#c6a889" stroke="none"/>
	<path d="M376 17L459 42L471 99L511 109L537 158L493 159L511 173L605 179L638 202L403 202L423 144L392 121L404 94Z" fill="#a18b7c" stroke="none"/>
	<path d="M189 94L198 53L250 39L275 21L360 12L408 3L465 35L465 61L411 42L384 41L354 48L328 38L235 64Z" fill="#94ac64" stroke="#709058"/>
	<path d="M158 130L211 103L303 97L343 85M209 120L265 116M263 169L312 141L401 146M452 117L504 131M51 185L93 183L143 166" stroke="#fbe8c7" stroke-width="6"/>
	""",1.0)
	v._svg("mesa",520,220,"""
	<path d="M3 212L30 192L94 185L139 140L157 99L184 85L193 25L234 12L312 8L338 23L345 101L372 111L390 179L464 187L518 215Z" fill="#d88854" stroke="#b8774b" stroke-width="2.5"/>
	<path d="M14 210L127 188L161 120L211 98L209 34L258 31L246 119L274 137L218 143L150 207Z" fill="#f1b269" stroke="none"/>
	<path d="M310 10L338 25L346 103L373 113L396 180L462 187L515 214L327 210L322 150L293 119L312 104L318 48L276 43Z M264 93L269 42L287 48L272 117Z" fill="#b66848" stroke="none"/>
	<path d="M187 17L267 3L323 4L349 24L323 28L309 19L195 33L184 28Z" fill="#f1af64" stroke="#c58454"/>
	<path d="M208 68L258 64M142 155L198 152L265 148M303 96L336 100M101 188L235 180M344 121L362 132" stroke="#f0be80" stroke-width="6"/>
	""",1.0)
	v._svg("pyramid",422,238,"""
	<path d="M2 223L218 4L417 218L239 235Z" fill="#f2bc62" stroke="#b57f48" stroke-width="2.5"/>
	<path d="M218 4L417 218L240 235Z" fill="#bb7845" stroke="none"/>
	<path d="M182 40L218 4L260 48L218 39Z" fill="#ffe4a0" stroke="none"/>
	<path d="M172 61L205 62M150 81H185M103 130H130M126 154L196 155M40 204L128 206M118 187L150 188L151 205M167 113H227M101 166L140 167M250 104L279 103M263 143L345 142M294 181L330 177M304 180L305 193M255 207L357 204" stroke="#b68046" stroke-opacity=".62" stroke-width="3"/>
	<path d="M147 229V208L175 207L177 231Z" fill="#aa683f" stroke="#d39851"/>
	<path d="M3 226L35 208L116 215L209 219L269 208L326 212L384 207L420 220L269 235Z" fill="#fed784" stroke="none"/>
	""",1.0)
	v._svg("palace",404,217,"""
	<g stroke="#ac7d58" stroke-width="2">
	<path d="M5 212L8 138H53V72L46 65L80 66L75 76V137H112V98H286V143H331V67L323 60H360L353 66V161H396L401 212Z" fill="#ffe2a8"/>
	<path d="M113 98L115 206L151 211L149 98ZM257 98V203L296 211V98ZM55 76H65V137H55ZM336 69H344V143H335Z" fill="#d6986d" stroke="none"/>
	<path d="M131 98C104 58 154 57 193 17C224 53 273 44 257 98ZM45 64Q34 46 63 29Q91 47 82 64ZM323 59Q302 43 341 17Q374 42 362 59Z" fill="#509698" stroke="#366c77"/>
	<path d="M192 20Q155 54 164 93H132Q117 66 137 55Z M339 22Q328 40 333 55H323Q311 43 339 22Z" fill="#96cec0" stroke="none"/>
	<path d="M17 212V176Q30 155 43 176V212ZM155 211V148Q199 92 238 147V210ZM353 209V174Q365 149 382 174V211ZM107 204V162Q123 140 138 162V212ZM257 211V161Q271 137 285 161V211Z" fill="#a97154"/>
	<path d="M172 210V154Q198 121 223 154V210Z" fill="#5f6b6b"/>
	<path d="M103 98H295M6 140H105M296 144H354" stroke="#ed9d59" stroke-width="8"/>
	<path d="M193 25V5M63 40V18M341 22V4" stroke="#955e44" stroke-width="3"/>
	</g>
	""",1.15)
	v._svg("spring",1220,74,"""
	<path d="M3 39Q122 22 230 22T466 11Q654 3 768 16T1024 22Q1157 26 1216 46Q952 32 828 54T401 57Q248 51 3 39Z" fill="#58bfc2" stroke="#408e94" stroke-width="2"/>
	<path d="M55 39L498 24L969 27L1106 33M319 46L354 45M629 48L722 42M832 36L923 35M386 38L518 37" stroke="#bcf5dc" stroke-width="3"/>
	<path d="M299 31Q403 15 463 22Q366 25 299 31ZM875 39L786 46L715 46Z" fill="#48a5af" stroke="none"/>
	""",1.0)
	v._svg("station",350,189,"""
	<path d="M64 181L74 104H281L288 181M158 101L158 39L194 100L158 76L178 62" stroke="#68859b" stroke-width="6"/>
	<path d="M80 9Q73 73 153 53L80 9Z" fill="#d7eff3" stroke="#577e9c" stroke-width="3"/>
	<path d="M119 28L143 5M119 55L112 90M252 79V8L264 17" stroke="#6f8593" stroke-width="4"/>
	<path d="M254 11L301 19L254 37Z" fill="#f08a56" stroke="none"/>
	<path d="M48 154V88L69 63H244L307 89V153Z" fill="#d95946" stroke="#5d6879" stroke-width="3"/>
	<path d="M248 70L308 92V153H251ZM74 153V98H113V154Z" fill="#984e49" stroke="none"/>
	<path d="M40 90H248L308 92L250 61H67Z" fill="#ecf8ff" stroke="#5e889d"/>
	<path d="M134 106H158V129H134ZM167 106H190V129H167ZM198 106H222V129H198Z" fill="#fdf2a5" stroke="#e9b875"/>
	<path d="M4 175L134 168L236 166L345 178L94 186Z" fill="#6294b8" stroke="none" opacity=".5"/>
	""",1.0)


static func _mist(svg:String) -> String:
	# Zamiana palety tylko podczas przygotowania ilustracji.
	var fog=svg.replace("#288e61","#58927a").replace("#204c48","#477d73")
	fog=fog.replace("#16715e","#457e72").replace("#22614e","#4b8476")
	fog=fog.replace("#6fc347","#83b56c").replace("#b7ed57","#b8d97f")
	return fog.replace("#613e34","#605e53").replace("#394a3e","#406053")

# Niskie sylwetki wyznaczają głębię drugiego aktu. Animowane części
# i ich cienie są rysowane osobno, w tym samym punkcie trasy.
static func _southern_shore(v):
	v._svg("parasols",200,146,"""
	<path d="M56 133L86 13" stroke="#674938" stroke-width="9"/>
	<path d="M57 131L87 13" stroke="#ffcc75" stroke-width="4"/>
	<g transform="rotate(14 81 19)" stroke="#793b38" stroke-width="3">
	<path d="M8 62Q20 22 77 17Q80 5 85 17Q143 22 155 62Q140 81 127 64Q113 80 96 65Q81 80 66 65Q50 81 35 64Q20 81 8 62Z" fill="#ed5442"/>
	<path d="M35 64Q43 27 81 17Q66 32 66 65Q50 81 35 64M96 65Q95 32 81 17Q117 30 127 64Q113 80 96 65" fill="#fff4c2"/>
	<path d="M8 62Q81 52 155 62" fill="none"/>
	<path d="M24 43Q40 26 61 24" stroke="#ffab61" stroke-width="5"/>
	</g>
	<path d="M91 141L146 115L163 90L179 94L163 126L104 143Z" fill="#49bcb4" stroke="#27516c" stroke-width="3"/>
	<path d="M111 140L159 121L176 92M113 119L149 140" stroke="#845232" stroke-width="5"/>
	<path d="M116 126L160 123" stroke="#fff4d8" stroke-width="4"/>
	<circle cx="23" cy="125" r="16" fill="#fff6d8" stroke="#7e624e" stroke-width="3"/>
	<path d="M20 110Q18 121 8 125Q16 125 24 141Q26 126 38 123Q24 122 20 110Z" fill="#ed6954" stroke="none"/>
	""")
	v._svg("channel_buoy",68,106,"""
	<g stroke="#203e58" stroke-width="3.5">
	<path d="M21 71L29 21L39 21L47 71Z" fill="#ff6849"/>
	<path d="M24 52L26 36H42L44 52Z" fill="#fff5c9" stroke="none"/>
	<path d="M6 82L16 65H52L62 82L56 97H12Z" fill="#e7442d"/>
	<path d="M6 82H62L56 97H12Z" fill="#a43632"/>
	<path d="M13 78L19 69H29L26 78Z" fill="#ffb356" stroke="none"/>
	<path d="M25 21L27 8Q34 2 41 8L43 21Z" fill="#ffe775"/>
	<path d="M21 22H47" stroke-width="6"/>
	</g>
	<path d="M3 97Q17 94 32 98T65 96" stroke="#c1fbff" stroke-width="5"/>
	""",2.0)
	v._svg("snow_ledge",248,78,"""
	<path d="M3 44L35 25L91 23L131 6L210 12L243 31L231 57L153 71L91 60L45 64L12 56Z" fill="#6ba6c8" stroke="#42769e" stroke-width="3"/>
	<path d="M4 43L35 25L91 23L131 6L210 12L243 31L150 45L90 39L59 48Z" fill="#f3fdff" stroke="#619dc8" stroke-width="3"/>
	<path d="M35 47L59 49L91 40L93 59L45 62L59 59L58 53ZM113 44L137 47L151 64ZM161 46L188 41L185 55L180 49L160 59ZM201 40L239 34L222 43L209 55Z" fill="#9cdcf0" stroke="none"/>
	<path d="M58 32L110 27L127 18L147 13L114 31ZM133 41L163 31L205 32L166 34L151 43Z" fill="#c0ddf4" stroke="none"/>
	<path d="M28 52L42 57M98 46V53M210 50L222 47" stroke="#5189af" stroke-width="3"/>
	""")
	v._svg("snow_drift",292,60,"""
	<path d="M4 48Q26 42 57 42L88 29L106 30L148 10L160 11L203 32L224 32L250 43L288 48L180 53L121 49L63 55Z" fill="#d5ecf9" stroke="none"/>
	<path d="M14 48L57 42L88 29L105 30L148 10L160 11L203 32L224 32L249 44L180 37L161 27L140 33L156 17L111 40L91 33L82 39L99 41Z" fill="#fff" stroke="none"/>
	<path d="M160 12L192 37L154 40L173 34ZM126 48L178 47L229 52L198 55Z" fill="#90bee0" stroke="none"/>
	""")

# Motywy krain przygotowujemy razem z pozostałymi ilustracjami.
# Światło pada z góry po prawej, a cień w zagłębieniach wpada w granat.
static func _vistas(v):
	v._svg("icefall",540,225,"""
	<defs>
	<linearGradient id="mantle" x1="0%" y1="0%" x2="0%" y2="100%">
	<stop offset="0" stop-color="#424886"/><stop offset=".54" stop-color="#516ca6"/>
	<stop offset="1" stop-color="#7cb4ca"/></linearGradient>
	<linearGradient id="glaze" x1="12%" y1="100%" x2="90%" y2="0%">
	<stop offset="0" stop-color="#659cce"/><stop offset=".58" stop-color="#9de9ed"/>
	<stop offset="1" stop-color="#fff5e3"/></linearGradient>
	</defs>
	<g stroke="none">
	<path d="M1 222L56 163L82 155L104 91L124 74L136 44L162 71L174 104L199 79L212 82L242 31L266 32L297 4L318 53L337 55L360 106L382 94L398 65L433 106L448 153L475 150L539 222Z" fill="url(#mantle)"/>
	<path d="M51 177L83 156L135 47L118 113L135 103L104 157L133 142L93 196ZM157 158L200 79L211 85L197 124L204 125ZM211 188L240 114L248 138L294 11L276 130L251 157L252 174ZM327 159L337 71L347 116L364 114L374 154ZM381 147L396 74L413 121L402 114L417 153Z" fill="#454f8e"/>
	<path d="M39 184L82 155L104 91L124 74L136 44L162 71L174 104L199 79L212 82L242 31L266 32L297 4L318 53L337 55L360 106L382 94L398 65L432 106L443 140L416 105L411 116L398 88L379 123L378 110L335 158L317 172L331 117L323 124L335 87L318 98L298 46L280 79L280 53L258 95L246 86L225 120L222 106L197 153L192 127L169 145L149 105L140 107L135 75L113 125L113 109L89 162Z" fill="url(#glaze)"/>
	<path d="M136 44L162 71L174 104L194 84L188 100L169 121L154 81L148 93ZM242 31L266 32L297 4L318 53L337 55L360 106L344 96L351 127L325 67L317 76L296 26L262 58L267 39L252 45ZM398 65L433 106L424 104L433 124L405 91Z" fill="#fff3dc"/>
	<path d="M179 179L231 117L232 128L261 104L237 146L247 141L217 179ZM292 76L306 95L313 124L305 119L317 148L295 132L284 96L298 105ZM322 87L323 101L308 92L294 42Z" fill="#a0d4e5"/>
	<path d="M85 210Q160 184 187 154L199 161L226 149L241 156L257 149L299 162L318 152L347 161L365 139L375 144L391 125L432 166L478 154L519 203L537 223H6Z" fill="#77a6c8"/>
	<path d="M180 223Q204 212 215 174L224 179L231 157L252 159L266 151L287 161L291 154L329 164L326 174L349 170Q353 199 412 224Z" fill="url(#glaze)"/>
	<path d="M120 189L212 161L229 151L248 155L264 147L292 154L313 150L347 161L380 151L342 174L321 170L290 164L283 175L260 160L247 163L234 174L226 169L216 182Z" fill="#e1fbff"/>
	<path d="M205 220L226 173L217 214ZM248 173L258 170L253 205ZM280 188L294 161L315 194L294 180ZM319 173L354 219L328 200ZM371 161L403 146L413 157Z" fill="#557eb3"/>
	<path d="M15 210L122 192L134 197L198 186L173 200L225 203L266 196L375 207L410 186L437 190L473 164L491 185L532 222H3Z" fill="#85b5d3"/>
	<path d="M60 155L131 152L220 159L157 159ZM309 130L396 125L465 129L438 135L454 136L371 131ZM335 193L407 188L491 192L418 198Z" fill="#e7f7ff" opacity=".57"/>
	</g>""",1.35)
	# Bezszwowe grupy ze wspólnym cieniem, rysowane jak jeden obiekt.
	var bloom="""
	<path d="M0 -22L7 -14L13 -18L14 -10L21 -8L17 -2L23 4L14 8L15 16L7 15L2 22L-4 16L-13 18L-12 10L-21 8L-16 1L-22 -5L-14 -9L-14 -17L-6 -14Z" fill="#ffb222" stroke="#996025" stroke-width="2.6"/>
	<path d="M-19 -5L-11 -7L-12 -14L-5 -11L0 -19L6 -11L11 -14L13 -8L18 -7L14 -2L19 3L12 5Q8 -8 -9 -3L-14 1Z" fill="#ffe555" stroke="none"/>
	<circle cx="0" cy="0" r="10" fill="#603d40" stroke="#a75423"/>
	<path d="M-6 0Q-2 -10 6 -4" stroke="#d79639" stroke-width="3"/>"""
	v._svg("sunflowers",147,113,"""
	<ellipse cx="70" cy="102" rx="68" ry="7" stroke="none" fill="#366942" opacity=".37"/>
	<path d="M52 101Q52 41 35 40M71 99Q78 52 72 24M103 101Q94 76 114 54" stroke="#256348" stroke-width="6"/>
	<path d="M39 100Q12 103 7 73Q27 72 42 94Q35 76 35 64Q49 68 55 84L60 99Q50 96 53 73Q71 77 69 93Q73 67 95 70Q96 84 80 95Q93 83 105 93Q108 71 139 78Q132 100 117 101L90 106L43 106Z" fill="#63ae38" stroke="#30683f" stroke-width="3"/>
	<path d="M23 95Q12 91 7 73Q28 75 38 90Q17 77 23 95M46 81L36 65Q49 68 52 81ZM76 91Q78 72 94 72ZM109 93Q122 73 138 79L128 87Z" fill="#c7dd34" stroke="none"/>
	<g transform="translate(36 41) rotate(-17) scale(.84)">"""+bloom+"""</g>
	<g transform="translate(72 25) rotate(13)">"""+bloom+"""</g>
	<g transform="translate(115 54) rotate(8) scale(.71)">"""+bloom+"""</g>""")
	v._svg("whitecap",408,49,"""
	<g stroke="none">
	<path d="M4 35L143 26Q190 23 210 11Q240 -4 257 12Q272 33 314 28L404 36L315 39L192 37L140 43Z" fill="#55ebe0"/>
	<path d="M29 36L134 36Q188 38 235 12Q227 26 176 36L234 34L178 41L105 42ZM237 43L274 36L343 42L283 45Z" fill="#197da5"/>
	<path d="M53 29Q176 26 199 12Q244 -8 258 11L238 9L256 15Q244 30 242 16L220 15Q186 25 172 26L131 25ZM237 34L270 29L294 31ZM312 25L351 23L330 28ZM43 43H116L73 46Z" fill="#fffdf3"/>
	<circle cx="267" cy="8" r="3" fill="#fff"/><circle cx="278" cy="16" r="2" fill="#fff"/>
	</g>""",1.1)
	# Mała kolonia na ruchomej względem kamery krze. Jest częścią krajobrazu.
	var bird="""
	<path d="M-8 -3Q-19 0 -21 -16Q-24 -29 -16 -37Q-15 -57 -2 -57Q12 -57 13 -40Q24 -7 10 -2Z" fill="#243858" stroke="#253956" stroke-width="3"/>
	<path d="M-7 -26Q-1 -44 4 -40Q14 -37 14 -14Q11 -3 4 -3Q-12 -5 -7 -26" stroke="none" fill="#e1faff"/>
	<path d="M-6 -45Q1 -53 9 -49L8 -44Q0 -46 -3 -42Z" fill="#ffbd39" stroke="none"/>
	<path d="M12 -43L25 -39L12 -37ZM-7 -5L3 -5L8 0L-10 0ZM6 -6L16 -6L21 -1L8 -1Z" fill="#ff9a3e" stroke="#664149"/>
	<circle cx="6" cy="-46" r="2.4" fill="#172944" stroke="none"/>"""
	v._svg("rookery",177,90,"""
	<ellipse cx="86" cy="82" rx="83" ry="6" fill="#698ebf" stroke="none" opacity=".51"/>
	<g transform="translate(32 80) scale(1.19)">"""+bird+"""</g>
	<g transform="translate(82 82) scale(.76)">"""+bird+"""</g>
	<g transform="translate(144 80) scale(-1.3 1.3)">"""+bird+"""</g>""")
