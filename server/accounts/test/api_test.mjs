// يجرب الخادم من البداية للنهاية: إنشاء حساب، دخول، حفظ واسترجاع، خروج، حذف.
// التشغيل: node test/api_test.mjs https://accounts.sebranov.com
import { pbkdf2Sync, randomBytes } from 'node:crypto';
import { gzipSync, gunzipSync } from 'node:zlib';

const base = (process.argv[2] || 'http://localhost:8799').replace(/\/$/, '');
const email = `smoke-${Date.now()}-${randomBytes(3).toString('hex')}@test.sebranov.com`;
const derive = (e, pw) => pbkdf2Sync(pw, 'bilalapps-accounts-v1:' + e.trim().toLowerCase(), 100000, 32, 'sha256').toString('base64');
const key = derive(email, 'correct horse 123');
let fails = 0;
const check = (name, ok, extra = '') => { console.log(`${ok ? 'PASS' : 'FAIL'} ${name} ${extra}`); if (!ok) fails++; };
async function call(method, path, body, token) {
  const r = await fetch(base + path, {
    method,
    headers: { 'content-type': 'application/json', ...(token ? { authorization: `Bearer ${token}` } : {}) },
    body: body ? JSON.stringify(body) : undefined,
  });
  let j = {};
  try { j = await r.json(); } catch {}
  return { s: r.status, j };
}

let r = await call('GET', '/health');
check('health', r.s === 200 && r.j.ok);
r = await call('POST', '/v1/signup', { email, key, app: 'kunnash' });
check('signup', r.s === 200 && r.j.token, JSON.stringify(r));
const t1 = r.j.token;
r = await call('POST', '/v1/signup', { email: email.toUpperCase(), key, app: 'kunnash' });
check('signup again -> email_taken', r.s === 409 && r.j.error === 'email_taken', JSON.stringify(r));
r = await call('POST', '/v1/signin', { email, key: derive(email, 'wrong pass 1'), app: 'kunnash' });
check('signin wrong -> invalid_login', r.s === 401 && r.j.error === 'invalid_login', JSON.stringify(r));
r = await call('POST', '/v1/signin', { email: ' ' + email.toUpperCase(), key, app: 'car_care' });
check('signin ok', r.s === 200 && r.j.token && r.j.email === email, JSON.stringify(r));
const t2 = r.j.token;
r = await call('GET', '/v1/me', null, t2);
check('me', r.s === 200 && r.j.email === email);
r = await call('GET', '/v1/backup?app=kunnash', null, t1);
check('no backup yet -> 404', r.s === 404);
const payload = { profile: { name: 'تجربة' }, txns: Array.from({ length: 50 }, (_, i) => ({ id: i, amount: i * 3 })) };
const data = gzipSync(Buffer.from(JSON.stringify(payload))).toString('base64');
r = await call('PUT', '/v1/backup?app=kunnash', { data }, t1);
check('put backup', r.s === 200 && r.j.ok, JSON.stringify(r));
r = await call('PUT', '/v1/backup?app=kunnash', { data }, t1);
check('put again at once -> too_soon', r.s === 429 && r.j.error === 'too_soon', JSON.stringify(r));
r = await call('GET', '/v1/backup?app=kunnash', null, t2);
const back = r.s === 200 ? JSON.parse(gunzipSync(Buffer.from(r.j.data, 'base64')).toString()) : null;
check('get backup from second session', back && back.profile.name === 'تجربة' && back.txns.length === 50);
r = await call('GET', '/v1/backup?app=car_care', null, t2);
check('other app separate -> 404', r.s === 404);
r = await call('GET', '/v1/backup?app=kunnash', null, 'x'.repeat(43));
check('bad token -> 401', r.s === 401);
r = await call('POST', '/v1/signout', null, t2);
r = await call('GET', '/v1/me', null, t2);
check('signed out token rejected', r.s === 401);
// عنوان غير مسجّل: نفس الرد ولا تُرسل أي رسالة (لا نستهلك حد البريد في الاختبار).
r = await call('POST', '/v1/forgot', { email: 'nobody-' + email });
check('forgot answers without revealing', [200, 503].includes(r.s), JSON.stringify(r));
r = await call('POST', '/v1/account/delete', null, t1);
check('delete account', r.s === 200);
r = await call('POST', '/v1/signin', { email, key, app: 'kunnash' });
check('deleted -> invalid_login', r.s === 401);
r = await call('GET', '/delete');
check('delete page', r.s === 200);
console.log(fails ? `${fails} FAILED` : 'ALL PASSED');
process.exit(fails ? 1 : 0);
