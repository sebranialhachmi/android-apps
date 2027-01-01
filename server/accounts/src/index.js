// خادم حسابات تطبيقات بلال (كنّاش، صيانة السيارة...) على Cloudflare Workers + D1.
// لا يتوقف مع قلة الاستخدام، ويعمل ضمن الخطة المجانية.
//
// كلمة المرور لا تصل الخادم أبدًا: التطبيق يشتق منها مفتاحًا بـ PBKDF2-SHA256 (100,000 دورة،
// والملح هو الإيميل)، والخادم يخزن SHA-256 لهذا المفتاح مع ملح عشوائي لكل مستخدم.
// هكذا يبقى عمل الخادم خفيفًا جدًا (حد المعالج في الخطة المجانية 10 ملي ثانية).
//
// النسخ الاحتياطية يضغطها التطبيق (gzip) ويرسلها base64، والخادم يخزنها كما هي.

import { page, resetPage, deletePage, homePage, donePage } from './pages.js';

const MAX_BACKUP_CHARS = 1_900_000; // أقل من حد الصف في D1 (2MB)
const MIN_BACKUP_GAP_S = 8; // أقل فاصل بين نسختين لنفس التطبيق، حماية لحد الكتابة اليومي
const RESET_TTL_S = 3600;
const APP_RE = /^[a-z][a-z0-9_]{1,31}$/;
const KEY_RE = /^[A-Za-z0-9+/]{43}=$/; // 32 بايت base64
const EMAIL_RE = /^[^\s@]{1,64}@[^\s@]{1,190}\.[^\s@]{2,63}$/;

export default {
  async fetch(request, env, ctx) {
    try {
      return await route(request, env, ctx);
    } catch (e) {
      console.log('error', e && e.stack ? e.stack : String(e));
      return json({ error: 'server_error' }, 500);
    }
  },
};

async function route(req, env, ctx) {
  const url = new URL(req.url);
  const p = url.pathname.replace(/\/+$/, '') || '/';
  const m = req.method;

  if (m === 'GET' && p === '/') return html(homePage());
  if (m === 'GET' && p === '/health') return json({ ok: true });
  if (m === 'GET' && p === '/reset') return showReset(url, env);
  if (m === 'GET' && p === '/delete') return html(deletePage());

  if (m === 'POST' && p === '/v1/signup') return signup(req, env, ctx);
  if (m === 'POST' && p === '/v1/signin') return signin(req, env, ctx);
  if (m === 'POST' && p === '/v1/signout') return signout(req, env);
  if (m === 'GET' && p === '/v1/me') return me(req, env);
  if (m === 'GET' && p === '/v1/backup') return getBackup(req, url, env);
  if (m === 'PUT' && p === '/v1/backup') return putBackup(req, url, env);
  if (m === 'POST' && p === '/v1/account/delete') return deleteAccount(req, env);
  if (m === 'POST' && p === '/v1/forgot') return forgot(req, env, ctx);
  if (m === 'POST' && p === '/v1/reset') return doReset(req, env);
  if (m === 'POST' && p === '/v1/delete-by-password') return deleteByPassword(req, env, ctx);

  if (p.startsWith('/v1/')) return json({ error: 'not_found' }, 404);
  return html(page('غير موجود', '<p>هذه الصفحة غير موجودة.</p>'), 404);
}

// ---------- الحساب ----------

async function signup(req, env, ctx) {
  const b = await body(req);
  const email = normEmail(b.email);
  const key = b.key;
  const app = b.app;
  if (!email || !validKey(key) || !APP_RE.test(app || '')) return json({ error: 'invalid_request' }, 400);
  if (!(await allow(env, ctx, `su:ip:${ip(req)}`, 10, 3600))) return json({ error: 'rate_limited' }, 429);

  const salt = hex(rand(16));
  const hash = await hashKey(salt, key);
  const now = nowS();
  const r = await env.DB.prepare(
    'INSERT INTO acct_users (email, salt, hash, created_at, pw_changed_at) VALUES (?1, ?2, ?3, ?4, ?4) ON CONFLICT(email) DO NOTHING RETURNING id'
  ).bind(email, salt, hash, now).first();
  if (!r) return json({ error: 'email_taken' }, 409);
  const token = await newSession(env, r.id, app);
  return json({ token, email });
}

