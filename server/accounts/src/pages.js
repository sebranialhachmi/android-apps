// صفحات الويب الصغيرة للحساب: تغيير كلمة المرور وحذف الحساب (Google Play يطلب رابط حذف على الويب).
// كلمة المرور تُشتق في المتصفح بنفس طريقة التطبيق، ولا تُرسل للخادم.

const esc = (s) => String(s).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]);

const CSS = `
:root{color-scheme:light dark;--g:#2F7A5C;--g2:#1f5a43;--bg:#f4f7f5;--card:#fff;--ink:#1d2b24;--soft:#5b6b63;--line:#dfe7e2;--red:#c0392b;--ease:cubic-bezier(.22,1,.36,1)}
@media (prefers-color-scheme:dark){:root{--bg:#111815;--card:#1a231f;--ink:#e8efeb;--soft:#a3b2aa;--line:#2b3832}}
*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--ink);font:16px/1.7 Tahoma,"Segoe UI",Arial,sans-serif}
main{max-width:440px;margin:0 auto;padding:28px 18px 48px}
.card{background:var(--card);border:1px solid var(--line);border-radius:20px;padding:24px;box-shadow:0 10px 30px rgba(0,0,0,.06)}
h1{font-size:22px;margin:0 0 6px}p{margin:0 0 14px;color:var(--soft)}
label{display:block;font-weight:700;margin:14px 0 6px;font-size:14px}
input{width:100%;padding:13px 14px;border:1.5px solid var(--line);border-radius:14px;background:transparent;color:var(--ink);font:inherit;direction:ltr;text-align:left;transition:border-color .25s var(--ease),box-shadow .25s var(--ease)}
input:focus{outline:none;border-color:var(--g);box-shadow:0 0 0 4px rgba(47,122,92,.18)}
.btn{position:relative;overflow:hidden;width:100%;margin-top:20px;padding:14px;border:0;border-radius:16px;background:var(--g);color:#fff;font:inherit;font-weight:700;cursor:pointer;transition:transform .25s var(--ease),background .25s var(--ease),box-shadow .25s var(--ease)}
.btn:hover{background:var(--g2);box-shadow:0 8px 20px rgba(47,122,92,.25)}.btn:active{transform:scale(.97)}
.btn:focus-visible{outline:3px solid rgba(47,122,92,.45);outline-offset:3px}
.btn .bar{position:absolute;inset:0;transform-origin:left;transform:scaleX(0);background:rgba(255,255,255,.22);transition:transform .45s var(--ease)}
.btn span{position:relative}
.btn[data-state=busy]{cursor:progress}
.btn[data-state=done]{background:#1e8a5a}
.hold{background:transparent;color:var(--red);border:1.5px solid var(--red)}
.hold:hover{background:rgba(192,57,43,.06);box-shadow:none}
.hold .bar{background:var(--red);transition:none}
.hold.filling span,.hold[data-state=busy] span,.hold[data-state=done] span{color:#fff}
.msg{min-height:24px;margin-top:14px;font-weight:700}.msg.err{color:var(--red)}.msg.ok{color:var(--g)}
small{display:block;color:var(--soft);margin-top:10px;font-size:13px}
@media (prefers-reduced-motion:reduce){*{transition:none!important;animation:none!important}}
`;

// نفس اشتقاق التطبيق: PBKDF2-SHA256، 100000 دورة، الملح "bilalapps-accounts-v1:" + الإيميل.
const DERIVE_JS = `
async function deriveKey(email,pw){
  const enc=new TextEncoder();
  const base=await crypto.subtle.importKey('raw',enc.encode(pw),'PBKDF2',false,['deriveBits']);
  const bits=await crypto.subtle.deriveBits({name:'PBKDF2',hash:'SHA-256',salt:enc.encode('bilalapps-accounts-v1:'+email.trim().toLowerCase()),iterations:100000},base,256);
  let s='';for(const b of new Uint8Array(bits))s+=String.fromCharCode(b);return btoa(s);
}
function progress(btn,on){const bar=btn.querySelector('.bar');btn.dataset.state=on?'busy':'';btn.setAttribute('aria-busy',on?'true':'false');
  if(on){bar.style.transition='transform 1.6s cubic-bezier(.22,1,.36,1)';requestAnimationFrame(()=>bar.style.transform='scaleX(.85)');}
  else{bar.style.transition='transform .3s cubic-bezier(.22,1,.36,1)';bar.style.transform='scaleX(0)';}}
function finish(btn,label){const bar=btn.querySelector('.bar');bar.style.transition='transform .3s cubic-bezier(.22,1,.36,1)';bar.style.transform='scaleX(1)';
  setTimeout(()=>{btn.dataset.state='done';btn.querySelector('span').textContent=label;bar.style.transform='scaleX(0)';},300);}
function say(t,ok){const m=document.getElementById('msg');m.textContent=t;m.className='msg '+(ok?'ok':'err');}
`;

export function page(title, inner) {
  return `<!doctype html><html lang="ar" dir="rtl"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="robots" content="noindex"><meta name="color-scheme" content="light dark"><title>${esc(title)}</title><style>${CSS}</style></head>
<body><main><div class="card">${inner}</div></main></body></html>`;
}

export function homePage() {
  return page('حسابات كنّاش', `<h1>حسابات كنّاش وصيانة السيارة</h1>
<p>هذا خادم الحسابات والنسخ الاحتياطي لتطبيقات كنّاش وصيانة السيارة.</p>
<p><a href="/delete" style="color:var(--red);font-weight:700">حذف حسابي وبياناتي</a></p>`);
}

export function donePage(title, text) {
  return page(title, `<h1>${esc(title)}</h1><p>${esc(text)}</p>`);
}

