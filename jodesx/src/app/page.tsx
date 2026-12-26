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
import { engagementModels, environments, generalFaqs, home, qualityPhilosophy } from "@/content/pages";
import { coreReasons } from "@/content/why";
import { getService } from "@/content/services";
import { createMetadata } from "@/lib/seo/metadata";
import { absoluteUrl } from "@/content/site";
import { faqJsonLd } from "@/lib/seo/structured-data";

const homeMeta = createMetadata({
  title: "JoDesx — Sales, call center and operations teams in Jordan",
  description:
    "Jordan-based outsourcing company running sales, call center, customer support, moderation, back-office and AI data teams in Arabic and English.",
  path: "/",
  absoluteTitle: true,
});

export const metadata = {
  ...homeMeta,
  alternates: {
    canonical: absoluteUrl("/"),
    languages: { en: absoluteUrl("/"), ar: absoluteUrl("/ar"), "x-default": absoluteUrl("/") },
  },
};

export default function HomePage() {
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
              <ButtonLink href="/contact">{home.hero.primaryCta}</ButtonLink>
              <ButtonLink href="/how-we-work" variant="secondary">
                {home.hero.secondaryCta}
              </ButtonLink>
            </div>
          </div>
          <div className="relative mx-auto w-full max-w-[38rem] lg:mr-[-2rem] lg:max-w-none">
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
          <ServiceGrid />
        </div>
      </Section>

      {/* ---------- Build your team ---------- */}
      <Section surface="paper" id="build-your-team" labelledBy="team-title">
        <SectionHeader
          id="team-title"
          kicker="Build your team"
          title="Shape the team you have in mind."
          lead="Choose the work, the languages, the hours and the size. Watch the team take shape, then send the outline to us as the start of a conversation."
        />
        <div className="mt-12">
          <TeamBuilder />
        </div>
      </Section>

      {/* ---------- Challenge selector ---------- */}
      <Section surface="light" id="challenge" labelledBy="challenge-title">
        <SectionHeader
          id="challenge-title"
          title="Where is the pressure in your operation?"
          lead="Start from the problem, not the service list. Pick what sounds most familiar and see where a JoDesx engagement would begin."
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
            kicker="The Operations Blueprint"
            title="See how work moves through each service."
            lead="Every service follows a defined path with a checkpoint at each stage. Choose a service, then step through it."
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
              title="Experience you can see in the work."
              lead="Our leads have run this work before. They set the standard, hold the team to it and show you the proof."
            />
            <div className="mt-8 flex flex-wrap gap-3">
              <ButtonLink href="/why-jodesx">All the reasons to choose JoDesx</ButtonLink>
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
                    <span className="sr-only">What this means for you: </span>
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
            title="From your requirement to a reported result."
          />
          <TextLink href="/how-we-work">The six-step process in detail</TextLink>
        </div>
        <div className="mt-14">
          <EngagementRail />
        </div>
      </Section>

      {/* ---------- Quality ---------- */}
      <Section surface="light" labelledBy="quality-title">
        <div className="grid gap-12 lg:grid-cols-[0.85fr_1.15fr] lg:items-center">
          <SectionHeader id="quality-title" title={qualityPhilosophy.title} lead={qualityPhilosophy.body} />
          <QualityLoop />
        </div>
      </Section>

      {/* ---------- Environments ---------- */}
      <Section surface="paper" labelledBy="env-title">
        <SectionHeader
          id="env-title"
          title="Built for businesses where operations carry real weight."
        />
        <ul className="mt-12 border-t border-line">
          {environments.map((env) => (
            <li key={env.title} className="reveal grid gap-3 border-b border-line py-6 md:grid-cols-[1.1fr_1.2fr_1.4fr] md:items-center md:gap-8">
              <h3 className="type-title">{env.title}</h3>
              <p className="text-fg-muted">{env.body}</p>
              <ul className="flex flex-wrap gap-2 md:justify-end" aria-label="Relevant services">
                {env.services.map((slug) => {
                  const s = getService(slug);
                  return (
                    <li key={slug}>
                      <a href={s.href} className="inline-flex rounded-[var(--radius-sm)] border border-line px-2.5 py-1 text-sm text-fg-muted transition-colors hover:border-fg-subtle hover:text-fg">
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
          title="Choose the structure that suits the work."
          lead="Most engagements begin with a contained scope and grow once the operation is proven."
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
          <SectionHeader id="faq-title" title="Questions worth asking before you outsource." size="md" />
          <FaqList faqs={generalFaqs} />
        </div>
      </Section>

      <ClosingCta
        title={home.closing.title}
        body={home.closing.body}
        secondary={{ label: "Compare services", href: "/services" }}
      />

      <JsonLd data={faqJsonLd(generalFaqs)} />
    </SignalThread>
  );
}
