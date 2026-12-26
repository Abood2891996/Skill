import Link from "next/link";
import { LanguageSwitch } from "@/components/careers/LanguageSwitch";
import { ButtonLink } from "@/components/ui/ButtonLink";
import { JsonLd } from "@/components/ui/JsonLd";
import { absoluteUrl, site } from "@/content/site";
import { createMetadata } from "@/lib/seo/metadata";
import { breadcrumbJsonLd } from "@/lib/seo/structured-data";

/**
 * Arabic overview page for Gulf and regional decision makers.
 * Every statement mirrors facts already published on the English pages
 * (services, Why JoDesx, How we work, About). No clients, numbers or prices.
 */

const meta = createMetadata({
  title: "JoDesx بالعربية — فرق مبيعات ومركز اتصال وعمليات من الأردن",
  description:
    "تبني JoDesx وتدير فرقاً متخصصة بالعربية والإنجليزية للمبيعات ومركز الاتصال ودعم العملاء والإشراف على المحتوى والأعمال المكتبية وبيانات الذكاء الاصطناعي، من الأردن.",
  path: "/ar",
});

export const metadata = {
  ...meta,
  alternates: {
    canonical: absoluteUrl("/ar"),
    languages: { en: absoluteUrl("/"), ar: absoluteUrl("/ar"), "x-default": absoluteUrl("/") },
  },
  openGraph: meta.openGraph ? { ...meta.openGraph, locale: "ar_SA" } : undefined,
};

const services = [
  { name: "المبيعات", href: "/services/sales", body: "بحث عن العملاء المحتملين، وتواصل خارجي، وتأهيل الفرص، وإغلاق الصفقات وتنمية الحسابات، داخل نظام إدارة العملاء الخاص بك." },
  { name: "مركز الاتصال", href: "/services/call-center", body: "مكالمات واردة وصادرة: خدمة العملاء، والدعم الفني، والمبيعات الهاتفية، وتأهيل العملاء المحتملين وحجز المواعيد." },
  { name: "دعم العملاء", href: "/services/customer-support", body: "البريد الإلكتروني والمحادثة والتذاكر داخل نظام الدعم الخاص بك، بأسلوبك ووفق سياساتك." },
  { name: "الإشراف على المحتوى", href: "/services/content-moderation", body: "مراجعة المحتوى وتطبيق سياسات منصتك وتصعيد الحالات الحساسة إلى أصحاب القرار عندك." },
  { name: "العمليات المكتبية", href: "/services/back-office", body: "الدعم الإداري وإدخال البيانات ومعالجتها والتوثيق، وفق إجراءات مكتوبة." },
  { name: "عمليات بيانات الذكاء الاصطناعي", href: "/services/ai-data-operations", body: "توسيم البيانات وتصنيفها وتقييم النصوص ومراجعة الجودة، بأيدي أشخاص يتبعون إرشاداتك." },
];

const reasons = [
  { title: "عربية أصيلة وإنجليزية مهنية", body: "فريقنا يتحدث العربية لغةً أم ويفهم لهجات المنطقة وثقافتها، ويعمل بإنجليزية مهنية. عملاؤك يتحدثون مع من يفهم ما يقصدونه، لا ما يقولونه فقط." },
  { title: "نفس توقيت السعودية والكويت وقطر", body: "نعمل من الأردن على توقيت UTC+3، وهو نفس توقيت السعودية والكويت وقطر، ويتداخل يوم عملنا بالكامل مع الإمارات وأوروبا." },
  { title: "يقودها من عمل في الميدان", body: "كل فريق يقوده أشخاص عملوا بأنفسهم في المبيعات ومراكز الاتصال والدعم والإشراف على المحتوى ومعالجة البيانات، فيكتشفون المشكلة مبكراً." },
  { title: "ترى ما نراه", body: "عينات المراجعة وسجلات الأخطاء والتقارير المتفق عليها تصلك في موعدها، ويمكن لفريقك فتح أي جزء من العمل والتحقق منه في أي وقت." },
  { title: "كل شيء مكتوب قبل اليوم الأول", body: "النطاق والمسؤوليات وصلاحيات القرار ومسارات التصعيد ومعايير الجودة تُكتب ويُتفق عليها قبل أول مهمة." },
  { title: "ابدأ صغيراً ثم توسّع", body: "ابدأ بقائمة عمل واحدة أو إجراء واحد أو دفعة تجريبية، وراجع النتائج وبيانات الجودة الحقيقية قبل أي التزام أكبر." },
];

const steps = [
  { title: "محادثة لفهم العمل", body: "نتحدث عن العمل والأحجام والأدوات وما يعنيه النجاح بالنسبة لك." },
  { title: "نطاق وإجراءات مكتوبة", body: "نتفق كتابياً على النطاق والفريق وسير العمل والتقارير." },
  { title: "فريق مختار ومدرَّب", body: "نختار الفريق وندرّبه ونشرف عليه، مع مراجعة جودة وتقارير منتظمة." },
];

const crumbs = [
  { name: "Home", path: "/" },
  { name: "العربية", path: "/ar" },
];

