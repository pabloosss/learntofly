// Dysza każdego napędu jest po lewej (32, 130) w układzie 440 × 260.
// Te same części można obracać i skalować na karcie i przy postaci.
const ink='#25313b', cream='#fff4d2', white='#fffdf1', brass='#ffb638', amber='#db6928'
const red='#e64938', ruby='#aa303b', teal='#1e988e', pine='#18636a', ice='#a4f6ed'
const iron='#627d8b', steel='#adc7cb', navy='#32455c', cyan='#38e7f2'
const path=(d,fill=ink,w=6,stroke=ink)=>`<path d="${d}" fill="${fill}" stroke="${stroke}" stroke-width="${w}"/>`
const line=(d,stroke=ink,w=5)=>path(d,'none',w,stroke)
const fill=(d,color)=>path(d,color,0,'none')
const oval=(x,y,a,b,color,w=6,stroke=ink)=>`<ellipse cx="${x}" cy="${y}" rx="${a}" ry="${b}" fill="${color}" stroke-width="${w}" stroke="${w?stroke:'none'}"/>`
const dot=(x,y,r,color,w=0)=>oval(x,y,r,r,color,w)
const rect=(x,y,width,height,r,fill,w=6)=>`<rect x="${x}" y="${y}" width="${width}" height="${height}" rx="${r}" fill="${fill}" stroke-width="${w}" stroke="${w?ink:'none'}"/>`
const repeat=(n,fn)=>Array.from({length:n},(_,i)=>fn(i)).join('')
const place=(x,y,body,ang=0,s=1)=>`<g transform="translate(${x} ${y}) rotate(${ang}) scale(${s})">${body}</g>`
const screw=(x,y)=>dot(x,y,5.7,ink)+dot(x-1,y-1,2.4,white)
const star=(x,y,r,color)=>place(x,y,fill('M0 -29L8 -10L29 -9L13 5L18 26L0 15L-18 26L-13 5L-29 -9L-8 -10Z',color),0,r/29)
const slit=(x,y,n=3)=>repeat(n,i=>line(`M${x+i*13} ${y}l-6 21`,ink,6))
const citrus=(x,y,r,c)=>dot(x,y,r,cream,5)+dot(x,y,r-7,c)+repeat(6,i=>place(x,y,line(`M0 0v-${r-4}`,cream,4),i*60+17))+dot(x,y,5,cream)
function collar(x,y,h,w=26,light=steel,dark=iron) {
  return rect(x,y,w,h,7,light)+rect(x+3,y+h*.63,w-6,h*.37-3,3,dark,0)+line(`M${x+6} ${y+10}h${w-12}`,white,4)
}
function nozzle(y=130,h=40,body=iron,lip=steel,core=ink) {
  return place(0,y,
    path(`M36 -${h}L108 -${h*.61}V${h*.61}L36 ${h}Z`,body)+
    fill(`M38 7L105 4V${h*.61-3}L38 ${h-4}Z`,navy)+
    line(`M47 -${h*.65}l34 ${h*.15}`,cream,4)+
    oval(36,0,12,h,lip)+oval(33,0,6,h*.74,core,3))
}
const fin=(y=130,c=red,shade=ruby)=>place(0,y,repeat(2,i=>
  `<g transform="scale(1 ${i?-1:1})">`+
  path('M82 -36Q72 -74 40 -99Q103 -112 172 -52L140 -29Z',c)+
  fill('M59 -95L112 -71L128 -47L84 -43Z',shade)+
  line('M70 -94Q90 -94 111 -83',cream,4)+'</g>'))
const vent=(x,y,r,c)=>dot(x,y,r,c,6)+dot(x,y,r*.76,ink)+
  repeat(8,i=>place(x,y,fill(`M-4 0Q${-r*.4} -${r*.4} 0 -${r*.7}L${r*.25} -${r*.62}Q0 -${r*.35} 6 0Z`,steel),i*45))+
  dot(x,y,r*.31,c,4)+dot(x-r*.08,y-r*.12,r*.09,white)

