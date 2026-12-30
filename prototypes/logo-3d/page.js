// Text, language switch and the service list. The page reads fully without 3D.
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
// Sections after the 3D opening, word for word from the live site.
const MORE = {
 "ar": {
  "flow": [
   [
    "متطلباتك",
    "المطلوب إنجازه، وحجمه، والمعيار المتوقّع."
   ],
   [
    "خطة التشغيل",
    "سير العمل وساعات التغطية والأدوات ومسارات التصعيد."
   ],
   [
    "تكوين الفريق",
    "الأدوار وعدد الأفراد والإشراف وخطة التدريب."
   ],
   [
    "التنفيذ",
    "العمل اليومي من داخل أدواتك ووفق إجراءاتك."
   ],
   [
    "مراجعة الجودة",
    "مراجعة عيّنات من العمل، وتوحيد التقييم، وملاحظات للفريق وفق معايير متفق عليها."
   ],
   [
    "التقارير",
    "حجم العمل ومدد الإنجاز ونتائج الجودة والتحسينات."
   ]
  ],
  "models": [
   [
    "فريق مخصّص لك",
    "فريق ثابت مخصّص لعملك، يعمل عن بُعد أو من مكاتبنا في الأردن حسب ما تفضّل، ومدرَّب على إجراءاتك، ويرفع تقاريره إلى جهات الاتصال لديك.",
    "الأنسب للعمل المستمر بحجم ثابت."
   ],
   [
    "إدارة كاملة لعملية محدّدة",
    "تتولّى JoDesx عملية محدّدة من بدايتها إلى نهايتها، وتقدّم تقارير بالنتائج ومقاييس الجودة المتفق عليها.",
    "الأنسب حين تريد النتيجة دون إدارة الأفراد."
   ],
   [
    "دعم مرن عند الحاجة",
    "فريق إضافي لأوقات الذروة، أو لإنجاز الأعمال المتأخرة، أو للعمل بعد الدوام، أو لمشروع محدّد.",
    "الأنسب للاحتياجات المتغيّرة أو المؤقتة."
   ]
  ],
  "faqs": [
   [
    "ماذا تقدّم JoDesx بالتحديد؟",
    "تبني JoDesx فرق عمل وتديرها، عن بُعد أو من مكاتبنا في الأردن، في ستة مجالات: المبيعات، ومراكز الاتصال، ودعم العملاء، والإشراف على المحتوى، والعمليات المساندة، وعمليات بيانات الذكاء الاصطناعي، بالعربية والإنجليزية. نحدّد معك سير العمل، ونوفّر الفريق، ونراجع الجودة، ونرفع إليك تقارير بالنتائج."
   ],
   [
    "هل JoDesx شركة توظيف أو استقدام؟",
    "لا. JoDesx مسؤولة عن إدارة العمل نفسه، من الإجراءات والإشراف إلى مراجعة الجودة والتقارير، ضمن النطاق الذي نتّفق عليه."
   ],
   [
    "أين يعمل الفريق؟",
    "مقرّنا في الأردن، ونعمل مع شركات من مختلف دول العالم. يعمل الفريق عن بُعد أو من مكاتبنا في الأردن، حسب ما يناسب عملك. ويتوافق توقيت الأردن مع ساعات العمل في أوروبا والخليج، ومع بداية يوم العمل في أمريكا الشمالية، ونتّفق معك على ساعات التغطية عند تحديد نطاق العمل."
   ],
   [
    "من سيعمل على مشروعنا؟",
    "حسب طبيعة العمل، ينفّذه موظفون يعملون عن بُعد أو من مكاتبنا في الأردن، أو مختصّون متعاقدون، وتتولّى JoDesx تنظيمهم جميعًا والإشراف عليهم. ونوضّح هيكل الفريق في اتفاقية التشغيل، فتعرف من يعمل على مشروعك."
   ],
   [
    "كيف نبدأ؟",
    "بمحادثة نتعرّف فيها على عملك. وإذا كان العمل مناسبًا للطرفين، نكتب نطاقه، ونبدأ عادةً بجزء صغير منه قبل التوسّع."
   ],
   [
    "كيف تتعاملون مع بياناتنا؟",
    "يعمل الفريق من داخل أدواتك كلما أمكن، بصلاحيات تمنحها أنت وتستطيع سحبها. ونتّفق كتابيًا على شروط السرّية وحماية البيانات قبل منح أي صلاحية."
   ]
  ],
  "f": "من متطلباتك إلى نتائج موثّقة في تقارير.",
  "fl": "الخطوات الست بالتفصيل",
  "m": "اختر طريقة العمل التي تناسبك.",
  "ml": "تبدأ معظم الشراكات بنطاق صغير، ثم تتوسّع بعد أن تثبت نتائجها.",
  "a": "أسئلة مهمّة قبل أن تُسند عملياتك إلى شريك.",
  "nav": [
   [
    "الخدمات",
    "/services"
   ],
   [
    "لماذا JoDesx",
    "/why-jodesx"
   ],
   [
    "كيف نعمل",
    "/how-we-work"
   ],
   [
    "من نحن",
    "/about"
   ],
   [
    "الوظائف",
    "/careers"
   ],
   [
    "سياسة الخصوصية",
    "/privacy"
   ],
   [
    "شروط الاستخدام",
    "/terms"
   ]
  ]
 },
 "en": {
  "flow": [
   [
    "Client requirement",
    "What needs to be done, at what volume, to what standard."
   ],
   [
    "Operational planning",
    "Workflows, coverage hours, tools and escalation paths."
   ],
   [
    "Team structure",
    "Roles, team size, supervision and training plan."
   ],
   [
    "Execution",
    "Daily operations inside your tools and procedures."
   ],
   [
    "Quality review",
    "Sampling, calibration and feedback against agreed standards."
   ],
   [
    "Reporting",
    "Volumes, turnaround, quality findings and improvements."
   ]
  ],
  "models": [
   [
    "Dedicated team",
    "A consistent team assigned to your operation, working remotely or from our offices in Jordan, as you prefer, trained on your processes and reporting to your contacts.",
    "Best for ongoing work with steady volume."
   ],
   [
    "Managed workflow",
    "JoDesx owns a defined workflow end to end and reports on agreed outputs and quality measures.",
    "Best when you want outcomes, not people management."
   ],
   [
    "Flexible capacity",
    "Additional capacity for peaks, backlogs, after-hours coverage or a defined project.",
    "Best for variable or time-bound needs."
   ]
  ],
  "faqs": [
   [
    "What exactly does JoDesx do?",
    "JoDesx organizes and runs operational teams, remote or on-site at our offices in Jordan, for six kinds of work: sales, call center, customer support, content moderation, back-office operations and AI data operations, in Arabic and English. We define the workflow with you, staff it, review quality and report on results."
   ],
   [
    "Is JoDesx a staffing or recruitment agency?",
    "No. JoDesx takes responsibility for how the work is run, procedures, supervision, quality review and reporting, within the scope we agree."
   ],
   [
    "Where is the team based?",
    "JoDesx is based in Jordan and works with businesses internationally. Teams work remotely or on-site at our offices in Jordan, whichever suits your operation. Jordan's time zone overlaps fully with European and Gulf business hours and with the start of the North American working day; coverage hours for your engagement are agreed during scoping."
   ],
   [
    "Who works on our account?",
    "Depending on the engagement, work is carried out by employees working remotely or from our offices in Jordan, or by contracted specialists, all organized and supervised by JoDesx. The team structure is described in the operating agreement, so you know how your work is staffed."
   ],
   [
    "How do we start?",
    "With a conversation about your operation. If there's a fit, we define scope in writing and usually begin with a contained piece of work before expanding."
   ],
   [
    "How do you handle our data?",
    "The team works inside your tools wherever possible, with access you grant and can revoke. Confidentiality and data-handling terms are agreed in writing before any access is given."
   ]
  ],
  "f": "From your requirement to a reported result.",
  "fl": "The six-step process in detail",
  "m": "Choose the structure that suits the work.",
  "ml": "Most engagements begin with a contained scope and grow once the operation is proven.",
  "a": "Questions worth asking before you outsource.",
  "nav": [
   [
    "Services",
    "/services"
   ],
   [
    "Why JoDesx",
    "/why-jodesx"
   ],
   [
    "How we work",
    "/how-we-work"
   ],
   [
    "About",
    "/about"
   ],
   [
    "Careers",
    "/careers"
   ],
   [
    "Privacy",
    "/privacy"
   ],
   [
    "Terms",
    "/terms"
   ]
  ]
 }
};
const $ = s => document.querySelector(s), root = document.documentElement;
const still = matchMedia('(prefers-reduced-motion: reduce)');
window.jd = { active: 0, rtl: true, icons: ICONS };
let lang = 'ar';
const url = p => `https://www.jodesx.com${lang === 'ar' ? '/ar' : ''}${p}`;

