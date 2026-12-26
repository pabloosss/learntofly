"""Połącz standardowy eksport Web Godota bez wątków w jeden plik HTML."""
import gzip
import json
import sys
from base64 import b64encode
from pathlib import Path
from html import escape

src, dest = map(Path, sys.argv[1:3])
def data(file, zipped=False):
    buf = (src / file).read_bytes()
    if zipped:
        buf = gzip.compress(buf, compresslevel=8, mtime=0)
    return b64encode(buf).decode()

html = (src / 'index.html').read_text(encoding='utf-8').replace('lang="en"', 'lang="pl"')
for name in ['index.png','index.icon.png','index.apple-touch-icon.png']:
    html = html.replace('"'+name+'"', '"data:image/png;base64,'+data(name)+'"')
js = (src / 'index.js').read_text(encoding='utf-8')
# Pliki lokalne nie rejestrują aktualizacji PWA.
js = js.replace('if("serviceWorker"in navigator)', 'if(location.protocol !== "file:" && "serviceWorker"in navigator)')
for ext in ['.audio.worklet.js' ,'.audio.position.worklet.js']:
    pattern = 'return `${loadPath}'+ext+'`;'
    assert pattern in js, 'Nieobsługiwana wersja szablonu'
    js = js.replace(pattern, 'return URL.createObjectURL(new Blob([atob("'+data('index'+ext)+'")], {type:"text/javascript"}));')
assert 'return fetch(file).then(' in js
js = js.replace('return fetch(file).then(', 'return unpackOffline(file).then(')
embedded = json.dumps({name:data(name, True) for name in ['index.pck','index.wasm']},separators=(',',':'))
unpack = '''
async function unpackOffline(file) {
 const bin = atob(embeddedGame[file]);
 delete embeddedGame[file];
 const bytes = new Uint8Array(bin.length);
 for(let i=0;i<bin.length;i++)bytes[i]=bin.charCodeAt(i);
 const stream=new Blob([bytes]).stream().pipeThrough(new DecompressionStream("gzip"));
 return new Response(stream,{headers:{"Content-Type":file.endsWith(".wasm")?"application/wasm":"application/octet-stream"}});
}
'''
html = html.replace('<script src="index.js"></script>', '<script>const embeddedGame='+embedded+';'+unpack+js.replace('</script>',r'<\/script>')+'</script>')
license_text = (Path(__file__).parent.parent / "LICENCJE.txt").read_text(encoding="utf-8")
html = html.replace("</body>", '<template id="licencje"><pre>'+escape(license_text)+'</pre></template></body>')
dest.write_text(html,encoding='utf-8')
