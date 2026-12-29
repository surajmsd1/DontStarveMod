// Draws the JSON from guide_shots.lua as pictures, with open fonts standing in for the game's. node render.js in.json outdir tiledir fontdir
const {chromium}=require('playwright'),fs=require('fs');const [,,inp,out,tiles,fd]=process.argv;
const S=JSON.parse(fs.readFileSync(inp));fs.mkdirSync(out,{recursive:true});const u=(f,m)=>`data:${m};base64,${fs.readFileSync(f).toString('base64')}`;
const cache={},img=n=>cache[n]??=fs.existsSync(`${tiles}/${n}.png`)?u(`${tiles}/${n}.png`,'image/png'):'';
const css=['bellefair','londrina-solid'].map(f=>`@font-face{font-family:${f};src:url(${u(`${fd}/node_modules/@fontsource/${f}/files/${f}-latin-400-normal.woff2`,'font/woff2')})}`).join('');
const esc=s=>s.replace(/&/g,'&amp;').replace(/</g,'&lt;');
(async()=>{const b=await chromium.launch(),p=await b.newPage({viewport:{width:1280,height:720}});
for(const [n,L] of Object.entries(S)){let h='';for(const d of L){const c=d.clip?`clip-path:inset(${720-d.clip[1]-d.clip[3]}px ${1280-d.clip[0]-d.clip[2]}px ${d.clip[1]}px ${d.clip[0]}px);`:'';
 let s;if(d.kind=='image'){const src=img(d.tex.replace('.tex',''));const t=d.tint&&d.tex=='square.tex'?`background:rgba(${d.tint.slice(0,3).map(v=>v*255)},${d.tint[3]});`:'';if(!src&&!t&&d.tex.match(/blank|clickbox/))continue;
  if(d.tex=='square.tex')d.w=d.h=3000;
  s=`<div style="position:absolute;left:${d.x-d.w/2}px;top:${720-d.y-d.h/2}px;width:${d.w}px;height:${d.h}px;${src?`background:url(${src}) 0 0/100% 100%`:t||'background:#0003;border:1px dashed #0006'}"></div>`}
 else{const f=d.font=='bellefair'?'bellefair':'londrina-solid',k=(d.colour||[1,1,1,1]);s=`<div style="position:absolute;left:${d.x-d.w/2}px;top:${720-d.y-d.h/2}px;white-space:pre;font:${d.size*.92}px/${d.size}px ${f};color:rgba(${k.slice(0,3).map(v=>v*255)},${k[3]??1})">${esc(d.str)}</div>`}
 h+=`<div style="position:absolute;inset:0;${c}">${s}</div>`}
 await p.setContent(`<style>${css}*{margin:0}body{background:#5d6b45;width:1280px;height:720px;overflow:hidden}</style>${h}`);await p.evaluate(()=>document.fonts.ready);await p.screenshot({path:`${out}/${n}.png`})}
await b.close()})();