async function signin(req, env, ctx) {
  const b = await body(req);
  const email = normEmail(b.email);
  const key = b.key;
  const app = b.app;
  if (!email || !validKey(key) || !APP_RE.test(app || '')) return json({ error: 'invalid_request' }, 400);
  const u = await checkPassword(req, env, ctx, email, key);
  if (u instanceof Response) return u;
  const token = await newSession(env, u.id, app);
  return json({ token, email: u.email });
}

/// يرجع المستخدم إن صحت كلمة المرور، أو Response بالخطأ.
async function checkPassword(req, env, ctx, email, key) {
  const okIp = await allow(env, ctx, `si:ip:${ip(req)}`, 40, 900);
  const okEm = okIp && (await allow(env, ctx, `si:em:${email}`, 10, 900));
  if (!okIp || !okEm) return json({ error: 'rate_limited' }, 429);
  const u = await env.DB.prepare('SELECT id, email, salt, hash FROM acct_users WHERE email = ?1').bind(email).first();
  // نحسب البصمة حتى لو لم يوجد المستخدم، حتى لا يختلف زمن الرد.
  const h = await hashKey(u ? u.salt : '00', key);
  if (!u || !safeEq(h, u.hash)) return json({ error: 'invalid_login' }, 401);
  return u;
}

async function signout(req, env) {
  const t = bearer(req);
  if (t) await env.DB.prepare('DELETE FROM acct_sessions WHERE token_hash = ?1').bind(await sha256hex(t)).run();
  return json({ ok: true });
}

async function me(req, env) {
  const s = await session(req, env);
  if (!s) return json({ error: 'unauthorized' }, 401);
  return json({ email: s.email });
}

async function deleteAccount(req, env) {
  const s = await session(req, env);
  if (!s) return json({ error: 'unauthorized' }, 401);
  await wipeUser(env, s.user_id);
  return json({ ok: true });
}

async function deleteByPassword(req, env, ctx) {
  const b = await body(req);
  const email = normEmail(b.email);
  if (!email || !validKey(b.key)) return json({ error: 'invalid_request' }, 400);
  const u = await checkPassword(req, env, ctx, email, b.key);
  if (u instanceof Response) return u;
  await wipeUser(env, u.id);
  return json({ ok: true });
}

async function wipeUser(env, id) {
  await env.DB.batch([
    env.DB.prepare('DELETE FROM acct_backups WHERE user_id = ?1').bind(id),
    env.DB.prepare('DELETE FROM acct_sessions WHERE user_id = ?1').bind(id),
    env.DB.prepare('DELETE FROM acct_resets WHERE user_id = ?1').bind(id),
    env.DB.prepare('DELETE FROM acct_users WHERE id = ?1').bind(id),
  ]);
}

// ---------- النسخ الاحتياطي ----------

async function getBackup(req, url, env) {
  const s = await session(req, env);
  if (!s) return json({ error: 'unauthorized' }, 401);
  const app = url.searchParams.get('app') || '';
  if (!APP_RE.test(app)) return json({ error: 'invalid_request' }, 400);
  const r = await env.DB.prepare('SELECT data, updated_at FROM acct_backups WHERE user_id = ?1 AND app = ?2').bind(s.user_id, app).first();
  if (!r) return json({ error: 'not_found' }, 404);
  return json({ data: r.data, updated_at: r.updated_at });
}

async function putBackup(req, url, env) {
  const s = await session(req, env);
  if (!s) return json({ error: 'unauthorized' }, 401);
  const app = url.searchParams.get('app') || '';
  if (!APP_RE.test(app)) return json({ error: 'invalid_request' }, 400);
  const len = Number(req.headers.get('content-length') || 0);
  if (len > MAX_BACKUP_CHARS + 200) return json({ error: 'too_large' }, 413);
  const b = await body(req);
  const data = b.data;
  if (typeof data !== 'string' || !data || !/^[A-Za-z0-9+/=]+$/.test(data)) return json({ error: 'invalid_request' }, 400);
  if (data.length > MAX_BACKUP_CHARS) return json({ error: 'too_large' }, 413);
  const now = nowS();
  const r = await env.DB.prepare(
    `INSERT INTO acct_backups (user_id, app, data, size, updated_at) VALUES (?1, ?2, ?3, ?4, ?5)
     ON CONFLICT(user_id, app) DO UPDATE SET data = excluded.data, size = excluded.size, updated_at = excluded.updated_at
     WHERE acct_backups.updated_at <= ?6`
  ).bind(s.user_id, app, data, data.length, now, now - MIN_BACKUP_GAP_S).run();
  if (!r.meta || !r.meta.changes) return json({ error: 'too_soon', retry_after: MIN_BACKUP_GAP_S }, 429);
  return json({ ok: true, updated_at: now });
}