export default function engines(draw) {
  draw('none_boost',
    path('M82 128H356L370 168L65 167Z',iron)+
    rect(60,152,314,34,10,steel)+
    repeat(2,i=>place(89+i*258,0,
      path('M-29 153L-35 91L-22 75H22L33 91L28 154Z',steel)+
      fill('M-27 96L-16 82H15L-1 99V145H-21Z',white)+
      dot(0,116,14,iron,5)+screw(0,169)))+
    dot(218,129,86,cream,7)+
    dot(218,129,61,'none',6)+
    line('M161 72L275 186',ink,29)+line('M161 72L275 186',red,18)+
    oval(218,129,74,74,'none',17,red))

  // Oranżada w butelce z tłoczonym dnem.
  draw('cola',
    path('M42 102H106C150 102 146 55 204 55L357 53Q395 52 391 84Q422 99 405 130Q424 163 393 176Q392 210 354 201H194C151 201 138 157 105 157H42Z','#a6e4da')+
    fill('M55 120H120Q159 111 184 90Q208 80 239 91T325 89L391 92L390 119L383 129L396 143L383 163L363 169L374 186H198Q170 187 148 161Q129 145 99 145H55Z','#ffb33a')+
    fill('M100 144Q183 146 199 161L345 159L355 171L379 174L375 186H193Q168 185 144 159Q123 147 100 149Z','#ed7225')+
    line('M388 85L367 93M404 130L380 129M390 175L367 167',ink,5)+
    path('M196 56Q214 130 196 201L308 202Q331 134 312 54Z',red)+
    fill('M204 181L312 159L305 198H201Z',ruby)+
    citrus(259,124,44,'#ff912a')+dot(170,123,7,cream)+dot(183,109,4,cream)+dot(347,143,6,cream)+dot(361,128,4,cream)+
    line('M101 113C145 113 150 73 190 70M214 68H265M334 68H367',white,8)+
    collar(32,95,71,31,red,ruby)+line('M67 107V154',ink,5))

  draw('cork',
    path('M93 100L176 95C207 92 213 54 275 54H381Q404 54 404 74V186Q404 206 381 206H275C213 206 207 168 176 165L93 160Z','#278364')+
    fill('M127 141Q209 139 246 163Q277 180 400 150L399 188Q398 201 373 202H275C214 201 202 163 175 161H124Z','#135348')+
    path('M97 98L176 94Q192 92 203 86L223 130L204 175Q189 168 174 167L98 161Z',brass)+
    line('M125 110H172M227 84Q248 67 276 68H366',cream,8)+
    path('M267 89Q313 95 352 72C374 138 349 170 309 187Q259 162 267 89Z',cream)+
    star(311,129,33,red)+line('M375 196Q394 130 376 64',ink,6)+
    path('M32 98Q35 72 69 75L91 80Q102 84 102 104L125 102V159L99 154Q99 180 74 184Q29 188 30 157Z','#e7ac65')+
    fill('M35 139L121 133V154L94 149Q95 178 63 179Q30 180 35 139Z','#b67448')+
    line('M98 105L96 153M52 120L60 118M65 163L71 157M77 98H83',ink,5)+
    line('M46 100Q49 86 66 87',cream,6)+collar(121,89,82,23,brass,amber))

  draw('spark',
    rect(57,171,299,20,7,'#ba6e40')+line('M82 181H340','#ffd77f',4)+
    fin(130,red,ruby)+nozzle(130,34)+
    rect(85,77,224,106,11,'#327ead')+
    repeat(3,i=>place(111+62*i,0,fill('M12 80H42L10 180H-20Z',white)))+
    fill('M89 153H304V175H89Z','#225c7e')+
    line('M115 89H178M195 89H210',white,7)+collar(76,73,114,22)+
    path('M279 62Q347 71 412 130Q350 190 279 198Q301 130 279 62Z',red)+
    fill('M293 161Q347 161 398 133Q341 182 285 193Z',ruby)+
    line('M300 78Q328 85 349 99',cream,7)+star(333,130,27,cream)+
    path('M148 130L44 115L53 142L93 141Z',red,5))

  draw('pump',
    line('M77 140C64 222 202 253 222 158',ink,24)+
    line('M77 140C64 222 202 253 222 158',iron,10)+
    rect(256,112,132,34,6,steel)+line('M282 121H364',white,6)+
    rect(364,47,37,166,16,teal)+rect(369,133,26,69,9,pine,0)+
    repeat(3,i=>line(`M375 ${73+i*12}h15`,pine,4))+
    rect(149,64,28,58,4,brass)+
    dot(163,64,46,iron,7)+dot(163,63,36,cream,4)+
    repeat(5,i=>place(163,63,line('M0 -28V-23',i===4?red:ink,4),-90+i*45))+
    line('M153 75L180 50',red,6)+dot(163,64,6,ink)+nozzle(130,27)+
    rect(71,92,218,76,15,red)+fill('M75 143H287V163H83Q77 162 75 153Z',ruby)+
    collar(62,85,90,31,teal,pine)+collar(268,86,88,31,teal,pine)+line('M109 105H196',white,7)+
    repeat(3,i=>place(147+35*i,0,fill('M-13 119L8 119L23 131L8 145H-13L0 131Z',cream))))

  draw('lemon',
    path('M41 94L104 96L149 42H369Q409 49 409 82V178Q407 215 362 218H152L104 164H41Z','#a4eadd')+
    fill('M53 109L115 108L155 76Q185 86 221 74T302 76L397 74L396 182Q388 207 363 207H154L112 150H53Z','#f4e445')+
    fill('M152 183Q260 192 396 158V182Q388 207 362 207H153L129 173Z','#ffa52b')+
    path('M201 43H303L277 218H179Z',teal)+citrus(243,137,68,'#ffcc2a')+
    path('M242 77Q270 27 324 48Q306 89 242 77Z','#69b745',5)+
    line('M252 72L299 57',pine,4)+
    collar(29,88,84,38,teal,pine)+line('M80 99V162',ink)+
    line('M122 95L157 57H195M339 54H364Q392 56 395 85',white,9)+
    dot(339,112,9,white)+dot(356,134,5,white)+dot(157,146,7,white)+
    line('M364 110V155M379 110V155',amber,6))

  const firework=(color,tip,letter)=>nozzle(130,24)+
    rect(71,95,217,70,7,color)+line('M87 107H177',white,6)+
    repeat(4,i=>star(100+41*i,136,18,letter))+
    path('M264 85Q317 93 367 130Q311 166 264 175Z',tip)+
    line('M276 97L307 108',cream,5)
  draw('powder',
    place(25,-39,firework(red,brass,cream),-4,.88)+
    place(9,53,firework(red,brass,cream),4,.88)+
    place(-3,-8,firework(pine,red,cream),0,1.065)+
    collar(122,37,186,26,brass,amber)+collar(212,30,200,25,brass,amber)+
    repeat(3,i=>screw(135,67+63*i))+repeat(3,i=>screw(225,67+63*i)))

  draw('leaf',
    path('M205 102V61Q205 26 248 26H327Q356 26 356 44V101H324V61H239V102Z',iron)+
    line('M221 58Q220 38 249 38H315',steel,6)+
    rect(346,91,61,108,18,navy)+slit(370,114,2)+
    path('M31 96L211 79V182L29 163Z',iron)+
    fill('M34 140L205 147L207 178L33 160Z',navy)+
    line('M56 107L168 96',steel,7)+oval(33,130,10,34,navy)+
    path('M149 74H293C402 74 407 230 292 230C237 230 216 181 152 183Z','#ff842d')+
    fill('M164 151C235 142 246 218 317 196L371 167Q355 224 298 226Q261 227 215 198L164 180Z','#dc4b23')+
    line('M176 89H281',cream,8)+collar(138,66,126,29)+
    vent(298,152,62,brass)+
    path('M179 136Q196 118 218 109Q230 154 188 150Z','#97d35b',5)+line('M182 153L206 128',pine,4))

  draw('pepper',
    path('M235 77Q324 103 374 68L354 105Q396 97 411 80Q404 163 326 171L332 200Q272 199 233 137Z','#65b945')+
    fill('M275 132Q334 159 406 96Q392 152 319 168L323 194Q269 176 252 137Z','#338449')+
    line('M319 125L381 113','#277349',5)+
    path('M32 130C83 105 165 17 269 52Q315 68 311 111Q323 175 251 197Q191 217 95 161Q67 144 32 145Z',red)+
    fill('M60 138C161 147 262 183 307 105Q323 176 247 195Q208 212 114 168Z',ruby)+
    path('M283 98Q304 89 324 65Q324 88 337 103L365 74Q380 42 407 69L388 94L366 90L338 126L351 154L307 146L269 179Q286 149 276 138L254 118L288 117Z','#7abd47')+
    line('M117 103Q167 61 227 63M248 68L263 73',cream,10)+
    path('M30 106L92 100L87 160L29 161Z',steel)+oval(32,133,10,28,ink)+
    path('M84 99L112 78L115 175L81 159Z',brass)+screw(99,129)+
    fill('M202 81L153 142L189 138L171 179L237 114L200 118Z',cream))

  draw('comet',
    fin(130,'#b36a3e','#80462c')+nozzle(130,44)+
    path('M88 64L243 58Q338 64 411 130Q364 197 260 204L86 197Z',cream)+
    fill('M90 154Q252 191 398 135Q345 197 251 200L89 194Z','#dbc195')+
    path('M270 63Q295 124 267 203Q362 194 415 132Q347 68 270 63Z',red)+
    fill('M280 179Q350 168 406 134Q347 188 274 198Z',ruby)+
    line('M300 79Q341 90 361 103',white,8)+
    collar(74,54,151,35)+collar(115,59,141,19,brass,amber)+
    dot(207,122,49,iron,6)+dot(207,122,36,teal,6)+
    line('M184 126Q182 101 209 100',ice,8)+dot(222,108,4,white)+
    screw(91,75)+screw(91,186)+screw(257,180)+screw(150,90)+
    place(103,131,rect(-65,-14,125,28,5,'#c6864e')+screw(-48,0)+screw(46,0)+line('M-28 3L12 2','#834028',4),-12))

  draw('blower',
    path('M208 155H306L348 202Q369 229 322 234L267 239Q241 237 231 218Z','#d54874')+
    line('M265 202L278 222H311','#ffbec6',7)+
    path('M51 98C123 90 172 32 268 31Q349 27 380 95L388 133Q374 185 306 189Q162 196 51 165Z','#ff8192')+
    fill('M63 144Q195 159 293 136L380 109Q386 185 306 185Q177 192 63 162Z','#bd385d')+
    path('M32 87L130 76Q113 127 130 180L32 167Z',cream)+
    fill('M37 145L119 147L124 175L36 164Z','#dbc195')+
    oval(32,127,11,40,navy)+line('M50 104L111 95',white,7)+
    line('M164 76Q229 36 288 48',cream,10)+slit(166,112,4)+
    oval(332,112,72,78,cream)+vent(337,112,58,teal)+
    rect(213,188,28,23,5,ink)+line('M221 194H231',red,5))

  draw('corn',
    nozzle(130,48)+
    path('M90 100Q213 75 205 18Q310 68 247 138L174 190Z','#74b538')+
    path('M99 77C172 35 314 53 379 97Q413 126 379 163C316 204 179 220 100 172Z','#ffcb40')+
    fill('M107 153Q266 184 387 138Q342 192 220 195L114 178Z','#f59427')+
    repeat(6,i=>place(161+i*35,130,
      line(`M0 ${-58+i*i*1.1} Q15 0 0 ${58-i*i*1.1}`,'#b76d1a',4)))+
    line('M117 105Q245 85 376 117M112 140Q246 157 381 138','#b76d1a',5)+
    line('M141 81L173 76M199 73H244M265 79L299 84',white,7)+
    path('M96 80Q157 86 177 140Q239 197 349 182Q266 235 156 203L97 171Z','#74b944')+
    fill('M125 150Q221 216 312 195Q262 226 160 201Z','#258356')+
    line('M128 121Q156 169 221 190','#d2f66d',6)+
    collar(80,67,125,39,red,ruby)+screw(99,103)+screw(99,164)+
    path('M84 110L40 104V77L80 90Z',red,5))

  draw('honey',
    path('M153 115C64 26 160 -27 202 70C235 -33 363 22 230 107Z','#cffff7')+
    line('M155 51L169 75M245 42L226 66',white,10)+line('M201 68L201 96',ink,5)+
    nozzle(130,35,iron,brass)+
    path('M81 86Q232 35 331 82L407 131Q325 208 206 205Q142 204 78 166Z',brass)+
    fill('M86 147Q304 192 400 131Q320 203 206 201Q131 201 85 164Z','#e18523')+
    fill('M143 74Q128 140 146 193L175 202Q151 132 176 66Z M232 64Q206 120 231 205L260 201Q241 113 266 65Z',ink)+
    path('M286 71Q327 69 408 130Q349 182 294 192Q310 120 286 71Z',ink)+
    fill('M301 84Q357 98 392 128L345 124Z',iron)+
    path('M94 111Q114 136 141 117Q151 132 141 158Q141 181 157 175Q167 172 164 150Q159 130 178 130Q192 149 201 125Q214 116 228 133L229 148Q243 172 252 145Q249 116 267 115Q280 121 293 106L287 84Q164 56 94 102Z','#ffd84a',4,'#a85b1f')+
    line('M126 94Q197 69 261 88',white,8)+collar(73,80,97,32,brass,amber)+
    path('M302 102L370 126L303 150Z',teal,5)+dot(317,121,5,ice))

  draw('air',
    // Żeliwny korpus, kolanko i mosiężny ruszt.
    path('M198 91V41L183 23H267L253 40V91Z',iron)+
    rect(179,17,93,22,6,brass)+line('M216 48V68',steel,8)+
    nozzle(130,58,iron,brass)+
    rect(298,84,108,102,24,iron)+slit(355,118,4)+
    rect(83,70,260,134,37,iron)+
    fill('M87 146Q156 185 338 130L340 175Q333 201 298 202H126Q94 201 87 169Z',navy)+
    rect(98,58,227,26,9,brass)+rect(97,190,228,27,9,brass)+
    repeat(2,i=>place(126+165*i,0,rect(-15,217,30,17,4,iron)+screw(0,104)+screw(0,163)))+
    rect(153,89,121,96,23,red)+
    rect(164,102,98,68,16,'#ffb638')+
    line('M175 130H251M181 151H243',cream,8)+
    repeat(3,i=>line(`M${190+22*i} 106v60`,ink,10))+
    line('M122 69H221M117 201H160',white,6)+
    rect(268,129,43,17,5,teal))

  draw('feather',
    // Pióra wychodzą spod miedzianego okucia.
    repeat(2,i=>place(154,131,
      path('M113 -20Q19 -125 -74 -110L-53 -76L-75 -81Q-54 -38 7 -33L99 19Z',i?red:teal)+
      line('M-51 -99Q15 -76 66 -21',cream,6),i?-28:4))+
    path('M83 94Q205 -18 294 40L264 61Q319 37 360 73L333 79L410 128L366 145L382 157Q338 187 265 181L281 197Q161 222 85 157Z',red)+
    path('M92 124Q202 42 309 87L292 103Q358 97 393 129L318 162Q255 182 153 157Z',brass)+
    path('M109 138Q214 95 330 129L239 152Z',cream)+nozzle(130,44,teal,brass)+
    path('M77 79Q134 95 214 63L185 110L265 130L180 151L215 187Q158 165 77 179Z',pine)+
    line('M93 105L166 93',ice,7)+
    star(135,130,33,brass)+collar(71,73,113,22,brass,amber))

  draw('sun',
    repeat(2,i=>`<g transform="translate(0 130) scale(1 ${i?-1:1})">`+
      path('M161 -38L101 -105L289 -102L331 -45Z','#376597')+
      line('M127 -78L300 -76M151 -101L197 -44M203 -98L239 -42M251 -99L288 -44','#87e3f0',4)+'</g>')+
    nozzle(130,48,amber,brass)+
    path('M78 80L279 88Q354 89 411 130Q354 171 279 175L78 180Z',red)+
    line('M105 94H180',cream,7)+slit(121,121,5)+
    collar(75,69,122,23,brass,amber)+
    repeat(12,i=>place(280,130,path('M-25 -65L1 -111L25 -65Z',brass,5),30*i))+
    dot(280,130,80,amber,7)+dot(280,130,65,brass,5)+
    dot(280,130,49,'#ffe85c')+
    line('M240 116Q251 86 283 88',white,9)+dot(300,93,5,white))

  draw('jet',
    path('M153 87L212 31H332L292 80Z',red)+
    line('M215 44H291',cream,7)+nozzle(130,53)+
    path('M69 84Q128 28 337 37V223Q118 230 69 176Z',white)+
    fill('M72 144Q173 175 335 159V219Q124 227 72 173Z',steel)+
    path('M75 79Q101 63 146 55Q114 111 145 206Q93 190 75 179Z',iron)+
    slit(97,117,3)+
    path('M164 51L206 43Q168 116 211 214L166 210Q137 139 164 51Z',red)+
    path('M184 47L194 46Q159 126 197 213L187 212Q147 126 184 47Z',ruby,0,'none')+
    line('M220 59L272 54',steel,7)+line('M169 66L189 63',cream,5)+
    collar(59,76,108,24)+
    oval(322,130,86,93,iron)+oval(334,130,79,91,cream)+
    place(335,130,'<g transform="scale(.86 1)">'+vent(0,0,77,red)+'</g>')+
    screw(217,85)+screw(216,179))

  const purple='#915bea', plum='#523385', lilac='#f4afff'
  draw('pulse',
    nozzle(130,50,plum,purple,lilac)+
    rect(66,72,303,116,43,plum)+
    repeat(3,i=>place(103+i*47,130,
      oval(0,0,29,79+i*7,purple)+oval(9,0,22,74+i*7,navy)+
      line(`M-12 -${56+i*7}q-11 20 -10 46`,lilac,6)))+
    rect(144,86,220,88,18,ink)+
    path('M270 70L330 28L392 61L417 130L391 203L327 232L270 190Z',plum)+
    path('M282 73L342 46L396 94L401 131L376 189L330 210L277 174Z',purple)+
    dot(320,130,73,navy,7)+dot(320,130,57,'#441d78',5)+
    oval(320,130,54,54,'none',9,lilac)+
    line('M161 131H247L263 111L288 150L310 83L333 171L349 126H372','#b53cea',22)+
    line('M161 131H247L263 111L288 150L310 83L333 171L349 126H372',white,8)+
    dot(408,131,10,cyan,4))

  draw('omega_engine',
    // Dwa stateczniki ze złotymi krawędziami obejmują rdzeń plazmowy.
    repeat(2,i=>`<g transform="translate(0 130) scale(1 ${i?-1:1})">`+
      path('M104 -29L47 -109L202 -94L302 -43L156 -21Z',navy)+
      path('M48 -109L202 -94L297 -45L179 -76L91 -85L110 -54Z',brass,5)+
      fill('M115 -73L181 -65L238 -46L138 -53Z',cyan)+'</g>')+
    nozzle(130,57,navy,brass,cyan)+
    path('M80 79L252 56L339 77L419 130L339 183L249 204L80 181Z',navy)+
    path('M92 99L265 77L389 131L264 180L92 160Z',cyan)+
    path('M164 111L309 93L374 131L309 168L164 149Z',ice)+
    repeat(3,i=>place(105+39*i,130,
      path('M-12 -67H13L4 -35V35L13 67H-12L-22 35V-35Z',navy,5)+
      line('M-10 -52H2M-10 52H2',brass,6)))+
    path('M246 57L310 46L371 82L414 130L368 179L308 214L246 203L218 130Z',brass)+
    path('M264 63L324 72L394 130L324 188L264 198L230 130Z',navy)+
    dot(303,130,52,pine,6)+dot(303,130,42,cyan,4)+
    path('M320 65L264 140H297L284 192L348 115H314Z',cream,5)+
    line('M251 57L305 50M321 206L353 187',white,5))
}
