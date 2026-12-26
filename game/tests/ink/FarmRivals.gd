extends RefCounted
## Rysunki w polu 260 × 320. Grubości podane przed skalowaniem do rozdzielczości gry.
## Don Śmigło ma pustą oś na wysokości 224. Skrzydła wprawia w ruch FlightView.

static func draw(id:int) -> String:
	match id:
		0: return _straw()
		1: return _mill()
		2: return _forest()
		3: return _gull()
	return ""

static func _straw() -> String:
	return """
	<!-- Kołek, słomiane dłonie, watowana kurtka. -->
	<path d="M111 240L149 237L156 312L116 314Z" fill="#995033" stroke-width="8"/>
	<path d="M126 272L143 269L145 307L136 308L134 281L131 295Z" fill="#db8140" stroke="none"/>
	<path d="M57 203L25 191L27 203L9 207L20 219L7 229L22 232L15 245L53 235M209 197L231 178L233 191L247 185L245 199L254 202L245 214L250 224L209 223" fill="#ffb02c"/>
	<path d="M22 215L49 214M28 229L53 219M222 205L237 199M222 213L239 216" stroke="#fff478" stroke-width="5"/>
	<path d="M86 181Q111 168 165 176L184 185L221 182L231 225L187 233L198 271L169 265L155 281L128 267L94 282L91 264L66 268L77 232L39 243L31 198L63 191Z" fill="#3787f8" stroke-width="8"/>
	<path d="M72 207L85 229L74 259L95 256L100 273L126 258L153 273L174 254L189 264L182 232L162 221L171 207L163 186L108 207Z" fill="#2746b4" stroke="none"/>
	<path d="M46 204L67 199M189 196L207 193" stroke="#78e0ff" stroke-width="7"/>
	<path d="M54 193L61 235M207 184L217 226M123 208L129 266" stroke-width="5"/>
	<path d="M78 233L73 213M187 233L193 207"/>
	<circle cx="125" cy="228" r="8" fill="#ffcd3c" stroke-width="4"/>
	<path d="M152 222L176 228L170 252L145 246Z" fill="#ff8239" stroke-width="4"/>
	<path d="M160 220L158 227M158 245L156 253" stroke-width="3"/>
	<!-- Chusta na wietrze -->
	<path d="M142 168Q199 164 203 136Q224 114 251 123L236 141L252 148Q224 178 153 183Z" fill="#ff413c" stroke-width="8"/>
	<path d="M184 170Q220 152 232 140L244 148Q218 169 184 170Z" stroke="none" fill="#af1642"/>
	<path d="M207 139L222 131" stroke="#ffac59" stroke-width="6"/>
	<path d="M87 154Q143 150 178 157L174 180L110 216L79 188L69 171Z" fill="#ed2540" stroke-width="8"/>
	<path d="M77 172L109 198L169 179L110 211Z" fill="#ac1942" stroke="none"/>
	<path d="M156 162Q184 137 192 155Q202 168 178 181Q156 184 156 162Z" fill="#ff5335" stroke-width="6"/>
	<!-- Głowa i słomiane kosmyki -->
	<path d="M62 65L28 134L56 127L48 150L83 134L193 139L214 148L208 131L226 131L195 77Z" fill="#ffb32d" stroke-width="7"/>
	<path d="M49 105C44 45 131 31 181 71C222 120 176 174 124 178C81 182 52 152 49 105Z" fill="#ffce76" stroke-width="8"/>
	<path d="M56 103L168 86Q191 131 151 166Q206 143 185 87L169 71L57 90Z" fill="#e08944" stroke="none"/>
	<path d="M58 127L72 130M156 125L174 119" stroke="#f38253" stroke-width="8"/>
	<path d="M65 113Q65 87 90 91Q106 95 102 121Q77 132 65 113Z" stroke-width="5" fill="#fffdf3"/>
	<ellipse cx="79" cy="109" rx="10" ry="14" fill="#211935" stroke="none"/>
	<circle cx="82" cy="103" r="4" fill="white" stroke="none"/>
	<circle cx="141" cy="97" r="22" fill="#4a3560" stroke-width="6"/>
	<path d="M129 91L151 106M148 85L134 109" stroke="#ffe378" stroke-width="6"/>
	<path d="M58 88Q84 82 103 100" stroke-width="8"/>
	<path d="M106 113L89 126L117 124Z" fill="#ff7335" stroke-width="4"/>
	<path d="M72 137Q109 159 154 126M83 135L78 147M101 139L99 154M125 135L129 149M141 127L149 140" stroke-width="5"/>
	<!-- Kapelusz, łatka i szerokie rondo -->
	<path d="M53 82L58 42L71 43L68 22Q95 9 118 18Q125 7 158 8L188 65Z" fill="#ffc638" stroke-width="8"/>
	<path d="M74 26Q91 18 115 24L101 33L77 36Z" fill="#fff68a" stroke="none"/>
	<path d="M142 13L155 13L178 57L159 51Z" fill="#ed8126" stroke="none"/>
	<path d="M55 60Q96 40 177 39L186 62L55 84Z" fill="#ec383c" stroke-width="6"/>
	<path d="M108 45L132 42L134 60L110 64Z" fill="#ffda54" stroke-width="4"/>
	<path d="M14 94Q29 68 108 61L166 53Q210 50 229 31Q237 85 122 83Q70 84 39 103L42 95L31 105Q6 117 14 94Z" fill="#ffba28" stroke-width="8"/>
	<path d="M74 72Q103 65 167 60Q208 58 221 46Q195 67 143 68Z" fill="#fff991" stroke="none"/>
	"""

