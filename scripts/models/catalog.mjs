import {readFileSync} from 'node:fs'
import assert from 'node:assert/strict'

// KIT zamyka plik GDScript. Oba generatory zachowują kolejność z zapisów gry.
const file = new URL('../../game/progression/Catalog.gd', import.meta.url)
const source = readFileSync(file, 'utf8')
const declaration = /^const KIT\s*=\s*/m.exec(source)
assert(declaration, 'Brak tablicy KIT w katalogu części')
export const groups = JSON.parse(source.slice(declaration.index + declaration[0].length))
assert.equal(groups.length, 4)
