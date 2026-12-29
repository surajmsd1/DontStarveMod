// Renders every guide picture to PNG tiles + a layout file; pack.py turns them into game textures.
const {chromium}=require('playwright'),fs=require('fs'),S=require('./sketches.js');
const out=process.argv[2]; fs.mkdirSync(out,{recursive:true});
const seedOf=s=>[...s].reduce((a,c)=>a+c.charCodeAt(0),0)%97;
function rnd(seed){let x=seed*7919+13;return()=>(x=(x*1103515245+12345)&0x7fffffff)/0x7fffffff}
function wobble(id,seed,f,k){return `<filter id="${id}" x="-10%" y="-10%" width="120%" height="120%"><feTurbulence type="fractalNoise" baseFrequency="${f}" numOctaves="2" seed="${seed}"/><feDisplacementMap in="SourceGraphic" scale="${k}" xChannelSelector="R" yChannelSelector="G"/></filter>`}
function hatch(r,n,op,w){let d='';for(let i=0;i<n;i++){const x=r()*300-30,y=r()*280-10,l=30+r()*60;d+=`M${x} ${y} q${l/2} ${-l*.5-8*r()} ${l} ${-l*.7} `}return `<path d="${d}" fill="none" stroke="#120d0a" stroke-width="${w}" stroke-linecap="round" opacity="${op}"/>`}
function sketch(id,veiled){const s=S[id],sd=seedOf(id),r=rnd(sd);
 const clip=`<clipPath id="c">${s.body}</clipPath>`;
 if(veiled) return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="-8 -8 272 272" width="256" height="256"><defs>${wobble('w',sd,.035,16)}${wobble('w2',sd+5,.05,22)}${clip}<radialGradient id="mg"><stop offset=".6" stop-color="#fff"/><stop offset="1" stop-color="#000"/></radialGradient><mask id="m"><ellipse cx="128" cy="130" rx="132" ry="126" fill="url(#mg)"/></mask><radialGradient id="g"><stop offset="0" stop-color="#120d0a" stop-opacity=".55"/><stop offset="1" stop-color="#120d0a" stop-opacity="0"/></radialGradient></defs>
 <ellipse cx="128" cy="140" rx="128" ry="112" fill="url(#g)"/>
 <g filter="url(#w)"><g fill="#17100c" stroke="#17100c" stroke-width="9" stroke-linejoin="round">${s.body}</g></g>
 <g mask="url(#m)"><g filter="url(#w2)">${hatch(r,34,.75,3.2)}</g></g><g clip-path="url(#c)" opacity=".3"><g stroke="#8a765c">${hatch(r,26,.9,1.6).replace('#120d0a','#8a765c')}</g></g>
 <g fill="#efe2c0" opacity=".9" filter="url(#w)">${s.eyes}</g></svg>`;
 return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="-8 -8 272 272" width="256" height="256"><defs>${wobble('w',sd,.03,7)}${wobble('w2',sd+3,.04,9)}${clip}</defs>
 <g filter="url(#w)"><g fill="${s.tint}" stroke="#1c1510" stroke-width="7" stroke-linejoin="round">${s.body}</g>
 <g clip-path="url(#c)"><g fill="${s.tint}">${s.body}</g><g transform="translate(26 30)" opacity=".28" fill="#1c1510"><g>${s.body}</g></g>${hatch(r,40,.32,1.8)}</g>
 <g fill="#f3e7c8" stroke="#1c1510" stroke-width="3">${s.eyes}</g><g fill="none" stroke="#1c1510" stroke-width="3.6" stroke-linecap="round" stroke-linejoin="round">${s.ink}</g></g>
 <g filter="url(#w2)" fill="none" stroke="#1c1510" stroke-width="1.6" opacity=".55">${s.body}</g></svg>`}
