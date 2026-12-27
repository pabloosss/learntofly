extends RefCounted

## Sześciu przeciwników z trasy Aktu II, od plaży po lodowiec.
## Plansza 260 × 320, światło z lewej góry, twarz zwrócona do kurczaka.
const KRAB = 10
const REKIN = 11
const ROZDYM = 12
const PINGWIN = 13
const YETI = 14
const MROZ = 15

static func draw(id:int) -> String:
	var body: String
	match id:
		KRAB: body = _crab()
		REKIN: body = _shark()
		ROZDYM: body = _puffer()
		PINGWIN: body = _penguins()
		YETI: body = _yeti()
		MROZ: body = _frost()
		_: return ""
	return '<g stroke="#382731" stroke-width="6" stroke-linecap="round" stroke-linejoin="round" fill="none">'+body+'</g>'

static func _crab() -> String:
	return """
	<!-- Odnóża -->
	<path d="M190 236L228 244L243 282L252 309L230 306L212 268L180 260Z" fill="#8f2c37"/>
	<path d="M170 252L200 266L211 310L189 309L178 284L156 270Z" fill="#a93439"/>
	<path d="M74 236L38 246L20 284L9 309L33 307L52 268L84 260Z" fill="#a93439"/>
	<path d="M92 252L62 268L50 311L73 310L84 284L106 270Z" fill="#c43f3c"/>
	<path d="M42 251L68 243M68 271L88 260" stroke="#ef7550" stroke-width="5"/>
	<!-- Lizak celnika w podniesionych szczypcach -->
	<path d="M43 62L52 60L60 146L49 147Z" fill="#b5713d" stroke-width="5"/>
	<circle cx="46" cy="42" r="33" fill="#fff1cd"/>
	<circle cx="46" cy="42" r="23" fill="#d23a35" stroke="none"/>
	<path d="M27 32Q37 19 54 22L44 28L31 41Z" fill="#f46b4b" stroke="none"/>
	<path d="M31 38L62 36L62 47L31 49Z" fill="#fff1cd" stroke="none"/>
	<path d="M80 206L44 196L30 160L52 146L64 172L92 182Z" fill="#b93a3b"/>
	<path d="M24 166Q4 134 16 104L32 82L36 112L50 122L64 112L70 84Q92 108 82 142Q70 172 46 174Z" fill="#dc4b3c"/>
	<path d="M20 128Q18 110 28 98L32 116L48 130L34 140L30 158Z" fill="#f9845a" stroke="none"/>
	<path d="M74 104Q82 124 72 144Q62 164 44 166Q64 146 62 128Z" fill="#a93439" stroke="none"/>
	<path d="M36 112L50 122L64 112" stroke-width="5"/>
	<!-- Prawe szczypce oparte na boku -->
	<path d="M184 190L222 168L240 190L226 222L196 218Z" fill="#a93439"/>
	<path d="M208 150Q214 126 236 118L234 142L246 146L252 128Q260 160 246 186Q232 206 212 200Q196 184 208 150Z" fill="#c9423b"/>
	<path d="M214 156Q218 138 230 130L228 148L236 156L222 172Z" fill="#f27a53" stroke="none"/>
	<!-- Słupki oczu i pancerz -->
	<path d="M94 158L90 116L112 114L116 156ZM148 156L148 114L170 116L170 158Z" fill="#c9423b" stroke-width="5"/>
	<path d="M48 214Q46 162 92 146L174 144Q218 158 217 210Q215 250 178 268L92 270Q50 254 48 214Z" fill="#dc4b3c"/>
	<path d="M56 206Q58 168 96 154L160 152L132 166L98 170L78 190L68 214Z" fill="#f9845a" stroke="none"/>
	<path d="M184 154Q212 170 211 210Q208 246 176 262L120 264Q176 244 190 210Q196 180 184 154Z" fill="#a93439" stroke="none"/>
	<!-- Granatowa kurtka i pas -->
	<path d="M49 218Q84 236 132 235Q184 234 217 212Q215 250 178 268L92 270Q54 256 49 218Z" fill="#29405a"/>
	<path d="M58 228Q88 242 126 242L122 262L94 263Q66 250 58 228Z" fill="#456680" stroke="none"/>
	<path d="M132 236L131 268" stroke-width="4"/>
	<path d="M50 220Q88 238 132 236Q184 234 216 214" stroke="#e8b758" stroke-width="5"/>
	<circle cx="119" cy="251" r="5" fill="#efbb65" stroke-width="3"/><circle cx="145" cy="251" r="5" fill="#efbb65" stroke-width="3"/>
	<path d="M170 240L194 233L196 249L173 256Z" fill="#c98543" stroke-width="4"/>
	<!-- Mina służbisty -->
	<path d="M86 213Q104 189 130 196Q146 200 152 210" stroke-width="5.5"/>
	<path d="M100 200L106 212L113 196Z" fill="#fff1cd" stroke-width="3.5"/>
	<path d="M76 186L86 182M164 178L174 182M184 192L192 188M178 202L184 204" stroke="#7f2734" stroke-width="4.5"/>
	<circle cx="100" cy="114" r="20" fill="#fff6dd" stroke-width="5"/>
	<circle cx="157" cy="114" r="20" fill="#fff6dd" stroke-width="5"/>
	<path d="M82 107L119 116Q116 92 100 93Q84 95 82 107ZM138 117L176 106Q170 92 157 93Q140 96 138 117Z" fill="#dc4b3c" stroke-width="4.5"/>
	<circle cx="93" cy="118" r="6.5" fill="#382731" stroke="none"/><circle cx="149" cy="119" r="6.5" fill="#382731" stroke="none"/>
	<circle cx="91" cy="116" r="2" fill="#fff" stroke="none"/><circle cx="147" cy="117" r="2" fill="#fff" stroke="none"/>
	<g transform="translate(-3 13)">
	<!-- Czapka z daszkiem -->
	<path d="M88 64L78 38L108 16L150 10L196 26L204 44L182 72Z" fill="#29405a"/>
	<path d="M86 40L111 22L150 16L176 22L132 28L104 40L94 58Z" fill="#4a687d" stroke="none"/>
	<path d="M84 62Q132 44 186 62L184 88Q132 74 86 90Z" fill="#253043" stroke-width="5"/>
	<path d="M87 74Q134 58 182 74" stroke="#e8b758" stroke-width="5.5"/>
	<path d="M136 82L94 94L64 98L70 86Q98 70 136 74Z" fill="#40313a" stroke-width="5"/>
	<path d="M78 90L102 81L122 79L100 88Z" fill="#70616a" stroke="none"/>
	<path d="M112 34L128 26L144 32L142 50L127 60L114 51Z" fill="#e2aa52" stroke-width="4"/>
	<path d="M121 38L135 48M135 37L121 49" stroke-width="3.5"/>
	</g>
	"""

