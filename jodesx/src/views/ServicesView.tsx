import { ChallengeSelector } from "@/components/interactive/ChallengeSelector";
import { ClosingCta } from "@/components/sections/ClosingCta";
import { PageHero } from "@/components/sections/PageHero";
import { ServiceList } from "@/components/services/ServiceList";
import { JsonLd } from "@/components/ui/JsonLd";
import { LocaleLink } from "@/components/ui/LocaleLink";
import { Section, SectionHeader } from "@/components/ui/Section";
import { findService, getContent } from "@/content/bundle";
import { getUi, type Locale } from "@/i18n";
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
          <ServiceList services={services} />
        </div>
      </Section>

      <Section surface="paper" id="compare" labelledBy="compare-title">
        <SectionHeader id="compare-title" title={p.compare.title} lead={p.compare.lead} size="md" />

        {/* Table for wider screens */}
        <div className="mt-10 hidden xl:block">
          <table className="w-full table-fixed border-collapse text-start">
            <caption className="sr-only">{p.compare.caption}</caption>
            <thead>
              <tr>
                <td className="w-[13%]" />
                {services.map((s) => (
                  <th key={s.slug} scope="col" className="px-4 pb-4 align-bottom text-start">
                    <LocaleLink href={s.href} className="block font-semibold underline-offset-4 hover:underline">
                      {s.name}
                    </LocaleLink>
                  </th>
                ))}
              </tr>
            </thead>
            <tbody>
              {comparisonRows.map((row) => (
                <tr key={row.label} className="border-t border-line">
                  <th scope="row" className="py-5 pe-4 align-top text-start text-[0.95rem] font-semibold">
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

        {/* Stacked comparison for small screens */}
        <div className="mt-10 grid gap-x-10 gap-y-12 md:grid-cols-2 xl:hidden">
          {services.map((s) => (
            <article key={s.slug} className="border-t-2 border-petrol-900 pt-5">
                <h3 className="type-title">
                  <LocaleLink href={s.href}>{s.name}</LocaleLink>
                </h3>
              <dl className="mt-5 grid gap-4">
                {comparisonRows.map((row) => (
                  <div key={row.label}>
                    <dt className="text-sm font-semibold">{row.label}</dt>
                    <dd className="mt-0.5 text-fg-muted">{row.values[s.slug]}</dd>
                  </div>
                ))}
              </dl>
            </article>
          ))}
        </div>
      </Section>

      <Section surface="light" labelledBy="problems-title">
        <SectionHeader id="problems-title" title={p.problems.title} lead={p.problems.lead} size="md" />
        <div className="mt-12">
          <ChallengeSelector challenges={c.challenges} services={serviceLinks(c)} />
        </div>
      </Section>

      <Section surface="paper" labelledBy="engage-title">
        <SectionHeader id="engage-title" title={p.engage} size="md" />
        <ul className="mt-10 grid gap-x-10 gap-y-9 md:grid-cols-3">
          {engagementModels.map((m) => (
            <li key={m.title} className="border-t border-line-strong pt-4">
              <h3 className="type-title">{m.title}</h3>
              <p className="mt-3 text-fg-muted">{m.body}</p>
              <p className="mt-3 font-semibold">{m.fit}</p>
            </li>
          ))}
        </ul>
      </Section>

      <Section surface="light" labelledBy="env-title">
        <SectionHeader id="env-title" title={c.copy.home.environments.title} size="md" />
        <ul className="mt-10 border-t border-line-strong">
          {c.environments.map((env) => (
            <li key={env.title} className="grid gap-x-10 gap-y-1.5 border-b border-line py-5 lg:grid-cols-[1fr_1.35fr]">
              <h3 className="font-semibold">{env.title}</h3>
              <div>
                <p className="text-fg-muted">{env.body}</p>
                <p className="mt-1">
                  {env.services.map((slug, i) => {
                    const s = findService(c, slug);
                    return (
                      <span key={slug}>
                        {i > 0 && (locale === "ar" ? "، " : ", ")}
                        <LocaleLink href={s.href} className="underline decoration-line-strong underline-offset-4 hover:decoration-fg">
                          {s.name}
                        </LocaleLink>
                      </span>
                    );
                  })}
                </p>
              </div>
            </li>
          ))}
        </ul>
      </Section>

      <ClosingCta title={p.closing.title} body={p.closing.body} secondary={{ label: ui.common.howWeWork, href: "/how-we-work" }} locale={locale} />

      <JsonLd data={crumbsJsonLd(locale, crumbs)} />
    </>
  );
}
