/* Fondo de ondas de agua (canvas detrás de todo, no recibe clics) + música de fondo con botón */
(()=>{
if(window.__amb)return;window.__amb=true;
const RAIZ=(document.currentScript&&document.currentScript.src)?document.currentScript.src.replace(/js\/[^\/]*$/,''):'';
const st=document.createElement('style');st.textContent=`#ondas{position:fixed;inset:0;width:100%;height:100%;z-index:-1;pointer-events:none;display:block}
#musica{position:fixed;right:16px;bottom:16px;z-index:30;width:46px;height:46px;border-radius:50%;border:2px solid #3A5560;background:#fff;color:#0B2A33;display:grid;place-items:center;cursor:pointer;padding:0;box-shadow:0 2px 8px rgba(0,0,0,.25)}
#musica.err{border-color:#9B1C1C;color:#9B1C1C}
@media print{#ondas,#musica{display:none!important}}`;document.head.append(st);
const cv=document.createElement('canvas');cv.id='ondas';cv.setAttribute('aria-hidden','true');document.body.prepend(cv);
const cx=cv.getContext('2d'),reduce=matchMedia('(prefers-reduced-motion: reduce)').matches;
let W=0,H=0,rip=[],prev=0,next=0,raf=0;
const LIFE=9,SPEED=130,GAP=30,RINGS=8,SQUASH=.45;
function size(){const d=Math.min(devicePixelRatio||1,2);W=innerWidth;H=innerHeight;cv.width=Math.round(W*d);cv.height=Math.round(H*d);cx.setTransform(d,0,0,d,0,0);if(reduce)draw()}
const oscuro=()=>{const t=document.documentElement.dataset.theme;return t=='dark'||(!t&&matchMedia('(prefers-color-scheme: dark)').matches)};
function gota(x,y,t0=0){rip.push({x,y,t:t0})}
function ring(r,ry,x,y,a,col,w){if(r<=0||a<=.01)return;cx.beginPath();cx.ellipse(x,y,r,ry,0,0,Math.PI*2);cx.lineWidth=w;cx.strokeStyle=`rgba(${col},${a})`;cx.stroke()}
function draw(){cx.clearRect(0,0,W,H);const dk=oscuro(),glow=dk?'40,170,230':'4,70,170',lite=dk?'190,245,255':'255,255,255';
for(const g of rip){const f=g.t/LIFE;if(f>=1)continue;const fade=Math.pow(1-f,1.6),R=g.t*SPEED;
for(let k=0;k<RINGS;k++){const r=R-k*GAP;if(r<=0)continue;const a=Math.min(1,fade*(1-k/(RINGS+1))*1.25),ry=r*SQUASH;
ring(r,ry,g.x,g.y,a*.55,glow,9-k*.8);ring(r,ry,g.x,g.y,a*.9,lite,2.4)}}}
function frame(ts){raf=requestAnimationFrame(frame);const dt=Math.min(.05,(ts-prev)/1000||0);prev=ts;
rip.forEach(g=>g.t+=dt);rip=rip.filter(g=>g.t<LIFE);
next-=dt;if(next<=0){gota(W*(.15+Math.random()*.7),H*(.2+Math.random()*.65));next=1.3+Math.random()*1.8}
draw()}
function inicia(){if(reduce){gota(W*.6,H*.55,3.2);draw();return}gota(W*.62,H*.5,.4);raf=requestAnimationFrame(frame)}
addEventListener('resize',size);
document.addEventListener('visibilitychange',()=>{if(reduce)return;if(document.hidden)cancelAnimationFrame(raf);else{prev=performance.now();raf=requestAnimationFrame(frame)}});
// una gota extra donde se hace clic o toque (solo escucha; no bloquea ni cambia nada de la pantalla)
addEventListener('pointerdown',e=>{if(!reduce&&rip.length<14)gota(e.clientX,e.clientY)},{passive:true,capture:true});
size();inicia();

/* ───── Música de fondo ───── */
const au=new Audio((RAIZ||'')+'audio/ambiente.mp3?v=2');au.loop=true;au.volume=.35;au.preload='auto';
const ls={get:k=>{try{return localStorage.getItem(k)}catch(e){return null}},set:(k,v)=>{try{localStorage.setItem(k,v)}catch(e){}}};
const btn=document.createElement('button');btn.id='musica';btn.type='button';document.body.append(btn);
const IC={on:'<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M11 5 6 9H3v6h3l5 4z"/><path d="M15.5 8.5a5 5 0 0 1 0 7M18.5 5.5a9 9 0 0 1 0 13"/></svg>',
off:'<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M11 5 6 9H3v6h3l5 4z"/><path d="M22 9l-6 6M16 9l6 6"/></svg>'};
let quiere=ls.get('musica')!=='0';
const ui=()=>{const s=!au.paused;btn.innerHTML=s?IC.on:IC.off;btn.setAttribute('aria-pressed',String(s));btn.setAttribute('aria-label',s?'Silenciar música de fondo':'Activar música de fondo');btn.title=btn.getAttribute('aria-label')};
const pos=parseFloat(sessionStorage.getItem('musicaPos')||'0');if(pos>0)au.addEventListener('loadedmetadata',()=>{try{au.currentTime=pos%(au.duration||1e9)}catch(e){}},{once:true});
const play=()=>au.play().then(ui,ui);
au.addEventListener('play',ui);au.addEventListener('pause',ui);
au.addEventListener('error',()=>{btn.classList.add('err');btn.setAttribute('aria-label','No se pudo cargar audio/ambiente.mp3');btn.title='No se pudo cargar audio/ambiente.mp3 (revisa que exista la carpeta audio)';console.warn('Agua-cero: no se pudo cargar',au.src)});
btn.addEventListener('click',()=>{if(au.paused){quiere=true;ls.set('musica','1');play()}else{quiere=false;ls.set('musica','0');au.pause()}});
// los navegadores bloquean el sonido hasta que la persona toca algo: se inicia con el primer toque o tecla
const arranca=()=>{if(quiere&&au.paused)play();if(!quiere||!au.paused){['pointerdown','keydown'].forEach(t=>removeEventListener(t,arranca,true))}};
['pointerdown','keydown'].forEach(t=>addEventListener(t,arranca,{capture:true,passive:true}));
if(quiere)play();ui();
addEventListener('pagehide',()=>{try{sessionStorage.setItem('musicaPos',String(au.currentTime))}catch(e){}});
})();
