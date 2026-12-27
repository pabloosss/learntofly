// Zapisujemy w atlasie tylko widoczny prostokąt każdej warstwy.
// Położenie osi pozostaje w układzie modelu, niezależnie od pakowania.
import assert from 'node:assert/strict'
import {createRequire} from 'node:module'
const {createCanvas,loadImage}=createRequire(import.meta.url)('@napi-rs/canvas')

const root=(w,h)=>`<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" fill="none" stroke="#25313b" stroke-width="5" stroke-linejoin="round" stroke-linecap="round">`
async function measure(svg){
  const c=createCanvas(440,260)
  c.getContext('2d').drawImage(await loadImage(Buffer.from(root(440,260)+svg+'</svg>')),0,0)
  const pixels=c.data()
  let x=440,y=260,u=0,v=0
  for(let i=3;i<pixels.length;i+=4)if(pixels[i]){
    const a=(i>>2)%440,b=Math.floor((i>>2)/440)
    x=Math.min(x,a);y=Math.min(y,b);u=Math.max(u,a);v=Math.max(v,b)
  }
  assert(x<=u && y<=v,'Pusta warstwa '+svg.slice(0,80))
  return {x:x-3,y:y-3,w:u-x+7,h:v-y+7}
}

export async function vehicleAtlas(models){
  const groups={},sprites=[]
  for(const [id,body] of models){
    const layers=[]
    const add=(svg,kind='body',pivot='0,0,0')=>{
      if(!svg.trim())return
      const layer={svg,kind,pivot}
      layers.push(layer)
      sprites.push(layer)
    }
    let from=0
    for(const m of body.matchAll(/<g data-motion="(\w+)" data-pivot="([^"]+)">([\s\S]*?)<\/g><!--end-part-->/g)){
      add(body.slice(from,m.index))
      add(m[3],m[1],m[2])
      from=m.index+m[0].length
    }
    add(body.slice(from))
    assert(layers.some(p=>p.kind!=='body') && !layers.some(p=>p.svg.includes('data-motion')),id)
    groups[id]=layers
  }
  for(const layer of sprites)Object.assign(layer,await measure(layer.svg))
  // Kolejność rysowania w grze wynika z groups, nie z pozycji na arkuszu.
  const width=1760,gap=5
  let x=gap,y=gap,height=0
  for(const s of sprites.sort((a,b)=>b.h-a.h)){
    if(x+s.w+gap>width){y+=height+gap;height=0;x=gap}
    s.left=x;s.top=y
    height=Math.max(height,s.h)
    x+=s.w+gap
  }
  const h=Math.max(1040,y+height+gap)
  assert(h<=2048,'Atlas za wysoki do importu 2×')
  const rows=sprites.map(s=>`<g transform="translate(${s.left-s.x} ${s.top-s.y})">${s.svg}</g>`)
  const svg=root(width,h)+'\n'+rows.join('\n')+'\n</svg>\n'
  const out=['extends RefCounted','','# Wygenerowano przez scripts/models/build.mjs.','## Ruch, wycinek atlasu, położenie, oś i promień w układzie modelu.','const PARTS = {']
  for(const [id,layers] of Object.entries(groups)){
    out.push(`\t"${id}": [`)
    for(const s of layers){
      const [a,b,r]=s.pivot.split(',')
      out.push(`\t\t["${s.kind}", Rect2(${s.left},${s.top},${s.w},${s.h}), Vector2(${s.x},${s.y}), Vector2(${a},${b}), ${r}],`)
    }
    out.push('\t],')
  }
  out.push('}','')
  return {svg,gd:out.join('\n')}
}