static func _shark() -> String:
	return """
	<!-- Płetwa grzbietowa i ogon w tle -->
	<path d="M168 60Q186 22 236 10Q222 50 238 98L200 118Z" fill="#3f6480"/>
	<path d="M182 58Q198 32 222 22Q212 50 214 74L198 86Z" fill="#5c8aa3" stroke="none"/>
	<!-- Tułów w garniturze -->
	<path d="M74 176L200 140Q240 160 246 226L250 296L30 296L36 236Q42 196 74 176Z" fill="#34385f"/>
	<path d="M48 232Q54 200 80 186L96 232L90 290L42 290Z" fill="#515788" stroke="none"/>
	<path d="M198 146Q232 164 238 226L242 290L194 290Q214 216 198 146Z" fill="#24264a" stroke="none"/>
	<path d="M66 214L62 288M176 236L178 288M204 200L212 288" stroke="#7f86b3" stroke-width="2.6"/>
	<!-- Koszula, krawat i klapy -->
	<path d="M84 176L168 158L142 276L112 284Z" fill="#fff6dd" stroke-width="5"/>
	<path d="M118 178L144 172L148 192L134 200L120 196Z" fill="#c8393a" stroke-width="4.5"/>
	<path d="M123 198L143 194L156 252L138 282L118 262Z" fill="#dc4b3c" stroke-width="4.5"/>
	<path d="M126 214L146 206M124 234L151 224M122 254L154 242" stroke="#ffb565" stroke-width="5"/>
	<path d="M84 174L74 204L92 210L86 226L116 288L108 218Z" fill="#454b7a" stroke-width="5"/>
	<path d="M168 156L190 186L172 198L184 212L140 290L150 216Z" fill="#2b2e55" stroke-width="5"/>
	<path d="M192 220L214 212L218 228L196 236Z" fill="#e8b758" stroke-width="4"/>
	<!-- Głowa z profilu i dolna szczęka -->
	<path d="M62 142Q92 178 142 176Q184 172 200 140L186 104L92 118Z" fill="#dbe4dc"/>
	<path d="M108 170Q168 172 192 134L186 112Q168 150 108 170Z" fill="#a3b8bd" stroke="none"/>
	<path d="M56 116L150 108L148 128Q108 148 66 140Z" fill="#7b2940" stroke-width="5"/>
	<path d="M70 140L76 126L86 142L93 127L103 141L110 125L120 137L126 122L136 131L140 118" fill="#fff6dd" stroke-width="3.6"/>
	<path d="M8 98Q32 60 88 42Q150 24 188 54Q218 84 208 144Q198 168 180 172Q176 132 152 112L112 114L54 122Q16 118 8 98Z" fill="#5b87a2"/>
	<path d="M18 94Q46 64 96 50Q140 38 168 52Q126 56 102 74L62 88L34 100Z" fill="#8cb7c5" stroke="none"/>
	<path d="M186 60Q210 88 202 140Q196 158 184 162Q186 128 164 104Q188 96 186 60Z" fill="#3f6480" stroke="none"/>
	<path d="M12 103Q34 111 60 110L148 102L152 112L112 116L54 122Q22 118 12 103Z" fill="#dbe4dc" stroke="none"/>
	<path d="M58 121L66 136L75 119L85 135L93 117L104 132L112 115L122 129L130 113L139 124L146 112" fill="#fff6dd" stroke-width="3.6"/>
	<path d="M54 122L112 114L152 112" stroke-width="5"/>
	<path d="M164 112Q172 124 172 140M178 106Q187 120 186 138M191 102Q199 114 198 130" stroke-width="4.5"/>
	<path d="M30 88L38 85M44 100L50 98" stroke-width="4.5"/>
	<!-- Złoty monokl i brew -->
	<path d="M128 90Q146 126 158 154L170 196" stroke="#e8b758" stroke-width="3.2"/>
	<circle cx="112" cy="82" r="19" fill="#fff6dd" stroke="#382731" stroke-width="10"/>
	<circle cx="112" cy="82" r="18" stroke="#efbb65" stroke-width="4.6"/>
	<circle cx="105" cy="85" r="7" fill="#382731" stroke="none"/><circle cx="102" cy="82" r="2.3" fill="#fff" stroke="none"/>
	<path d="M84 72Q106 54 136 74L130 82Q112 72 90 82Z" fill="#3f6480" stroke-width="4.5"/>
	<!-- Płetwa z mankietem i złotą spinką -->
	<path d="M66 196Q44 200 34 222L52 252L84 234Q88 208 66 196Z" fill="#454b7a"/>
	<path d="M62 204Q48 210 42 222L52 238Q58 216 72 208Z" fill="#646b9c" stroke="none"/>
	<path d="M34 216L26 230L46 260L58 250Z" fill="#fff6dd" stroke-width="5"/>
	<circle cx="42" cy="238" r="5" fill="#efbb65" stroke-width="3.5"/>
	<path d="M28 228L6 236Q10 262 30 270Q44 272 48 258Z" fill="#5b87a2"/>
	<path d="M24 236L13 241Q17 256 28 262Q22 248 24 236Z" fill="#8cb7c5" stroke="none"/>
	<!-- Fala -->
	<path d="M10 308L6 278Q26 280 40 294L46 280Q66 284 80 296L108 286L126 298L156 282L170 296L200 280L212 294L250 276L252 308L200 314L70 314Z" fill="#66bfc3"/>
	<path d="M13 285Q28 288 40 302L48 288Q62 292 72 303L48 306L20 303ZM116 302L154 289L166 302L198 288L208 301L244 284L232 298L196 308L140 308Z" fill="#e1fff2" stroke="none"/>
	"""

