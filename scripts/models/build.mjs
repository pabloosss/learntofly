// Uruchom z dowolnego katalogu: node scripts/models/build.mjs
// Atlas jest ułożony według Catalog.KIT. Nazwy plików i indeksy są wspólne
// dla warsztatu i lotu, także gdy dwie części należą do jednej rodziny fizyki.
import fs from 'node:fs'
import {fileURLToPath} from 'node:url'
import assert from 'node:assert/strict'
const root=new URL('../../game/',import.meta.url)
const source=fs.readFileSync(new URL('progression/Catalog.gd',root),'utf8').split('const KIT = [')[1]
const items=[...source.matchAll(/\{"id":\s*"([^"]+)",\s*"name":\s*"([^"]+)",\s*"art":\s*"([^"]+)"/g)]
const families=['vehicles','wings','engines','loads']
const start=['plank','napkin','none_boost','none_load']
const dir=new URL('models/',root)
fs.mkdirSync(dir,{recursive:true})
const check=process.argv.includes('--check')
for (const [slot,family] of families.entries()){
  const build=(await import('./'+family+'.mjs')).default
  const models=new Map()
  build((id,model)=>{
    assert(!models.has(id),'Powtórzony model '+id)
    assert(model.length>70 && !/undefined|NaN|Infinity|<image|<script|<text/.test(model),'Błędna geometria '+id)
    models.set(id,model)
  })
  const a=items.findIndex(i=>i[1]===start[slot])
  const b=slot===3?items.length:items.findIndex(i=>i[1]===start[slot+1])
  assert(a>=0 && b>a)
  const ids=items.slice(a,b).map(i=>i[1])
  if(slot===3)ids.push('parasol_folded')
  assert.deepEqual([...models.keys()].sort(),[...ids].sort())
  const cells=ids.map((id,i)=>`<g id="${id}" transform="translate(${i%4*440} ${Math.floor(i/4)*260})">\n${models.get(id).replaceAll('><','>\n<')}\n</g>`)
  const svg=`<svg xmlns="http://www.w3.org/2000/svg" width="1760" height="${Math.ceil(ids.length/4)*260}" fill="none" stroke="#25313b" stroke-width="5" stroke-linejoin="round" stroke-linecap="round">\n${cells.join('\n')}\n</svg>\n`
  const file=new URL(family+'.svg',dir)
  if(check)assert.equal(fs.readFileSync(file,'utf8')===svg,true,'Odbuduj '+fileURLToPath(file))
  else fs.writeFileSync(file,svg)
  console.log(family,models.size)
}
