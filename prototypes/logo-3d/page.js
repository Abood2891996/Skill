// Text, language switch and the two step-by-step chapters. Works without 3D.
const SLUGS = ['content-moderation', 'customer-support', 'call-center', 'back-office', 'ai-data-operations', 'sales'];
const TEXT = {
  ar: {
    cta: 'أرسل استفسارك', more: 'تفاصيل الخدمة', other: 'English', group: 'الخدمات',
    h0: 'نُدير عنك عملياتك.', p0: 'متخصّصون أصحاب خبرة يعملون بالعربية والإنجليزية، لتصبح عملياتك أكثر تنظيمًا ودقة.',
    h1: 'كل طلب له مكان.', p1: 'مكالمة أو رسالة أو ملف: يصل إلى شخص مسؤول عنه، وفق إجراء مكتوب.',
    h2: 'ست خدمات، وطريقة واحدة في إدارتها.',
    h3: 'الجودة عمل يومي، لا وعد.', p3: 'نطبّق دورة الجودة نفسها في كل مشروع، فلا تعتمد النتائج على اجتهاد شخص واحد في يوم جيد.',
    h4: 'لنرتقِ بعملياتك معًا.', p4: 'أخبرنا بما تحتاج إلى تشغيله. هدفنا في المحادثة الأولى أن نفهم عملك، لا أن نبيعك باقة جاهزة.',
    s: [['الإشراف على المحتوى', 'مراجعة بشرية دقيقة لكل ما يُنشر على منصتك.'], ['دعم العملاء', 'نردّ على عملائك كما كنت ستردّ عليهم بنفسك.'], ['مركز الاتصال', 'نردّ على كل مكالمة، ونمنح كل متصل حقّه من الاهتمام.'], ['العمليات المساندة', 'الأعمال المتكررة التي يعتمد عليها كل شيء آخر.'], ['بيانات الذكاء الاصطناعي', 'عمل بشري دقيق وراء بيانات تدريب الذكاء الاصطناعي.'], ['المبيعات', 'فريق مبيعات يبيع منتجك كأنه منتجه.']],
    q: [['المعيار', 'نكتب مواصفات العمل الجيد قبل أن نبدأ.'], ['المراجعة', 'نراجع عيّنات من العمل المنجز وفق هذا المعيار بانتظام.'], ['توحيد الفهم', 'نناقش الاختلافات والأخطاء حتى يفهم الفريق المعيار بالطريقة نفسها.'], ['التحسين', 'نحدّث الإجراءات والإرشادات، ونوثّق كل تعديل.']]
  },
  en: {
    cta: 'Start an inquiry', more: 'About this service', other: 'العربية', group: 'Services',
    h0: 'Operations, structured around your business.', p0: 'Seasoned Arabic and English specialists. Your operations, handed back sharper.',
    h1: 'Every request has a place.', p1: 'A call, a message or a file: it reaches a person who owns it, following a written procedure.',
    h2: 'Six areas of work. One way of running them.',
    h3: 'Quality is a process, not a promise.', p3: "Every JoDesx engagement runs on the same quality loop. It doesn't depend on any one person having a good day.",
    h4: "Let's make your next operation work better.", p4: 'Tell us what you need to run. The first conversation is about understanding your operation, not selling you a package.',
    s: [['Content Moderation', 'Human review for the content your platform carries.'], ['Customer Support', 'Support conversations, handled the way you would handle them.'], ['Call Center', 'Every call answered, every conversation handled with care.'], ['Back-Office Operations', 'The repeatable work that keeps everything else running.'], ['AI Data Operations', 'Human judgment, structured for AI training data.'], ['Sales', 'A sales team that sells your product like its own.']],
    q: [['Standard', 'What good looks like is written down before work begins.'], ['Sample', 'Completed work is reviewed against that standard on a regular cadence.'], ['Calibrate', 'Disagreements and errors are discussed until the team reads the standard the same way.'], ['Refine', 'Procedures and guidelines are updated, and the change is recorded.']]
  }
};
const $ = s => document.querySelector(s), root = document.documentElement;
const still = matchMedia('(prefers-reduced-motion: reduce)');
const QSTEPS = [0.11, 0.35, 0.58, 0.785, 1.001];                          // where each quality step starts, matched to the 3D
window.jd = { active: 0, rtl: true, tone: lit => { if (root.classList.contains('lit') !== lit) root.classList.toggle('lit', lit); } };
let lang = 'ar', step = -2;