static func _puffer() -> String:
	return """
	<!-- Płetwa ogonowa -->
	<path d="M206 172L248 132Q256 150 244 170Q258 184 254 206L212 206Z" fill="#c9672d"/>
	<path d="M218 176L242 150M220 188L246 190" stroke="#7d3b2a" stroke-width="4"/>
	<!-- Kolce wokół nadętego brzucha -->
	<path d="M44 128L14 104L52 104L42 72L76 88L80 56L104 76L128 50L148 74L180 58L182 88L216 78L206 110L240 118L214 142L238 166L212 178L224 206L194 206L62 214L32 226L44 198L10 196L36 172L6 152Z" fill="#fff1cd"/>
	<path d="M34 114L52 122L46 130ZM54 86L74 96L66 104ZM90 68L104 82L94 86ZM20 156L40 160L38 170Z" fill="#fff" stroke="none"/>
	<!-- Ciało -->
	<path d="M34 164Q36 96 96 78Q150 64 192 98Q228 132 216 188Q204 252 130 258Q54 256 38 204Q33 184 34 164Z" fill="#efa43a"/>
	<path d="M42 160Q46 104 98 86Q138 76 168 90Q120 94 92 118Q66 138 58 172Z" fill="#ffd063" stroke="none"/>
	<path d="M190 104Q220 136 210 186Q198 240 140 250Q188 214 192 170Q196 134 190 104Z" fill="#c9672d" stroke="none"/>
	<path d="M36 178Q62 196 106 190Q160 184 214 192Q200 252 130 258Q56 254 38 204Z" fill="#fff1cd" stroke-width="4.5"/>
	<path d="M150 194Q182 190 208 196Q196 244 140 252Q168 230 150 194Z" fill="#e6c48f" stroke="none"/>
	<path d="M128 100L138 92L148 102L139 110ZM168 122L180 114L188 128L178 134ZM152 136L160 130L167 139L159 145ZM104 104L111 98L117 105L110 111ZM182 156L191 150L197 161L188 166Z" fill="#a9512b" stroke="none"/>
	<path d="M70 226L78 216L83 230M112 232L120 220L126 234M158 226L166 214L172 226" fill="#fff" stroke-width="4"/>
	<!-- Wydęte policzki, gwizdek i spojrzenie -->
	<path d="M108 176Q104 154 122 150Q142 150 144 170Q142 190 122 190Q112 188 108 176Z" fill="#f58253" stroke-width="4.5"/>
	<path d="M114 168Q116 158 126 157" stroke="#ffc08a" stroke-width="4.5"/>
	<path d="M38 172Q38 158 50 157Q60 160 60 172Q56 182 46 182Z" fill="#f58253" stroke-width="4.5"/>
	<path d="M62 164Q62 154 78 154Q98 154 100 166Q100 178 82 180Q64 178 62 164Z" fill="#d85a45" stroke-width="5"/>
	<path d="M20 160L70 158L74 172L48 176Q46 190 32 190Q18 188 16 176Z" fill="#e8b758" stroke-width="5"/>
	<path d="M24 166L58 164" stroke="#fff1a8" stroke-width="4"/><circle cx="32" cy="177" r="5" fill="#382731" stroke="none"/>
	<ellipse cx="106" cy="128" rx="21" ry="20" fill="#fff6dd" stroke-width="5"/>
	<ellipse cx="59" cy="130" rx="15" ry="18" fill="#fff6dd" stroke-width="5"/>
	<circle cx="97" cy="131" r="6.5" fill="#382731" stroke="none"/><circle cx="53" cy="133" r="6" fill="#382731" stroke="none"/>
	<circle cx="94" cy="128" r="2.2" fill="#fff" stroke="none"/><circle cx="50" cy="130" r="2" fill="#fff" stroke="none"/>
	<path d="M82 124L128 114Q120 102 104 104Q88 106 82 124ZM45 118L76 126Q72 110 60 109Q50 110 45 118Z" fill="#efa43a" stroke-width="4.5"/>
	<!-- Marynarska czapka z pomponem -->
	<path d="M66 72Q66 36 112 30Q164 26 176 66L172 78Q120 58 72 86Z" fill="#fff6dd"/>
	<path d="M128 34Q160 38 168 66L148 66Q146 46 128 34Z" fill="#cbd3cf" stroke="none"/>
	<path d="M66 70Q116 42 176 64L175 84Q120 64 70 92Z" fill="#29507a" stroke-width="5"/>
	<path d="M74 76Q118 54 160 65" stroke="#5f93b5" stroke-width="4"/>
	<circle cx="116" cy="25" r="15" fill="#dc4b3c" stroke-width="5"/><path d="M107 23Q109 16 116 15" stroke="#f9845a" stroke-width="4.5"/>
	<path d="M174 74L204 66L198 78L214 88L176 86Z" fill="#29507a" stroke-width="4.5"/>
	<!-- Koło ratunkowe -->
	<path d="M20 246Q20 220 48 216Q64 236 128 238Q190 236 210 212Q240 220 240 246Q236 292 130 296Q24 292 20 246Z" fill="#fff1cd"/>
	<path d="M210 218Q232 226 232 248Q224 284 140 290Q206 268 210 218Z" fill="#dcbd8b" stroke="none"/>
	<path d="M22 232L46 217Q54 228 66 232L56 282Q18 268 22 232ZM108 238L152 237L156 294L104 295ZM196 226L211 213Q240 222 239 248Q236 268 208 281Z" fill="#dc4b3c" stroke-width="5"/>
	<path d="M30 238L44 226L52 234L42 250ZM114 244L132 244L132 262L114 262Z" fill="#f9845a" stroke="none"/>
	<!-- Fala -->
	<path d="M8 306L4 270Q26 274 42 290L48 274Q70 278 84 292L112 282L130 294L160 278L174 292L202 276L214 290L252 270L254 306L200 313L70 313Z" fill="#66bfc3"/>
	<path d="M11 278Q28 282 41 298L50 282Q64 288 76 300L48 305L18 301ZM120 299L158 285L170 299L200 284L210 298L246 279L234 295L196 307L140 307Z" fill="#e1fff2" stroke="none"/>
	"""

