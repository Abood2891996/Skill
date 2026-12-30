import { HeroWork } from "@/components/hero/HeroWork";
import { OperationsBlueprint } from "@/components/interactive/OperationsBlueprint";
import { TeamBuilder } from "@/components/interactive/TeamBuilder";
import { SignalThread } from "@/components/motion/ScrollSignal";
import { ClosingCta } from "@/components/sections/ClosingCta";
import { EngagementRail } from "@/components/sections/EngagementRail";
import { ServiceGrid } from "@/components/services/ServiceGrid";
import { ButtonLink } from "@/components/ui/ButtonLink";
import { FaqList } from "@/components/ui/FaqList";
import { JsonLd } from "@/components/ui/JsonLd";
import { Section, SectionHeader } from "@/components/ui/Section";
import { TextLink } from "@/components/ui/TextLink";
import { getContent } from "@/content/bundle";
import { getUi, type Locale } from "@/i18n";
import { faqJsonLd } from "@/lib/seo/structured-data";
import { blueprintServices, serviceLinks } from "./shared";

export function HomeView({ locale }: { locale: Locale }) {
  const c = getContent(locale);
  const ui = getUi(locale);
  const p = c.copy.home;
  const { home, generalFaqs, coreReasons } = c;

  return (
    <SignalThread>
      {/* ---------- Hero ---------- */}
      <section aria-labelledby="hero-title" className="surface-dark relative overflow-hidden pt-[calc(var(--header-h)+2rem)] pb-14 sm:pb-20 lg:pt-[calc(var(--header-h)+3rem)]">
        <div aria-hidden="true" className="hero-grid pointer-events-none absolute inset-0" />
        <HeroWork id="hero-title" lead={home.hero.titleLead} words={p.kinetic} examples={c.examples}>
          <p className="type-lead mt-6 max-w-xl">{home.hero.lead}</p>
          <div className="mt-8 flex flex-wrap gap-3">
            <ButtonLink href="/contact">{home.hero.primaryCta}</ButtonLink>
            <ButtonLink href="/how-we-work" variant="secondary">
              {home.hero.secondaryCta}
            </ButtonLink>
          </div>
        </HeroWork>
      </section>

      {/* ---------- Services ---------- */}
      <Section surface="light" labelledBy="services-title">
        <div className="grid gap-6 lg:grid-cols-[1fr_1fr] lg:items-end">
          <SectionHeader id="services-title" title={home.intro.title} />
          <p className="type-lead max-w-lg lg:justify-self-end">{home.intro.body}</p>
        </div>
        <div className="mt-10 lg:mt-12">
          <ServiceGrid services={c.services} locale={locale} compact />
        </div>
      </Section>

      {/* ---------- Operations Blueprint ---------- */}
      <Section surface="dark" labelledBy="blueprint-title" className="overflow-hidden">
        <SectionHeader id="blueprint-title" title={p.blueprint.title} lead={p.blueprint.lead} />
        <div className="mt-10 lg:mt-12">
          <OperationsBlueprint services={blueprintServices(c)} labelledBy="blueprint-title" />
        </div>
      </Section>

      {/* ---------- Why JoDesx ---------- */}
      <Section surface="light" labelledBy="why-title">
        <div className="flex flex-wrap items-end justify-between gap-x-10 gap-y-6">
          <SectionHeader id="why-title" title={p.why.title} lead={p.why.lead} />
          <TextLink href="/why-jodesx">{p.why.cta}</TextLink>
        </div>
        <ul className="mt-10 grid gap-x-14 md:grid-cols-2 lg:mt-12">
          {coreReasons.map((r) => (
            <li key={r.id} className="reveal border-t border-fg/15 py-7 lg:py-9">
              <h3 className="type-title sm:text-[1.5rem]">{r.title}</h3>
              <p className="mt-2 max-w-xl text-fg-muted">{r.body}</p>
              <p className="mt-3 font-semibold text-accent-text">
                <span className="sr-only">{ui.common.whatThisMeans}</span>
                {r.outcome}
              </p>
            </li>
          ))}
        </ul>
      </Section>

      {/* ---------- Build your team ---------- */}
      <Section surface="paper" id="build-your-team" labelledBy="team-title">
        <SectionHeader id="team-title" title={p.team.title} lead={p.team.lead} />
        <div className="mt-12">
          <TeamBuilder services={serviceLinks(c)} />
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

      {/* ---------- FAQ ---------- */}
      <Section surface="light" id="faq" labelledBy="faq-title">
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