export default function ArabicPage() {
  return (
    <div lang="ar" dir="rtl" className="lang-ar">
      <section className="surface-dark relative overflow-hidden pt-[calc(var(--header-h)+3.5rem)] pb-16 sm:pb-20">
        <div aria-hidden="true" className="hero-grid pointer-events-none absolute inset-0" />
        <div className="container-site relative">
          <div className="flex flex-wrap items-center justify-between gap-4">
            <p className="font-semibold text-cyan-300">JoDesx بالعربية</p>
            <LanguageSwitch href="/" lang="en" label="English" />
          </div>
          <h1 className="type-display-xl mt-6 max-w-4xl">فرق عمل منظّمة حول عملك، من الأردن.</h1>
          <p className="type-lead mt-6 max-w-2xl">
            تبني JoDesx وتدير فرقاً متخصصة بالعربية والإنجليزية للمبيعات ومركز الاتصال ودعم العملاء والإشراف على المحتوى والعمليات المكتبية وبيانات الذكاء الاصطناعي، عن بُعد أو من مكاتبنا في الأردن.
          </p>
          <div className="mt-10 flex flex-wrap gap-3">
            <ButtonLink href="/contact">ابدأ استفسارك</ButtonLink>
            <a href={`mailto:${site.contactEmail}`} className="btn btn-secondary">
              راسلنا على <bdi dir="ltr">{site.contactEmail}</bdi>
            </a>
          </div>
        </div>
      </section>

      <section className="surface-light section-pad" aria-labelledby="ar-services">
        <div className="container-site">
          <h2 id="ar-services" className="type-display-md">ست خدمات، وطريقة واحدة في إدارتها</h2>
          <p className="mt-4 max-w-2xl text-fg-muted">
            لكل خدمة محتوى مختلف وانضباط واحد: نطاق متفق عليه كتابياً، وإجراءات موثّقة، ومراجعة للجودة، وتقارير بالنتائج.
          </p>
          <ul className="mt-10 grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
            {services.map((s) => (
              <li key={s.href} className="rounded-[var(--radius-lg)] border border-line bg-paper p-6">
                <h3 className="font-semibold">{s.name}</h3>
                <p className="mt-2 text-fg-muted">{s.body}</p>
                <Link href={s.href} hrefLang="en" className="mt-4 inline-block text-sm font-medium underline underline-offset-4">
                  التفاصيل (بالإنجليزية)
                </Link>
              </li>
            ))}
          </ul>
        </div>
      </section>

      <section className="surface-light surface-paper section-pad" aria-labelledby="ar-why">
        <div className="container-site">
          <h2 id="ar-why" className="type-display-md">لماذا JoDesx</h2>
          <ul className="mt-10 grid gap-x-10 gap-y-8 sm:grid-cols-2 lg:grid-cols-3">
            {reasons.map((r) => (
              <li key={r.title} className="border-t border-line pt-5">
                <h3 className="font-semibold">{r.title}</h3>
                <p className="mt-2 text-fg-muted">{r.body}</p>
              </li>
            ))}
          </ul>
        </div>
      </section>

      <section className="surface-light section-pad" aria-labelledby="ar-how">
        <div className="container-site">
          <h2 id="ar-how" className="type-display-md">كيف نبدأ معك</h2>
          <ol className="mt-10 grid gap-6 lg:grid-cols-3">
            {steps.map((s, i) => (
              <li key={s.title} className="flex gap-4">
                <span aria-hidden="true" className="grid size-8 shrink-0 place-items-center rounded-[6px] border border-line-strong text-sm font-semibold">
                  {i + 1}
                </span>
                <div>
                  <h3 className="font-semibold">{s.title}</h3>
                  <p className="mt-1 text-fg-muted">{s.body}</p>
                </div>
              </li>
            ))}
          </ol>
          <p className="mt-10 text-fg-muted">الاستفسار بداية محادثة وليس التزاماً. ويمكنك كتابة رسالتك في النموذج بالعربية أو بالإنجليزية.</p>
        </div>
      </section>

      <section className="surface-dark section-pad" aria-labelledby="ar-cta">
        <div className="container-site">
          <h2 id="ar-cta" className="type-display-md">أخبرنا عن العمل الذي تريد تشغيله.</h2>
          <p className="type-lead mt-4 max-w-2xl">شاركنا ما تعرفه الآن، والأرقام التقريبية تكفي. المحادثة الأولى هي المكان الذي نحدد فيه التفاصيل.</p>
          <div className="mt-8 flex flex-wrap gap-3">
            <ButtonLink href="/contact">ابدأ استفسارك</ButtonLink>
            <a href={`mailto:${site.contactEmail}`} className="btn btn-secondary">
              <bdi dir="ltr">{site.contactEmail}</bdi>
            </a>
          </div>
          <p className="mt-8 text-sm text-fg-subtle">
            JoDesx اسم تجاري لـ {site.legal.name}، شركة مسجلة في المملكة الأردنية الهاشمية.
          </p>
        </div>
      </section>

      <JsonLd data={breadcrumbJsonLd(crumbs)} />
    </div>
  );
}
