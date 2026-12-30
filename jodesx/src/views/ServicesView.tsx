import { ChevronDown } from "lucide-react";
import { ChallengeSelector } from "@/components/interactive/ChallengeSelector";
import { ClosingCta } from "@/components/sections/ClosingCta";
import { PageHero } from "@/components/sections/PageHero";
import { ServiceGlyph } from "@/components/services/ServiceGlyph";
import { ServiceGrid } from "@/components/services/ServiceGrid";
import { JsonLd } from "@/components/ui/JsonLd";
import { LocaleLink } from "@/components/ui/LocaleLink";
import { Section, SectionHeader } from "@/components/ui/Section";
import { findService, getContent } from "@/content/bundle";
import { fmt, getUi, type Locale } from "@/i18n";
import { crumbsJsonLd, serviceLinks } from "./shared";

export function ServicesView({ locale }: { locale: Locale }) {
  const c = getContent(locale);
  const ui = getUi(locale);
  const p = c.copy.servicesPage;
  const { services, comparisonRows, engagementModels } = c;
  const crumbs = [
    { name: ui.common.home, path: "/" },
    { name: ui.common.services, path: "/services" },
  ];

  return (
    <>
      <PageHero crumbs={crumbs} crumbLabel={ui.common.breadcrumb} title={p.title} lead={p.lead} />

      <Section surface="light" labelledBy="overview-title">
        <SectionHeader id="overview-title" title={p.overview} size="md" />
        <div className="mt-10">
          <ServiceGrid services={services} locale={locale} />
        </div>
      </Section>

      <Section surface="paper" id="compare" labelledBy="compare-title">
        <SectionHeader id="compare-title" title={p.compare.title} lead={p.compare.lead} size="md" />

        {/* Table for wider screens */}
        <div className="mt-12 hidden overflow-hidden rounded-[var(--radius-lg)] border border-line xl:block">
          <table className="w-full table-fixed border-collapse text-start">
            <caption className="sr-only">{p.compare.caption}</caption>
            <thead>
              <tr className="bg-navy-900 text-soft-white">
                <td className="w-[13%] p-5" />
                {services.map((s) => (
                  <th key={s.slug} scope="col" className="px-4 py-5 align-top">
                    <span className="surface-dark block bg-transparent">
                      <ServiceGlyph slug={s.slug} size={32} />
                    </span>
                    <LocaleLink href={s.href} className="mt-3 block font-semibold hover:text-cyan-300">
                      {s.name}
                    </LocaleLink>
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

        {/* Small screens: one service open at a time */}
        <div className="mt-8 border-t border-line xl:hidden">
          {services.map((s, i) => (
            <details key={s.slug} name="compare" open={i === 0} className="faq-item group border-b border-line">
              <summary className="flex min-h-16 cursor-pointer list-none items-center gap-4 py-3 [&::-webkit-details-marker]:hidden">
                <ServiceGlyph slug={s.slug} size={32} className="flex-none" />
                <h3 className="type-title flex-1">{s.name}</h3>
                <ChevronDown size={20} aria-hidden="true" className="flex-none text-fg-subtle transition-transform duration-200 group-open:rotate-180" />
              </summary>
              <dl className="grid gap-x-10 gap-y-4 pb-7 pt-2 md:grid-cols-2">
                {comparisonRows.map((row) => (
                  <div key={row.label}>
                    <dt className="font-semibold">{row.label}</dt>
                    <dd className="mt-0.5 text-fg-muted">{row.values[s.slug]}</dd>
                  </div>
                ))}
              </dl>
              <LocaleLink href={s.href} className="link-signal mb-7">
                {fmt(ui.team.about, { name: s.name })}
              </LocaleLink>
            </details>
          ))}
        </div>
      </Section>

      <Section surface="light" labelledBy="problems-title">
        <SectionHeader id="problems-title" title={p.problems.title} lead={p.problems.lead} size="md" />
        <div className="mt-12">
          <ChallengeSelector challenges={c.challenges} services={serviceLinks(c)} />
        </div>
      </Section>

      <Section surface="paper" labelledBy="env-title">
        <SectionHeader id="env-title" title={c.copy.home.environments.title} />
        <ul className="mt-12 border-t border-line">
          {c.environments.map((env) => (
            <li key={env.title} className="reveal grid gap-3 border-b border-line py-6 md:grid-cols-[1.1fr_1.2fr_1.4fr] md:items-center md:gap-8">
              <h3 className="type-title">{env.title}</h3>
              <p className="text-fg-muted">{env.body}</p>
              <ul className="flex flex-wrap gap-2 md:justify-end" aria-label={c.copy.home.environments.servicesAria}>
                {env.services.map((slug) => {
                  const s = findService(c, slug);
                  return (
                    <li key={slug}>
                      <LocaleLink
                        href={s.href}
                        className="inline-flex rounded-[var(--radius-sm)] border border-line px-2.5 py-2 text-sm text-fg-muted transition-colors sm:py-1 hover:border-fg-subtle hover:text-fg"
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

      <Section surface="light" labelledBy="engage-title">
        <SectionHeader id="engage-title" title={p.engage} size="md" />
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

      <ClosingCta title={p.closing.title} body={p.closing.body} secondary={{ label: ui.common.howWeWork, href: "/how-we-work" }} locale={locale} />

      <JsonLd data={crumbsJsonLd(locale, crumbs)} />
    </>
  );
}
