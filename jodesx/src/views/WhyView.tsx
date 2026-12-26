import { Check } from "lucide-react";
import { ClosingCta } from "@/components/sections/ClosingCta";
import { PageHero } from "@/components/sections/PageHero";
import { ButtonLink } from "@/components/ui/ButtonLink";
import { JsonLd } from "@/components/ui/JsonLd";
import { Section, SectionHeader } from "@/components/ui/Section";
import { WhyVisual } from "@/components/why/WhyVisual";
import { lhref, type Locale } from "@/content/i18n";
import { getContent } from "@/content/localized";
import { ui } from "@/content/ui";
import { breadcrumbJsonLd } from "@/lib/seo/structured-data";

export const WHY_META = {
  en: {
    title: "Why JoDesx",
    description:
      "Why businesses choose JoDesx: experienced specialists, a rising quality standard, native Arabic and professional English, and evidence you can check.",
  },
  ar: {
    title: "لماذا JoDesx",
    description:
      "لماذا تختار الشركات JoDesx: مختصون ذوو خبرة، ومعيار جودة يرتفع باستمرار، وعربية أصيلة وإنجليزية مهنية، ودليل تستطيع التحقق منه.",
  },
};

const T = {
  en: {
    includesTitle: "What every engagement includes",
    includesLead: "The same foundations, whichever service you choose and however large the team.",
    includesCaption: "What every JoDesx engagement includes",
    coreTitle: "Four reasons teams hand their operations to JoDesx",
    coreLead: "The difference shows in your results, your inbox and the time you get back.",
    moreTitle: "And more that matter every day",
    commitTitle: "Our commitments to you",
    commitLead: "Simple promises, written down — so you can hold us to them.",
    closingTitle: "See what a structured operation looks like for your business.",
    closingBody: "Tell us what you need to hand over. We'll show you how JoDesx would run it — scope, team, workflow and reporting.",
  },
  ar: {
    includesTitle: "ما يشمله كل تعاقد",
    includesLead: "الأسس نفسها، أيًّا كانت الخدمة التي تختارها ومهما كان حجم الفريق.",
    includesCaption: "ما يشمله كل تعاقد مع JoDesx",
    coreTitle: "أربعة أسباب تجعل الفرق تسلّم عملياتها إلى JoDesx",
    coreLead: "يظهر الفرق في نتائجك، وفي بريدك، وفي الوقت الذي تستعيده.",
    moreTitle: "وأسباب أخرى تُحدث فرقًا كل يوم",
    commitTitle: "التزاماتنا تجاهك",
    commitLead: "وعود بسيطة ومكتوبة، لتحاسبنا عليها.",
    closingTitle: "اعرف كيف تبدو العمليات المنظّمة في شركتك.",
    closingBody: "أخبرنا بما تريد تسليمه، وسنريك كيف ستديره JoDesx: النطاق والفريق وسير العمل والتقارير.",
  },
};