static func _penguins() -> String:
	return """
	<!-- Stopy i dolny pingwin wystający spod płaszcza -->
	<path d="M74 296L46 304L38 313L104 313L112 296ZM150 296L142 313L208 313L200 303L178 294Z" fill="#ee9331" stroke-width="5"/>
	<path d="M58 312L64 304M78 312L82 304M162 312L160 304M184 312L180 304" stroke-width="3.5"/>
	<path d="M66 240Q70 220 126 220Q184 222 190 244L188 302L70 302Z" fill="#2f3b58"/>
	<path d="M80 302Q74 262 102 254Q122 254 128 264Q138 252 156 256Q180 264 174 302Z" fill="#fff6dd" stroke-width="4.5"/>
	<circle cx="104" cy="272" r="5.5" fill="#382731" stroke="none"/><circle cx="146" cy="272" r="5.5" fill="#382731" stroke="none"/>
	<path d="M104 280L124 274L140 281L122 293Z" fill="#ee9331" stroke-width="4"/>
	<!-- Rękawy ze skrzydłami -->
	<path d="M190 130L228 170L246 214L222 226L190 190Z" fill="#a87843"/>
	<path d="M222 224L246 213L252 240Q244 256 232 244Z" fill="#2f3b58" stroke-width="5"/>
	<path d="M72 132L32 166L8 196L26 216L70 194Z" fill="#dda75f"/>
	<path d="M66 142L36 168L20 192L30 194L60 170Z" fill="#f6cd85" stroke="none"/>
	<!-- Walizeczka z rybą -->
	<path d="M8 198L28 216Q24 232 12 234Q4 224 8 198Z" fill="#2f3b58" stroke-width="5"/>
	<path d="M9 236Q22 222 38 230L52 220L50 246L38 242Q22 252 9 236Z" fill="#7fb7c4" stroke-width="4.5"/>
	<path d="M16 235Q24 228 34 233" stroke="#d8f3ef" stroke-width="4"/><circle cx="18" cy="238" r="2.4" fill="#382731" stroke="none"/>
	<!-- Zbyt długi prochowiec -->
	<path d="M76 118L186 116Q206 150 204 200L222 280L186 292L152 262L126 254L100 264L74 294L36 282L56 202Q54 150 76 118Z" fill="#cf9550"/>
	<path d="M80 124L112 122L98 180L92 246L70 284L46 277L66 204Q62 156 80 124Z" fill="#eebc72" stroke="none"/>
	<path d="M184 122Q200 154 197 202L213 276L188 284L170 258Q184 190 170 122Z" fill="#a87843" stroke="none"/>
	<!-- Środkowy pingwin zagląda między guzikami -->
	<path d="M100 172Q104 144 130 142Q156 146 158 172Q158 204 130 210Q102 202 100 172Z" fill="#4a3040"/>
	<path d="M106 172Q110 150 130 149Q150 152 152 172Q152 198 130 203Q108 196 106 172Z" fill="#2f3b58" stroke="none"/>
	<path d="M108 178Q110 160 122 161L130 170L138 161Q150 162 150 178Q146 200 130 202Q112 198 108 178Z" fill="#fff6dd" stroke="none"/>
	<circle cx="118" cy="174" r="5.5" fill="#382731" stroke="none"/><circle cx="141" cy="174" r="5.5" fill="#382731" stroke="none"/>
	<circle cx="116" cy="172" r="1.8" fill="#fff" stroke="none"/><circle cx="139" cy="172" r="1.8" fill="#fff" stroke="none"/>
	<path d="M116 185L130 180L143 186L129 196Z" fill="#ee9331" stroke-width="4"/>
	<!-- Pas, klapy i guziki -->
	<path d="M56 214Q130 230 206 210L210 230Q130 250 52 234Z" fill="#8c5a35" stroke-width="5"/>
	<path d="M112 222L146 221L147 242L113 243Z" fill="#efbb65" stroke-width="4.5"/><path d="M121 228L138 228L138 236L121 236Z" fill="#8c5a35" stroke-width="3"/>
	<path d="M126 254L128 243" stroke-width="4.5"/>
	<path d="M84 110L62 134L92 158L84 168L116 196" fill="none" stroke-width="5"/>
	<path d="M84 108L60 134L92 156L128 142L112 116Z" fill="#eebc72" stroke-width="5"/>
	<path d="M174 108L202 132L168 156L128 142L148 114Z" fill="#b98247" stroke-width="5"/>
	<circle cx="82" cy="194" r="5.5" fill="#8c5a35" stroke-width="3.5"/><circle cx="178" cy="190" r="5.5" fill="#8c5a35" stroke-width="3.5"/>
	<!-- Głowa z ciemnymi okularami -->
	<path d="M80 122Q70 64 116 48Q168 40 184 84Q190 110 178 124Q130 144 80 122Z" fill="#2f3b58"/>
	<path d="M86 88Q92 60 120 54L142 54L112 70L96 100Z" fill="#4d6283" stroke="none"/>
	<path d="M84 122Q80 96 100 92Q124 88 144 98Q158 112 148 130Q112 138 84 122Z" fill="#fff6dd" stroke-width="4.5"/>
	<path d="M98 102L58 104L24 116L58 124L100 122Z" fill="#ee9331" stroke-width="5"/>
	<path d="M36 114L62 108L92 107L66 114Z" fill="#ffc96a" stroke="none"/><path d="M34 117L96 114" stroke-width="3.6"/>
	<path d="M72 74L108 76Q112 98 92 100Q74 98 72 74ZM116 77L162 76Q160 100 140 102Q118 100 116 77Z" fill="#382731" stroke-width="5"/>
	<path d="M106 80L118 80M160 80L182 74" stroke-width="5.5"/>
	<path d="M82 80L92 80L86 92ZM126 82L140 82L130 94Z" fill="#8fb4c4" stroke="none"/>
	<!-- Kapelusz -->
	<path d="M82 62L88 24Q100 8 122 18Q146 6 162 20L176 60Z" fill="#7a5a48"/>
	<path d="M92 50L97 28Q106 18 122 26L112 36L108 54Z" fill="#a67f61" stroke="none"/>
	<path d="M122 18Q130 24 140 20" stroke-width="4"/>
	<path d="M82 46Q126 36 172 44L177 62L80 66Z" fill="#c8393a" stroke-width="5"/>
	<path d="M42 72Q58 56 84 60Q130 50 178 57Q204 54 214 66Q206 78 176 78Q126 68 82 80Q52 86 42 72Z" fill="#7a5a48"/>
	<path d="M52 70Q68 62 90 66Q130 57 160 62" stroke="#b88f6e" stroke-width="4.5"/>
	"""