// ---------- نسيت كلمة المرور ----------

async function forgot(req, env, ctx) {
  const b = await body(req);
  const email = normEmail(b.email);
  if (!email) return json({ error: 'invalid_request' }, 400);
  if (!env.RESEND_API_KEY) return json({ error: 'email_unavailable' }, 503);
  const okIp = await allow(env, ctx, `fg:ip:${ip(req)}`, 10, 3600);
  const okEm = okIp && (await allow(env, ctx, `fg:em:${email}`, 3, 3600));
  if (!okIp || !okEm) return json({ error: 'rate_limited' }, 429);
  const u = await env.DB.prepare('SELECT id FROM acct_users WHERE email = ?1').bind(email).first();
  // نفس الرد سواء وُجد الحساب أم لا، حتى لا يُعرف من عنده حساب.
  if (!u) return json({ ok: true });
  const token = b64url(rand(32));
  await env.DB.prepare('INSERT INTO acct_resets (token_hash, user_id, expires_at) VALUES (?1, ?2, ?3)')
    .bind(await sha256hex(token), u.id, nowS() + RESET_TTL_S).run();
  const link = `${origin(req, env)}/reset?t=${token}`;
  const sent = await sendMail(env, email, 'تغيير كلمة المرور', resetMail(link));
  if (!sent) return json({ error: 'email_failed' }, 502);
  return json({ ok: true });
}

async function showReset(url, env) {
  const t = url.searchParams.get('t') || '';
  const r = t ? await resetRow(env, t) : null;
  if (!r) return html(donePage('الرابط غير صالح', 'انتهت صلاحية هذا الرابط أو استُعمل من قبل. اطلب رابطًا جديدًا من التطبيق: «نسيت كلمة المرور».'), 400);
  return html(resetPage(r.email, t));
}

async function doReset(req, env) {
  const b = await body(req);
  if (typeof b.token !== 'string' || !validKey(b.key)) return json({ error: 'invalid_request' }, 400);
  const r = await resetRow(env, b.token);
  if (!r) return json({ error: 'invalid_token' }, 400);
  const salt = hex(rand(16));
  const hash = await hashKey(salt, b.key);
  await env.DB.batch([
    env.DB.prepare('UPDATE acct_users SET salt = ?1, hash = ?2, pw_changed_at = ?3 WHERE id = ?4').bind(salt, hash, nowS(), r.user_id),
    env.DB.prepare('DELETE FROM acct_resets WHERE user_id = ?1').bind(r.user_id),
    env.DB.prepare('DELETE FROM acct_sessions WHERE user_id = ?1').bind(r.user_id),
  ]);
  return json({ ok: true });
}

async function resetRow(env, token) {
  return env.DB.prepare(
    'SELECT r.user_id, u.email FROM acct_resets r JOIN acct_users u ON u.id = r.user_id WHERE r.token_hash = ?1 AND r.expires_at > ?2'
  ).bind(await sha256hex(token), nowS()).first();
}

function resetMail(link) {
  return `<div dir="rtl" style="font-family:Tahoma,Arial,sans-serif;font-size:16px;line-height:1.7;color:#1d2b24">
<p>مرحبًا،</p>
<p>طلبت تغيير كلمة مرور حسابك في تطبيقات بلال (كنّاش وغيره). اضغط الزر لاختيار كلمة مرور جديدة. الرابط صالح لمدة ساعة.</p>
<p><a href="${link}" style="display:inline-block;background:#2F7A5C;color:#fff;padding:12px 22px;border-radius:12px;text-decoration:none;font-weight:bold">اختر كلمة مرور جديدة</a></p>
<p style="color:#5b6b63;font-size:14px">إن لم تطلب هذا فتجاهل الرسالة، وكلمة مرورك تبقى كما هي.</p>
</div>`;
}