static func _mill() -> String:
	return """
	<!-- Stożek i przyziemie. -->
	<path d="M53 78L199 77L236 309Q128 319 24 308Z" fill="#fff0b0" stroke-width="8"/>
	<path d="M51 119L54 89L195 80L231 306L179 309L168 104L125 119L101 112L71 128Z" fill="#ffbe67" stroke="none"/>
	<path d="M32 278L54 275L52 297L28 296M226 257L206 260L203 239L224 237M183 299L211 296L210 276L186 276Z" stroke="none" fill="#dc7846"/>
	<path d="M26 303L232 303L231 309L28 309Z" stroke="none" fill="#d88953"/>
	<path d="M69 310L71 264Q73 229 122 228Q165 229 171 266L174 311Z" fill="#ad5537" stroke-width="7"/>
	<path d="M77 272Q75 239 122 234Q165 237 165 272L140 273L118 264Z" stroke="none" fill="#713345"/>
	<path d="M121 233L122 309M77 300L161 255M77 255L167 300" stroke-width="5"/>
	<path d="M35 187L218 184L222 220L36 226Z" fill="#b47555" stroke="none"/>
	<path d="M21 193Q118 185 230 191L230 212Q116 208 20 216Z" fill="#9e5039" stroke-width="7"/>
	<path d="M27 198Q116 192 223 196" stroke="#ffac5c" stroke-width="6"/>
	<g fill="#ffda63" stroke-width="4"><circle cx="45" cy="204" r="6"/><circle cx="207" cy="202" r="6"/></g>
	<!-- Oczy zerkają w lewo, uniesiona brew, szczerbaty uśmiech -->
	<path d="M52 133Q47 103 65 93Q92 83 105 120C113 80 165 72 176 110Q187 146 154 152Q125 159 103 141Q69 158 52 133Z" fill="#fffefa" stroke-width="6"/>
	<g fill="#211935" stroke="none">
	<ellipse cx="75" cy="123" rx="14" ry="19"/><ellipse cx="129" cy="121" rx="18" ry="23"/>
	</g>
	<g fill="white" stroke="none"><circle cx="79" cy="116" r="6"/><circle cx="134" cy="113" r="7"/></g>
	<path d="M43 91L95 111M119 102Q155 70 180 92" stroke-width="9"/>
	<path d="M175 152L187 148M48 154L55 157" stroke="#fd8e53" stroke-width="8"/>
	<path d="M77 158Q116 175 161 143Q155 186 121 187Q90 187 77 158Z" fill="#561e3d" stroke-width="5"/>
	<path d="M108 181Q126 167 141 176Q126 189 108 181Z" fill="#ff6079" stroke="none"/>
	<path d="M87 161L92 172L107 173L109 162" fill="#ffffff" stroke-width="3.5"/>
	<!-- Zaokrąglona, krzywa czapa z czerwonych dachówek -->
	<path d="M19 93Q43 48 109 18Q121 11 133 12Q180 17 232 87L229 101Q184 99 138 87L106 101L73 95Q44 111 19 105Z" fill="#a02a3b" stroke-width="8"/>
	<path d="M16 93Q47 40 114 14L121 7L139 9L153 20Q194 32 235 85L205 91L154 81L111 92L76 85Q49 99 16 93Z" fill="#fb4731" stroke-width="8"/>
	<path d="M136 15L154 28Q185 40 225 83L205 86L155 76L152 47Z" fill="#c72341" stroke="none"/>
	<path d="M55 57Q83 56 94 48L121 55Q132 55 155 43L187 48M73 83L91 50M115 89Q118 65 133 19M155 79L151 47L143 26M206 87L181 50" stroke-width="5"/>
	<path d="M69 43Q88 27 113 22L94 36L87 41ZM43 79L60 63L72 62L59 76Z" fill="#ffba44" stroke="none"/>
	"""

