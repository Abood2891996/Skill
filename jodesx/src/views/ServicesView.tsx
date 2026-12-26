import { ChallengeSelector } from "@/components/interactive/ChallengeSelector";
import { ClosingCta } from "@/components/sections/ClosingCta";
import { PageHero } from "@/components/sections/PageHero";
import { ServiceGlyph } from "@/components/services/ServiceGlyph";
import { ServiceGrid } from "@/components/services/ServiceGrid";
import { JsonLd } from "@/components/ui/JsonLd";
import { Section, SectionHeader } from "@/components/ui/Section";
import { lhref, type Locale } from "@/content/i18n";
import { getContent, getServices } from "@/content/localized";
import { ui } from "@/content/ui";
import { breadcrumbJsonLd } from "@/lib/seo/structured-data";

export const SERVICES_META = {
  en: {
    title: "Outsourced Operations Services",
    description:
      "Six outsourced services from Jordan: sales, call center, customer support, content moderation, back-office and AI data operations, in Arabic and English.",
  },
  ar: {
    title: "خدمات العمليات الخارجية",
    description:
      "ست خدمات من الأردن: المبيعات، ومركز الاتصال، ودعم العملاء، والإشراف على المحتوى، والعمليات المكتبية، وعمليات بيانات الذكاء الاصطناعي، بالعربية والإنجليزية.",
  },
};

const SERVICES_T = {
  en: {
    heroTitle: "Six services. The same operating discipline.",
    heroLead: "Each JoDesx service covers a different kind of work. All of them run on written scope, documented procedures, quality review and regular reporting.",
    overview: "Service overview",
    compareTitle: "How the services compare",
    compareLead: "What you hand over, what you get back and which decisions remain yours.",
    caption: "Comparison of JoDesx services",
    problemsTitle: "Start from the problem you have",
    problemsLead: "Not sure which service applies? Choose the challenge that sounds most like yours.",
    engage: "Engagement possibilities",
    closingTitle: "Not sure where to start? Start with the operation.",
    closingBody: "Describe what your team is handling today. We'll tell you which parts are ready to hand over — and which aren't yet.",
  },
  ar: {
    heroTitle: "ست خدمات، والانضباط التشغيلي نفسه.",
    heroLead: "تغطي كل خدمة من خدمات JoDesx نوعًا مختلفًا من العمل، وجميعها تقوم على نطاق مكتوب، وإجراءات موثّقة، ومراجعة للجودة، وتقارير منتظمة.",
    overview: "نظرة عامة على الخدمات",
    compareTitle: "مقارنة بين الخدمات",
    compareLead: "ما تسلّمه لنا، وما نسلّمه لك، والقرارات التي تبقى في يدك.",
    caption: "مقارنة بين خدمات JoDesx",
    problemsTitle: "ابدأ من المشكلة التي تواجهها",
    problemsLead: "لست متأكدًا أي خدمة تنطبق على وضعك؟ اختر التحدي الأقرب إلى ما تواجهه.",
    engage: "خيارات التعاقد",
    closingTitle: "لا تعرف من أين تبدأ؟ ابدأ من العمليات نفسها.",
    closingBody: "صِف لنا ما يتولاه فريقك اليوم، وسنخبرك أي الأجزاء جاهزة للتسليم، وأيها ليس جاهزًا بعد.",
  },
};

export function ServicesView({ locale }: { locale: Locale }) {
  const T = SERVICES_T[locale];
  const t = ui(locale);
  const L = (p: string) => lhref(locale, p);
  const services = getServices(locale);
  const { comparisonRows, engagementModels } = getContent(locale);
  const crumbs = [
    { name: t.home, path: L("/") },
    { name: t.services, path: L("/services") },
  ];
  return (
    <>
      <PageHero
        crumbs={crumbs}
        title={T.heroTitle}
        lead={T.heroLead}
      />

      <Section surface="light" labelledBy="overview-title">
        <SectionHeader id="overview-title" title={T.overview} size="md" />
        <div className="mt-10">
          <ServiceGrid locale={locale} />
        </div>
      </Section>

      <Section surface="paper" id="compare" labelledBy="compare-title">
        <SectionHeader
          id="compare-title"
          title={T.compareTitle}
          lead={T.compareLead}
          size="md"
        />

        {/* Table for wider screens */}
        <div className="mt-12 hidden overflow-hidden rounded-[var(--radius-lg)] border border-line xl:block">
          <table className="w-full table-fixed border-collapse text-start">
            <caption className="sr-only">{T.caption}</caption>
            <thead>
              <tr className="bg-navy-900 text-soft-white">
                <td className="w-[13%] p-5" />
                {services.map((s) => (
                  <th key={s.slug} scope="col" className="px-4 py-5 align-top">
                    <span className="surface-dark block bg-transparent">
                      <ServiceGlyph slug={s.slug} size={32} />
                    </span>
                    <a href={L(s.href)} className="mt-3 block font-semibold hover:text-cyan-300">
                      {s.name}
                    </a>
                  </th>
                ))}
              </tr>
            </thead>
            <tbody>
              {comparisonRows.map((row) => (
                <tr key={row.label} className="border-t border-line bg-paper">
                  <th scope="row" className="p-5 align-top text-sm font-semibold">
                    {row.label}
                  </th>
                  {services.map((s) => (
                    <td key={s.slug} className="px-4 py-5 align-top text-[0.95rem] leading-relaxed text-fg-muted">
                      {row.values[s.slug]}
                    </td>
                  ))}
                </tr>
              ))}
            </tbody>
          </table>
        </div>

        {/* Stacked comparison for small screens */}
        <div className="mt-10 grid gap-4 md:grid-cols-2 xl:hidden">
          {services.map((s) => (
            <article key={s.slug} className="panel p-6">
              <div className="flex items-center gap-3">
                <ServiceGlyph slug={s.slug} size={32} />
                <h3 className="type-title">
                  <a href={L(s.href)}>{s.name}</a>
                </h3>
              </div>
              <dl className="mt-5 grid gap-4">
                {comparisonRows.map((row) => (
                  <div key={row.label}>
                    <dt className="text-sm font-semibold">{row.label}</dt>
                    <dd className="mt-0.5 text-fg-muted">{row.values[s.slug]}</dd>
                  </div>
                ))}
              </dl>
            </article>
          ))}
        </div>
      </Section>

      <Section surface="light" labelledBy="problems-title">
        <SectionHeader
          id="problems-title"
          title={T.problemsTitle}
          lead={T.problemsLead}
          size="md"
        />
        <div className="mt-12">
          <ChallengeSelector />
        </div>
      </Section>

      <Section surface="paper" labelledBy="engage-title">
        <SectionHeader id="engage-title" title={T.engage} size="md" />
        <ul className="mt-10 grid gap-5 md:grid-cols-3">
          {engagementModels.map((m) => (
            <li key={m.title} className="panel p-7">
              <h3 className="type-title">{m.title}</h3>
              <p className="mt-3 text-fg-muted">{m.body}</p>
              <p className="mt-5 text-sm font-medium text-accent-text">{m.fit}</p>
            </li>
          ))}
        </ul>
      </Section>

      <ClosingCta
        locale={locale}
        title={T.closingTitle}
        body={T.closingBody}
        secondary={{ label: t.nav.how, href: L("/how-we-work") }}
      />

      <JsonLd data={breadcrumbJsonLd(crumbs)} />
    </>
  );
}
