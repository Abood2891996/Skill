import { WorkedExample } from "@/components/examples/WorkedExample";
import { TeamBuilder } from "@/components/interactive/TeamBuilder";
import { ClosingCta } from "@/components/sections/ClosingCta";
import { ServiceList } from "@/components/services/ServiceList";
import { ButtonLink } from "@/components/ui/ButtonLink";
import { FaqList } from "@/components/ui/FaqList";
import { JsonLd } from "@/components/ui/JsonLd";
import { Section, SectionHeader } from "@/components/ui/Section";
import { TextLink } from "@/components/ui/TextLink";
import { getContent } from "@/content/bundle";
import { getUi, type Locale } from "@/i18n";
import { faqJsonLd } from "@/lib/seo/structured-data";
import { serviceLinks } from "./shared";

export function HomeView({ locale }: { locale: Locale }) {
  const c = getContent(locale);
  const ui = getUi(locale);
  const p = c.copy.home;
  const how = c.copy.howPage;
  const { home, engagementModels, generalFaqs, coreReasons } = c;

  return (
    <>
      {/* The work itself is the hero: one message, what we do with it, what the reviewer marks. */}
      <section aria-labelledby="hero-title" className="surface-dark pt-[calc(var(--header-h)+3rem)] pb-16 sm:pb-20 lg:pt-[calc(var(--header-h)+4.5rem)] lg:pb-24">
        <div className="container-site grid items-center gap-x-14 gap-y-12 lg:grid-cols-[1fr_1.18fr]">
          <div>
            <h1 id="hero-title" className="type-display-xl">
              {home.hero.title}
            </h1>
            <p className="type-lead mt-6 max-w-[34ch]">{home.hero.lead}</p>
            <div className="mt-9 flex flex-wrap gap-3">
              <ButtonLink href="/contact">{home.hero.primaryCta}</ButtonLink>
              <ButtonLink href="/how-we-work" variant="secondary">
                {home.hero.secondaryCta}
              </ButtonLink>
            </div>
          </div>
          <WorkedExample examples={c.examples} className="min-w-0" />
        </div>
      </section>

      <Section surface="paper" labelledBy="services-title">
        <SectionHeader id="services-title" title={home.intro.title} lead={home.intro.body} />
        <div className="mt-12">
          <ServiceList services={c.services} />
        </div>
      </Section>

      {/* Who does what */}
      <Section surface="light" labelledBy="roles-title">
        <div className="flex flex-wrap items-end justify-between gap-6">
          <SectionHeader id="roles-title" title={how.roles.title} lead={how.roles.lead} />
          <TextLink href="/how-we-work">{p.flow.link}</TextLink>
        </div>
        <div className="mt-12 grid gap-x-16 gap-y-12 md:grid-cols-2">
          {[how.ours, how.yours].map((side) => (
            <div key={side.title}>
              <h3 className="type-title border-b-2 border-petrol-900 pb-3">{side.title}</h3>
              <ul>
                {side.items.map((item) => (
                  <li key={item} className="border-b border-line py-3.5">
                    {item}
                  </li>
                ))}
              </ul>
            </div>
          ))}
        </div>
      </Section>

      {/* Why */}
      <Section surface="paper" labelledBy="why-title">
        <div className="grid gap-x-16 gap-y-12 lg:grid-cols-[0.8fr_1.2fr]">
          <div className="lg:sticky lg:top-28 lg:self-start">
            <SectionHeader id="why-title" title={p.why.title} lead={p.why.lead} />
            <div className="mt-7">
              <TextLink href="/why-jodesx">{p.why.cta}</TextLink>
            </div>
          </div>
          <ul className="grid gap-11">
            {coreReasons.map((r) => (
              <li key={r.id}>
                <h3 className="type-display-md">{r.title}</h3>
                <p className="mt-3 max-w-[60ch] text-fg-muted">
                  {r.body} <span className="font-semibold text-fg">{r.outcome}</span>
                </p>
              </li>
            ))}
          </ul>
        </div>
      </Section>

      <Section surface="light" id="build-your-team" labelledBy="team-title">
        <SectionHeader id="team-title" title={p.team.title} lead={p.team.lead} />
        <div className="mt-12">
          <TeamBuilder services={serviceLinks(c)} />
        </div>
      </Section>

      <Section surface="paper" labelledBy="models-title">
        <SectionHeader id="models-title" title={p.models.title} lead={p.models.lead} />
        <dl className="mt-10 border-t border-line-strong">
          {engagementModels.map((m) => (
            <div key={m.title} className="grid gap-x-10 gap-y-2 border-b border-line py-7 lg:grid-cols-[1fr_1.35fr]">
              <dt className="type-title">{m.title}</dt>
              <dd className="max-w-[62ch] text-fg-muted">
                {m.body} <span className="font-semibold text-fg">{m.fit}</span>
              </dd>
            </div>
          ))}
        </dl>

        <div id="faq" className="mt-24 grid scroll-mt-28 gap-x-10 gap-y-8 lg:grid-cols-[1fr_1.35fr]">
          <h2 className="type-display-md max-w-sm">{p.faq.title}</h2>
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
    </>
  );
}