static func _yeti() -> String:
	return """
	<!-- Nogi w wełnianych skarpetach -->
	<path d="M60 264L56 292L34 300L30 312L114 312L118 268Z" fill="#2f7a7c"/>
	<path d="M142 268L146 312L230 312L226 299L202 290L200 262Z" fill="#256467"/>
	<path d="M58 279L116 281M144 281L201 277" stroke="#efd695" stroke-width="7"/>
	<path d="M42 304L52 300" stroke="#66b0a8" stroke-width="5"/>
	<!-- Dalsze ramię -->
	<path d="M196 128L230 140L246 176L240 190L252 210L242 218L246 240L226 236L214 250L200 234L190 236L188 200Z" fill="#8fb7d0"/>
	<path d="M210 144L232 160L238 186L230 194L238 212L228 220L214 214Q222 180 210 144Z" fill="#6c94b8" stroke="none"/>
	<path d="M202 236L198 254L212 262L222 256L232 260L240 246L240 236Z" fill="#5a6f9c" stroke-width="5"/>
	<path d="M214 260L216 250M228 257L228 248" stroke-width="3.6"/>
	<!-- Kudłaty tułów -->
	<path d="M60 142L42 160L50 172L32 194L44 204L30 228L46 236L40 260L60 262L64 282L84 272L100 288L114 274L130 288L146 274L164 286L176 270L198 278L200 258L220 252L212 232L226 218L212 202L220 180L204 168L200 140Z" fill="#dcecf1"/>
	<path d="M64 150L52 164L60 174L44 196L56 206L44 226L58 234L54 252L70 254L82 232L74 214L88 196L80 178L94 160Z" fill="#fff" stroke="none"/>
	<path d="M194 150L196 172L210 184L202 204L214 218L202 232L208 246L192 250L190 266L174 260L162 274L148 262Q190 222 178 150Z" fill="#a4c5da" stroke="none"/>
	<path d="M100 226L108 236L116 226M130 246L138 256L146 244M88 248L96 258L104 248M150 212L158 222L166 210" stroke="#8fb0c8" stroke-width="4.5"/>
	<!-- Rogi -->
	<path d="M72 70Q42 62 36 24Q62 24 74 36Q88 48 96 58Z" fill="#d9b07a"/>
	<path d="M44 32Q58 32 68 42L84 58L74 60Q52 54 44 32Z" fill="#f6dba6" stroke="none"/>
	<path d="M178 56Q206 50 214 14Q230 34 224 58Q214 78 192 84Z" fill="#b98957"/>
	<path d="M52 52L62 44M60 62L72 52M212 40L222 48M204 54L214 64" stroke-width="3.6"/>
	<!-- Głowa -->
	<path d="M56 92L66 76L64 60L82 58L90 40L104 46L114 24L128 36L142 20L150 38L168 32L172 50L190 54L188 72L204 84L196 98L210 114L198 126L206 146L186 152L174 168L156 162L136 176L118 164L98 174L86 160L64 160L66 144L50 134L60 118L46 104Z" fill="#dcecf1"/>
	<path d="M68 90L76 78L74 68L88 66L96 50L106 54L116 36L128 46L138 34L132 58L104 70L88 90L80 116L66 122L68 114L60 104Z" fill="#fff" stroke="none"/>
	<path d="M176 60L182 78L194 88L186 100L198 114L188 126L194 140L180 144L170 156L156 152Q186 116 176 60Z" fill="#a4c5da" stroke="none"/>
	<!-- Sina twarz, brwi i dolne kły -->
	<path d="M72 104Q76 82 102 86Q118 92 130 86Q160 80 166 106Q172 144 142 154Q104 162 82 148Q66 130 72 104Z" fill="#6f86b4" stroke-width="5"/>
	<path d="M80 106Q84 92 102 94L114 98L96 110L88 136Q76 122 80 106Z" fill="#94add0" stroke="none"/>
	<ellipse cx="93" cy="112" rx="11" ry="12" fill="#ffe27a" stroke-width="4.5"/><ellipse cx="138" cy="111" rx="13" ry="13" fill="#ffe27a" stroke-width="4.5"/>
	<circle cx="89" cy="114" r="4.6" fill="#382731" stroke="none"/><circle cx="132" cy="114" r="5" fill="#382731" stroke="none"/>
	<path d="M70 92L82 88L86 82L104 100L108 108L94 104L78 106ZM118 108L126 98L152 80L158 88L172 90L160 102L140 102Z" fill="#fff" stroke-width="4.5"/>
	<path d="M106 122Q114 116 122 122L118 130L109 130Z" fill="#3b4366" stroke-width="3.5"/>
	<path d="M86 142Q114 130 150 140Q146 152 116 153Q94 153 86 142Z" fill="#3a2540" stroke-width="4.5"/>
	<path d="M93 145L97 127L106 146ZM130 145L139 125L144 143Z" fill="#fff6dd" stroke-width="4"/>
	<!-- Szalik od babci -->
	<path d="M62 156Q92 178 132 176Q176 174 202 148L210 168Q176 200 130 200Q84 200 54 178Z" fill="#dc4b3c"/>
	<path d="M66 164Q94 182 126 182L124 190Q86 190 62 176Z" fill="#f9845a" stroke="none"/>
	<path d="M84 172L78 188M112 180L110 197M144 179L146 197M172 170L180 186" stroke="#efd695" stroke-width="7"/>
	<path d="M158 186L186 178L196 232L186 228L182 240L174 230L166 240Z" fill="#b93a3b"/><path d="M168 204L190 199M170 218L193 212" stroke="#efd695" stroke-width="6"/>
	<!-- Bliższa łapa z kubkiem kakao -->
	<path d="M56 166L34 176L12 206L22 212L8 232L24 236L26 250L62 256L84 246L78 230L88 222L74 208L82 194Z" fill="#dcecf1"/>
	<path d="M52 176L38 182L24 202L32 210L20 226L32 230L46 214L42 206L58 188Z" fill="#fff" stroke="none"/>
	<path d="M10 190L52 190L48 236L16 236Z" fill="#e8a33b" stroke-width="5"/>
	<path d="M16 196L28 196L26 230L20 230Z" fill="#ffd063" stroke="none"/><ellipse cx="31" cy="190" rx="21" ry="6" fill="#6d3b2c" stroke-width="4.5"/>
	<path d="M46 204L62 202L70 210L62 216L72 222L62 228L70 234L58 242L42 240L36 230L46 226L38 220L47 215L40 208Z" fill="#6f86b4" stroke-width="4.5"/>
	<path d="M24 176Q16 166 25 158Q32 150 24 142M40 174Q34 166 41 159" stroke="#fff" stroke-width="5"/>
	"""

