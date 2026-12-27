// Pojazdy pośrednie. Koła mają wspólną linię styku z torem na y=228.
export default function farmers(draw, tools) {
 const {ink,milk,hot,mint,gold,path,fill,line,rect,dot,group,times,bolts,wheel,brace,lens,peg,twinkle,part}=tools

 // Bolid z beczki. Dębowe klepki, stalowe obręcze i lotki ze starego dwupłatowca.
 draw('barrel',[
  brace('M98 183 L345 187','#4b5864',19),
  part('vane',106,102,0,[
  path('M76 117 L22 30 Q55 21 82 32 L152 104Z',gold),
  fill('M33 36 L71 37 124 94 82 90Z','#ffdf53'),
  path('M39 59 L96 55 110 70 48 73Z',hot,ink,3),
  line('M32 35 Q56 29 75 36',milk,4),
  ].join('')),
  brace('M128 153 L90 128 43 130','#9ab0ba',18),
  rect(34,114,22,32,5,'#c7d5da',ink,4),
  line('M38 121 L38 139 M70 127 L84 126',ink,4),
  path('M276 101 L310 63 Q333 50 348 71 L353 104Z','#56b7ca'),
  line('M302 83 L317 68 M321 81 L329 72','#c7f7ee',5),
  path('M81 105 Q222 72 354 101 Q400 151 353 187 Q212 211 84 179 Q60 145 81 105Z','#cb7138'),
  fill('M84 109 Q225 77 351 104 L366 125 Q237 104 73 127Z','#ffbf62'),
  fill('M75 132 Q235 112 366 130 L369 151 Q202 146 74 157Z','#f59c46'),
  fill('M79 164 Q209 189 363 169 L351 184 Q213 208 87 176Z','#92452d'),
  line('M74 130 Q209 105 371 127 M74 156 Q201 143 375 154 M87 174 Q244 184 368 171','#823d27',3.6),
  line('M149 104 Q206 93 269 98 M174 135 L215 130 M287 165 L314 167','#ffe3a2',4),
  line('M151 146 L172 142 184 144 202 139 M253 113 L279 109 290 112 310 109 M166 167 L197 169','#ac4d2a',3),
  path('M136 93 L273 89 286 100 131 104Z','#a3482e',ink,4),
  path('M101 98 L132 93 Q108 146 134 191 L104 186 Q79 150 101 98Z M304 90 L331 94 Q356 142 335 192 L308 196 Q331 157 304 90Z','#7394a9'),
  line('M108 104 L123 102 M312 98 L325 100 M322 116 L327 137','#dbf1ed',5),
  bolts([[107,121],[323,110],[330,153],[321,181]],milk,4),
  path('M348 100 Q382 97 402 137 L409 148 Q396 185 351 188 Q380 146 348 100Z',hot),
  fill('M366 107 Q391 117 400 139 L376 131Z','#ff9874'),
  path('M383 125 L406 126 Q423 135 420 150 L389 154Z',gold,ink,4),
  line('M391 132 L405 133',milk,4),
  path('M79 155 L25 88 Q40 82 66 86 L172 129 139 149Z',gold),
  fill('M36 91 L67 91 146 126 78 128Z','#ffe559'),
  line('M48 98 L71 123 M67 101 L83 118',hot,6),
  path('M180 125 L141 111 164 148 196 152Z M257 133 L291 114 275 148 252 156Z',milk,ink,4),
  dot(219,147,38,milk,ink,5),
  path('M199 125 L241 125 219 169 203 169 221 138 201 138Z',hot,ink,3),
  wheel(102,50,mint),wheel(349,35,mint),
  path('M45 163 Q81 102 145 140 L160 155 150 164 Q104 115 56 170Z',gold,ink,4),
  line('M65 149 Q92 125 127 139',milk,4),
  peg(147,154)
 ].join(''))

 // Ciuchcia z czajnika. Zagięty dzióbek odprowadza parę za pojazd.
 draw('kettle',[
  path('M104 162 L356 164 409 214 362 207 321 183 97 194Z','#435568'),
  path('M341 155 L367 154 414 211 358 205 330 174Z',hot),
  line('M355 166 L372 193 M370 171 L387 196',milk,5),
  line('M353 205 L418 212',ink,9),line('M353 205 L418 212','#e29a42',4),
  path('M125 162 C54 141 88 71 33 65 L60 39 C117 38 86 103 162 95Z',gold),
  fill('M105 145 C77 109 93 70 58 54 C110 55 74 103 137 117 L129 150Z','#cf6a2a'),
  line('M65 48 Q80 48 84 66 M90 78 Q95 103 111 107',milk,5),
  group('rotate(-45 47 52)',rect(22,42,50,20,7,'#e4862a',ink,4)+line('M30 48 L63 48',milk,4)),
  // Porcelanowy uchwyt z mosiężnymi obejmami.
  brace('M290 92 C347 -5 419 82 344 139','#bb782e',21),
  brace('M301 74 C346 4 406 70 359 119','#394650',25),
  line('M306 73 Q346 19 374 66','#748c9a',5),
  path('M292 76 L311 87 301 104 279 92Z M346 110 L369 125 359 140 332 127Z',gold,ink,4),
  rect(62,153,298,37,8,'#743738'),
  wheel(115,39,hot),wheel(206,39,hot),wheel(297,39,hot),
  path('M114 167 Q80 144 114 111 Q187 66 288 98 Q340 103 347 154 L333 173Z',mint),
  fill('M105 132 Q121 96 211 97 Q291 92 320 120 Q231 106 174 124Z','#62d5bd'),
  fill('M108 148 Q213 169 339 132 L342 153 330 168 115 162Z','#135871'),
  line('M117 126 Q133 112 152 110 M161 108 L169 106',milk,5),
  path('M86 162 L350 158 357 173 81 178Z',gold,ink,4),
  line('M95 168 L183 166 M249 165 L316 164',milk,3.8),
  path('M127 102 Q138 89 153 90 L277 90 Q299 92 303 104Z',gold,ink,4),
  line('M145 96 L276 95',milk,4),
  group('rotate(-8 123 82)',rect(118,66,13,39,4,'#a55a28',ink,4)+dot(124,66,14,hot)+dot(120,62,4,milk,'none',0)),
  line('M119 143 L184 142 M235 141 L318 136',gold,6),
  bolts([[103,169],[322,167],[145,143],[280,139]],ink,3.4),
  lens(338,135,17),
  dot(210,136,35,gold,ink,5),dot(210,136,26,milk,ink,4),
  line('M191 139 L195 139 M196 123 L199 126 M210 117 L210 121',ink,3),
  line('M220 120 Q229 125 229 138',hot,4),
  part('needle',210,136,0,[
  path('M206 141 L210 116 214 141Z',hot,ink,2.4),dot(210,136,5,ink,'none'),
  ].join('')),
  twinkle(293,124,10)
 ].join(''))

 // Kombajn odrzutowy. Snop żyta wystaje za osłonę turbiny.
 draw('reaper',[
  rect(82,146,224,45,11,'#3c5956'),
  brace('M261 158 L337 198 411 200','#557444',20),
  path('M281 172 L356 197 426 189 399 218 316 212Z',hot,ink,5),
  line('M320 202 L395 209','#ffab61',5),
  part('straw',128,92,0,[
  ...[-41,-16,11].map((deg,i)=>group(`translate(${109+17*i} 90) rotate(${deg})`,
   line('M0 5 L0 -39',ink,7)+line('M0 5 L0 -39',gold,3.7)+
   path('M0 -21 Q-16 -23 -15 -40 L-8 -36 -13 -50 -4 -47 0 -66 7 -49 15 -52 10 -36 16 -41 Q17 -25 0 -21Z',gold,ink,3.6)+
   line('M0 -25 L0 -47 M0 -32 L9 -40 M0 -40 L-7 -48','#aa5525',3)
  )),
  ].join('')),
  path('M83 115 L154 96 247 106 296 77 341 122 313 171 74 164Z','#469342'),
  path('M266 119 L278 48 336 50 369 113 333 131Z','#77d3dc'),
  fill('M276 108 L289 65 323 63 315 102Z','#3385a1'),
  line('M298 64 L281 94 M312 65 L302 83 M336 73 L346 96','#e8fafa',5),
  line('M320 57 L329 109',ink,6),
  path('M265 53 L270 36 340 32 352 49Z','#92c932'),
  line('M279 42 L327 40','#dfff73',4),
  part('beacon',290,25,0,[
  rect(277,18,26,17,5,'#ff9125',ink,4),
  line('M283 24 L293 24',milk,4),
  ].join('')),
  path('M56 96 L161 98 229 97 340 96 339 118 140 168 65 163Z','#96c934'),
  fill('M75 135 L234 125 195 151 94 159Z','#4d983b'),
  line('M150 107 L257 105 M269 104 L291 103','#e6fb8b',5),
  path('M81 112 L205 116 192 137 78 137Z',gold,ink,4),
  times(4,i=>fill(`M${111+i*21} 116 l12 .6 -11 18 -12 0Z`,ink)),
  // Wylot po lewej stronie. Osłona stopniowo przechodzi w kadłub.
  path('M35 74 L95 83 92 116 35 123Z','#667e8b'),
  rect(25,70,23,56,6,'#a8c0c5',ink,4),
  line('M33 80 L33 110',milk,4),
  path('M65 70 L124 66 163 97 131 124 67 124 Q81 93 65 70Z',hot),
  fill('M79 103 L150 98 130 118 76 119Z','#ae312c'),
  line('M80 79 L119 76 144 93','#ffbb67',5),
  ...[94,108,122].map(x=>line(`M${x} 94 l-6 14`,ink,5)),
  path('M149 89 L185 90 166 124 134 130Z','#80b731',ink,4),
  peg(160,105),lens(335,111,12),
  wheel(92,38,gold,true),wheel(254,62,gold,true),
  path('M178 145 Q207 74 289 104 L316 126 307 141 Q254 87 193 151Z','#8fc934',ink,5),
  line('M193 134 Q218 96 266 106','#d6f479',5),
  brace('M288 144 L362 159','#e59c32',13),
  peg(289,145),
  part('reel',364,159,60,[
  group('translate(364 159)',[
   dot(0,0,44,'none',ink,14),dot(0,0,44,'none',hot,6.5),
   times(6,i=>group(`rotate(${i*60})`,[
    path('M-8 -8 L-7 -43 4 -48 7 -8Z',hot,ink,3.5),
    path('M-8 -40 L-10 -52 5 -58 2 -45 8 -40Z','#ff6f42',ink,3.8),
    line('M-4 -46 L-4 -50',milk,3)
   ].join(''))),
   dot(0,0,16,gold,ink,4),peg(0,0)
  ].join('')),
  ].join(''))
 ].join(''))
}
