// node scripts/models/gallery.mjs work/v27/gallery.html
// Samodzielna przeglądarka modeli. Dane, grafika, fonty i licencje są w jednym pliku.
import fs from 'node:fs'
import {dirname} from 'node:path'
import assert from 'node:assert/strict'
import vehicles from './vehicles.mjs'
import wings from './wings.mjs'
import engines from './engines.mjs'
import loads from './loads.mjs'
import {groups} from './catalog.mjs'

const read=(path,enc)=>fs.readFileSync(new URL('../../game/'+path,import.meta.url),enc)
const titles=['Pojazdy','Skrzydła','Napędy','Ładunki']
const drawings={}
for(const build of [vehicles,wings,engines,loads])build((key,svg)=>{
  assert(!drawings[key])
  drawings[key]=svg
})
for(const [i,group] of groups.entries())for(const item of group){
  assert(drawings[item.id])
  item.group=i
}
// Zachowaj indeksy atlasu i zapisów. Sortuj tylko kopię na potrzeby książki.
const catalogue=groups.flatMap((group,i)=>i===0?[...group].sort((a,b)=>a.price-b.price):group)
assert.equal(catalogue.length,67)
const fonts=['Bangers-Regular','PatrickHand-Regular','Caveat_700Bold'].map((file,i)=>
  `@font-face{font-family:f${i};src:url(data:font/ttf;base64,${read('fonts/'+file+'.ttf','base64')}) format('truetype');font-display:swap}`
).join('')

