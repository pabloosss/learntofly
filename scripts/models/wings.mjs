// Skrzydła w widoku bocznym. Punkt podwieszenia wyznaczają dwie przelotki.
// Łopaty montuje widok gry na osi (220,49), po narysowaniu kadłuba.
const ink='#25313b', milk='#fff6db', snow='#fffdf1', gold='#ffb638', lemon='#ffde65',
      red='#e64938', brick='#af3033', teal='#1e988e', steel='#84a5ae', navy='#25485b',
      blue='#67ceec', cyan='#9bf7ec', brown='#a96837', black='#192734';
const path=(d,f='none',s=ink,w=5)=>`<path d="${d}" fill="${f}" stroke="${s}" stroke-width="${w}"/>`;
const dot=(x,y,r,f,s=ink,w=4)=>`<circle cx="${x}" cy="${y}" r="${r}" fill="${f}" stroke="${s}" stroke-width="${w}"/>`;
const tint=(d,f)=>path(d,f,'none');
const line=(d,s=ink,w=4)=>path(d,'none',s,w);
const gleam=(d,w=5)=>line(d,snow,w);
const repeat=(n,fn)=>Array.from({length:n},(_,i)=>fn(i)).join('');
const group=(tf,g)=>`<g transform="${tf}">${g}</g>`;
const pin=(x,y)=>dot(x,y,9,gold,ink,4)+dot(x,y,3.8,ink,'none')+gleam(`M${x-4} ${y-4}l3 -1`,2.5);
const grommets=pin(164,165)+pin(288,165);
const spar=line('M150 161L302 161',ink,18)+line('M150 161L302 161',brown,9)+line('M150 159L303 159','#ffc26c',4);
const mast=path('M212 99V49H228V99Z',steel)+line('M217 54V90',milk,4)+path('M203 78H237V96H203Z',gold);
const engineSlits=(x,y)=>repeat(3,i=>line(`M${x+i*13} ${y}l-8 17`,ink,7));
const glass=(d,h)=>path(d,'#549db0')+line(h,'#a9eeee',11)+line(h,snow,4);
const bearing=(x,y,r,c=red)=>dot(x,y,r,ink)+dot(x,y,r*.79,c,ink,3)+dot(x,y,r*.43,milk)+dot(x,y,r*.14,ink,'none')+
  line(`M${x-r*.58} ${y-r*.28}l${r*.21} -${r*.26}`,snow,3.75);
const fin=(x,y,r)=>group(`translate(${x} ${y}) scale(${r/30})`,repeat(3,i=>
  group(`rotate(${i*120-12})`,path('M-3 -1L-14 -28L-1 -33Q9 -31 5 -4Z',milk,'#273948',4)+line('M-10 -25L2 -29',red,5)))+dot(0,0,9,gold));
const legs=path('M152 138L165 166H289L307 137Z',navy)+line('M161 159H295',steel,4);