// torn paper: jagged outline, stains and grain
function paper(w,h,seed,o={}){const r=rnd(seed),pts=[];const m=o.m||14,st=o.step||26,j=o.j||7;
 for(let x=m;x<w-m;x+=st*(.6+r()*.8))pts.push([x,m+r()*j]);for(let y=m;y<h-m;y+=st*(.6+r()*.8))pts.push([w-m-r()*j,y]);
 for(let x=w-m;x>m;x-=st*(.6+r()*.8))pts.push([x,h-m-r()*j]);for(let y=h-m;y>m;y-=st*(.6+r()*.8))pts.push([m+r()*j,y]);
 const d='M'+pts.map(p=>p.map(v=>v.toFixed(1)).join(' ')).join('L')+'Z';
 let stains='';for(let i=0;i<(o.stains||5);i++)stains+=`<circle cx="${r()*w}" cy="${r()*h}" r="${20+r()*60}" fill="none" stroke="#6b4a26" stroke-width="${2+r()*8}" opacity="${.05+r()*.06}"/>`;
 return `<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}"><defs><clipPath id="p"><path d="${d}"/></clipPath>
 <filter id="gr"><feTurbulence type="fractalNoise" baseFrequency=".018 .03" numOctaves="4" seed="${seed}"/><feColorMatrix values="0 0 0 0 .38  0 0 0 0 .25  0 0 0 0 .11  .9 0 0 0 -.33"/></filter>
 <radialGradient id="v" cx=".5" cy=".5" r=".72"><stop offset=".55" stop-color="#5b3b1a" stop-opacity="0"/><stop offset="1" stop-color="#4a2c10" stop-opacity=".62"/></radialGradient></defs>
 <path d="${d}" fill="#120c07" opacity=".55" transform="translate(4 6)"/><path d="${d}" fill="${o.fill||'#d9c194'}"/>
 <g clip-path="url(#p)"><rect width="${w}" height="${h}" filter="url(#gr)" opacity=".5"/>${stains}<rect width="${w}" height="${h}" fill="url(#v)"/>${o.extra||''}</g>
 <path d="${d}" fill="none" stroke="#20140a" stroke-width="${o.line||5}" stroke-linejoin="round"/></svg>`}
