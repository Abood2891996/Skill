// Text, language switch and the service list. Works without 3D.
const ICONS = [
  '<path d="M20 13c0 5-3.5 7.5-8 9-4.500-1.500-8-4-8-9V5l8-3 8 3z"/><path d="m9 12 2 2 4-4"/>',
  '<path d="M21 12a8 8 0 0 1-8 8H4l2-3.500A8 8 0 1 1 21 12z"/><path d="M9 11h7M9 14.500h4"/>',
  '<path d="M22 16.900v3a2 2 0 0 1-2.200 2A19.800 19.800 0 0 1 2.100 4.200 2 2 0 0 1 4.100 2h3a2 2 0 0 1 2 1.700l.9 3.200a2 2 0 0 1-.5 2.100L8.100 10.300a16 16 0 0 0 6 6l1.300-1.300a2 2 0 0 1 2.100-.5l3.200.9a2 2 0 0 1 1.300 1.500z"/>',
  '<path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><path d="M14 2v6h6M8 13h8M8 17h5"/>',
  '<path d="M3 8V5a2 2 0 0 1 2-2h3M16 3h3a2 2 0 0 1 2 2v3M21 16v3a2 2 0 0 1-2 2h-3M8 21H5a2 2 0 0 1-2-2v-3"/><path d="M8 8h8v8H8z"/>',
  '<path d="m3 17 6-6 4 4 8-8"/><path d="M15 7h6v6"/>'
];
const SLUGS = ['content-moderation', 'customer-support', 'call-center', 'back-office', 'ai-data-operations', 'sales'];
const TEXT = {
  ar: {
    cta: 'أرسل استفسارك', more: 'تفاصيل الخدمة', other: 'English', group: 'الخدمات',
    h0: 'نُدير عنك عملياتك.', p0: 'متخصّصون أصحاب خبرة يعملون بالعربية والإنجليزية، لتصبح عملياتك أكثر تنظيمًا ودقة.',
    h1: 'كل طلب له مكان.', p1: 'مكالمة أو رسالة أو ملف: يصل إلى شخص مسؤول عنه، وفق إجراء مكتوب.',
    h2: 'ست خدمات، وطريقة واحدة في إدارتها.',
    h3: 'الجودة عمل يومي، لا وعد.', p3: 'نطبّق دورة الجودة نفسها في كل مشروع، فلا تعتمد النتائج على اجتهاد شخص واحد في يوم جيد.',
    h4: 'لنرتقِ بعملياتك معًا.', p4: 'أخبرنا بما تحتاج إلى تشغيله. هدفنا في المحادثة الأولى أن نفهم عملك، لا أن نبيعك باقة جاهزة.',
    s: [['الإشراف على المحتوى', 'مراجعة بشرية دقيقة لكل ما يُنشر على منصتك.'], ['دعم العملاء', 'نردّ على عملائك كما كنت ستردّ عليهم بنفسك.'], ['مركز الاتصال', 'نردّ على كل مكالمة، ونمنح كل متصل حقّه من الاهتمام.'], ['العمليات المساندة', 'الأعمال المتكررة التي يعتمد عليها كل شيء آخر.'], ['بيانات الذكاء الاصطناعي', 'عمل بشري دقيق وراء بيانات تدريب الذكاء الاصطناعي.'], ['المبيعات', 'فريق مبيعات يبيع منتجك كأنه منتجه.']]
  },
  en: {
    cta: 'Start an inquiry', more: 'About this service', other: 'العربية', group: 'Services',
    h0: 'Operations, structured around your business.', p0: 'Seasoned Arabic and English specialists. Your operations, handed back sharper.',
    h1: 'Every request has a place.', p1: 'A call, a message or a file: it reaches a person who owns it, following a written procedure.',
    h2: 'Six areas of work. One way of running them.',
    h3: 'Quality is a process, not a promise.', p3: "Every JoDesx engagement runs on the same quality loop. It doesn't depend on any one person having a good day.",
    h4: "Let's make your next operation work better.", p4: 'Tell us what you need to run. The first conversation is about understanding your operation, not selling you a package.',
    s: [['Content Moderation', 'Human review for the content your platform carries.'], ['Customer Support', 'Support conversations, handled the way you would handle them.'], ['Call Center', 'Every call answered, every conversation handled with care.'], ['Back-Office Operations', 'The repeatable work that keeps everything else running.'], ['AI Data Operations', 'Human judgment, structured for AI training data.'], ['Sales', 'A sales team that sells your product like its own.']]
  }
};
// Shared with scene.js
window.jd = { icons: ICONS, active: 0, rtl: true };
const $ = id => document.getElementById(id);
let lang = 'ar';

function pick(i) {
  window.jd.active = i;
  const t = TEXT[lang], base = 'https://www.jodesx.com' + (lang === 'ar' ? '/ar' : '');
  [...$('svc').children].forEach((b, n) => b.setAttribute('aria-pressed', n === i));
  $('svcText').textContent = t.s[i][1];
  $('svcLink').textContent = t.more;
  $('svcLink').href = `${base}/services/${SLUGS[i]}`;
}
function setLang(l) {
  lang = l;
  const t = TEXT[l], root = document.documentElement;
  root.lang = l; root.dir = l === 'ar' ? 'rtl' : 'ltr';
  window.jd.rtl = l === 'ar';
  document.querySelectorAll('[data-t]').forEach(e => { e.textContent = t[e.dataset.t]; });
  document.querySelectorAll('a[data-t=cta]').forEach(e => { e.href = `https://www.jodesx.com${l === 'ar' ? '/ar' : ''}/contact`; });
  $('lang').textContent = t.other; $('lang').lang = l === 'ar' ? 'en' : 'ar';
  $('svc').setAttribute('aria-label', t.group);
  $('svc').innerHTML = t.s.map((s, i) => `<button type="button"><svg viewBox="0 0 24 24" aria-hidden="true">${ICONS[i]}</svg>${s[0]}</button>`).join('');
  [...$('svc').children].forEach((b, i) => { b.onclick = () => pick(i); });
  pick(window.jd.active);
}
$('lang').onclick = () => setLang(lang === 'ar' ? 'en' : 'ar');
setLang('ar');

// Text fades as it leaves its resting place, so it never slides across the logo.
const secEls = [...document.querySelectorAll('section')];
function fade() {
  const h = innerHeight, tall = innerWidth <= 820;
  secEls.forEach((s, i) => {
    const c = s.firstElementChild, r = c.getBoundingClientRect();
    const rest = i === 0 ? (r.top + scrollY) : (tall || i === 4) ? h * 0.94 - r.height : (h - r.height) / 2;
    const d = Math.abs(r.top - rest) / h;
    c.style.opacity = Math.max(0, Math.min(1, 1 - (d - 0.16) / 0.2)).toFixed(3);
  });
}
addEventListener('scroll', fade, { passive: true });
addEventListener('resize', fade);
document.fonts?.ready.then(fade);
fade();
