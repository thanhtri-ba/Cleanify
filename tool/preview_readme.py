#!/usr/bin/env python3
"""Render README and CONTRIBUTING as a local, tabbed documentation preview.
Requires markdown-it-py in the Python environment. Does not modify app code.
"""
from pathlib import Path
import argparse
import json
import re
import posixpath
from markdown_it import MarkdownIt

ROOT = Path(__file__).resolve().parents[1]
PAGES = [
    ('readme', 'README', 'README.md'),
    ('contributing', 'Contributing', 'CONTRIBUTING.md'),
    ('conduct', 'Code of Conduct', 'CODE_OF_CONDUCT.md'),
    ('security', 'Security', 'SECURITY.md'),
    ('docs', 'Tài liệu', 'docs/00-DOCUMENTATION-INDEX.md'),
    ('roadmap', 'Roadmap', 'docs/37-IMPLEMENTATION-PLAN.md'),
    ('changelog', 'Changelog', 'CHANGELOG.md'),
    ('status', 'Tiến độ', 'docs/42-PROJECT-STATUS.md'),
]
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--output', type=Path, default=ROOT / 'docs/assets/readme/preview.html')
args = parser.parse_args()
md = MarkdownIt('commonmark', {'html': True}).enable('table')
book = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 5c-3-2-6-2-9-1v15c3-1 6-1 9 1m0-15c3-2 6-2 9-1v15c-3-1-6-1-9 1V5Z"/></svg>'
people = '<svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="9" cy="7" r="3"/><path d="M3 20v-2a6 6 0 0 1 12 0v2m2-16a3 3 0 0 1 0 6m4 10v-2a6 6 0 0 0-4-5"/></svg>'
style = '''*{box-sizing:border-box}body{margin:0;background:#fff;color:#1f2328;font:16px/1.6 -apple-system,BlinkMacSystemFont,Arial,sans-serif}.shell{max-width:1340px;margin:32px auto;border:1px solid #d0d7de;border-radius:8px;overflow:hidden}.tabs{display:flex;overflow-x:auto;gap:4px;padding:0 16px;border-bottom:1px solid #d0d7de;background:#f6f8fa}.tabs button{flex:none;white-space:nowrap;display:flex;align-items:center;gap:10px;position:relative;padding:19px 12px;border:0;border-bottom:3px solid transparent;background:transparent;color:inherit;font:inherit;cursor:pointer}.tabs button[aria-selected=true]{font-weight:650;border-bottom-color:#fd8c73}.tabs button:focus-visible{outline:2px solid #0969da;outline-offset:-5px;border-radius:5px}.tabs svg{width:22px;height:22px;fill:none;stroke:#656d76;stroke-width:1.8;stroke-linecap:round;stroke-linejoin:round}article{padding:42px}article[hidden]{display:none}img{max-width:100%;vertical-align:middle}h1,h2{border-bottom:1px solid #d8dee4;padding-bottom:10px}h2{margin-top:32px}h3{margin-top:24px}a{color:#0969da;text-decoration:none}a:hover{text-decoration:underline}table{border-collapse:collapse;max-width:100%;display:block;overflow:auto}td,th{border:1px solid #d0d7de;padding:12px}blockquote{margin:16px 0;padding:0 16px;border-left:4px solid #d0d7de;color:#59636e}pre{background:#f6f8fa;padding:16px;overflow:auto}code{font-family:monospace}summary{cursor:pointer}p{margin:16px 0}@media(max-width:700px){.shell{margin:12px 8px}article{padding:22px 16px}.tabs{padding:0 5px}.tabs button{padding:15px 10px}}@media(prefers-color-scheme:dark){body{background:#0d1117;color:#e6edf3}.shell,.tabs,td,th{border-color:#30363d}.tabs{background:#0d1117}h1,h2{border-color:#30363d}a{color:#58a6ff}blockquote{color:#8b949e;border-color:#30363d}pre{background:#161b22}.tabs svg{stroke:#8b949e}}'''
script = r'''const tabs=[...document.querySelectorAll('[role=tab]')];const pages=__PAGES__;let active='readme';function select(name){if(!tabs.some(t=>t.dataset.panel===name))name='readme';active=name;tabs.forEach(t=>{const on=t.dataset.panel===name;t.setAttribute('aria-selected',String(on));t.tabIndex=on?0:-1;document.getElementById(t.getAttribute('aria-controls')).hidden=!on;});const t=tabs.find(t=>t.dataset.panel===name);document.title=t.textContent.trim()+' · Cleanify';t.scrollIntoView({block:'nearest',inline:'nearest'});}tabs.forEach((t,i)=>{t.addEventListener('click',()=>select(t.dataset.panel));t.addEventListener('keydown',e=>{let n;if(e.key==='ArrowRight')n=(i+1)%tabs.length;else if(e.key==='ArrowLeft')n=(i+tabs.length-1)%tabs.length;else if(e.key==='Home')n=0;else if(e.key==='End')n=tabs.length-1;else return;e.preventDefault();select(tabs[n].dataset.panel);tabs[n].focus();});});document.querySelectorAll('article').forEach(panel=>{const seen={};panel.querySelectorAll('h1,h2,h3,h4').forEach(h=>{let slug=h.textContent.toLowerCase().replace(/[^\p{L}\p{N}_\s-]/gu,'').replace(/ /g,'-');let n=seen[slug]||0;seen[slug]=n+1;h.dataset.anchor=slug+(n?'-'+n:'');h.id=panel.id+'--'+h.dataset.anchor;});});select(new URLSearchParams(location.search).get('tab')||'readme');document.addEventListener('click',e=>{const a=e.target.closest('a');if(!a)return;const raw=a.getAttribute('href');if(!raw)return;const url=new URL(raw,document.baseURI);const page=pages.find(p=>new URL(p[2],document.baseURI).pathname===url.pathname);if(!page)return;e.preventDefault();select(page[0]);if(url.hash){const anchor=decodeURIComponent(url.hash.slice(1));const target=[...document.getElementById('panel-'+active).querySelectorAll('[data-anchor]')].find(h=>h.dataset.anchor===anchor);if(target){target.closest('details')?.setAttribute('open','');target.scrollIntoView();}}else window.scrollTo(0,0);});'''.replace('__PAGES__', json.dumps(PAGES, ensure_ascii=False))
html = '<!doctype html><html lang="vi"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>README · Cleanify</title><base href="'+ROOT.as_uri()+'/"><style>'+style+'</style><main class="shell"><nav class="tabs" role="tablist" aria-label="Tài liệu dự án">'
icons = {
 'conduct':'<path d="M12 21s-9-5-9-12a5 5 0 0 1 9-3 5 5 0 0 1 9 3c0 7-9 12-9 12Z"/>',
 'security':'<path d="M12 2 3 6v6c0 6 9 10 9 10s9-4 9-10V6Z"/>',
 'roadmap':'<path d="m3 5 6-3 6 3 6-3v17l-6 3-6-3-6 3Zm6-3v17m6-14v17"/>',
 'changelog':'<path d="M4 4h16v16H4Zm4 5h8m-8 4h8m-8 4h5"/>',
 'status':'<path d="M4 20V10m8 10V4m8 16v-7"/>',
}
for i,(name,label,filename) in enumerate(PAGES):
    icon=people if name=='contributing' else book
    if name in icons:icon='<svg viewBox="0 0 24 24" aria-hidden="true">'+icons[name]+'</svg>'
    html+='<button id="tab-'+name+'" role="tab" data-panel="'+name+'" aria-controls="panel-'+name+'" aria-selected="'+str(i==0).lower()+'" tabindex="'+('0' if i==0 else '-1')+'">'+icon+label+'</button>'
html+='</nav>'
for i,(name,label,filename) in enumerate(PAGES):
    content=md.render((ROOT/filename).read_text())
    def rebase(match):
        attr,quote,target=match.groups()
        if target.startswith(('http:', 'https:', 'mailto:', 'data:', 'file:', '/')):return match.group(0)
        path,sep,fragment=target.partition('#')
        path=posixpath.normpath(posixpath.join(posixpath.dirname(filename),path)) if path else filename
        return attr+'='+quote+path+(sep+fragment if sep else '')+quote
    content=re.sub(r'(href|src|srcset)=(["\'])([^"\']+)\2',rebase,content)
    html+='<article id="panel-'+name+'" role="tabpanel" aria-labelledby="tab-'+name+'"'+(' hidden' if i else '')+'>'+content+'</article>'
html+='</main><script>'+script+'</script></html>'
args.output.parent.mkdir(parents=True,exist_ok=True)
args.output.write_text(html)
print(args.output)
