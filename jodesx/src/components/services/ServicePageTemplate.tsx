import { WorkedExample } from "@/components/examples/WorkedExample";
import { ClosingCta } from "@/components/sections/ClosingCta";
import { PageHero } from "@/components/sections/PageHero";
import { ButtonLink } from "@/components/ui/ButtonLink";
import { FaqList } from "@/components/ui/FaqList";
import { JsonLd } from "@/components/ui/JsonLd";
import { Section, SectionHeader } from "@/components/ui/Section";
import { LocaleLink as Link } from "@/components/ui/LocaleLink";
import { getContent } from "@/content/bundle";
import type { Service } from "@/content/types";
import { fmt, getUi, type Locale } from "@/i18n";
import { faqJsonLd, serviceJsonLd } from "@/lib/seo/structured-data";
import { crumbsJsonLd } from "@/views/shared";
import { WorkflowSteps } from "./WorkflowSteps";

/** Shared layout for every service page; all content comes from src/content/services.ts. */
export function ServicePageTemplate({ service, locale = "en" }: { service: Service; locale?: Locale }) {
  const { services, examples } = getContent(locale);
  const ui = getUi(locale);
  const t = ui.service;
  // English runs the name into a sentence ("Discuss customer support"); Arabic keeps it as is.
  const inline = locale === "en" ? service.name.toLowerCase() : service.name;
  const crumbs = [
    { name: ui.common.home, path: "/" },
    { name: ui.common.services, path: "/services" },
    { name: service.name, path: service.href },
  ];
  const related = services.filter((s) => s.slug !== service.slug);
  const contactHref = `/contact?service=${service.slug}`;

  return (
    <>
      <PageHero
        title={service.hero.title}
        lead={service.hero.lead}
        crumbs={crumbs}
        crumbLabel={ui.common.breadcrumb}
        aside={<WorkedExample examples={examples.filter((e) => e.slug === service.slug)} />}
      >
        <ButtonLink href={contactHref}>{fmt(t.discuss, { name: inline })}</ButtonLink>
        <ButtonLink href="#workflow" variant="secondary">
          {t.seeWorkflow}
        </ButtonLink>
      </PageHero>

      <Section surface="light" labelledBy="signs-title">
        <div className="grid gap-x-10 gap-y-8 lg:grid-cols-[1fr_1.35fr]">
          <SectionHeader id="signs-title" title={t.signs} size="md" />
          <ul className="border-t border-line-strong">
            {service.problems.map((p) => (
              <li key={p} className="border-b border-line py-4 text-[1.125rem]">
                {p}
              </li>
            ))}
          </ul>
        </div>
      </Section>

      <Section surface="paper" labelledBy="capabilities-title">
        <SectionHeader id="capabilities-title" title={service.capabilitiesTitle} size="md" />
        <ul className="mt-10 grid gap-x-10 gap-y-9 sm:grid-cols-2 lg:grid-cols-3">
          {service.capabilities.map((c) => (
            <li key={c.title} className="border-t border-line-strong pt-4">
              <h3 className="type-title text-[1.15rem]">{c.title}</h3>
              <p className="mt-2.5 text-fg-muted">{c.body}</p>
            </li>
          ))}
        </ul>
        {service.channels && (
          <p className="mt-12 max-w-[70ch] text-fg-muted">
            <strong className="font-semibold text-fg">{service.channels.title}:</strong> {service.channels.items.join(locale === "ar" ? "، " : ", ")}.
          </p>
        )}
        {service.note && (
          <p className="mt-6 max-w-[70ch] text-fg-muted">
            {service.note}
          </p>
        )}
      </Section>

      <Section surface="light" id="workflow" labelledBy="workflow-title">
        <SectionHeader
          id="workflow-title"
          lead={service.workflowIntro}
          title={fmt(t.workflowTitle, { name: inline })}
          size="md"
        />
        <div className="mt-10">
          <WorkflowSteps service={service} locale={locale} />
        </div>
      </Section>

      <Section surface="paper" labelledBy="quality-title">
        <div className="grid gap-12 lg:grid-cols-[0.8fr_1.2fr]">
          <SectionHeader id="quality-title" title={service.qualityTitle} size="md" />
          <ul className="grid gap-x-10 gap-y-9 sm:grid-cols-2">
            {service.quality.map((q) => (
              <li key={q.title} className="border-t border-line-strong pt-4">
                <h3 className="font-semibold">{q.title}</h3>
                <p className="mt-2 text-fg-muted">{q.body}</p>
              </li>
            ))}
          </ul>
        </div>
      </Section>

      <Section surface="light" labelledBy="usecases-title">
        <div className="grid gap-12 lg:grid-cols-2">
          <div>
            <SectionHeader id="usecases-title" title={t.useCases} size="md" />
            <ul className="mt-8 border-t border-line-strong">
              {service.useCases.map((u) => (
                <li key={u.title} className="border-b border-line py-5">
                  <h3 className="font-semibold">{u.title}</h3>
                  <p className="mt-1.5 text-fg-muted">{u.body}</p>
                </li>
              ))}
            </ul>
          </div>
          <div>
            <h2 className="type-display-md" id="engagement-title">
              {t.engage}
            </h2>
            <ul className="mt-8 border-t border-line-strong" aria-labelledby="engagement-title">
              {service.engagement.map((e) => (
                <li key={e.title} className="border-b border-line py-5">
                  <h3 className="font-semibold">{e.title}</h3>
                  <p className="mt-1.5 text-fg-muted">{e.body}</p>
                </li>
              ))}
            </ul>
          </div>
        </div>
      </Section>

      <Section surface="paper" labelledBy="service-faq-title">
        <div className="grid gap-12 lg:grid-cols-[0.8fr_1.2fr]">
          <SectionHeader id="service-faq-title" title={t.faq} size="md" />
          <FaqList faqs={service.faqs} />
        </div>
        <nav aria-labelledby="related-title" className="mt-20 border-t border-line pt-10">
          <h2 id="related-title" className="text-sm font-semibold text-fg-muted">
            {t.related}
          </h2>
          <ul className="mt-3 flex flex-wrap gap-x-8 gap-y-1">
            {related.map((r) => (
              <li key={r.slug}>
                <Link href={r.href} className="inline-flex min-h-11 items-center text-[1.125rem] font-semibold underline-offset-4 hover:underline">
                  {r.name}
                </Link>
              </li>
            ))}
          </ul>
        </nav>
      </Section>

      <ClosingCta
        title={service.cta.title}
        body={service.cta.body}
        primary={{ label: fmt(t.discuss, { name: inline }), href: contactHref }}
        secondary={{ label: ui.common.howWeWork, href: "/how-we-work" }}
        locale={locale}
      />

      <JsonLd
        data={[
          serviceJsonLd(service, locale),
          faqJsonLd(service.faqs),
          crumbsJsonLd(locale, crumbs),
        ]}
      />
    </>
  );
}
