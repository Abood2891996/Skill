import { ClosingCta } from "@/components/sections/ClosingCta";
import { EngagementRail } from "@/components/sections/EngagementRail";
import { PageHero } from "@/components/sections/PageHero";
import { ButtonLink } from "@/components/ui/ButtonLink";
import { JsonLd } from "@/components/ui/JsonLd";
import { Section, SectionHeader } from "@/components/ui/Section";
import { lhref, type Locale } from "@/content/i18n";
import { getContent } from "@/content/localized";
import { ui } from "@/content/ui";
import { breadcrumbJsonLd } from "@/lib/seo/structured-data";

export const HOW_META = {
  en: {
    title: "How We Work",
    description:
      "How JoDesx runs an outsourced operation: scope agreed in writing, documented procedures, a supervised team, quality review and regular reporting.",
  },
  ar: {
    title: "طريقة عملنا",
    description:
      "كيف تدير JoDesx العمليات التي تُسند إليها: نطاق متفق عليه كتابيًا، وإجراءات موثّقة، وفريق تحت الإشراف، ومراجعة للجودة، وتقارير منتظمة.",
  },
};

const T = {
  en: {
    heroTitle: "Six steps from first conversation to a working operation.",
    heroLead:
      "An outsourced operation runs best when its scope, processes and definition of quality are settled before the first task. Our process is designed to settle those questions first.",
    heroCta: "Start with step one",
    process: "The process",
    step: "Step",
    outcome: "Outcome:",
    loopTitle: "Once running, every engagement follows the same loop.",
    loopLead: "Requirements become plans, plans become a team, and the team's work is reviewed and reported — continuously.",
    rolesTitle: "Clear responsibilities on both sides",
    rolesLead: "An outsourced operation works when both parties know exactly what they own.",
    ours: "What JoDesx takes on",
    yours: "What we\u2019ll need from you",
    closingTitle: "Step one is a conversation.",
    closingBody: "Tell us about the work you want to hand over. We'll ask the questions that shape a realistic scope.",
    explore: "Explore services",
    responsibilities: {
      ours: [
        "Design the workflow and document each procedure",
        "Recruit, train and supervise the team",
        "Run quality sampling and calibration",
        "Report on volume, turnaround and quality findings",
        "Raise issues early, including ones we caused",
      ],
      yours: [
        "Share context: goals, volumes, current pain points",
        "Provide access to tools, with permissions you control",
        "Name decision-makers for policy and escalations",
        "Review reporting and take part in regular check-ins",
      ],
    },
  },
  ar: {
    heroTitle: "ست مراحل من المحادثة الأولى إلى عمليات قائمة.",
    heroLead:
      "تسير العمليات التي تُسند إلى جهة خارجية بأفضل صورة عندما يُحسم نطاقها وإجراءاتها وتعريف الجودة فيها قبل المهمة الأولى. وقد صُممت طريقة عملنا لحسم هذه المسائل أولًا.",
    heroCta: "ابدأ بالمرحلة الأولى",
    process: "مراحل العمل",
    step: "المرحلة",
    outcome: "النتيجة:",
    loopTitle: "بعد التشغيل، يسير كل تعاقد في الحلقة نفسها.",
    loopLead: "تتحول المتطلبات إلى خطط، والخطط إلى فريق، ويُراجَع عمل الفريق ويُرفع في تقارير، باستمرار.",
    rolesTitle: "مسؤوليات واضحة للطرفين",
    rolesLead: "تنجح العمليات المسندة عندما يعرف الطرفان بالضبط ما يتحمله كل منهما.",
    ours: "ما تتولاه JoDesx",
    yours: "ما سنحتاجه منك",
    closingTitle: "المرحلة الأولى محادثة.",
    closingBody: "أخبرنا عن العمل الذي تريد تسليمه، وسنطرح الأسئلة التي تحدد نطاقًا واقعيًا.",
    explore: "استكشف الخدمات",
    responsibilities: {
      ours: [
        "تصميم سير العمل وتوثيق كل إجراء",
        "استقطاب الفريق وتدريبه والإشراف عليه",
        "أخذ العيّنات لمراجعة الجودة وإجراء المعايرة",
        "رفع التقارير عن الحجم ومدد الإنجاز ونتائج الجودة",
        "طرح المشكلات مبكرًا، بما فيها تلك التي تسببنا بها",
      ],
      yours: [
        "مشاركة السياق: الأهداف والأحجام ونقاط الضعف الحالية",
        "إتاحة الوصول إلى الأدوات بصلاحيات تتحكم فيها",
        "تسمية أصحاب القرار في السياسات والتصعيد",
        "مراجعة التقارير والمشاركة في اجتماعات المتابعة الدورية",
      ],
    },
  },
};