function gallery(items,drawings,titles) {
  const $=selector=>document.querySelector(selector)
  const pad=x=>String(x).padStart(2,'0')
  const tips={mill:'#ef443d',rotor:'#2da593',gyro:'#ffb83b',mixer:'#ef8033',dragon:'#75f3e5',heli:'#ee4534'}
  // Identyczny środek, liczba łopat i kolory jak w grze.
  function rotor(id,t){
    const c=tips[id]
    if(!c)return ''
    const n=['dragon','heli','rotor'].includes(id)?4:3
    let blades=''
    for(let i=0;i<n;i++){
      const a=t+2*Math.PI*i/n
      const x=200*Math.cos(a),y=25.6*Math.sin(a)
      const blade=(start,end,color,width)=>`<path d="M${(x*start).toFixed(2)} ${(y*start).toFixed(2)}L${(x*end).toFixed(2)} ${(y*end).toFixed(2)}" stroke="${color}" stroke-width="${width}"/>`
      const side=blade(0,1,'#25313b',16)+blade(.045,1,y<0?'#72909e':'#b8cbd1',9.5)+blade(.78,1,c,9.5)+blade(.69,.74,'#fff4d2',9.5)
      blades=y<0?side+blades:blades+side
    }
    return `<g transform="translate(220 49)">${blades}<circle r="13" fill="${c}" stroke-width="6"/><circle cx="-2" cy="-3" r="3.5" fill="#fff" stroke="none"/></g>`
  }
  const staticAngle=.45
  function picture(key){
    return `<svg xmlns="http://www.w3.org/2000/svg" width="440" height="260" viewBox="0 0 440 260" stroke="#25313b" stroke-width="5" stroke-linecap="round" stroke-linejoin="round" fill="none">${drawings[key]}<g class="pin">${rotor(key,staticAngle)}</g></svg>`
  }
  function button(box,label,action){
    const b=document.createElement('button')
    b.setAttribute('aria-label',label)
    b.title=label
    b.onclick=action
    box.append(b)
    return b
  }
  const grid=$('#grid'), current=$('#current'), next=$('#next'), prev=$('#prev')
  let index=-1, group=-1, folded=false, timer=0, activeCard=null
  const last=['barrel','napkin','powder','bomb'].map(id=>items.findIndex(part=>part.id===id))
  const reduced=matchMedia('(prefers-reduced-motion: reduce)')
  const tabs=titles.map((title,i)=>{
    const total=items.filter(it=>it.group===i).length
    const tab=button($('nav'),title,()=>select(last[i]))
    tab.innerHTML=`${title}<span>${total}</span>`
    return tab
  })
  // Każdy ruch powstaje w układzie 440 × 260. Koła pokonują tę samą
  // drogę, niezależnie od ich średnicy i odświeżania wyświetlacza.
  function mechanism(node) {
    const [x,y,r]=node.dataset.pivot.split(',').map(Number)
    const rest=node.getAttribute('transform')||''
    const move=(dx,dy,a=0)=>node.setAttribute('transform',
      `translate(${dx} ${dy}) rotate(${a*180/Math.PI} ${x} ${y}) ${rest}`)
    const swing=(amplitude,rate)=>t=>move(0,0,amplitude*Math.sin(t*rate))
    const phase=x*.043
    switch(node.dataset.motion){
      case 'wheel': return t=>move(0,0,t*180/r)
      case 'reel': return t=>move(0,0,-t*180/(r||45))
      case 'piston': return t=>move(11*Math.cos(t*180/38),11*Math.sin(t*180/38))
      case 'needle': return swing(.75,3.8)
      case 'beacon': return t=>node.style.opacity=.25+.75*((1+Math.cos(6*t))*.5)**4
      case 'shine': return t=>node.style.opacity=.15+.85*((1+Math.cos(4*t+phase))*.5)**3
      case 'flex': return t=>node.style.filter=`brightness(${1+.17*Math.sin(5*t)}) hue-rotate(${11*Math.sin(5*t)}deg)`
      case 'eggs': return t=>move(0,-5*Math.max(0,Math.sin(t*6+phase))**2,.045*Math.sin(t*6+phase))
      case 'ore': return t=>move(0,-3*Math.max(0,Math.sin(t*9+phase))**2)
      case 'engine': return t=>move(.6*Math.sin(t*22),1.25*Math.sin(t*20))
      case 'drop': return t=>{const u=(t*.82)%1;move(0,19*u*u);node.style.opacity=Math.sin(Math.PI*u)}
      case 'bubbles': return t=>{const u=(t*.82)%1;move(-22*u,-30*u);node.style.opacity=Math.sin(Math.PI*u)}
      case 'duck': return t=>move(1.7*Math.sin(t*3),2.6*Math.sin(t*5),.09*Math.sin(t*3.5))
      case 'flag': return t=>move(0,0,.09*Math.sin(t*6)+.025*Math.sin(t*13))
      case 'sprig': return swing(.19,5.6)
      case 'bell': return swing(.16,9)
      case 'letter': return swing(.085,5.3)
      case 'runner': return swing(.035,7)
      case 'scoop': return swing(.14,6.1)
      case 'spoiler': return swing(.052,4.3)
      case 'straw': return swing(.11,6.6)
      case 'vane': return swing(.065,5.1)
    }
  }
  function renderPicture(it) {
    const key=folded?'parasol_folded':it.id
    const svg=picture(key)
    cancelAnimationFrame(timer)
    current.innerHTML=svg
    current.setAttribute('aria-label',it.name)
    $('#fold').hidden=it.id!=='parasol'
    $('#fold').textContent=folded?'Rozłóż parasolkę':'Złóż parasolkę'
    $('#save').href='data:image/svg+xml;charset=utf-8,'+encodeURIComponent(svg)
    $('#save').download=key+'.svg'
    if(reduced.matches)return
    const parts=Array.from(current.querySelectorAll('g[data-motion]'),mechanism).filter(Boolean)
    const pin=tips[key]?current.querySelector('.pin'):null
    if(!pin&&!parts.length)return
    let elapsed=0, previous=performance.now(), lastRotor=0
    function spin(time) {
      elapsed+=Math.max(0,Math.min(time-previous,50))*.001
      previous=time
      for(const draw of parts)draw(elapsed)
      if(pin&&time-lastRotor>30) {
        pin.innerHTML=rotor(key,staticAngle+elapsed*4.4)
        lastRotor=time
      }
      timer=requestAnimationFrame(spin)
    }
    spin(previous)
  }
  reduced.addEventListener('change',()=>renderPicture(items[index]))
  function select(num) {
    index=(num+items.length)%items.length
    const it=items[index]
    folded=false
    if(it.group!==group){
      group=it.group
      grid.replaceChildren()
      grid.classList.toggle('vehicles',group===0)
      tabs.forEach((b,i)=>b.setAttribute('aria-pressed',String(i===group)))
      items.forEach((part,i)=>{
        if(part.group!==group)return
        const thumb=button(grid,part.name,()=>select(i))
        thumb.dataset.id=part.id
        if(['barrel','kettle','reaper'].includes(part.id)){
          thumb.classList.add('new')
          thumb.setAttribute('aria-label',part.name+' • nowy pojazd')
        }
        thumb.innerHTML=picture(part.id)+`<span>${part.name}</span>`
      })
    }
    last[group]=index
    activeCard?.setAttribute('aria-pressed','false')
    activeCard=grid.querySelector('[data-id="'+it.id+'"]')
    activeCard.setAttribute('aria-pressed','true')
    $('#page').textContent='Nr '+pad(index+1)+' / '+items.length
    $('#shelf').textContent=titles[group]
    $('#name').textContent=it.name
    $('#info').textContent=it.info.replace(/(\d)\.(\d)/g,'$1,$2').replace(/\+(\d+)\/s/g,'+$1 km/h na s')
    $('#quote').textContent=it.desc
    $('#price').textContent=it.price?it.price.toLocaleString('pl-PL',{useGrouping:'always'})+' $':'Na start'
    $('#omega').hidden=!it.id.startsWith('omega_')
    renderPicture(it)
    if(matchMedia('(max-width: 800px)').matches&&$('#name').getBoundingClientRect().top<0)
      $('header').scrollIntoView()
  }
  $('#fold').onclick=()=>{folded=!folded;renderPicture(items[index])}
  prev.onclick=()=>select(index-1)
  next.onclick=()=>select(index+1)
  document.addEventListener('keydown',e=>{
    if(e.ctrlKey||e.altKey||e.metaKey||!['ArrowLeft','ArrowRight'].includes(e.key))return
    const focused=grid.contains(document.activeElement)
    e.preventDefault()
    select(index+(e.key==='ArrowRight'?1:-1))
    if(focused)activeCard.focus({preventScroll:true})
  })
  let from=0
  current.onpointerdown=e=>{from=e.clientX;current.setPointerCapture(e.pointerId)}
  current.onpointerup=e=>{if(Math.abs(e.clientX-from)>45)select(index+(e.clientX<from?1:-1))}
  const anchor=items.findIndex(i=>i.id===location.hash.slice(1))
  select(anchor>=0?anchor:last[0])
}