export default function wings(draw) {
  function add(id,shape){ draw(id,shape+grommets); }

  // Woskowany papier z niebieskim drukiem i kostką masła na etykiecie.
  add('napkin',
    path('M17 114L109 64L303 50L423 103L335 170L160 179L95 156Z','#ddc796')+
    path('M17 114L109 64L303 50L423 103L360 128L355 120L346 132L329 126L258 146L88 144Z',milk)+
    tint('M25 113L112 67L296 54L256 77L155 85Z',snow)+
    tint('M138 64L260 56L246 79L154 88Z','#ffdf69')+
    path('M17 114L153 85L271 75L378 116L338 148L155 158Z','#f3e5b7')+
    tint('M143 90L270 78L344 108L231 117Z',snow)+
    line('M49 118L152 95L170 94M60 129L158 108M283 89L353 117M278 100L341 127','#3d8baa',6)+
    path('M168 127L183 95L237 85L267 104L255 132L194 138Z',gold,navy,4)+
    path('M168 127L183 95L237 85L223 114Z',lemon,navy,3)+
    line('M223 115L251 127',navy,3)+gleam('M184 111L190 102L216 97',5)+
    line('M110 65L149 84M337 150L346 158M91 145L122 153','#816645',3)+
    line('M200 156l12 9M238 154l12 9','#b99961',4));

  // Rozłożona torba z ząbkowaną krawędzią.
  add('bag',
    path('M37 68L99 53L369 74L407 104L385 184L104 177L30 151L39 139L29 123L40 106L28 87Z','#bf7442')+
    path('M37 68L99 53L369 74L405 103L99 91Z','#ffda86')+
    path('M80 86L99 91L405 103L385 184L104 177L65 167L78 153L68 139L79 120L70 106Z','#e7a65a')+
    tint('M88 92L396 107L392 121L176 114L93 127Z','#ffc779')+
    tint('M76 158L388 146L382 180L104 173L75 166Z','#d58e49')+
    line('M42 77L59 102L53 125L68 137M105 100L113 162M381 116L369 167','#875235',4)+
    line('M42 149L53 125M145 64L243 70',milk,4)+
    path('M150 115Q202 96 251 108L301 127Q248 160 148 147Z','#b13d2a','#863721',4)+
    line('M166 135Q218 127 276 126','#ffe9a8',4)+
    repeat(4,i=>group(`translate(${178+i*20} ${134-i*2})`,
      tint('M14 -2Q-4 -1 -5 -14Q8 -13 14 -2M15 1Q0 14 -4 5L4 2Z',lemon)))+
    line('M320 123L343 126M315 135L339 138','#9a522d',4));

  add('kite',
    line('M127 122Q101 101 76 149T22 196',ink,4)+
    group('translate(50 178) rotate(-35)',path('M-22 -15L0 -3L19 -15L21 15L1 4L-21 13Z',teal)+dot(0,0,5,gold))+
    group('translate(92 132) rotate(-25)',path('M-19 -12L0 -3L17 -12L19 13L0 3L-19 10Z',red)+dot(0,0,4,milk))+
    path('M105 119L218 42L421 96L232 202Z',gold)+
    path('M105 119L218 42L230 107Z',red)+
    path('M230 107L421 96L232 202Z',red)+
    tint('M113 120L230 110L228 192Z','#f69133')+
    tint('M241 184L245 164L398 105Z',brick)+
    tint('M233 101L224 48L244 54L299 99Z',lemon)+
    line('M217 38L232 205M100 120L423 96',ink,9)+line('M217 38L232 205M100 120L423 96','#eab26b',3.5)+
    dot(226,109,9,milk)+gleam('M148 102L196 69M251 60L312 77',5)+
    line('M156 150L174 158L164 165M300 156L288 165',ink,8));

  add('mill',mast+
    path('M134 127Q101 95 53 89L78 112L39 112Q76 154 126 158L192 157Z',red)+
    tint('M63 119L94 119L79 103L134 127L147 148L117 140Z',gold)+
    path('M118 131L153 96L273 86L351 101L382 145L345 165L143 168Z','#ffc251')+
    tint('M127 134L301 127L377 142L344 161L146 164Z','#df8238')+
    path('M128 121L148 93L176 82L271 82L325 102L331 122Z','#f05438')+
    gleam('M153 103L175 92H211',6)+
    line('M279 98L295 112M299 104L311 115',milk,6)+engineSlits(276,132)+
    bearing(347,133,26,teal)+
    group('translate(202 129) rotate(-15)',repeat(4,i=>group(`rotate(${i*90})`,
      path('M0 0L-31 -28L-14 -47Q13 -39 7 -22Z',[red,teal,red,teal][i],ink,4)+
      tint('M-12 -41Q7 -32 4 -16L-20 -23Z',i%2?cyan:lemon)))+dot(0,0,10,milk)));

  // Sześć klinów czaszy schodzi się przy jednym guziku.
  const skirt=[18,79,148,220,292,361,422];
  add('bat',
    path('M214 66V40Q220 29 226 40V66Z',gold)+
    path('M20 146Q221 -48 420 146L405 169Q220 191 35 169Z',brick)+
    repeat(6,i=>{
      const a=skirt[i], b=skirt[i+1], c=(a+b)/2;
      const seam=j=>220+(skirt[j]-220)*.79;
      return path(`M220 53Q${seam(i)} 61 ${a} 145Q${c} 132 ${b} 145Q${seam(i+1)} 61 220 53Z`,i%2?milk:red,ink,4)+
        path(`M${a} 145Q${c} 132 ${b} 145L${b-3} 163Q${c} 191 ${a+3} 163Z`,i%2?'#e4d5b9':red,ink,4)+
        line(`M${a+10} 156Q${c} 168 ${b-10} 156`,i%2?snow:'#ff8270',4);
    })+gleam('M203 70Q181 82 169 111M178 68L154 80',6)+dot(220,52,10,gold));

  add('rotor',mast+
    path('M79 153L103 113Q111 96 142 96L311 92Q342 99 365 154L333 179L125 180Z','#33a495')+
    tint('M86 152L356 149L331 175L125 176Z','#117369')+
    path('M132 100L158 82L280 82L314 98L308 123L124 122Z',milk)+
    line('M152 94H258M142 109H252',navy,6)+
    path('M115 132H311L317 145H106Z','#b8f5e1')+
    line('M118 152L53 152Q30 155 32 133Q36 119 51 126',ink,7)+
    group('translate(49 125) rotate(-35)',path('M0 -11H26V11H0Z',red)+line('M26 -6H42M26 6H42',ink,5))+
    dot(338,130,62,navy)+
    group('translate(338 130)',repeat(4,i=>group(`rotate(${i*90})`,
      path('M-7 0C-22 -22 -12 -48 9 -51Q32 -46 33 -29Q12 -26 9 2Z',blue,ink,3))))+
    dot(338,130,50,'none',steel,4)+dot(338,130,35,'none',milk,3)+
    line('M338 70V190M278 130H398M297 89L379 171M297 171L379 89',milk,3)+
    dot(338,130,17,red)+gleam('M331 124L337 122',4)+gleam('M120 159L141 159',4));

  // Wzór na obrusie biegnie wzdłuż krzywizny materiału.
  const check=(i,j)=>[Math.round(22+i*39+8*Math.sin(i*.68+j*.8)),Math.round(73+j*26+18*Math.cos(.82*i+j*.35))];
  const quilt=(i,j)=>'M'+[check(i,j),check(i+1,j),check(i+1,j+1),check(i,j+1)].map(p=>p.join(' ')).join('L')+'Z';
  add('cloth',spar+
    repeat(10,i=>line('M'+check(i,4).join(' ')+'q-6 7 -4 17',ink,6))+
    repeat(4,j=>repeat(10,i=>path(quilt(i,j),ink,ink,8)))+
    repeat(4,j=>repeat(10,i=>{
      const c=[milk,'#ff9682','#de3837'][(i%2)+(j%2)];
      return path(quilt(i,j),c,c,1);
    }))+line('M37 99L68 93L103 79L135 69M230 76L263 89',snow,4)+
    line('M206 150L237 159L277 157L309 142M67 158L96 147L123 139','#a23730',3));

  const feather=(x,y,n,w,h,f,rib)=>group(`translate(${x} ${y}) rotate(${n}) scale(${w/110} ${h/46})`,
    path('M0 0C-42 -19 -101 -16 -110 5Q-95 34 -49 27L-54 21Q-30 29 0 15Z',f,ink,4)+
    line('M-16 7L-90 6',rib,3));
  add('duck',
    path('M92 101Q162 67 259 78Q349 74 410 120Q372 175 244 181L107 158Z','#db9858')+
    repeat(5,i=>feather(222+i*25,131+i*6,27-i*10,215-i*17,59,i<3?'#8a5d48':'#9f7050','#e4b979'))+
    path('M83 62L228 100L331 132L250 152L121 110Z',milk)+
    path('M119 88Q149 73 176 78L292 131L233 145Q160 125 119 88Z','#226c77')+
    line('M146 90L177 107M182 95L211 116M219 110L247 124',blue,5)+
    path('M161 65Q199 46 281 63Q363 72 415 119L365 154L333 153L338 144L300 149L309 139L261 133L273 126L228 115L232 110L190 95Z','#df9a4f')+
    tint('M177 66Q243 40 347 90L268 80Z','#ffde8a')+
    line('M295 96Q320 111 341 115M239 88L269 108','#954331',5)+gleam('M366 103L389 118'));

  add('gyro',mast+legs+
    path('M42 110L27 64L58 65L86 103L198 137L198 160L44 124Z',gold)+
    line('M77 115L159 159L179 93L269 156L287 110',ink,11)+
    line('M77 115L159 159L179 93L269 156L287 110',red,5)+
    path('M141 118L168 86L242 86L266 122L235 143L169 142Z','#e7a245')+
    engineSlits(182,106)+bearing(240,114,21,teal)+
    path('M255 146Q315 152 307 91L326 95Q369 104 398 144Q390 185 265 172Z',gold)+
    glass('M310 89Q331 43 370 86L395 138L361 125L329 120Z','M324 90Q336 69 355 87')+
    line('M284 156Q342 165 376 146',red,9)+
    line('M74 113L144 131',snow,3)+fin(55,105,38));

  add('dune',spar+
    path('M21 136L218 42Q308 67 423 143Q329 118 227 189Q162 154 21 136Z',gold)+
    path('M21 136L218 42L227 189L162 159Z','#e6692d')+
    path('M22 135L218 42Q308 67 423 143Q321 99 219 84Z',red)+
    path('M24 134L218 67L419 142L218 85Z',milk,ink,3)+
    tint('M229 97L254 104L234 169L229 173Z',lemon)+
    tint('M186 111L209 100L203 165Z',gold)+
    line('M220 45L227 187M89 118L161 157M319 110L289 151',ink,5)+
    dot(277,119,15,'#e45822',brick,3)+
    tint('M241 156Q277 122 329 126Q310 128 287 146Z','#af4334')+
    line('M250 72L300 93',snow,5)+gleam('M105 102L156 79',4));

  add('sail',
    path('M46 156L311 30Q232 91 397 159Q234 198 46 156Z',milk)+
    tint('M65 150L231 93L249 136L218 139L118 145Z','#a8d7d4')+
    path('M76 131L316 36L187 129L116 147L38 145Z',snow)+
    path('M37 146L69 124L284 51L271 65L97 136Z',red)+
    path('M295 54Q272 102 380 155L325 164Q263 109 274 76Z',teal,ink,4)+
    line('M67 166L383 154M205 189L315 26',ink,13)+
    line('M67 166L383 154M205 189L315 26','#dc934f',6)+
    path('M307 32Q280 43 231 25L250 47L225 62L287 57Z',red)+
    group('translate(150 134) rotate(-17)',dot(0,-16,5,milk)+
      line('M0 -11V20M-11 -7H11M-19 6Q-15 19 0 20Q16 17 20 4',navy,5))+
    line('M83 150L89 169M99 150L106 171M194 155L212 172',milk,4));

  add('mixer',mast+
    path('M183 115L80 108L56 80L28 80L37 132L162 155Z',red)+
    line('M78 120L158 132',gold,7)+
    path('M150 123L172 83L264 81L301 98L339 100Q382 105 408 154L375 175L185 188L123 156Z',gold)+
    tint('M139 151L400 153L374 171L186 184Z','#d45724')+
    path('M162 119Q127 139 142 154L172 171L308 160L294 111Z','#ef6b2a')+
    path('M173 116H248V150H163Z',navy)+
    line('M181 128H235M176 139H232',steel,4)+
    glass('M288 100Q366 73 399 145L303 145Z','M311 110L346 109L365 119')+
    line('M335 97L347 146',ink,5)+gleam('M179 95L243 92',5)+
    path('M252 116L284 111L292 144L257 147Z',blue)+gleam('M271 122L270 136')+
    line('M78 112L63 88','#ffe495',4)+fin(57,114,37)+
    line('M273 169L349 165',milk,7)+dot(385,156,7,milk));

  // Jasne pióra albatrosa mają czarne obrzeża.
  add('alba',
    path('M22 85L110 77L198 112L315 111L418 150L294 177L168 170L87 136Z',navy)+
    path('M23 85Q151 42 273 87Q331 96 417 150L305 148Q232 121 161 124Z',snow)+
    path('M21 84L70 61L134 53L96 67L170 56L135 70L179 68L129 112Z',navy)+
    tint('M154 80Q265 61 363 131L269 110L209 107Z','#c7e9ef')+
    path('M86 134L163 107Q278 85 377 156Q274 194 155 169L177 158L116 157L146 144Z',milk)+
    path('M62 149L154 106L202 108L176 120L217 120L171 138L208 138L179 152L203 155L146 165L158 156L96 168L120 152L67 158L100 142Z',navy)+
    line('M201 154Q283 155 337 145M214 135L256 128','#94baca',4)+
    gleam('M245 117L292 125',6)+
    path('M336 138Q371 130 416 150L406 165L342 158Z',gold));

  add('dragon',mast+
    path('M60 108Q65 55 270 112L291 152L214 149Z',cyan)+
    path('M190 123Q143 84 78 88L136 111L104 94L125 87L169 115L176 95Z','none',teal,3)+
    line('M177 136L43 146',ink,18)+line('M177 136L43 146',cyan,9)+
    repeat(5,i=>group(`translate(${41+i*24} ${146-i*2})`,
      path('M-14 -7L2 -12L12 -7L13 7L2 12L-14 8Z',teal,ink,4)+gleam('M-6 -4L1 -6',3)))+
    path('M143 138Q161 88 197 84Q255 76 331 127L322 150Q280 190 190 169Z',teal)+
    tint('M172 145L298 131L288 153L265 165L193 163Z',navy)+
    path('M177 131Q39 153 89 188Q154 199 221 132Z',cyan)+
    line('M96 167L155 153L125 179L117 161M157 175L151 155L190 137',teal,3)+
    engineSlits(217,101)+gleam('M185 100L209 93')+
    path('M273 132Q310 59 387 99Q426 123 387 157L337 170L297 161Z',gold)+
    glass('M294 124L320 97Q335 87 351 94L346 137L305 145Z','M312 124L328 108')+
    glass('M355 93Q393 83 409 126L384 143L350 136Z','M365 104L381 109')+
    line('M326 157L359 153',navy,4));

  add('ray',
    path('M17 184Q103 126 186 60Q206 94 362 92Q382 104 418 128L389 131L417 152Q318 137 252 194Q174 118 17 184Z','#266188')+
    path('M24 179Q121 121 185 62Q193 116 345 94Q230 133 146 132Z',navy)+
    tint('M103 129L177 78L197 101Z',teal)+
    path('M41 174Q179 126 238 121Q281 116 326 130L252 195Q231 153 138 157Z','#1b96a1')+
    line('M98 150Q176 121 247 121L217 132L244 143L260 174L308 136',cyan,5)+
    repeat(6,i=>dot(132+21*i,143-2*i,3+1.3*(i%2),milk,'none'))+
    dot(354,115,10,gold)+dot(358,113,3,ink,'none')+
    line('M320 109L307 118M306 110L294 120M292 111L282 120',milk,3.5)+
    path('M153 154L159 169H179L188 154M278 168L306 167L315 147',navy));

  add('heli',mast+
    line('M181 164L169 194H335L322 162M149 194H342Q364 193 375 180',ink,10)+
    line('M152 193L339 193',steel,4)+
    path('M39 117L29 69L58 65L97 102L164 101L207 76L280 76L321 104Q382 96 411 149Q403 189 218 179Q165 178 130 140Z',snow)+
    tint('M41 113L33 71L55 69L86 103L63 102Z',red)+
    path('M40 118L154 106L207 81L277 81L288 97L181 109L153 148L121 134Z',red,ink,3)+
    tint('M173 163L395 142L406 149Q399 186 219 176Z',red)+
    engineSlits(203,109)+
    dot(56,112,39,red)+dot(56,112,29,navy)+
    group('translate(56 112)',repeat(7,i=>group(`rotate(${i*360/7})`,
      tint('M-3 -5L-9 -24L-1 -26L4 -9L3 -4Z',milk))))+
    dot(56,112,10,gold)+gleam('M29 96L34 88',4)+
    glass('M294 102Q380 83 407 146L299 148Z','M309 114L344 108L365 115')+
    line('M337 100L350 148',ink,6)+
    path('M242 111L282 104L287 148L246 148Z',blue)+gleam('M257 124L266 116')+
    dot(162,138,26,red)+line('M143 138H152L159 125L167 150L173 137H181',snow,5)+
    line('M322 165L370 159',gold,7)+dot(391,154,6,lemon));

  add('stork',
    path('M34 59Q141 33 263 68Q362 104 414 121L331 156L210 133L108 122Z',snow)+
    path('M20 74L96 80L39 56L145 65L109 45L213 54L171 68L136 99L218 117L118 115Z',navy)+
    line('M75 66L128 79M141 56L176 62',steel,4)+
    path('M38 129Q183 92 248 81Q329 77 400 134L342 158L287 188L184 151Z',snow)+
    tint('M222 102Q295 78 353 114L311 109L270 122L290 139L339 139L282 168L202 123Z','#b7d2df')+
    path('M206 89Q137 92 21 131L86 135L35 155L107 152L67 176L150 159L111 188L174 174L217 151L170 150L237 131L183 128L227 107L152 116Z',black)+
    line('M56 130L139 116M74 146L145 133M106 159L157 146',steel,3)+
    path('M204 149L247 131L345 137L411 122L393 150L314 171L247 180Z',red)+
    tint('M237 148L338 148L302 157L256 160Z',milk)+
    dot(334,127,7,ink)+gleam('M248 92L282 93'));

  add('condor',
    path('M21 45L125 71L107 44L193 71L191 50L292 83L421 123L291 170L91 126Z',navy)+
    tint('M41 60L132 82L140 96L111 89L109 107Z','#517994')+
    line('M131 60L188 88M203 67L259 87',cyan,6)+
    path('M36 116L140 110L120 92L216 110Q271 70 353 95L415 128L348 166L224 187L147 167L172 151L86 153L114 139Z','#52799d')+
    tint('M59 123L220 134L172 147L123 133L140 125Z',black)+
    tint('M187 154L285 127L234 174Z',navy)+
    path('M128 92L224 98L295 75L382 107L411 127L325 111L252 134L281 112L192 129L208 116Z','#ceeff4')+
    line('M194 110L291 86L342 97',snow,6)+
    path('M254 158L312 126L380 142L330 162L292 178Z',navy)+
    line('M281 155L314 139L352 145',cyan,6)+
    dot(310,131,12,blue)+dot(307,127,4,snow,'none'));

  add('omega_wing',
    path('M14 42L121 56L83 30L241 60L229 39L343 74L416 119L337 175L225 175L95 126Z',black)+
    path('M25 51L174 78L133 51L289 81L265 60L344 88L374 112L141 114Z',gold,ink,4)+
    tint('M67 65L229 98L191 71L309 93L285 75L355 102L138 111Z','#39607a')+
    path('M27 109L191 104L251 84L333 95L392 121L340 152L241 193L137 190L177 165L77 166L115 146Z',black)+
    path('M29 109L191 104L251 84L223 100L281 103L236 118L87 134Z',gold,ink,4)+
    path('M78 166L209 130L251 132L190 154Z',gold,ink,4)+
    path('M137 190L231 153L289 146L246 177Z',gold,ink,4)+
    line('M110 119L183 116M148 147L204 134M195 174L231 161',milk,5)+
    path('M221 126L302 81L348 90L409 114L384 144L350 132L279 180Z',gold)+
    path('M305 102L366 105L354 129L302 155L254 128Z',navy,ink,4)+
    path('M260 128L302 107L334 122L302 150Z','#2ad2d8',ink,4)+
    tint('M276 128L301 112L319 122L304 127Z',snow)+
    path('M325 92Q405 89 420 125L399 148L392 126L364 125Z',lemon)+
    path('M348 101L383 112L365 117Z',black,ink,3)+gleam('M358 98L379 101',4));
}
