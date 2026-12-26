import { ClosingCta } from "@/components/sections/ClosingCta";
import { EngagementRail } from "@/components/sections/EngagementRail";
import { PageHero } from "@/components/sections/PageHero";
import { QualityLoop } from "@/components/sections/QualityLoop";
import { ButtonLink } from "@/components/ui/ButtonLink";
import { JsonLd } from "@/components/ui/JsonLd";
import { Section, SectionHeader } from "@/components/ui/Section";
import { getContent } from "@/content/bundle";
import { fmt, getUi, type Locale } from "@/i18n";
import { crumbsJsonLd } from "./shared";

export function HowView({ locale }: { locale: Locale }) {
  const c = getContent(locale);
  const ui = getUi(locale);
  const p = c.copy.howPage;
  const crumbs = [
    { name: ui.common.home, path: "/" },
    { name: ui.common.howWeWork, path: "/how-we-work" },
  ];

  return (
    <>
      <PageHero crumbs={crumbs} crumbLabel={ui.common.breadcrumb} title={p.title} lead={p.lead}>
        <ButtonLink href="/contact">{p.cta}</ButtonLink>
      </PageHero>

      <Section surface="light" labelledBy="steps-title">
        <SectionHeader id="steps-title" title={p.stepsTitle} size="md" className="sr-only" />
        <ol className="process-steps relative">
          {c.processSteps.map((step) => (
            <li key={step.number} className="process-step relative grid gap-6 border-t border-line py-12 first:border-t-0 first:pt-0 md:grid-cols-[9rem_1fr_1fr] md:gap-10 md:py-16">
              <div className="flex items-baseline gap-4 md:block">
                <span aria-hidden="true" className="type-display-md block tabular-nums">
                  {step.number}
                </span>
              </div>
              <div>
                <h2 className="type-display-md">
                  <span className="sr-only">{fmt(ui.common.stepPrefix, { n: step.number })}</span>
                  {step.title}
                </h2>
                <p className="type-lead mt-4">{step.summary}</p>
              </div>
              <div className="md:pt-2">
                <ul className="grid gap-3">
                  {step.activities.map((a) => (
                    <li key={a} className="flex gap-3 text-fg-muted">
                      {a}
                    </li>
                  ))}
                </ul>
                <p className="mt-5 font-medium">
                  <span>
                    <span className="text-fg-subtle">{p.outcome}</span>
                    {step.outcome}
                  </span>
                </p>
              </div>
            </li>
          ))}
        </ol>
      </Section>

      <Section surface="paper" labelledBy="lifecycle-title">
        <SectionHeader id="lifecycle-title" title={p.lifecycle.title} lead={p.lifecycle.lead} size="md" />
        <div className="mt-12">
          <EngagementRail steps={c.engagementFlow} />
        </div>
      </Section>

      <Section surface="light" labelledBy="roles-title">
        <SectionHeader id="roles-title" title={p.roles.title} lead={p.roles.lead} size="md" />
        <div className="mt-12 grid gap-x-16 gap-y-12 md:grid-cols-2">
          <div>
            <h3 className="type-title border-b-2 border-petrol-900 pb-3">{p.ours.title}</h3>
            <ul>
              {p.ours.items.map((r) => (
                <li key={r} className="border-b border-line py-3.5">
                  {r}
                </li>
              ))}
            </ul>
          </div>
          <div>
            <h3 className="type-title border-b-2 border-petrol-900 pb-3">{p.yours.title}</h3>
            <ul>
              {p.yours.items.map((r) => (
                <li key={r} className="border-b border-line py-3.5">
                  {r}
                </li>
              ))}
            </ul>
          </div>
        </div>
      </Section>

      <Section surface="paper" labelledBy="quality-title">
        <div className="grid gap-x-10 gap-y-10 lg:grid-cols-[1fr_1.35fr]">
          <SectionHeader id="quality-title" title={c.qualityPhilosophy.title} lead={c.qualityPhilosophy.body} size="md" />
          <QualityLoop steps={c.qualityPhilosophy.loop} />
        </div>
      </Section>

      <ClosingCta title={p.closing.title} body={p.closing.body} secondary={{ label: ui.common.exploreServices, href: "/services" }} locale={locale} />

      <JsonLd data={crumbsJsonLd(locale, crumbs)} />
    </>
  );
}
