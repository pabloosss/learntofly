import farmers from './farmers.mjs'

// Jednostki rysunku 440 × 260. Styk z torem na y=228, środek stóp na x=213.
// Wspólny kontur, koła i okucia. Podwozia i nadwozia mają własne sylwetki.
const ink='#25313b', milk='#fff4d2', hot='#e64938', mint='#1e988e', gold='#ffb638'
const path=(d,f='none',s=ink,w=5)=>`<path d="${d}" fill="${f}" stroke="${s}" stroke-width="${w}"/>`
const fill=(d,f)=>path(d,f,'none',0)
const line=(d,s=ink,w=4)=>path(d,'none',s,w)
const rect=(x,y,w,h,r,f,s=ink,width=5)=>`<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="${r}" fill="${f}" stroke="${s}" stroke-width="${width}"/>`
const dot=(x,y,r,f,s=ink,width=4)=>`<circle cx="${x}" cy="${y}" r="${r}" fill="${f}" stroke="${s}" stroke-width="${width}"/>`
const group=(tf,body)=>`<g transform="${tf}">${body}</g>`
const times=(n,fn)=>Array.from({length:n},(_,i)=>fn(i)).join('')
const bolts=(list,f=milk,r=4)=>list.map(([x,y])=>dot(x,y,r,f,ink,2.7)).join('')
// Podział na warstwy jest wspólny dla generatora atlasu i przeglądarki modeli.
const part=(kind,x,y,r,svg)=>`<g data-motion="${kind}" data-pivot="${x},${y},${r}">${svg}</g><!--end-part-->`
const wheel=(x,r,f=gold,tyre=false)=>part('wheel',x,228-r,r,group(`translate(${x} ${228-r}) scale(${r/40})`,[
 dot(0,0,38,'#384657',ink,4),
 fill('M-34 11 Q-6 39 29 -15 L34 -1 Q32 27 7 34 Q-25 39 -34 11',ink),
 line('M-31 -5 A31 31 0 0 1 -10 -29 M0 -31 L5 -30','#738595',4),
 tyre ? times(14,i=>group('rotate('+360*i/14+')',path('M-7 -32 L-4 -38 L5 -38 L8 -32','#53616b',ink,3))):'',
 dot(0,0,24,f,ink,3.8),
 fill('M-17 11 A21 21 0 0 0 17 11 Q2 21 -17 11','#955038'),
 line('M-16 -7 Q-11 -18 1 -17',milk,4.2),
 // Kontrastowy klin i otwory w feldze pokazują kierunek obrotu również w miniaturze.
 path('M-3 -23 L4 -23 2 -10 -3 -10Z',milk,'none',0),
 ...[15,105,195,285].map(deg=>group('rotate('+deg+')',dot(0,16,3.8,ink,'none'))),
 line('M-32 10 L-30 15',gold,4),
 dot(0,0,9,'#bbc7c4',ink,4.8),
 dot(-2,-3,3.1,milk,'none',0)
].join('')))
const brace=(d,hue,thick=15)=>line(d,ink,thick+9)+line(d,hue,thick)
const lens=(x,y,r=14)=>dot(x,y,r,gold)+dot(x-2,y-2,r*.59,milk,'none',0)
const peg=(x,y)=>dot(x,y,6,'#a5bac4',ink,3)+line(`M${x-2} ${y+2} l4 -4`,ink,2.3)
const twinkle=(x,y,r)=>part('shine',x,y,0,group(`translate(${x} ${y}) scale(${r/10})`,fill('M0 -10 L3 -3 9 0 3 3 0 10 -3 3 -9 0 -3 -3Z',milk)))
export default function vehicles(draw){
 // Deska z płotu. Ostry koniec sztachety i odłażąca farba.
 draw('plank',[
 path('M80 179 L63 138 77 142 86 170 112 180Z','#927666'),
 path('M50 144 L77 132 82 140 53 153Z','#b5c3c4',ink,4),
 part('sprig',313,167,0,[
 path('M313 172 Q300 126 262 134 Q268 170 313 172 Q313 125 364 110 Q360 157 313 172Z','#9ed53e',ink,5),
 line('M278 144 L312 167 314 186 M346 129 L312 166','#347543',4)
 ].join('')),
 path('M23 171 L65 166 53 160 363 159 419 185 383 219 41 226 27 209 44 204 22 194 51 191Z','#bc6539'),
 path('M23 171 L65 166 53 160 363 159 419 185 368 195 36 195 51 190Z','#efa94d',ink,4),
 fill('M35 173 L69 167 360 162 391 175 353 169 68 174 48 181Z','#ffe193'),
 fill('M96 163 L145 162 129 168 166 169 148 179 110 181 125 185 62 185 92 174 78 171Z','#259b92'),
 fill('M279 162 L356 162 405 182 352 175 376 183 306 182 329 171 271 170 301 167Z','#47b7a3'),
 fill('M39 209 L76 216 301 212 375 213 412 191 381 217 43 223Z','#864332'),
 line('M51 201 L125 199 113 205 152 205 M191 201 Q274 206 290 199 M312 206 L368 201','#743f2a',3),
 line('M171 174 L195 174 Q216 163 240 173 L265 173 M189 181 L295 180 M351 174 L363 174','#a05a32',3),
 line('M68 185 L105 183 M164 186 L225 186 M319 186 L353 186',milk,3.5),
 ...[92,305,352].map(x=>peg(x,176)),
 path('M355 159 L369 158 421 184 384 220 362 220 394 186Z','#9bb9bd',ink,4),
 line('M370 165 L404 182 M382 207 L396 193',milk,4),
 ...[76,87,98].map((x,i)=>group('rotate(-10 '+x+' 182)',rect(x,160,11,65,5,'#ffde82',ink,3.5)+line('M'+(x+3)+' 169 v17',milk,3))),
 path('M193 193 Q201 174 217 173 L211 184 Q220 180 228 182 L221 189 239 191 Q220 210 198 201Z','#fff2c2',ink,3),
 line('M148 218 L159 214 169 217 166 210 M43 218 L66 218','#e8974c',3)
 ].join(''))
 // Skrzynka po jajach. Drewniane okucia i emaliowany szyld.
 draw('box',[
 path('M88 164 L342 167 364 172 344 197 98 202Z','#65422f'),
 wheel(329,27),wheel(113,28),
 path('M46 96 L345 85 398 110 378 182 76 189Z','#a45a36'),
 path('M46 96 L345 85 398 110 101 122Z','#ffd186'),
 path('M73 100 L341 93 367 104 109 113Z','#663b2b',ink,3),
 part('eggs',105,106,0,[
 path('M80 113 Q69 68 92 53 Q121 43 126 107Z','#fff2c7',ink,4),
 path('M92 112 Q95 70 128 67 Q145 75 147 106Z','#f4be74',ink,4),
 fill('M89 68 Q107 52 114 77 Q97 66 89 87Z','white')
 ].join('')),
 part('eggs',334,97,0,[
 path('M299 104 Q310 43 340 51 Q359 54 359 98Z','#fff3ca',ink,4)
 ].join('')),
 path('M46 95 L103 111 396 99 379 185 76 192Z','#ef9d4c'),
 path('M46 95 L103 111 112 191 76 192Z','#b96c37',ink,4),
 line('M63 139 L108 152 386 142','#72412a',4),
 line('M107 117 L383 105 M127 158 L279 152 M66 104 L94 112','#ffdb83',5),
 line('M159 128 L233 125 M191 135 L210 133 M282 134 L303 133 320 128 337 129 M165 174 L189 170 209 171 M320 169 L355 167','#9d562d',3),
 path('M102 107 L132 105 145 192 115 194Z M352 98 L383 96 367 187 337 189Z','#ffbf65',ink,4),
 bolts([[120,123],[128,177],[365,113],[354,173]]),
 path('M226 156 Q222 131 246 118 Q273 124 274 154 Q272 177 249 178 Q230 180 226 156Z','#fff6da',ink,4),
 dot(249,157,12,gold,'#ca722d',3),dot(245,153,3,'white','none'),
 path('M186 159 L149 142 154 165 186 172 M302 164 L325 143 326 166Z','#fdf0be',ink,3),
 line('M155 151 L179 163 M314 161 L324 152','#d97939',3),
 line('M211 147 L200 140 M284 146 L295 137 M287 154 L304 153',ink,3)
 ].join(''))
 // Hulajnoga z dzwonkiem i poprowadzoną linką hamulca.
 draw('scoot',[
 wheel(78,36,hot),wheel(366,36,hot),
 line('M318 48 C390 47 348 120 381 168',ink,4),
 brace('M289 190 L349 148 366 192','#b9cac8',13),
 brace('M349 151 L313 51',mint,17),
 line('M321 65 L342 125','#85e3cf',4),
 group('rotate(-19 346 143)',rect(333,113,26,38,5,gold,ink,4)+line('M339 122 L339 141',milk,3)),
 path('M36 178 Q71 120 118 180 L296 176 329 145 344 160 306 206 114 210 Q90 151 36 178Z',mint),
 fill('M125 183 L292 179 310 170 301 189 128 194Z','#6de3c8'),
 line('M57 162 Q86 146 106 174 M140 185 L203 184',milk,4),
 path('M199 181 L221 174 213 185 244 182 201 201 208 191 179 194Z',gold,ink,3),
 brace('M271 47 L347 45','#8cabb1',11),
 rect(254,35,52,22,9,hot),rect(332,33,30,22,9,hot),
 line('M265 41 L288 41 M338 40 L351 40',milk,3.5),
 peg(365,191),
 path('M140 183 L161 182 148 201 127 202 M243 182 L268 181 254 198 232 199Z','#fff5dc',ink,3),
 line('M281 45 L269 45 M345 45 L352 45',ink,4),
 part('bell',319,37,0,[
 path('M276 32 Q283 18 297 17 M347 24 L357 30',gold,4),
 path('M302 37 Q300 7 327 18 Q338 21 337 36Z',gold,ink,4),
 dot(317,14,4,milk,ink,3),line('M309 29 L314 23',milk,4)
 ].join('')),
 ].join(''))
 // Taczka. Misa z przetłoczeniem i łataną emalią.
 draw('cart',[
 brace('M103 113 L159 220 205 219 239 168','#7c9a9a',10),
 brace('M39 84 L339 183','#e0a154',15),
 group('rotate(18 60 89)',rect(19,77,82,24,10,'#954529')+line('M32 84 L81 84','#f8b864',4)),
 path('M96 82 L402 93 319 162 Q295 182 257 175 L148 143Z',hot),
 fill('M119 103 L149 142 255 172 Q298 181 324 153 L368 115 Q282 180 159 121Z','#ac3032'),
 fill('M144 100 L362 106 338 126 171 121Z','#ff7750'),
 path('M87 73 L402 87 Q423 88 413 102 L390 115 99 99Z','#f05339'),
 line('M101 81 L323 90 M337 91 L370 93','#ffde99',4),
 path('M259 125 L273 114 298 119 287 148 260 144Z','#f3ac52',ink,3),
 bolts([[272,123],[282,139]],ink,2.1),
 path('M107 74 Q113 28 146 40 L158 60 Q171 18 204 40 L236 67 Q273 31 306 61 L311 82Z','#a76b3c',ink,5),
 path('M270 58 Q273 26 301 26 Q296 51 270 58Z M271 57 Q244 50 246 28 Q270 30 271 57Z','#90c53e',ink,4),
 line('M130 55 L140 63 M179 50 L195 43 M247 67 L261 60','#f5ae56',6),
 line('M187 124 L214 129 M203 117 L236 124','#f7956d',4),
 part('scoop',136,100,0,[
 path('M93 99 Q130 99 142 116 L153 125 159 107 173 110 157 97Z','#98c64e',ink,3)
 ].join('')),
 wheel(351,46,'#ffb638',true),brace('M283 169 L350 183','#aebfc0',10),peg(350,183)
 ].join(''))
 // Narty. Dwie różne okleiny, drewniane rdzenie i świeży wosk.
 draw('ski',[
 path('M23 147 L313 140 Q366 140 374 100 Q391 105 386 127 Q370 166 324 172 L44 180Z',mint),
 line('M40 153 L305 148 Q370 147 375 119','#96eadb',5),
 path('M73 181 L304 174 Q381 169 389 131 Q409 113 416 136 Q406 214 310 225 L47 226 31 202Z','#ab3233'),
 path('M49 177 L316 169 Q373 163 389 131 Q408 113 416 136 Q389 196 292 201 L34 204 20 191Z',hot),
 line('M42 188 L292 179 Q377 177 393 146','#ff9471',6),
 line('M61 218 L297 216 Q374 213 395 168','#ffbd5b',5),
 part('runner',200,181,0,[
 ...[155,245].map(x=>group(`translate(${x} 165)`,path('M-25 22 L-18 -14 Q4 -29 25 -17 L27 15 13 18 10 -2 -5 -1 -11 22Z','#4a6179')+line('M-11 -12 L13 -14','#c4d2d6',4)+peg(-15,14)))
 ].join('')),
 path('M211 218 L224 208 246 208 238 218 M248 218 L261 208 285 208 277 218Z','#ffde82','none'),
 path('M308 177 L331 149 342 163 357 126 375 155 359 171Z',milk,ink,3),
 path('M47 176 Q62 164 83 178 Q116 171 119 186 L103 186 Q101 213 87 209 L81 189 66 187 Q61 206 55 198Z','#ffe390',ink,3),
 twinkle(113,144,12),twinkle(132,118,8),twinkle(375,91,9)
 ].join(''))
 // Wózek pocztowy. Znaczek z lakiem i pasiasta listwa.
 draw('race',[
 brace('M70 123 L46 40','#d0b180',8),
 part('flag',53,48,0,[
 path('M51 74 Q37 75 13 66 L29 45 12 22 Q33 31 61 19 L74 55 Q55 58 51 74Z',hot,ink,4),
 line('M29 32 L55 28 M38 45 L57 42',milk,4)
 ].join('')),
 path('M119 110 L305 86 305 58 Q327 63 342 93 L378 108 343 153 103 156Z','#cf9639'),
 part('letter',337,97,0,[
 path('M291 86 L353 39 381 96 320 116Z','#fff2ce',ink,4),
 line('M294 86 L340 82 353 39 M331 82 L322 104 M342 82 L375 92',ink,3)
 ].join('')),
 path('M91 166 L359 156 347 200 89 199Z','#5a788b'),
 wheel(102,34,hot),wheel(335,34,hot),
 path('M48 94 Q117 86 126 107 L326 107 Q391 81 396 117 L371 183 75 188Z','#307aaa'),
 fill('M59 111 L119 114 121 173 77 176Z M259 113 L382 112 372 122 267 124Z','#5eafc9'),
 fill('M61 132 L85 168 375 163 369 180 77 185Z','#204270'),
 path('M52 95 L385 91 380 110 54 116Z',milk,ink,4),
 times(10,i=>fill(`M${60+i*32} ${98-i*.4} l15 0 -7 15 -14 0Z`,i%2?'#3273a7':hot)),
 line('M79 135 L164 135 M256 133 L346 133 M114 147 L304 146','#ffc434',6),
 group('rotate(-5 216 145)',rect(159,119,99,53,4,milk,ink,4)+line('M160 121 L211 150 258 122 M164 168 L195 141 M254 168 L229 140',ink,3.8)+dot(209,148,10,hot,ink,3)),
 lens(383,147,12),bolts([[95,173],[331,172]])
 ].join(''))
 // Kosiarka z kolektorem wydechowym i brzuchem noża.
 draw('mower',[
 brace('M144 168 L84 57 40 48','#99b2bf',10),
 group('rotate(13 64 54)',rect(26,41,57,23,9,'#35424a')+line('M39 48 L68 48','#9eabb3',4)),
 line('M78 56 C93 119 50 176 169 147',ink,3),
 path('M51 118 L101 116 156 161 145 198 61 197Z','#57636b'),
 line('M65 132 L96 129 M69 145 L109 141 M72 157 L120 153','#9eacac',4),
 rect(126,161,256,47,12,'#7f322d'),
 path('M76 164 L155 151 221 151 271 140 371 145 407 191 65 192Z','#69b644'),
 fill('M86 168 L217 158 254 163 330 155 375 155 388 177 83 178Z','#a7d84f'),
 line('M151 167 L210 163','#e6fb8f',5),
 part('engine',300,151,0,[
 path('M175 161 L228 161 218 185 157 187Z','#ffe16b',ink,3),
 ...[0,1,2].map(n=>line('M'+(181+14*n)+' 165 l-9 17',ink,5)),
 brace('M264 139 L246 86 218 74','#b4c8cb',17),
 path('M226 81 L185 77 192 44 235 62Z','#94a6aa'),
 line('M200 55 L221 66',milk,4),
 rect(239,96,124,62,12,'#445760'),
 rect(263,81,91,61,8,'#94a6aa'),
 rect(289,56,48,20,6,'#414857',ink,4),
 path('M244 112 L243 88 Q247 66 284 66 L348 69 Q374 73 374 116Z',hot),
 line('M254 89 Q258 76 279 76 L329 78','#ffbd6d',5),
 ...[296,315,334].map(x=>line(`M${x} 97 l8 -9`,ink,6)),
 line('M268 125 L347 125 M275 139 L333 139',ink,5)
 ].join('')),
 wheel(112,40,gold,true),wheel(351,32,gold,true),
 part('straw',157,200,0,[
 path('M146 201 L131 182 155 197 154 173 170 196 189 184 174 207Z','#b7dd47',ink,3)
 ].join('')),
 ].join(''))
 // Wanna na płozach. Kaczuszka, kurki mosiężne i piana.
 draw('sled',[
 brace('M104 180 L94 211 M338 180 L351 210',gold,16),
 path('M35 204 Q166 212 365 204 L403 183 Q420 184 404 203 Q381 228 345 226 L71 226Z',mint),
 line('M69 214 L346 214 380 207','#a9ebe3',5),
 brace('M335 121 L335 64 Q335 27 304 31 Q276 32 284 63',gold,13),
 line('M331 74 L331 50 Q330 35 314 35',milk,3.8),
 rect(272,56,27,13,5,'#ffb03a',ink,4),
 brace('M335 82 L366 81','#ba772d',8),
 dot(367,81,11,hot),line('M363 79 L371 79',milk,3),
 part('drop',283,77,0,[
 path('M282 76 Q299 92 286 99 Q273 100 282 76Z','#53c8dc',ink,3)
 ].join('')),
 ...[[70,92,28],[97,96,17],[158,108,22],[297,105,24],[339,105,16]].map(([x,y,r])=>dot(x,y,r,'#e1faff',ink,3.5)),
 path('M48 105 Q76 199 134 194 L321 190 Q376 188 397 104Z','#fffbe9'),
 fill('M60 124 Q76 186 134 191 L322 187 Q365 185 386 120 L370 130 Q340 170 281 170 L153 173 Q105 173 87 124Z','#9ed1dd'),
 path('M45 95 Q226 115 396 90 Q421 95 404 112 Q219 144 43 117 Q23 110 32 99Z','#eff9f7'),
 line('M101 120 Q214 135 373 114','#87bcc7',4),
 part('duck',130,98,0,[
 path('M117 103 Q95 94 102 73 L86 66 104 61 Q119 35 138 54 Q146 62 140 73 L170 69 Q168 98 146 105Z',gold,ink,4),
 path('M85 65 L101 60 105 71 93 73Z','#ff773e',ink,3),
 dot(118,62,4,ink,'none'),line('M119 83 Q137 97 151 80','#c76722',4)
 ].join('')),
 line('M83 153 Q111 177 140 175 M344 152 L357 136','#74b3c5',5),
 path('M258 107 L305 105 316 179 269 182Z',hot,ink,4),
 line('M270 151 L309 149 M272 163 L311 160',milk,6),
 part('bubbles',58,45,0,[
 dot(58,45,11,'#cff6f6',ink,3),dot(73,24,5,milk,ink,3)
 ].join('')),
 dot(89,70,6,'white','none'),twinkle(190,150,13)
 ].join(''))
 // Ciągnik. Wysokie opony z bieżnikiem i osobna maska.
 draw('tractor',[
 rect(114,152,247,44,5,'#506770'),
 brace('M178 157 L265 156','#cc8a42',18),
 brace('M345 96 L345 32 363 24','#586d7b',12),
 rect(330,37,30,43,9,'#657787'),
 line('M338 45 L338 65','#acc4cb',4),
 brace('M132 108 L140 49',gold,9),
 rect(117,49,49,11,4,'#3f505f',ink,3),
 path('M157 133 L148 110 192 76 209 80 192 89 173 121Z','#7e482c',ink,4),
 part('beacon',141,41,0,[
 rect(123,28,38,28,9,'#fd9235',ink,4),
 line('M133 36 L149 36',milk,4)
 ].join('')),
 path('M66 102 Q115 58 173 107 L202 133 246 135 250 98 374 95 379 159 168 167Z','#32a174'),
 rect(184,134,75,18,6,'#6a4130',ink,4),
 path('M241 87 L356 81 Q387 81 388 104 L384 155 238 154Z','#84b438'),
 fill('M245 125 L374 120 381 150 241 150Z','#3d8b45'),
 line('M252 99 L317 95','#e1ef8c',5),
 rect(348,95,34,56,7,'#384a4e',ink,4),
 times(4,i=>line(`M355 ${105+i*12} h19`,'#a6babb',4)),
 line('M248 114 L341 109',gold,7),
 ...[256,270,284,298].map(x=>line(`M${x} 138 l5 -11`,ink,5)),
 lens(381,115,14),rect(362,156,49,21,5,'#536374'),
 path('M240 162 L365 162 382 184 249 183Z','#32494f',ink,4),
 ...[0,1,2].map(i=>line('M'+(255+i*21)+' 183 v-14','#f7a93e',6)),
 wheel(110,77,gold,true),wheel(333,43,gold,true),
 path('M36 116 Q92 42 175 92 L198 124 181 130 Q115 59 44 127Z','#87bf45'),
 line('M62 100 Q103 70 148 89','#cdf584',5)
 ].join(''))
 // Wagonik. Górniczy kilof na tarczy, ruda i żelazne nity.
 draw('rail',[
 rect(66,149,306,55,12,'#405365'),
 ...[113,329].map(x=>part('wheel',x,192,36,group('translate('+x+' 192)',dot(0,0,34,'#8a9eae',ink,4)+dot(0,0,25,'#4c6070')+times(5,i=>group('rotate('+i*72+')',line('M0 6 V22','#b7d5da',6)))+dot(0,0,10,'#b4c7cc',ink,4)))),
 part('ore',111,78,0,[
 path('M76 90 L64 66 86 43 114 52 132 28 151 33 170 73 195 88Z','#30404d'),
 path('M90 69 L102 52 121 60 124 78Z M124 51 L138 32 148 39 150 56Z','#648191',ink,3)
 ].join('')),
 part('ore',318,78,0,[
 path('M263 86 L290 62 305 58 336 28 374 41 357 87Z','#52687a'),
 path('M308 61 L323 21 353 34 343 78Z M282 74 L269 43 296 35 314 76Z',gold,ink,4),
 fill('M277 46 L292 41 300 58 290 63Z M325 29 L344 36 326 58Z','#ffeb86')
 ].join('')),
 path('M36 77 L402 80 361 175 91 179Z','#607c91'),
 fill('M49 89 L387 93 380 106 86 110 112 149 363 145 355 171 95 175Z','#405062'),
 path('M35 69 L403 70 Q413 70 410 79 L405 96 37 96 28 78 Q26 70 35 69Z','#94a6ad'),
 line('M42 79 L117 79 M148 79 L345 80','#c6d6d8',5),
 path('M92 93 L123 94 156 175 128 178Z M316 95 L346 96 318 174 288 174Z','#a0b6bc',ink,4),
 bolts([[71,83],[376,84],[111,108],[135,163],[326,109],[309,160]],'#435667'),
 ...[0,1,2].map(i=>fill('M'+(144+15*i)+' 107 l12 0 7 15 -12 0Z',i%2?ink:gold)),
 line('M274 150 L295 149 M158 156 L176 156','#869ea9',4),
 path('M221 87 L275 130 226 179 168 134Z',gold,ink,4),
 line('M206 151 L233 119 M208 110 Q237 105 247 137',ink,9),
 line('M208 109 Q226 106 237 118',milk,3.8),
 twinkle(363,24,12)
 ].join(''))
 // Kurnik GT. Trzy kolektory, lotka, komin i szachownica.
 draw('drag',[
 brace('M106 137 L73 62','#586676',12),
 part('spoiler',78,63,0,[
 path('M21 43 L103 49 129 75 37 70Z',hot),
 line('M41 56 L96 60',milk,4),
 path('M26 41 L44 32 60 50 46 58Z','#e84232',ink,4)
 ].join('')),
 part('engine',181,143,0,[
 ...[0,1,2].map(j=>group(`translate(${j*27} ${j*5})`,path('M169 159 L137 98 157 91 202 154Z','#9fb6bf',ink,4)+path('M134 107 L127 90 155 79 168 92Z','#d4e4e6',ink,4)+line('M141 95 L155 90',ink,5)))
 ].join('')),
 path('M52 157 L125 111 203 147 268 146 293 124 Q343 125 411 178 L411 200 118 201Z',hot),
 fill('M156 191 L171 175 356 160 405 182 406 196Z','#a72e30'),
 path('M252 151 L300 94 329 99 321 137Z','#87c9dd',ink,4),
 line('M284 131 L301 109',milk,6),
 fill('M169 175 L248 166 232 177 319 164 280 187 159 195Z','#ffb438'),
 line('M298 138 Q340 135 373 158','#ffba7d',5),
 ...[0,1].map(r=>group(`translate(${202+r*9} ${148+r*10}) rotate(-4)`,times(7,i=>rect(10*i,0,10,10,0,(r+i)%2?milk:ink,'none',0)))),
 rect(371,189,49,15,4,'#596878',ink,4),
 path('M308 165 L354 164 368 177 305 180Z','#3c4259',ink,3),
 line('M336 171 L353 171',milk,4),
 wheel(110,62,hot),wheel(350,36,'#ffb22e'),
 path('M38 157 Q63 86 145 106 Q171 113 184 147 L169 157 Q106 78 47 166Z',hot,ink,4),
 line('M59 139 Q91 104 135 119',milk,5),
 lens(391,175,10)
 ].join(''))
 // Bocian Express. Ptasie czoło lokomotywy i korbowód.
 draw('express',[
 path('M64 148 L350 145 402 207 327 197 80 197Z','#304858'),
 path('M38 124 L28 42 100 74 119 133Z',milk),
 path('M42 119 L29 45 53 53 75 116Z','#304858',ink,4),
 path('M310 115 L365 116 405 197 367 198Z',hot),
 line('M355 139 L384 188 M347 154 L368 190',milk,4),
 rect(46,111,279,65,21,'#2b8a90'),
 wheel(101,38,hot),wheel(197,38,hot),wheel(295,38,hot),
 part('piston',197,190,38,[
 brace('M102 191 L198 192 296 190','#e2ba6f',9),
 peg(101,191),peg(197,192),peg(295,190)
 ].join('')),
 path('M57 69 L117 68 171 124 253 124 Q278 43 325 55 Q361 58 365 98 L340 153 85 155Z','#fff6da'),
 fill('M67 83 L99 82 146 133 278 133 Q311 127 324 86 L361 100 338 150 87 152Z','#aad7dc'),
 path('M91 96 Q134 95 189 149 L145 148 154 157 106 141 116 151 67 111 102 121Z','#fff8e6',ink,4),
 fill('M78 117 L98 126 116 144Z M102 104 L124 112 142 142Z','#354a58'),
 path('M332 97 L421 126 349 130 328 118Z',hot),
 line('M338 113 L394 123','#8b3231',3),
 path('M292 76 Q305 62 326 80 L314 109 282 106Z','#32798b',ink,4),
 line('M293 94 L305 79','#93eeee',4),
 dot(332,83,8,ink),dot(334,80,3,'white','none'),
 rect(64,151,284,14,5,hot,ink,4),
 line('M181 131 L248 131',milk,3)
 ].join(''))
 // Omega. Rozwidlone złote ramiona i dwie napięte taśmy.
 draw('omega_car',[
 path('M50 155 L25 79 56 60 120 114 292 147 358 114 414 130 359 207 67 209Z','#253957'),
 path('M258 154 L341 27 369 37 316 144Z','#f1a42d'),
 line('M306 94 L342 39',milk,6),
 part('flex',206,70,0,[
 brace('M70 101 L343 38','#28cde4',10),
 line('M76 98 L347 34','#f2ffc3',4)
 ].join('')),
 path('M28 153 L88 126 142 137 161 152 329 143 396 117 419 138 350 199 86 199Z','#2e4b75'),
 fill('M43 149 L116 150 172 175 316 158 298 189 84 193Z','#1b293e'),
 path('M29 79 L59 59 100 99 68 134Z','#d78725'),
 path('M25 67 L60 55 96 78 39 105Z',gold),
 line('M38 72 L61 63 78 74',milk,5),
 part('flex',220,78,0,[
 brace('M63 92 L388 68','#30e3f0',10),
 line('M81 87 L386 64','#c4fffe',4)
 ].join('')),
 path('M302 146 L373 58 404 70 359 166Z',gold),
 fill('M375 66 L392 75 352 157 338 147Z','#cc7418'),
 line('M322 135 L374 72',milk,5),
 path('M357 71 L369 45 417 61 406 92Z','#455c94'),
 lens(387,70,15),dot(388,70,7,'#71f1ee',ink,3),
 line('M157 161 L277 158','#62eff2',5),
 path('M57 202 L322 192 405 168 351 223 97 226Z','#203650'),
 path('M165 210 L305 203 369 183 339 209 194 216Z','#49ecef',ink,3),
 ...[0,1,2].map(i=>fill(`M${178+32*i} 173 l17 -1 10 8 -11 9 -17 0 11 -9Z`,gold)),
 ...[110,324].map(x=>part('wheel',x,187,41,group(`translate(${x} 187)`,dot(0,0,39,'#194161')+dot(0,0,30,'#49ecef')+dot(0,0,20,'#253957')+path('M-12 0 L0 -12 12 0 0 12Z',gold,ink,3)+line('M-24 -9 L-17 -17',milk,4)))),
 twinkle(308,44,12),twinkle(394,107,9)
 ].join(''))
 farmers(draw,{ink,milk,hot,mint,gold,path,fill,line,rect,dot,group,times,bolts,wheel,brace,lens,peg,twinkle,part})
}