static func _forest() -> String:
	return """
	<!-- Dwa sęki z pięściami, gałąź po prawej ma młody listek -->
	<path d="M66 205L22 195L13 148L30 138L39 167L63 167M192 187L224 174L218 147L238 139L254 190L199 230" fill="#99503a" stroke-width="8"/>
	<path d="M45 174L35 160L20 165L7 152L8 125Q11 110 26 116Q36 102 48 114L62 137L59 162Z" fill="#da8341" stroke-width="7"/>
	<path d="M10 150L27 150L44 133L57 153L45 168L33 156L22 162Z" fill="#ac593e" stroke="none"/>
	<path d="M26 116L29 132M45 144L30 132L18 137" stroke-width="5"/>
	<path d="M227 151L218 132L232 116L245 118L248 138L239 152Z" fill="#d7843c"/>
	<path d="M229 121Q226 88 250 89Q258 115 229 121Z" fill="#9cdc20" stroke-width="5"/>
	<path d="M73 105L179 94L208 228L224 277L251 297L194 300L178 289L177 311L137 304L118 282L105 308L46 311L58 292L9 298L34 271L57 219Z" fill="#a45b3a" stroke-width="8"/>
	<path d="M67 158L187 150L204 248L221 282L190 266L178 220L167 256L163 300L142 294L117 269L98 301L69 302L83 256L35 282L49 256Z" fill="#713747" stroke="none"/>
	<path d="M203 252L227 289L210 289M77 298L88 257L94 288" fill="#e69338" stroke="none"/>
	<path d="M191 291L181 259M58 292L65 273M161 291L154 275" stroke-width="5"/>
	<!-- Korona i muchomor -->
	<path d="M53 156Q18 153 23 119Q-9 84 30 68Q30 28 79 42Q111 1 152 33Q191 12 211 54Q251 55 236 91Q271 124 219 141L183 155Z" fill="#51bf46" stroke-width="8"/>
	<path d="M29 81Q20 103 51 115Q84 80 114 99L169 77Q177 66 208 87Q224 95 233 76Q231 108 245 116L228 132L160 147L43 145Q23 135 28 111Q2 91 29 81Z" fill="#08865e" stroke="none"/>
	<path d="M34 65Q45 33 83 48Q105 18 143 37Q120 34 104 56Q69 51 62 70Q47 64 34 79Z" fill="#bcf630" stroke="none"/>
	<path d="M155 51L173 22L182 25L177 55Z" fill="#ffe5aa" stroke-width="5"/>
	<path d="M147 24Q180 -11 203 27Q210 52 183 40Q172 32 148 36Q135 34 147 24Z" fill="#ff4952" stroke-width="6"/>
	<g fill="#fff5c3" stroke="none"><ellipse cx="169" cy="18" rx="8" ry="5"/><circle cx="190" cy="27" r="5"/></g>
	<!-- Stara, zaspana twarz z liściastymi brwiami -->
	<path d="M40 143Q58 88 120 86Q191 84 203 134L185 202L90 220L46 192Z" fill="#cc7642" stroke-width="7"/>
	<path d="M156 104L199 129L176 189L122 192L88 172L62 187L51 150L96 124Z" fill="#9d4737" stroke="none"/>
	<path d="M43 116L98 126L89 162Q32 163 43 116ZM102 117L177 112Q179 171 122 163L99 148Z" fill="#fffaf0" stroke-width="6"/>
	<g fill="#211935" stroke="none"><ellipse cx="64" cy="140" rx="14" ry="16"/><ellipse cx="125" cy="140" rx="17" ry="20"/></g>
	<g fill="#ffffff" stroke="none"><circle cx="68" cy="139" r="5"/><circle cx="130" cy="135" r="6"/></g>
	<path d="M28 117Q15 89 50 89L41 79Q78 77 103 119L93 137Q55 122 28 129L36 116ZM97 120Q127 67 187 78L179 87L208 87L189 113L197 124Q147 115 107 136Z" fill="#82d632" stroke-width="7"/>
	<path d="M38 104Q59 88 85 109L74 96L53 88L58 95Q37 91 38 104ZM119 105Q146 80 174 83L166 93L189 92L173 102Z" fill="#daff68" stroke="none"/>
	<!-- Usta ukryte w brodzie -->
	<path d="M41 175Q84 192 112 177Q182 197 207 157L198 214L187 205Q173 253 146 258L147 244L95 281L88 245L77 255L52 215L38 219Z" fill="#278c50" stroke-width="8"/>
	<path d="M51 201L73 221L82 212L97 254L132 225L131 241L169 211L164 229L101 270L89 235L77 246Z" fill="#93dc26" stroke="none"/>
	<path d="M76 183Q133 166 144 202Q113 216 75 207Z" fill="#4d2335" stroke-width="5"/>
	<path d="M84 190L82 211L99 212L101 193" fill="#fffee6" stroke-width="4"/>
	<path d="M98 170Q78 204 45 189L23 180L47 174Q58 155 94 166ZM102 166Q123 150 157 166Q185 181 202 166Q195 197 165 195L176 205Q131 202 101 177Z" fill="#74cb35" stroke-width="6"/>
	<path d="M108 173Q134 158 163 182L141 177L145 184Z" stroke="none" fill="#c6f459"/>
	<path d="M96 143L65 166L87 181L119 166Z" fill="#ed9041" stroke-width="6"/>
	<path d="M99 164L75 166L95 151Z" fill="#ffd069" stroke="none"/>
	"""