export function resetPage(email, token) {
  return page('كلمة مرور جديدة', `<h1>كلمة مرور جديدة</h1>
<p>للحساب <b dir="ltr">${esc(email)}</b></p>
<form id="f" novalidate>
<label for="p1">كلمة المرور الجديدة (8 أحرف على الأقل)</label><input id="p1" type="password" autocomplete="new-password" required minlength="8">
<label for="p2">أعد كتابتها</label><input id="p2" type="password" autocomplete="new-password" required minlength="8">
<button class="btn" id="b" type="submit"><i class="bar"></i><span>احفظ كلمة المرور</span></button>
<div id="msg" class="msg" role="status" aria-live="polite"></div>
</form>
<script>${DERIVE_JS}
const email=${JSON.stringify(email)},token=${JSON.stringify(token)};
document.getElementById('f').addEventListener('submit',async(e)=>{e.preventDefault();const b=document.getElementById('b');if(b.dataset.state)return;
 const p1=document.getElementById('p1').value,p2=document.getElementById('p2').value;
 if(p1.length<8)return say('كلمة المرور قصيرة: 8 أحرف على الأقل.');if(p1!==p2)return say('الكلمتان غير متطابقتين.');
 progress(b,true);say('',true);
 try{const key=await deriveKey(email,p1);const r=await fetch('/v1/reset',{method:'POST',headers:{'content-type':'application/json'},body:JSON.stringify({token,key})});
  if(r.ok){finish(b,'تم الحفظ');say('تم. ارجع للتطبيق وسجّل الدخول بكلمة المرور الجديدة.',true);}
  else{progress(b,false);const j=await r.json().catch(()=>({}));say(j.error==='invalid_token'?'انتهت صلاحية الرابط. اطلب رابطًا جديدًا من التطبيق.':'تعذّر الحفظ، حاول مرة أخرى.');}}
 catch(_){progress(b,false);say('تعذّر الاتصال بالخادم. تحقق من الإنترنت وحاول مرة أخرى.');}});
</script>`);
}

export function deletePage() {
  return page('حذف الحساب', `<h1>حذف الحساب والبيانات</h1>
<p>يحذف حسابك في كنّاش وصيانة السيارة وكل النسخ المحفوظة على الخادم نهائيًا. البيانات المحفوظة داخل هاتفك لا تتأثر. يمكنك أيضًا الحذف من داخل التطبيق: حسابي ثم حذف الحساب.</p>
<form id="f" novalidate>
<label for="em">الإيميل</label><input id="em" type="email" autocomplete="email" required>
<label for="pw">كلمة المرور</label><input id="pw" type="password" autocomplete="current-password" required>
<button class="btn hold" id="b" type="button" aria-describedby="hint"><i class="bar"></i><span>اضغط مطولًا للحذف</span></button>
<small id="hint">اضغط على الزر واستمر حتى يمتلئ (ثانية تقريبًا). يعمل أيضًا بالضغط المطول على مفتاح المسافة أو Enter.</small>
<div id="msg" class="msg" role="status" aria-live="polite"></div>
</form>
<script>${DERIVE_JS}
const b=document.getElementById('b'),bar=b.querySelector('.bar');let t0=0,raf=0,fired=false;
const reduce=matchMedia('(prefers-reduced-motion: reduce)').matches;
function start(){if(b.dataset.state||t0)return;const em=document.getElementById('em').value.trim(),pw=document.getElementById('pw').value;
 if(!em.includes('@')||!pw){say('اكتب الإيميل وكلمة المرور أولًا.');return;}
 fired=false;t0=performance.now();b.classList.add('filling');bar.style.transition='none';
 const step=(now)=>{const k=Math.min(1,(now-t0)/1200);bar.style.transform='scaleX('+(reduce?(k<1?0:1):k)+')';if(k<1){raf=requestAnimationFrame(step);}else{fired=true;t0=0;go(em,pw);}};raf=requestAnimationFrame(step);}
function stop(){if(!t0)return;cancelAnimationFrame(raf);t0=0;if(!fired){b.classList.remove('filling');bar.style.transition='transform .3s cubic-bezier(.22,1,.36,1)';bar.style.transform='scaleX(0)';}}
b.addEventListener('pointerdown',start);['pointerup','pointerleave','pointercancel'].forEach(e=>b.addEventListener(e,stop));
b.addEventListener('keydown',e=>{if((e.key===' '||e.key==='Enter')&&!e.repeat){e.preventDefault();start();}});
b.addEventListener('keyup',e=>{if(e.key===' '||e.key==='Enter')stop();});
async function go(em,pw){b.dataset.state='busy';b.querySelector('span').textContent='جارٍ الحذف…';
 try{const key=await deriveKey(em,pw);const r=await fetch('/v1/delete-by-password',{method:'POST',headers:{'content-type':'application/json'},body:JSON.stringify({email:em,key})});
  if(r.ok){b.dataset.state='done';b.querySelector('span').textContent='حُذف الحساب';say('حُذف حسابك وكل بياناته من الخادم.',true);return;}
  const j=await r.json().catch(()=>({}));reset();
  say(j.error==='invalid_login'?'الإيميل أو كلمة المرور غير صحيحة.':j.error==='rate_limited'?'محاولات كثيرة. حاول بعد ربع ساعة.':'تعذّر الحذف، حاول مرة أخرى.');}
 catch(_){reset();say('تعذّر الاتصال بالخادم. تحقق من الإنترنت وحاول مرة أخرى.');}}
function reset(){b.dataset.state='';b.classList.remove('filling');b.querySelector('span').textContent='اضغط مطولًا للحذف';bar.style.transition='transform .3s cubic-bezier(.22,1,.36,1)';bar.style.transform='scaleX(0)';}
</script>`);
}
