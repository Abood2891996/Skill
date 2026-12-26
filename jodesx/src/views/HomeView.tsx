import { KineticHeadline } from "@/components/hero/KineticHeadline";
import { SignalFlow } from "@/components/hero/SignalFlow";
import { TeamBuilder } from "@/components/interactive/TeamBuilder";
import { SignalThread } from "@/components/motion/ScrollSignal";
import { ChallengeSelector } from "@/components/interactive/ChallengeSelector";
import { OperationsBlueprint } from "@/components/interactive/OperationsBlueprint";
import { ClosingCta } from "@/components/sections/ClosingCta";
import { EngagementRail } from "@/components/sections/EngagementRail";
import { QualityLoop } from "@/components/sections/QualityLoop";
import { ServiceGrid } from "@/components/services/ServiceGrid";
import { ButtonLink } from "@/components/ui/ButtonLink";
import { FaqList } from "@/components/ui/FaqList";
import { JsonLd } from "@/components/ui/JsonLd";
import { Section, SectionHeader } from "@/components/ui/Section";
import { TextLink } from "@/components/ui/TextLink";
import { lhref, type Locale } from "@/content/i18n";
import { getContent, getServiceIn } from "@/content/localized";
import { ui } from "@/content/ui";
import { faqJsonLd } from "@/lib/seo/structured-data";


const HOME_T = {
  en: {
    teamKicker: "Build your team",
    teamTitle: "Shape the team you have in mind.",
    teamLead: "Choose the work, the languages, the hours and the size. Watch the team take shape, then send the outline to us as the start of a conversation.",
    challengeTitle: "Where is the pressure in your operation?",
    challengeLead: "Start from the problem, not the service list. Pick what sounds most familiar and see where a JoDesx engagement would begin.",
    blueprintKicker: "The Operations Blueprint",
    blueprintTitle: "See how work moves through each service.",
    blueprintLead: "Every service follows a defined path with a checkpoint at each stage. Choose a service, then step through it.",
    whyTitle: "Experience you can see in the work.",
    whyLead: "Our leads have run this work before. They set the standard, hold the team to it and show you the proof.",
    whyCta: "All the reasons to choose JoDesx",
    flowTitle: "From your requirement to a reported result.",
    flowLink: "The six-step process in detail",
    envTitle: "Built for businesses where operations carry real weight.",
    modelsTitle: "Choose the structure that suits the work.",
    modelsLead: "Most engagements begin with a contained scope and grow once the operation is proven.",
    faqTitle: "Questions worth asking before you outsource.",
    compare: "Compare services",
  },
  ar: {
    teamKicker: "كوّن فريقك",
    teamTitle: "ارسم ملامح الفريق الذي تحتاجه.",
    teamLead: "اختر نوع العمل واللغات والساعات والحجم، وشاهد الفريق يتشكّل أمامك، ثم أرسل ملامحه إلينا لتكون بداية المحادثة.",
    challengeTitle: "أين يقع الضغط في عملياتك؟",
    challengeLead: "ابدأ من المشكلة لا من قائمة الخدمات. اختر ما يبدو مألوفًا لك أكثر، واعرف من أين يبدأ التعاقد مع JoDesx.",
    blueprintKicker: "مخطط العمليات",
    blueprintTitle: "شاهد كيف يسير العمل في كل خدمة.",
    blueprintLead: "تسير كل خدمة في مسار محدد بنقطة تحقق في كل مرحلة. اختر خدمة، ثم تنقّل بين مراحلها.",
    whyTitle: "خبرة تراها في العمل نفسه.",
    whyLead: "قادة فرقنا أداروا هذا العمل من قبل. يضعون المعيار، ويُلزمون الفريق به، ويُطلعونك على الأدلة.",
    whyCta: "كل أسباب اختيار JoDesx",
    flowTitle: "من متطلباتك إلى نتيجة موثّقة في تقرير.",
    flowLink: "المراحل الست بالتفصيل",
    envTitle: "مصمَّمة للشركات التي تحمل فيها العمليات وزنًا حقيقيًا.",
    modelsTitle: "اختر الهيكل الذي يناسب العمل.",
    modelsLead: "تبدأ معظم التعاقدات بنطاق محدد، ثم تتوسع بعد أن تثبت العمليات نجاحها.",
    faqTitle: "أسئلة تستحق الطرح قبل أن تسند عملك إلى جهة خارجية.",
    compare: "قارن بين الخدمات",
  },
};