static func _gull() -> String:
	return """
	<!-- Patyki, płetwy i sterówki -->
	<path d="M72 257L91 256L94 295L88 305L13 304Q11 290 31 292Q31 280 60 286ZM147 260L169 258L174 300Q165 319 102 309Q94 297 116 295Q120 285 140 290Z" fill="#ff9e1d" stroke-width="7"/>
	<path d="M31 292L47 294M116 295L129 297" stroke-width="4"/>
	<path d="M169 224L248 199L230 230L250 240L211 256L159 254Z" fill="#5265a3" stroke-width="7"/>
	<path d="M93 156L197 137L213 218Q225 278 125 279Q2 277 72 188Z" fill="#fffbeb" stroke-width="8"/>
	<path d="M68 240Q131 272 155 203L204 197Q236 279 102 273Q73 267 68 240Z" fill="#abcdfb" stroke="none"/>
	<path d="M143 185Q183 153 231 222L206 224L218 243L191 236L197 252Q123 249 143 185Z" fill="#729bde" stroke-width="7"/>
	<path d="M162 210L191 235M183 207L204 223" stroke-width="5"/>
	<!-- Krańce chusty i wielki kaczy dziób -->
	<path d="M185 153Q215 159 226 137L250 146L238 160L254 166Q230 188 193 174Z" fill="#e7223d" stroke-width="7"/>
	<path d="M78 152L191 143L210 173Q155 212 74 190Z" fill="#ff3d38" stroke-width="7"/>
	<path d="M91 166L193 151L179 171L152 187L112 193Z" fill="#ac1442" stroke="none"/>
	<path d="M70 111Q79 43 156 56Q214 59 213 114L228 123L208 130L221 143L192 146Q172 173 110 171L63 150Z" fill="#fffdf3" stroke-width="8"/>
	<path d="M83 112L178 81L202 113L184 121L194 131L169 136L141 161L169 158L191 141L211 141L199 129L219 122L206 116L197 81L86 80Z" fill="#a9d8ff" stroke="none"/>
	<path d="M47 148Q58 174 102 181Q137 193 154 144Q137 138 106 133Z" fill="#ff9724" stroke-width="7"/>
	<path d="M64 150Q89 178 122 169Q144 164 152 141Z" fill="#59213c" stroke-width="4"/>
	<path d="M99 166Q107 155 130 164Q120 171 99 166Z" fill="#ff5977" stroke="none"/>
	<path d="M66 113C63 76 117 74 124 103Q127 140 89 136Q71 136 66 113Z" fill="white" stroke-width="6"/>
	<ellipse cx="88" cy="115" rx="15" ry="20" fill="#211935" stroke="none"/>
	<circle cx="93" cy="110" r="6.5" stroke="none" fill="white"/>
	<path d="M62 88L114 108" stroke-width="9"/>
	<path d="M148 95L125 80M174 122L201 143" stroke-width="8"/>
	<path d="M125 101Q149 69 189 90Q201 126 158 134Q129 138 125 101Z" fill="#302545" stroke-width="6"/>
	<path d="M139 102Q155 87 180 94L160 98L139 118Z" fill="#5b4b73" stroke="none"/>
	<path d="M10 172Q4 124 49 121Q77 118 105 136L146 133Q137 156 98 154Q28 137 10 172Z" fill="#ffcb22" stroke-width="8"/>
	<path d="M31 133L50 127L70 131L54 134Z" fill="#fff384" stroke="none"/>
	<path d="M17 153Q41 133 86 143L128 146L113 151Q44 135 17 161Z" fill="#fb8b1c" stroke="none"/>
	<!-- Trójgraniasty kapelusz ze skrzyżowanymi kośćmi -->
	<path d="M49 103Q33 74 28 43Q57 54 88 41Q132 -19 187 33Q210 41 240 19L215 93Q148 66 49 103Z" fill="#343a79" stroke-width="8"/>
	<path d="M91 83Q117 48 171 31Q206 56 232 31L212 86Q173 68 91 83Z" fill="#292150" stroke="none"/>
	<path d="M36 58Q69 61 96 48Q130 8 175 40Q207 58 230 37" stroke="#6880bb" stroke-width="7"/>
	<path d="M50 92Q132 55 215 80" stroke="#211935" stroke-width="14"/>
	<path d="M50 92Q132 55 215 80" stroke="#ffbb27" stroke-width="8"/>
	<g transform="translate(134 47) rotate(-5)">
	<path d="M-21 -10L21 11M-21 11L21 -10" stroke="#211935" stroke-width="19"/>
	<path d="M-21 -10L21 11M-21 11L21 -10" stroke="#fff9df" stroke-width="8"/>
	<g fill="#fff9df" stroke="none">
	<circle cx="-24" cy="-7" r="5"/><circle cx="-21" cy="-14" r="5"/>
	<circle cx="24" cy="-7" r="5"/><circle cx="21" cy="-14" r="5"/>
	<circle cx="-24" cy="8" r="5"/><circle cx="-21" cy="15" r="5"/>
	<circle cx="24" cy="8" r="5"/><circle cx="21" cy="15" r="5"/>
	</g></g>
	"""