export function WhyView({ locale }: { locale: Locale }) {
  const t = ui(locale);
  const L = (p: string) => lhref(locale, p);
  const { commitments, coreReasons, inclusions, moreReasons, whyHero } = getContent(locale);
  const x = T[locale];
  const crumbs = [
    { name: t.home, path: L("/") },
    { name: t.nav.why, path: L("/why-jodesx") },
  ];
  return (
    <>
      <PageHero crumbs={crumbs} title={whyHero.title} lead={whyHero.lead} aside={<WhyVisual locale={locale} />}>
        <ButtonLink href={L("/contact")}>{t.startInquiry}</ButtonLink>
        <ButtonLink href="#includes" variant="secondary">
          {x.includesTitle}
        </ButtonLink>
      </PageHero>

      {/* Core reasons */}
      <Section surface="light" labelledBy="core-title">
        <SectionHeader
          id="core-title"
          title={x.coreTitle}
          lead={x.coreLead}
          size="md"
        />
        <ol className="mt-12 grid gap-5 md:grid-cols-2">
          {coreReasons.map((r, i) => (
            <li key={r.id} className="reason-card group relative flex flex-col overflow-hidden rounded-[var(--radius-lg)] border border-line bg-paper p-7 sm:p-9">
              <span aria-hidden="true" className="reason-index">{String(i + 1).padStart(2, "0")}</span>
              <h3 className="type-display-md relative max-w-md pe-20 text-[1.75rem] sm:pe-24 sm:text-[2rem]">{r.title}</h3>
              <p className="relative mt-4 max-w-lg text-fg-muted">{r.body}</p>
              <p className="relative mt-auto flex items-center gap-3 pt-7 font-semibold text-fg">
                <span aria-hidden="true" className="size-2.5 flex-none bg-violet-600" />
                <span>
                  <span className="sr-only">{t.meansForYou} </span>
                  {r.outcome}
                </span>
              </p>
            </li>
          ))}
        </ol>
      </Section>

      {/* More reasons */}
      <Section surface="paper" labelledBy="more-title">
        <SectionHeader id="more-title" title={x.moreTitle} size="md" />
        <ul className="mt-12 grid gap-px overflow-hidden rounded-[var(--radius-lg)] border border-line bg-line sm:grid-cols-2 lg:grid-cols-3">
          {moreReasons.map((r) => (
            <li key={r.id} className="flex flex-col bg-surface-raised p-7">
              <h3 className="type-title">{r.title}</h3>
              <p className="mt-3 text-fg-muted">{r.body}</p>
              <p className="mt-auto flex items-start gap-2.5 pt-6 text-sm font-semibold text-accent-text">
                <Check size={16} className="mt-0.5 flex-none" aria-hidden="true" />
                {r.outcome}
              </p>
            </li>
          ))}
        </ul>
      </Section>

      {/* What every engagement includes */}
      <Section surface="dark" id="includes" labelledBy="includes-title">
        <SectionHeader
          id="includes-title"
          title={x.includesTitle}
          lead={x.includesLead}
          size="md"
        />
        <div className="mt-12 overflow-hidden rounded-[var(--radius-lg)] border border-line">
          <table className="w-full border-collapse text-start">
            <caption className="sr-only">{x.includesCaption}</caption>
            <tbody>
              {inclusions.map((row) => (
                <tr key={row.label} className="border-t border-line first:border-t-0">
                  <th scope="row" className="w-[34%] p-5 align-top font-semibold sm:w-[28%]">
                    <span className="flex items-start gap-2.5">
                      <span aria-hidden="true" className="mt-2 size-2 flex-none bg-violet-400" />
                      {row.label}
                    </span>
                  </th>
                  <td className="p-5 align-top text-fg-muted">
                    <span className="flex gap-2.5">
                      <Check size={16} className="mt-1 flex-none text-cyan-400" aria-hidden="true" />
                      {row.detail}
                    </span>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </Section>

      {/* Commitments */}
      <Section surface="light" labelledBy="commit-title">
        <div className="grid gap-12 lg:grid-cols-[0.9fr_1.1fr] lg:items-start">
          <SectionHeader
            id="commit-title"
            title={x.commitTitle}
            lead={x.commitLead}
            size="md"
          />
          <ul className="grid gap-3 sm:grid-cols-2">
            {commitments.map((c) => (
              <li key={c} className="flex items-start gap-3 rounded-[var(--radius-md)] border border-line bg-paper p-5 font-medium">
                <span aria-hidden="true" className="grid size-6 flex-none place-items-center rounded-full bg-navy-900 text-cyan-400">
                  <Check size={14} strokeWidth={2.5} />
                </span>
                {c}
              </li>
            ))}
          </ul>
        </div>
      </Section>

      <ClosingCta
        locale={locale}
        title={x.closingTitle}
        body={x.closingBody}
        secondary={{ label: t.nav.how, href: L("/how-we-work") }}
      />

      <JsonLd data={breadcrumbJsonLd(crumbs)} />
    </>
  );
}