const ink='#1c1510';
const icon={
 good:`<g filter="url(#w)"><path d="M32 54 C6 36 6 14 20 10 C28 8 32 16 32 20 C32 16 36 8 44 10 C58 14 58 36 32 54Z" fill="#7d8f4a" stroke="${ink}" stroke-width="4"/><path d="M22 30 L30 38 L43 22" fill="none" stroke="#f3e7c8" stroke-width="5" stroke-linecap="round"/></g>`,
 bad:`<g filter="url(#w)"><path d="M12 30 C10 12 22 6 32 6 C42 6 54 12 52 30 C52 38 46 40 45 44 L44 54 L20 54 L19 44 C18 40 12 38 12 30Z" fill="#a5432f" stroke="${ink}" stroke-width="4"/><circle cx="24" cy="29" r="5.5" fill="${ink}"/><circle cx="40" cy="29" r="5.5" fill="${ink}"/><path d="M27 54 v-9 M32 54 v-9 M37 54 v-9" stroke="${ink}" stroke-width="3"/></g>`,
 tip:`<g filter="url(#w)"><path d="M14 50 L44 14 L52 20 L22 56 L12 58Z" fill="#c79a45" stroke="${ink}" stroke-width="4" stroke-linejoin="round"/><path d="M40 20 L48 26" stroke="${ink}" stroke-width="3"/></g>`,
 book:`<g filter="url(#w)"><path d="M8 14 C18 8 28 10 32 16 C36 10 46 8 56 14 L56 52 C46 47 36 48 32 54 C28 48 18 47 8 52Z" fill="#8c3b2b" stroke="${ink}" stroke-width="4"/><path d="M32 16 V53 M14 22 C20 19 26 20 28 23 M14 30 C20 27 26 28 28 31 M50 22 C44 19 38 20 36 23 M50 30 C44 27 38 28 36 31" fill="none" stroke="#f0ddb0" stroke-width="3"/></g>`,
 // the narrator: a grin and two eyes under a tall hat
 narrator:`<g filter="url(#w)"><path d="M14 40 C14 30 50 30 50 40 C50 54 42 62 32 62 C22 62 14 54 14 40Z" fill="#cdbb9a" stroke="${ink}" stroke-width="3.5"/><path d="M18 34 L20 6 L44 6 L46 34Z" fill="#241a16" stroke="${ink}" stroke-width="3"/><path d="M6 34 C20 28 44 28 58 34 C46 41 18 41 6 34Z" fill="#241a16" stroke="${ink}" stroke-width="3"/><path d="M19 27 L45 27" stroke="#8c3b2b" stroke-width="5"/><circle cx="25" cy="44" r="2.6" fill="${ink}"/><circle cx="39" cy="44" r="2.6" fill="${ink}"/><path d="M20 41 l8 -1 M44 40 l-8 -1" stroke="${ink}" stroke-width="2"/><path d="M22 51 C28 58 38 58 44 49 C38 53 28 53 22 51Z" fill="#f3e7c8" stroke="${ink}" stroke-width="2"/></g>`,
 locked:`<g filter="url(#w)"><path d="M4 14 C24 8 42 18 60 11 L58 50 C40 57 22 47 6 54Z" fill="#17100c"/><path d="M8 24 L56 18 M8 34 L56 30 M10 44 L54 41" stroke="#3a2a1e" stroke-width="3"/><text x="32" y="43" text-anchor="middle" font-size="30" font-family="serif" font-weight="bold" fill="#d9c194">?</text></g>`,
 tick:`<path filter="url(#w)" d="M10 34 L26 50 L54 14" fill="none" stroke="#5f7030" stroke-width="10" stroke-linecap="round" stroke-linejoin="round"/>`,
 box:`<path filter="url(#w)" d="M12 14 L52 11 L54 51 L10 54Z" fill="none" stroke="${ink}" stroke-width="5"/>`,
};
const tiles={};
for(const id in S){tiles['boss_'+id]=[256,256,sketch(id,false)];tiles['veil_'+id]=[256,256,sketch(id,true)]}
for(const k in icon)tiles['icon_'+k]=[128,128,`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" width="128" height="128"><defs>${wobble('w',seedOf(k),.06,3)}</defs>${icon[k]}</svg>`];
tiles.card=[1024,512,paper(1024,512,11,{m:16,step:34,j:12,line:7})];
tiles.bubble=[1024,256,paper(1024,256,23,{m:14,step:30,j:9,line:6,fill:'#cdb88e'})];
tiles.page=[1024,1024,paper(1024,1024,5,{m:18,step:44,j:16,stains:9,line:8})];
tiles.tab=[512,96,paper(512,96,31,{m:7,step:26,j:5,stains:1,line:5,fill:'#bfa274'})];
tiles.tab_on=[512,96,paper(512,96,31,{m:7,step:26,j:5,stains:1,line:5,fill:'#e4cf9f'})];
tiles.cover=[1024,1024,`<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024"><defs>${wobble('w',8,.02,10)}<filter id="lt"><feTurbulence type="fractalNoise" baseFrequency=".12" numOctaves="3" seed="4"/><feColorMatrix values="0 0 0 0 .05  0 0 0 0 .02  0 0 0 0 .02  1.2 0 0 0 -.45"/></filter></defs><g filter="url(#w)"><rect x="18" y="18" width="988" height="988" rx="26" fill="#4a2119" stroke="#140a07" stroke-width="14"/><rect x="46" y="46" width="932" height="932" rx="14" fill="none" stroke="#a5793b" stroke-width="5" stroke-dasharray="26 12"/></g><rect x="22" y="22" width="980" height="980" rx="24" filter="url(#lt)" opacity=".7"/></svg>`];
(async()=>{const b=await chromium.launch();const p=await b.newPage();const layout={};
 for(const [k,[w,h,svg]] of Object.entries(tiles)){await p.setViewportSize({width:w,height:h});await p.setContent(`<style>*{margin:0}body{background:transparent}svg{display:block}</style>${svg}`);await p.screenshot({path:`${out}/${k}.png`,omitBackground:true});layout[k]=[w,h]}
 fs.writeFileSync(`${out}/layout.json`,JSON.stringify(layout));await b.close()})();