export function HomeView({ locale }: { locale: Locale }) {
  const t = ui(locale);
  const L = (p: string) => lhref(locale, p);
  const { home, coreReasons, environments, engagementModels, generalFaqs, qualityPhilosophy } = getContent(locale);
  const T = HOME_T[locale];
  return (
    <SignalThread>
      {/* ---------- Hero ---------- */}
      <section aria-labelledby="hero-title" className="surface-dark relative overflow-hidden pt-[calc(var(--header-h)+2.5rem)] pb-16 sm:pb-20 lg:pt-[calc(var(--header-h)+4rem)]">
        <div aria-hidden="true" className="hero-grid pointer-events-none absolute inset-0" />
        <div className="container-site relative grid items-center gap-12 lg:grid-cols-[1.05fr_1fr] lg:gap-8">
          <div className="hero-copy relative z-10">
            <KineticHeadline id="hero-title" lead={home.hero.titleLead} />
            <p className="type-lead mt-7 max-w-xl">{home.hero.lead}</p>
            <div className="mt-10 flex flex-wrap gap-3">
              <ButtonLink href={L("/contact")}>{home.hero.primaryCta}</ButtonLink>
              <ButtonLink href={L("/how-we-work")} variant="secondary">
                {home.hero.secondaryCta}
              </ButtonLink>
            </div>
          </div>
          <div className="relative mx-auto w-full max-w-[38rem] lg:me-[-2rem] lg:max-w-none">
            <SignalFlow />
          </div>
        </div>
      </section>

      {/* ---------- Services ---------- */}
      <Section surface="light" labelledBy="services-title">
        <div className="grid gap-8 lg:grid-cols-[1fr_1fr] lg:items-end">
          <SectionHeader id="services-title" title={home.intro.title} />
          <p className="type-lead max-w-lg lg:justify-self-end">{home.intro.body}</p>
        </div>
        <div className="mt-14">
          <ServiceGrid locale={locale} />
        </div>
      </Section>

      {/* ---------- Build your team ---------- */}
      <Section surface="paper" id="build-your-team" labelledBy="team-title">
        <SectionHeader
          id="team-title"
          kicker={T.teamKicker}
          title={T.teamTitle}
          lead={T.teamLead}
        />
        <div className="mt-12">
          <TeamBuilder />
        </div>
      </Section>

      {/* ---------- Challenge selector ---------- */}
      <Section surface="light" id="challenge" labelledBy="challenge-title">
        <SectionHeader
          id="challenge-title"
          title={T.challengeTitle}
          lead={T.challengeLead}
        />
        <div className="mt-12">
          <ChallengeSelector />
        </div>
      </Section>

      {/* ---------- Operations Blueprint ---------- */}
      <Section surface="dark" labelledBy="blueprint-title" className="overflow-hidden">
        <div className="grid gap-8 lg:grid-cols-[1fr_auto] lg:items-end">
          <SectionHeader
            id="blueprint-title"
            kicker={T.blueprintKicker}
            title={T.blueprintTitle}
            lead={T.blueprintLead}
          />
        </div>
        <div className="mt-12">
          <OperationsBlueprint labelledBy="blueprint-title" />
        </div>
      </Section>

      {/* ---------- Why JoDesx ---------- */}
      <Section surface="light" labelledBy="why-title">
        <div className="grid gap-14 lg:grid-cols-[0.9fr_1.1fr]">
          <div className="lg:sticky lg:top-28 lg:self-start">
            <SectionHeader
              id="why-title"
              title={T.whyTitle}
              lead={T.whyLead}
            />
            <div className="mt-8 flex flex-wrap gap-3">
              <ButtonLink href={L("/why-jodesx")}>{T.whyCta}</ButtonLink>
            </div>
          </div>
          <ol className="border-t border-fg/15">
            {coreReasons.map((r, i) => (
              <li key={r.id} className="reveal grid gap-x-8 gap-y-3 border-b border-fg/15 py-9 sm:grid-cols-[4.5rem_1fr]">
                <span aria-hidden="true" className="type-display-md text-5xl leading-none text-accent-text tabular-nums">
                  {String(i + 1).padStart(2, "0")}
                </span>
                <div>
                  <h3 className="type-display-md text-[1.6rem] sm:text-[1.9rem]">{r.title}</h3>
                  <p className="mt-3 max-w-xl text-fg-muted">{r.body}</p>
                  <p className="mt-5 text-sm font-semibold uppercase tracking-[0.08em] text-fg">
                    <span className="sr-only">{t.meansForYou} </span>
                    {r.outcome}
                  </p>
                </div>
              </li>
            ))}
          </ol>
        </div>
      </Section>

      {/* ---------- Engagement flow ---------- */}
      <Section surface="deep" labelledBy="flow-title">
        <div className="flex flex-wrap items-end justify-between gap-6">
          <SectionHeader
            id="flow-title"
            title={T.flowTitle}
          />
          <TextLink href={L("/how-we-work")}>{T.flowLink}</TextLink>
        </div>
        <div className="mt-14">
          <EngagementRail locale={locale} />
        </div>
      </Section>

      {/* ---------- Quality ---------- */}
      <Section surface="light" labelledBy="quality-title">
        <div className="grid gap-12 lg:grid-cols-[0.85fr_1.15fr] lg:items-center">
          <SectionHeader id="quality-title" title={qualityPhilosophy.title} lead={qualityPhilosophy.body} />
          <QualityLoop locale={locale} />
        </div>
      </Section>

      {/* ---------- Environments ---------- */}
      <Section surface="paper" labelledBy="env-title">
        <SectionHeader
          id="env-title"
          title={T.envTitle}
        />
        <ul className="mt-12 border-t border-line">
          {environments.map((env) => (
            <li key={env.title} className="reveal grid gap-3 border-b border-line py-6 md:grid-cols-[1.1fr_1.2fr_1.4fr] md:items-center md:gap-8">
              <h3 className="type-title">{env.title}</h3>
              <p className="text-fg-muted">{env.body}</p>
              <ul className="flex flex-wrap gap-2 md:justify-end" aria-label={t.relevant}>
                {env.services.map((slug) => {
                  const s = getServiceIn(locale, slug);
                  return (
                    <li key={slug}>
                      <a href={L(s.href)} className="inline-flex rounded-[var(--radius-sm)] border border-line px-2.5 py-1 text-sm text-fg-muted transition-colors hover:border-fg-subtle hover:text-fg">
                        {s.name}
                      </a>
                    </li>
                  );
                })}
              </ul>
            </li>
          ))}
        </ul>
      </Section>

      {/* ---------- Engagement models ---------- */}
      <Section surface="light" labelledBy="models-title">
        <SectionHeader
          id="models-title"
          title={T.modelsTitle}
          lead={T.modelsLead}
        />
        <ul className="mt-12 grid gap-5 md:grid-cols-3">
          {engagementModels.map((m) => (
            <li key={m.title} className="panel spotlight reveal flex flex-col border-t-2 border-t-navy-900 p-7">
              <h3 className="type-title">{m.title}</h3>
              <p className="mt-3 text-fg-muted">{m.body}</p>
              <p className="mt-auto pt-6 text-sm font-medium text-accent-text">{m.fit}</p>
            </li>
          ))}
        </ul>
      </Section>

      {/* ---------- FAQ ---------- */}
      <Section surface="paper" id="faq" labelledBy="faq-title">
        <div className="grid gap-12 lg:grid-cols-[0.8fr_1.2fr]">
          <SectionHeader id="faq-title" title={T.faqTitle} size="md" />
          <FaqList faqs={generalFaqs} />
        </div>
      </Section>

      <ClosingCta
        locale={locale}
        title={home.closing.title}
        body={home.closing.body}
        secondary={{ label: T.compare, href: L("/services") }}
      />

      <JsonLd data={faqJsonLd(generalFaqs)} />
    </SignalThread>
  );
}