const html=`<!doctype html>
<html lang="pl"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Katalog części • Jeszcze dolecę! v27</title>
<style>
${fonts}
*{box-sizing:border-box}
:root{--ink:#243443;--teal:#086f72;--red:#b83823;--paper:#fff8df;--shadow:#48281555}
body{margin:0;color:var(--ink);font:20px/1.1 f1,sans-serif;min-height:100vh;
 background:repeating-linear-gradient(2deg,transparent 0 117px,#4823143b 118px 120px,#f6ba7b55 121px 123px,transparent 124px 125px),
 repeating-linear-gradient(3deg,#80381709 0 2px,transparent 3px 8px),radial-gradient(ellipse at 45% 45%,#e0ad6e,#ac663b)}
button,a{color:inherit;font:inherit;cursor:pointer;touch-action:manipulation}
button{border:0;background:none;padding:0}
svg{display:block;width:100%;height:auto}
[hidden]{display:none!important}
:focus-visible{outline:3px dashed #bc271d;outline-offset:3px}
main{width:min(1210px,94%);margin:clamp(20px,4vh,58px) auto 0}
header,nav,.top,.bottom,.line,footer{display:flex;align-items:center;justify-content:space-between}
header{height:80px;gap:14px;align-items:flex-end}
h1,h2,h3,p{margin:0;font-weight:400}
h1{align-self:center;display:flex;align-items:center;transform:rotate(-3deg);gap:10px;font:clamp(28px,3.8vw,52px) f0,sans-serif;letter-spacing:1px;color:#ffeba8;text-shadow:0 3px 0 #552e22,1px 5px 5px var(--shadow)}
h1 img{width:clamp(84px,9vw,140px);transform:rotate(5deg)}
nav{gap:7px;align-items:flex-end}
nav button{display:flex;gap:.45em;align-items:center;justify-content:center;min-height:52px;padding:7px clamp(10px,1.4vw,25px);
 background:#eac18a;color:#553b2c;box-shadow:0 -1px 5px #44241255;transform:rotate(1deg);border-radius:8px 8px 0 0;font:clamp(17px,2vw,26px) f0,sans-serif;letter-spacing:.6px}
nav span{font:18px f1,sans-serif}
nav button:nth-child(odd){transform:rotate(-1deg)}
nav button:hover{background:#ffdfa7}
nav button[aria-pressed=true]{color:white;background:var(--teal);height:64px;transform:rotate(0);box-shadow:inset 0 4px #48b6a5}
.book{display:grid;grid-template-columns:48% 52%;position:relative;box-shadow:0 3px #d5c6a9,0 6px #f4e3b9,0 9px #bdad87,0 12px #604331,0 16px 21px #40231677;border-radius:4px 8px 6px 4px}
.book:after{content:'';position:absolute;left:48%;top:3%;height:94%;width:46px;transform:translateX(-50%);pointer-events:none;
 background:linear-gradient(to bottom,transparent 18px,#3e494e 18px,#bbc2b9 21px,#f6f7ea 23px,#566575 26px,#24313a 29px,transparent 29px) 50% 0/76% 57px repeat-y,
 radial-gradient(circle at 16% 23px,#47322b 6px,#cabb90 7px,transparent 8px) 0 0/100% 57px,
 radial-gradient(circle at 84% 23px,#49362f 6px,#cabb90 7px,transparent 8px) 0 0/100% 57px}
article{display:flex;flex-direction:column;justify-content:space-between;gap:12px;padding:26px 8% 30px 6%;border-radius:4px 0 0 4px;background:
 linear-gradient(to left,#a898754d,transparent 8%),
 linear-gradient(#85a8ae33 1px,transparent 1px) 0 0/23px 23px,
 linear-gradient(90deg,#85a8ae33 1px,transparent 1px) 0 0/23px 23px,#fffbed}
.top{font:700 23px f2,cursive;color:#486b75}
#page{color:var(--red);font:22px f1;transform:rotate(2deg)}
#name{font:clamp(32px,3.5vw,49px)/1 f0,sans-serif;letter-spacing:.7px;transform:rotate(-1deg);margin:5px 0 0}
.stage{display:grid;grid-template-columns:40px 1fr 40px;align-items:center;margin:0 -10px;flex:1}
#current{touch-action:pan-y;user-select:none;filter:drop-shadow(1px 6px 0 #78553120)}
.stage button{border:2px solid #293e49;color:#203849;background:#ffca53;box-shadow:0 3px 0 #293e49;border-radius:50%;height:39px;padding:8px}
.stage button:hover{background:#ffdb7b}
.stage button:active{transform:translateY(3px);box-shadow:none}
#prev svg{transform:rotate(180deg)}
.line{gap:10px;justify-content:space-between}
#info{font:clamp(21px,1.95vw,28px)/1.07 f1,sans-serif;color:var(--teal)}
#price{color:#57351f;font:26px f0,sans-serif;background:#ffd767;box-shadow:1px 2px 3px #94724844;padding:6px 12px;transform:rotate(-3deg);white-space:nowrap;letter-spacing:.6px}
#quote{min-height:2.55em;font:clamp(21px,2vw,26px)/1.12 f2,cursive}
#omega{color:var(--red);font-size:19px}
#save{display:flex;gap:10px;align-items:center;justify-content:center;color:white;background:var(--teal);font:21px f0,sans-serif;letter-spacing:.7px;border-radius:5px;box-shadow:0 3px #204048;border:2px solid #204048;padding:10px 19px;text-decoration:none}
#save svg{width:20px}
#save:hover{background:#10555a}
#fold{font-size:19px;text-decoration:underline}
section{padding:22px 4.5% 28px 7%;background:linear-gradient(to right,#a898754d,transparent 8%),var(--paper);border-left:2px solid #8a735577;border-radius:0 7px 7px 0}
.shelf{display:flex;align-items:center;gap:15px;margin-bottom:12px}
h3{font:35px f2,cursive;transform:rotate(-2deg);color:var(--teal)}
.shelf:after{content:'';height:2px;background:#a5916855;flex:1;transform:rotate(-.5deg)}
#grid{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:10px}
#grid button{font:clamp(15px,1.42vw,19px)/1.03 f1,sans-serif;background:#fffef5;border-radius:4px;padding:5px 3px 7px;border:2px solid #c9b99188;box-shadow:0 2px #b19d7240;display:flex;flex-direction:column;align-items:center}
#grid svg{width:100%;max-height:clamp(50px,7.5vh,80px);margin-bottom:3px}
#grid span{display:flex;flex:1;align-items:center;justify-content:center}
#grid .new{position:relative}
#grid .new:before{content:'Nowy';position:absolute;left:-4px;top:-6px;background:#ffcd56;color:#5a331f;transform:rotate(-6deg);font:14px/1 f0,sans-serif;letter-spacing:.5px;padding:3px 6px;border-radius:2px;box-shadow:0 2px #8e633865}
#grid button:hover{transform:rotate(-2deg);border-color:#dfa04c}
#grid button[aria-pressed=true]{border-color:#087878;box-shadow:0 2px var(--teal);background:#d7f0dc;color:#145850;transform:rotate(-1deg)}
footer{color:#fff7d9;text-shadow:0 1px 3px #532302;padding:26px 0 20px;font-size:19px}
@media(min-width:801px){.book{min-height:min(655px,83vh)}}
@media(max-width:980px){#grid{gap:7px;grid-template-columns:repeat(3,minmax(0,1fr))}#grid.vehicles{grid-template-columns:repeat(4,minmax(0,1fr));row-gap:12px}}
@media(max-width:800px){
 main{max-width:580px;width:95%;margin:12px auto}header{flex-direction:column;align-items:center;height:auto;gap:9px}
 h1{font-size:33px}h1 img{width:83px}
 nav{width:100%;gap:3px}nav button{flex:1;min-height:40px;padding:4px 2px;letter-spacing:.2px;font-size:clamp(15px,4.4vw,21px);gap:5px}nav span{font-size:15px}nav button[aria-pressed=true]{height:46px}
 .book{display:block}.book:after{display:none}
 article,section{padding:15px 5%}article{gap:9px}
 .stage{grid-template-columns:36px 1fr 36px;margin:0 -5px}.stage button{height:35px}#current svg{max-height:210px}
 .top,#page,#fold,#omega{font-size:18px}#name{font-size:clamp(29px,7.5vw,37px)}#price{font-size:21px}#quote{min-height:0}
 #save{font-size:18px;padding:8px 12px}.bottom{gap:10px}
 section{border:0;border-top:2px dashed #b19d7277}.shelf{margin-bottom:9px}h3{font-size:29px}
 footer{font-size:16px;justify-content:center}footer span:last-child{display:none}
}
@media(max-width:500px){#grid.vehicles{grid-template-columns:repeat(2,minmax(0,1fr))}}
@media(max-width:370px){nav span{display:none}#grid{grid-template-columns:repeat(2,minmax(0,1fr))}}
</style></head>
<body><main>
<header><h1><img alt="" src="data:image/png;base64,${read('bird/7.png','base64')}">Jeszcze dolecę!</h1><nav aria-label="Kategorie"></nav></header>
<div class="book">
<article>
<div class="top"><span>Katalog części</span><span id="page"></span></div>
<h2 id="name" aria-live="polite"></h2>
<div class="stage">
<button id="prev" title="Poprzednia część" aria-label="Poprzednia część"><svg viewBox="0 0 24 24"><path d="M3 12H21M13 4L21 12L13 20" fill="none" stroke="currentColor" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/></svg></button>
<div id="current" role="img"></div>
<button id="next" title="Następna część" aria-label="Następna część"><svg viewBox="0 0 24 24"><path d="M3 12H21M13 4L21 12L13 20" fill="none" stroke="currentColor" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/></svg></button>
</div>
<div class="line"><p id="info"></p><span id="price"></span></div>
<p id="quote"></p>
<div class="bottom"><a id="save"><svg viewBox="0 0 24 24"><path d="M12 2V16M5 9L12 16L19 9M3 16V22H21V16" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/></svg>Pobierz SVG</a><button id="fold" hidden></button><span id="omega" hidden>Katalog Omega • 150 PB</span></div>
</article>
<section aria-labelledby="shelf"><div class="shelf"><h3 id="shelf"></h3></div><div id="grid"></div></section>
</div>
<footer><span>Jeszcze dolecę! &nbsp; • &nbsp; Warsztat kurczaka &nbsp; / &nbsp; v27</span><span>← &nbsp; → &nbsp; Zmieniaj części strzałkami</span></footer>
</main>
<script type="text/plain" id="licenses">${read('fonts/OFL.txt','utf8')}</script>
<script>(${gallery.toString()})(${[catalogue,drawings,titles].map(x=>JSON.stringify(x).replaceAll('<','\\u003c')).join(',')})</script>
</body></html>`
const file=process.argv[2]
assert(file,'Podaj nazwę docelowego pliku HTML')
fs.mkdirSync(dirname(file),{recursive:true})
fs.writeFileSync(file,html)
console.log(file,Buffer.byteLength(html),'B')
