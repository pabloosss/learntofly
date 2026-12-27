// Uruchom z dowolnego katalogu: node scripts/models/build.mjs
// Pojazdy korzystają z identyfikatorów i osobnych warstw.
// Pozostałe atlasy zachowują kolejność z zapisów.
import fs from 'node:fs'
import {fileURLToPath} from 'node:url'
import assert from 'node:assert/strict'
import {groups} from './catalog.mjs'
const root=new URL('../../game/',import.meta.url)
const families=['vehicles','wings','engines','loads']
const dir=new URL('models/',root)
fs.mkdirSync(dir,{recursive:true})
const check=process.argv.includes('--check')
function write(file,source){
  if(check)assert(fs.readFileSync(file,'utf8')===source,'Odbuduj '+fileURLToPath(file))
  else fs.writeFileSync(file,source)
}
for (const [slot,family] of families.entries()){
  const build=(await import('./'+family+'.mjs')).default
  const models=new Map()
  build((id,model)=>{
    assert(!models.has(id),'Powtórzony model '+id)
    assert(model.length>70 && !/undefined|NaN|Infinity|<image|<script|<text/.test(model),'Błędna geometria '+id)
    models.set(id,model)
  })
  const ids = groups[slot].map(item => item.id)
  if(slot===3)ids.push('parasol_folded')
  assert.deepEqual([...models.keys()].sort(),[...ids].sort())
  if(slot===0)ids.sort((a,b)=>groups[0].find(x=>x.id===a).price-groups[0].find(x=>x.id===b).price)
  const cells=ids.map((id,i)=>`<g id="${id}" transform="translate(${i%4*440} ${Math.floor(i/4)*260})">\n${models.get(id).replaceAll('><','>\n<')}\n</g>`)
  const svg=`<svg xmlns="http://www.w3.org/2000/svg" width="1760" height="${Math.ceil(ids.length/4)*260}" fill="none" stroke="#25313b" stroke-width="5" stroke-linejoin="round" stroke-linecap="round">\n${cells.join('\n')}\n</svg>\n`
  const file=new URL(family+'.svg',dir)
  if(slot===0){
    const {vehicleAtlas}=await import('./layers.mjs')
    const atlas=await vehicleAtlas(models)
    write(new URL('../grafika/pojazdy.svg',root),svg)
    write(new URL('render/VehicleLayout.gd',root),atlas.gd)
    write(file,atlas.svg)
  }else write(file,svg)
  console.log(family,models.size)
}