function service(i, quiet) {
  if (i === window.jd.active && !quiet) return;
  window.jd.active = i;
  const t = TEXT[lang];
  [...$('#svc').children].forEach((b, n) => b.setAttribute('aria-pressed', n === i));
  $('#svcText').textContent = t.s[i][1];
  $('#svcLink').textContent = t.more;
  $('#svcLink').setAttribute('aria-label', `${t.more}: ${t.s[i][0]}`);
  $('#svcLink').href = url(`/services/${SLUGS[i]}`);
}
function setLang(l) {
  lang = l;
  const t = TEXT[l], m = MORE[l];
  root.lang = l; root.dir = l === 'ar' ? 'rtl' : 'ltr'; window.jd.rtl = l === 'ar';
  document.querySelectorAll('[data-t]').forEach(e => { e.textContent = t[e.dataset.t]; });
  document.querySelectorAll('[data-m]').forEach(e => { e.textContent = m[e.dataset.m]; });
  document.querySelectorAll('a[data-t=cta]').forEach(e => { e.href = url('/contact'); });
  $('#flowLink').href = url('/how-we-work');
  $('#lang').textContent = t.other; $('#lang').lang = l === 'ar' ? 'en' : 'ar';
  $('#svc').setAttribute('aria-label', t.group);
  $('#svc').innerHTML = t.s.map((s, i) => `<button type="button"><svg viewBox="0 0 24 24" aria-hidden="true">${ICONS[i]}</svg>${s[0]}</button>`).join('');
  [...$('#svc').children].forEach((b, i) => { b.onclick = () => { if (still.matches) return service(i); const s = $('.services'); scrollTo({ top: s.offsetTop + (s.offsetHeight - innerHeight) * (i + .5) / 6, behavior: 'smooth' }); }; });
  $('#q').innerHTML = t.q.map(s => `<li><h3>${s[0]}</h3><p>${s[1]}</p></li>`).join('');
  $('#flow').innerHTML = m.flow.map(s => `<li><h3>${s[0]}</h3><p>${s[1]}</p></li>`).join('');
  $('#models').innerHTML = m.models.map(s => `<li><h3>${s[0]}</h3><p>${s[1]}</p><p class="fit">${s[2]}</p></li>`).join('');
  $('#faqs').innerHTML = m.faqs.map(s => `<details><summary>${s[0]}</summary><p>${s[1]}</p></details>`).join('');
  $('#nav').innerHTML = m.nav.map(s => `<a href="${url(s[1])}">${s[0]}</a>`).join('');
  service(window.jd.active, true); follow();
}
$('#lang').onclick = () => setLang(lang === 'ar' ? 'en' : 'ar');

const pins = [...document.querySelectorAll('.chapter .pin')], rest = $('.rest');
function follow() {
  const h = innerHeight, phone = innerWidth <= 820;
  // text leaves at scroll speed behind a soft edge: under the header on wide screens, under the logo on phones
  pins.forEach(p => { const top = p.getBoundingClientRect().top; p.style.setProperty('--edge', top < -1 ? `${((phone ? h * .43 : 76) - top).toFixed(1)}px` : '-60px'); });
  const r = rest.getBoundingClientRect();
  $('#stage').style.transform = `translateY(${Math.min(0, $('footer').getBoundingClientRect().top - h)}px)`;   // the wall sign makes room for the footer
  root.classList.toggle('lit', r.top < 40 && r.bottom > 40);
  if (still.matches) return;
  const s = $('.services');
  service(Math.max(0, Math.min(5, Math.floor((scrollY - s.offsetTop) / Math.max(1, s.offsetHeight - h) * 6))));
}
addEventListener('scroll', follow, { passive: true }); addEventListener('resize', follow);
setLang('ar');