function service(i, quiet) {
  if (i === window.jd.active && !quiet) return;
  window.jd.active = i;
  const t = TEXT[lang], say = $('#svcSay');
  [...$('#svc').children].forEach((b, n) => b.setAttribute('aria-pressed', n === i));
  $('#svcText').textContent = t.s[i][1];
  $('#svcLink').textContent = t.more;
  $('#svcLink').setAttribute('aria-label', `${t.more}: ${t.s[i][0]}`);
  $('#svcLink').href = `https://www.jodesx.com${lang === 'ar' ? '/ar' : ''}/services/${SLUGS[i]}`;
  if (!quiet && !still.matches) say.animate([{ transform: 'translateY(14px)', opacity: 0 }, { transform: 'none', opacity: 1 }], { duration: 520, easing: 'cubic-bezier(.23,1,.32,1)' });
}
function setLang(l) {
  lang = l;
  const t = TEXT[l];
  root.lang = l; root.dir = l === 'ar' ? 'rtl' : 'ltr'; window.jd.rtl = l === 'ar';
  document.querySelectorAll('[data-t]').forEach(e => { e.textContent = t[e.dataset.t]; });
  document.querySelectorAll('a[data-t=cta]').forEach(e => { e.href = `https://www.jodesx.com${l === 'ar' ? '/ar' : ''}/contact`; });
  $('#lang').textContent = t.other; $('#lang').lang = l === 'ar' ? 'en' : 'ar';
  $('#svc').setAttribute('aria-label', t.group);
  $('#svc').innerHTML = t.s.map(s => `<button type="button"><span>${s[0]}</span><i></i></button>`).join('');
  [...$('#svc').children].forEach((b, i) => { b.onclick = () => go($('.services'), (i + .5) / 6, () => service(i)); });
  $('#q').innerHTML = t.q.map(s => `<li><h3>${s[0]}</h3><p>${s[1]}</p><i></i></li>`).join('');
  service(window.jd.active, true); step = -2; follow();
}
const span = s => Math.max(1, s.offsetHeight - innerHeight);
function go(s, p, now) { still.matches ? now() : scrollTo({ top: s.offsetTop + span(s) * p, behavior: 'smooth' }); }
$('#lang').onclick = () => setLang(lang === 'ar' ? 'en' : 'ar');

const pins = [...document.querySelectorAll('.pin')], bar = (el, v) => { el.style.transform = `scaleX(${v.toFixed(3)})`; };
function follow() {
  const y = scrollY, h = innerHeight, phone = innerWidth <= 820;
  // text leaves behind a soft edge at scroll speed: under the header on wide screens, under the logo on phones
  pins.forEach(p => {
    const top = p.getBoundingClientRect().top, edge = phone ? h * .43 : 84;
    p.style.setProperty('--edge', top < -1 ? `${(edge - top).toFixed(1)}px` : '-60px');
  });
  if (still.matches) return;
  const A = $('.services'), a = (y - A.offsetTop) / span(A), i = Math.max(0, Math.min(5, Math.floor(a * 6)));
  service(i);
  [...$('#svc').children].forEach((b, n) => bar(b.lastChild, n < i ? 1 : n > i ? 0 : Math.max(0, Math.min(1, a * 6 - i))));
  const Q = $('.quality'), q = (y - Q.offsetTop) / span(Q), k = q < QSTEPS[0] ? -1 : QSTEPS.findIndex((v, n) => q < QSTEPS[n + 1]);
  const at = q >= 1 ? 3 : k;
  [...$('#q').children].forEach((li, n) => bar(li.lastChild, n < at ? 1 : n > at || at < 0 ? 0 : Math.min(1, (q - QSTEPS[n]) / (QSTEPS[n + 1] - QSTEPS[n]))));
  if (at !== step) { step = at; $('.quality .copy').classList.toggle('going', at >= 0); [...$('#q').children].forEach((li, n) => { li.classList.toggle('now', n === at); li.classList.toggle('done', n < at); }); }
}
addEventListener('scroll', follow, { passive: true }); addEventListener('resize', follow);
setLang('ar');
