import { KineticHeadline } from "@/components/hero/KineticHeadline";
import { SignalFlow } from "@/components/hero/SignalFlow";
import { ChallengeSelector } from "@/components/interactive/ChallengeSelector";
import { OperationsBlueprint } from "@/components/interactive/OperationsBlueprint";
import { TeamBuilder } from "@/components/interactive/TeamBuilder";
import { SignalThread } from "@/components/motion/ScrollSignal";
import { ClosingCta } from "@/components/sections/ClosingCta";
import { EngagementRail } from "@/components/sections/EngagementRail";
import { QualityLoop } from "@/components/sections/QualityLoop";
import { ServiceGrid } from "@/components/services/ServiceGrid";
import { ButtonLink } from "@/components/ui/ButtonLink";
import { FaqList } from "@/components/ui/FaqList";
import { JsonLd } from "@/components/ui/JsonLd";
import { LocaleLink } from "@/components/ui/LocaleLink";
import { Section, SectionHeader } from "@/components/ui/Section";
import { TextLink } from "@/components/ui/TextLink";
import { findService, getContent } from "@/content/bundle";
import { getUi, type Locale } from "@/i18n";
import { faqJsonLd } from "@/lib/seo/structured-data";
import { blueprintServices, serviceLinks } from "./shared";

export function HomeView({ locale }: { locale: Locale }) {
  const c = getContent(locale);
  const ui = getUi(locale);
  const p = c.copy.home;
  const { home, qualityPhilosophy, environments, engagementModels, generalFaqs, coreReasons } = c;

  return (
    <SignalThread>
      {/* ---------- Hero ---------- */}
      <section aria-labelledby="hero-title" className="surface-dark relative overflow-hidden pt-[calc(var(--header-h)+2.5rem)] pb-16 sm:pb-20 lg:pt-[calc(var(--header-h)+4rem)]">
        <div aria-hidden="true" className="hero-grid pointer-events-none absolute inset-0" />
        <div className="container-site relative grid items-center gap-12 lg:grid-cols-[1.05fr_1fr] lg:gap-8">
          <div className="hero-copy relative z-10">
            <KineticHeadline id="hero-title" lead={home.hero.titleLead} words={p.kinetic} />
            <p className="type-lead mt-7 max-w-xl">{home.hero.lead}</p>
            <div className="mt-10 flex flex-wrap gap-3">
              <ButtonLink href="/contact">{home.hero.primaryCta}</ButtonLink>
              <ButtonLink href="/how-we-work" variant="secondary">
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
          <ServiceGrid services={c.services} locale={locale} />
        </div>
      </Section>

      {/* ---------- Build your team ---------- */}
      <Section surface="paper" id="build-your-team" labelledBy="team-title">
        <SectionHeader id="team-title" kicker={p.team.kicker} title={p.team.title} lead={p.team.lead} />
        <div className="mt-12">
          <TeamBuilder services={serviceLinks(c)} />
        </div>
      </Section>

      {/* ---------- Challenge selector ---------- */}
      <Section surface="light" id="challenge" labelledBy="challenge-title">
        <SectionHeader id="challenge-title" title={p.challenge.title} lead={p.challenge.lead} />
        <div className="mt-12">
          <ChallengeSelector challenges={c.challenges} services={serviceLinks(c)} />
        </div>
      </Section>

      {/* ---------- Operations Blueprint ---------- */}
      <Section surface="dark" labelledBy="blueprint-title" className="overflow-hidden">
        <div className="grid gap-8 lg:grid-cols-[1fr_auto] lg:items-end">
          <SectionHeader id="blueprint-title" kicker={p.blueprint.kicker} title={p.blueprint.title} lead={p.blueprint.lead} />
        </div>
        <div className="mt-12">
          <OperationsBlueprint services={blueprintServices(c)} labelledBy="blueprint-title" />
        </div>
      </Section>

      {/* ---------- Why JoDesx ---------- */}
      <Section surface="light" labelledBy="why-title">
        <div className="grid gap-14 lg:grid-cols-[0.9fr_1.1fr]">
          <div className="lg:sticky lg:top-28 lg:self-start">
            <SectionHeader id="why-title" title={p.why.title} lead={p.why.lead} />
            <div className="mt-8 flex flex-wrap gap-3">
              <ButtonLink href="/why-jodesx">{p.why.cta}</ButtonLink>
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
                  <p className="outcome-label mt-5 text-sm font-semibold uppercase tracking-[0.08em] text-fg">
                    <span className="sr-only">{ui.common.whatThisMeans}</span>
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
          <SectionHeader id="flow-title" title={p.flow.title} />
          <TextLink href="/how-we-work">{p.flow.link}</TextLink>
        </div>
        <div className="mt-14">
          <EngagementRail steps={c.engagementFlow} />
        </div>
      </Section>

      {/* ---------- Quality ---------- */}
      <Section surface="light" labelledBy="quality-title">
        <div className="grid gap-12 lg:grid-cols-[0.85fr_1.15fr] lg:items-center">
          <SectionHeader id="quality-title" title={qualityPhilosophy.title} lead={qualityPhilosophy.body} />
          <QualityLoop steps={qualityPhilosophy.loop} />
        </div>
      </Section>

      {/* ---------- Environments ---------- */}
      <Section surface="paper" labelledBy="env-title">
        <SectionHeader id="env-title" title={p.environments.title} />
        <ul className="mt-12 border-t border-line">
          {environments.map((env) => (
            <li key={env.title} className="reveal grid gap-3 border-b border-line py-6 md:grid-cols-[1.1fr_1.2fr_1.4fr] md:items-center md:gap-8">
              <h3 className="type-title">{env.title}</h3>
              <p className="text-fg-muted">{env.body}</p>
              <ul className="flex flex-wrap gap-2 md:justify-end" aria-label={p.environments.servicesAria}>
                {env.services.map((slug) => {
                  const s = findService(c, slug);
                  return (
                    <li key={slug}>
                      <LocaleLink
                        href={s.href}
                        className="inline-flex rounded-[var(--radius-sm)] border border-line px-2.5 py-1 text-sm text-fg-muted transition-colors hover:border-fg-subtle hover:text-fg"
                      >
                        {s.name}
                      </LocaleLink>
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
        <SectionHeader id="models-title" title={p.models.title} lead={p.models.lead} />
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
          <SectionHeader id="faq-title" title={p.faq.title} size="md" />
          <FaqList faqs={generalFaqs} />
        </div>
      </Section>

      <ClosingCta
        title={home.closing.title}
        body={home.closing.body}
        secondary={{ label: ui.common.compareServices, href: "/services" }}
        locale={locale}
      />

      <JsonLd data={faqJsonLd(generalFaqs)} />
    </SignalThread>
  );
}