async function sendMail(env, to, subject, htmlBody) {
  const from = env.EMAIL_FROM || 'noreply@mail.sebranov.com';
  const name = env.EMAIL_FROM_NAME || 'تطبيقات بلال';
  const r = await fetch('https://api.resend.com/emails', {
    method: 'POST',
    headers: { Authorization: `Bearer ${env.RESEND_API_KEY}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ from: `${name} <${from}>`, to: [to], subject, html: htmlBody }),
  });
  if (!r.ok) console.log('resend failed', r.status);
  return r.ok;
}

// ---------- أدوات ----------

async function session(req, env) {
  const t = bearer(req);
  if (!t) return null;
  return env.DB.prepare(
    'SELECT s.user_id, u.email FROM acct_sessions s JOIN acct_users u ON u.id = s.user_id WHERE s.token_hash = ?1'
  ).bind(await sha256hex(t)).first();
}

async function newSession(env, userId, app) {
  const token = b64url(rand(32));
  await env.DB.prepare('INSERT INTO acct_sessions (token_hash, user_id, app, created_at) VALUES (?1, ?2, ?3, ?4)')
    .bind(await sha256hex(token), userId, app, nowS()).run();
  return token;
}

/// عدّاد محاولات بسيط في D1. يرجع false إن تجاوز الحد في النافذة.
async function allow(env, ctx, k, limit, windowS) {
  const now = nowS();
  const r = await env.DB.prepare(
    `INSERT INTO acct_rl (k, n, reset_at) VALUES (?1, 1, ?2)
     ON CONFLICT(k) DO UPDATE SET
       n = CASE WHEN acct_rl.reset_at < ?3 THEN 1 ELSE acct_rl.n + 1 END,
       reset_at = CASE WHEN acct_rl.reset_at < ?3 THEN ?2 ELSE acct_rl.reset_at END
     RETURNING n`
  ).bind(k, now + windowS, now).first();
  if (Math.random() < 0.02 && ctx && ctx.waitUntil) {
    ctx.waitUntil(env.DB.prepare('DELETE FROM acct_rl WHERE reset_at < ?1').bind(now - 3600).run().catch(() => {}));
  }
  return !r || r.n <= limit;
}

async function hashKey(salt, key) {
  return sha256hex(`${salt}:${key}`);
}

function validKey(k) {
  return typeof k === 'string' && KEY_RE.test(k);
}

function normEmail(e) {
  if (typeof e !== 'string') return null;
  const v = e.trim().toLowerCase();
  return EMAIL_RE.test(v) ? v : null;
}

async function body(req) {
  try {
    const v = await req.json();
    return v && typeof v === 'object' ? v : {};
  } catch {
    return {};
  }
}

function bearer(req) {
  const h = req.headers.get('authorization') || '';
  const m = /^Bearer ([A-Za-z0-9_-]{20,100})$/.exec(h);
  return m ? m[1] : null;
}

function ip(req) {
  return req.headers.get('cf-connecting-ip') || 'x';
}

function origin(req, env) {
  return env.APP_URL || new URL(req.url).origin;
}

function nowS() {
  return Math.floor(Date.now() / 1000);
}

function rand(n) {
  return crypto.getRandomValues(new Uint8Array(n));
}

function hex(b) {
  return [...b].map((x) => x.toString(16).padStart(2, '0')).join('');
}

function b64url(b) {
  let s = '';
  for (const x of b) s += String.fromCharCode(x);
  return btoa(s).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

async function sha256hex(s) {
  return hex(new Uint8Array(await crypto.subtle.digest('SHA-256', new TextEncoder().encode(s))));
}

function safeEq(a, b) {
  if (typeof a !== 'string' || typeof b !== 'string' || a.length !== b.length) return false;
  let d = 0;
  for (let i = 0; i < a.length; i++) d |= a.charCodeAt(i) ^ b.charCodeAt(i);
  return d === 0;
}

function json(o, status = 200) {
  return new Response(JSON.stringify(o), {
    status,
    headers: { 'content-type': 'application/json; charset=utf-8', 'cache-control': 'no-store', 'x-content-type-options': 'nosniff' },
  });
}

function html(s, status = 200) {
  return new Response(s, {
    status,
    headers: {
      'content-type': 'text/html; charset=utf-8',
      'cache-control': 'no-store',
      'x-content-type-options': 'nosniff',
      'x-frame-options': 'DENY',
      'referrer-policy': 'no-referrer',
      'content-security-policy': "default-src 'none'; script-src 'unsafe-inline'; style-src 'unsafe-inline'; connect-src 'self'; form-action 'self'; base-uri 'none'; frame-ancestors 'none'",
    },
  });
}
