// عميل البريد المشترك لتطبيقات Sebranov. انسخ هذا الملف كما هو داخل أي تطبيق.
// الاستعمال: await sendMail(env, { app: "yaqiz", to, subject, html, text, fromName, replyTo })
// 1) إن وُجد ربط الخدمة env.MAILER يرسل عبر عامل mailer (المزوّد يُختار هناك: Brevo الآن، SES لاحقًا).
// 2) إن فشل ذلك أو لم يوجد الربط، يرجع للطريقة القديمة داخل التطبيق (RESEND_API_KEY أو BREVO_API_KEY) حتى لا يتوقف شيء.
// يرجع { ok, provider } أو يرمي خطأ فيه .tried عند فشل كل الطرق.

export function mailReady(env) {
  return !!(env.MAILER || env.RESEND_API_KEY || env.BREVO_API_KEY);
}

async function legacy(env, m) {
  const from = env.EMAIL_FROM || "noreply@mail.sebranov.com";
  const name = String(m.fromName || env.EMAIL_FROM_NAME || "").replace(/["<>\r\n]/g, "").slice(0, 70);
  const order = String(env.EMAIL_PROVIDER || "").toLowerCase() === "brevo" ? ["brevo", "resend"] : ["resend", "brevo"];
  for (const p of order) {
    if (p === "resend" && env.RESEND_API_KEY) {
      const r = await fetch("https://api.resend.com/emails", {
        method: "POST",
        headers: { Authorization: `Bearer ${env.RESEND_API_KEY}`, "Content-Type": "application/json" },
        body: JSON.stringify({ from: name ? `${name} <${from}>` : from, to: [m.to], subject: m.subject, ...(m.html ? { html: m.html } : {}), ...(m.text ? { text: m.text } : {}), ...(m.replyTo ? { reply_to: m.replyTo } : {}) }),
      });
      if (r.ok) return { ok: true, provider: "resend-direct" };
      throw new Error(`resend ${r.status}: ${(await r.text()).slice(0, 200)}`);
    }
    if (p === "brevo" && env.BREVO_API_KEY) {
      const r = await fetch("https://api.brevo.com/v3/smtp/email", {
        method: "POST",
        headers: { "api-key": env.BREVO_API_KEY, "Content-Type": "application/json", Accept: "application/json" },
        body: JSON.stringify({ sender: { email: from, ...(name ? { name } : {}) }, to: [{ email: m.to }], subject: m.subject, ...(m.html ? { htmlContent: m.html } : {}), ...(m.text ? { textContent: m.text } : {}), ...(m.replyTo ? { replyTo: { email: m.replyTo } } : {}) }),
      });
      if (r.ok) return { ok: true, provider: "brevo-direct" };
      throw new Error(`brevo ${r.status}: ${(await r.text()).slice(0, 200)}`);
    }
  }
  return null;
}

export async function sendMail(env, m) {
  const tried = [];
  if (env.MAILER && typeof env.MAILER.fetch === "function") {
    try {
      const r = await env.MAILER.fetch("https://mailer.internal/send", { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify(m) });
      const d = await r.json().catch(() => ({}));
      if (r.ok && d.ok) return { ok: true, provider: d.provider };
      // خطأ في الرسالة نفسها (بريد غير صالح مثلًا): لا فائدة من الطريق القديم
      if (r.status === 400) { const e = new Error(`mailer 400: ${d.error || ""}`); e.tried = ["mailer:400"]; throw e; }
      tried.push(`mailer:${r.status}:${(d.tried || []).join("|")}`);
    } catch (e) {
      if (e.tried) throw e;
      tried.push(`mailer:error:${String(e.message).slice(0, 80)}`);
    }
  }
  try {
    const r = await legacy(env, m);
    if (r) return r;
    tried.push("direct:not_configured");
  } catch (e) {
    tried.push(String(e.message).slice(0, 120));
  }
  const err = new Error(`email failed: ${tried.join(" ; ")}`);
  err.tried = tried;
  throw err;
}