export function HowView({ locale }: { locale: Locale }) {
  const t = ui(locale);
  const L = (p: string) => lhref(locale, p);
  const { processSteps } = getContent(locale);
  const x = T[locale];
  const responsibilities = x.responsibilities;
  const crumbs = [
    { name: t.home, path: L("/") },
    { name: t.nav.how, path: L("/how-we-work") },
  ];
  return (
    <>
      <PageHero
        crumbs={crumbs}
        title={x.heroTitle}
        lead={x.heroLead}
      >
        <ButtonLink href={L("/contact")}>{x.heroCta}</ButtonLink>
      </PageHero>

      <Section surface="light" labelledBy="steps-title">
        <SectionHeader id="steps-title" title={x.process} size="md" className="sr-only" />
        <ol className="process-steps relative">
          {processSteps.map((step) => (
            <li key={step.number} className="process-step relative grid gap-6 border-t border-line py-12 first:border-t-0 first:pt-0 md:grid-cols-[9rem_1fr_1fr] md:gap-10 md:py-16">
              <div className="flex items-baseline gap-4 md:block">
                <span aria-hidden="true" className="type-display-lg block text-violet-600">
                  {step.number}
                </span>
              </div>
              <div>
                <h2 className="type-display-md">
                  <span className="sr-only">{x.step} {step.number}: </span>
                  {step.title}
                </h2>
                <p className="type-lead mt-4">{step.summary}</p>
              </div>
              <div className="md:pt-2">
                <ul className="grid gap-3">
                  {step.activities.map((a) => (
                    <li key={a} className="flex gap-3 text-fg-muted">
                      <span aria-hidden="true" className="mt-2.5 size-1.5 flex-none bg-navy-900" />
                      {a}
                    </li>
                  ))}
                </ul>
                <p className="mt-6 flex gap-3 rounded-[var(--radius-md)] bg-surface-raised p-4 text-sm font-medium">
                  <span aria-hidden="true" className="mt-1.5 size-2 flex-none bg-violet-600" />
                  <span>
                    <span className="text-fg-subtle">{x.outcome} </span>
                    {step.outcome}
                  </span>
                </p>
              </div>
            </li>
          ))}
        </ol>
      </Section>

      <Section surface="deep" labelledBy="lifecycle-title">
        <SectionHeader
          id="lifecycle-title"
          title={x.loopTitle}
          lead={x.loopLead}
          size="md"
        />
        <div className="mt-12">
          <EngagementRail locale={locale} />
        </div>
      </Section>

      <Section surface="paper" labelledBy="roles-title">
        <SectionHeader
          id="roles-title"
          title={x.rolesTitle}
          lead={x.rolesLead}
          size="md"
        />
        <div className="mt-12 grid gap-5 md:grid-cols-2">
          <div className="surface-dark rounded-[var(--radius-lg)] p-7 sm:p-9">
            <h3 className="type-title">{x.ours}</h3>
            <ul className="mt-6 grid gap-3.5">
              {responsibilities.ours.map((r) => (
                <li key={r} className="flex gap-3 text-fg-muted">
                  <span aria-hidden="true" className="mt-2.5 size-1.5 flex-none bg-cyan-400" />
                  {r}
                </li>
              ))}
            </ul>
          </div>
          <div className="panel p-7 sm:p-9">
            <h3 className="type-title">{x.yours}</h3>
            <ul className="mt-6 grid gap-3.5">
              {responsibilities.yours.map((r) => (
                <li key={r} className="flex gap-3 text-fg-muted">
                  <span aria-hidden="true" className="mt-2.5 size-1.5 flex-none bg-violet-600" />
                  {r}
                </li>
              ))}
            </ul>
          </div>
        </div>
      </Section>

      <ClosingCta
        locale={locale}
        title={x.closingTitle}
        body={x.closingBody}
        secondary={{ label: x.explore, href: L("/services") }}
      />

      <JsonLd data={breadcrumbJsonLd(crumbs)} />
    </>
  );
}