static func _frost() -> String:
	return """
	<!-- Zaspa -->
	<path d="M4 310L16 282L50 270L90 280L170 276L216 264L246 284L256 310L196 315L60 315Z" fill="#c8e2ef"/>
	<path d="M16 300L24 286L52 277L82 286L58 292L44 304Z" fill="#fff" stroke="none"/>
	<!-- Płaszcz generała -->
	<path d="M70 176L186 168Q226 180 234 230L242 296L22 298L32 230Q40 188 70 176Z" fill="#2c4f86"/>
	<path d="M44 230Q50 196 76 186L92 220L84 292L34 292Z" fill="#4a7ab0" stroke="none"/>
	<path d="M190 176Q220 190 226 232L234 290L184 292Q208 232 190 176Z" fill="#1d3463" stroke="none"/>
	<path d="M96 190L164 186L170 296L88 298Z" fill="#e4f2f4" stroke-width="5"/>
	<path d="M140 190L164 187L169 294L138 296Z" fill="#aecfde" stroke="none"/>
	<path d="M94 236L168 232M92 262L169 258" stroke="#e8b758" stroke-width="7"/>
	<circle cx="131" cy="235" r="6.5" fill="#efbb65" stroke-width="3.5"/><circle cx="131" cy="260" r="6.5" fill="#efbb65" stroke-width="3.5"/>
	<path d="M96 188L74 232L88 296M164 186L188 230L170 296" stroke-width="5"/>
	<!-- Ordery -->
	<path d="M186 232L200 230L200 246L194 252L187 247ZM206 228L220 226L221 242L215 248L207 243Z" fill="#d23a35" stroke-width="4"/>
	<circle cx="194" cy="258" r="8" fill="#efbb65" stroke-width="4"/><circle cx="215" cy="254" r="8" fill="#cfe9f2" stroke-width="4"/>
	<!-- Epolety z soplami -->
	<path d="M186 182Q206 164 232 180L246 198L238 226L230 206L224 228L214 206L208 226L200 206L192 218Z" fill="#8fe0ee" stroke-width="5"/>
	<path d="M182 190Q204 166 236 180L246 198Q214 188 188 204Z" fill="#efbb65" stroke-width="5"/>
	<path d="M72 184Q50 168 28 186L16 204L24 230L32 210L38 230L48 210L54 228L62 208L72 218Z" fill="#b7f0f6" stroke-width="5"/>
	<path d="M76 192Q52 170 26 186L15 204Q46 192 70 206Z" fill="#efbb65" stroke-width="5"/>
	<path d="M30 192Q48 180 64 190" stroke="#fff1a8" stroke-width="4"/>
	<!-- Dłoń na szabli z sopla -->
	<path d="M24 250L52 246L48 284L34 314L27 286Z" fill="#8fe0ee"/>
	<path d="M30 258L38 256L36 280L33 294Z" fill="#eafeff" stroke="none"/>
	<path d="M12 222L54 210L58 220L16 233Z" fill="#efbb65" stroke-width="5"/>
	<path d="M22 230L46 222L60 232L58 256L40 268L20 258L16 242Z" fill="#fff6dd" stroke-width="5"/>
	<path d="M22 243L36 239M24 253L38 250" stroke-width="4"/>
	<!-- Lodowa głowa -->
	<path d="M74 86L188 82L200 116L192 158L164 190L104 194L74 164L62 124Z" fill="#8ccbe3"/>
	<path d="M80 92L128 88L108 112L88 122L84 152L70 124Z" fill="#d3f5fa" stroke="none"/>
	<path d="M182 90L193 118L185 154L160 182L148 166L168 128Z" fill="#5796c3" stroke="none"/>
	<path d="M176 104L166 116L172 128M184 134L174 142" stroke="#3a719f" stroke-width="4"/>
	<!-- Broda, wąsy i nos -->
	<path d="M66 134L80 150L112 146L146 146L178 140L198 124L200 152L190 184L180 176L174 214L160 194L148 238L134 204L118 246L108 206L92 226L88 188L72 200L74 172L60 176Z" fill="#dff4f7"/>
	<path d="M72 146L84 158L108 154L98 174L102 194L94 206L92 178L80 184L80 164L68 166Z" fill="#fff" stroke="none"/>
	<path d="M192 138L193 154L186 170L176 162L168 196L158 178L146 218L140 194Q166 166 176 148Z" fill="#a3cfe2" stroke="none"/>
	<path d="M118 142Q86 128 60 146L30 138L42 156L34 166Q74 178 112 160Q140 180 188 166L180 154L198 148Q158 132 118 142Z" fill="#fff" stroke-width="5"/>
	<path d="M54 156Q80 160 104 150M132 154Q152 164 174 160" stroke="#9ec6da" stroke-width="4.5"/>
	<path d="M96 158Q110 152 126 160L112 170Z" fill="#35456d" stroke-width="4"/>
	<path d="M106 112L84 138Q90 150 108 148Q122 146 120 134Z" fill="#6fb2d6" stroke-width="5"/>
	<path d="M103 122L92 137L100 140Z" fill="#e2fbff" stroke="none"/>
	<!-- Zimne spojrzenie -->
	<path d="M72 114L98 118L94 130Q80 134 74 126ZM124 120L160 110L160 124Q146 134 128 130Z" fill="#fff6dd" stroke-width="4.5"/>
	<circle cx="84" cy="123" r="4.8" fill="#382731" stroke="none"/><circle cx="138" cy="123" r="5.2" fill="#382731" stroke="none"/>
	<path d="M64 100L74 98L104 112L100 121L72 114ZM118 113L160 94L176 96L166 108L124 122Z" fill="#fff" stroke-width="4.5"/>
	<!-- Dwurożny kapelusz z kokardą -->
	<path d="M10 92Q30 78 46 50Q84 6 134 8Q186 8 212 50Q226 74 250 84Q246 104 218 104Q132 74 44 112Q14 112 10 92Z" fill="#22386b"/>
	<path d="M26 92Q48 74 60 50Q92 18 132 16Q94 32 80 62Q66 84 40 98Z" fill="#4a6fa8" stroke="none"/>
	<path d="M200 44Q214 72 238 88Q230 98 214 96Q196 88 176 86Q200 72 200 44Z" fill="#16264c" stroke="none"/>
	<path d="M15 97Q32 98 46 90Q130 54 218 86Q234 92 246 88" stroke="#e8b758" stroke-width="7"/>
	<path d="M130 24L154 34L158 58L136 72L112 62L108 38Z" fill="#dff4f7" stroke-width="5"/>
	<path d="M133 32L133 64M118 40L148 56M148 40L118 56" stroke="#3b82b8" stroke-width="5"/>
	<path d="M150 14Q158 -2 180 6Q174 12 182 18Q168 16 164 28Z" fill="#dc4b3c" stroke-width="4.5"/>
	"""
