import { ClosingCta } from "@/components/sections/ClosingCta";
import { PageHero } from "@/components/sections/PageHero";
import { ButtonLink } from "@/components/ui/ButtonLink";
import { JsonLd } from "@/components/ui/JsonLd";
import { Section, SectionHeader } from "@/components/ui/Section";
import { getContent } from "@/content/bundle";
import { getUi, type Locale } from "@/i18n";
import { crumbsJsonLd } from "./shared";

export function WhyView({ locale }: { locale: Locale }) {
  const c = getContent(locale);
  const ui = getUi(locale);
  const p = c.copy.whyPage;
  const { whyHero, coreReasons, moreReasons, inclusions, commitments } = c;
  const crumbs = [
    { name: ui.common.home, path: "/" },
    { name: c.copy.crumbs.why, path: "/why-jodesx" },
  ];

  return (
    <>
      <PageHero crumbs={crumbs} crumbLabel={ui.common.breadcrumb} title={whyHero.title} lead={whyHero.lead}>
        <ButtonLink href="/contact">{p.primaryCta}</ButtonLink>
        <ButtonLink href="#includes" variant="secondary">
          {p.secondaryCta}
        </ButtonLink>
      </PageHero>

      {/* Core reasons */}
      <Section surface="light" labelledBy="core-title">
        <SectionHeader id="core-title" title={p.core.title} lead={p.core.lead} size="md" />
        <ul className="mt-12 grid gap-x-16 gap-y-12 md:grid-cols-2">
          {coreReasons.map((r) => (
            <li key={r.id}>
              <h3 className="type-display-md">{r.title}</h3>
              <p className="mt-3 max-w-[60ch] text-fg-muted">
                {r.body} <span className="font-semibold text-fg">{r.outcome}</span>
              </p>
            </li>
          ))}
        </ul>
      </Section>

      {/* More reasons */}
      <Section surface="paper" labelledBy="more-title">
        <SectionHeader id="more-title" title={p.more} size="md" />
        <ul className="mt-12 grid gap-x-10 gap-y-9 sm:grid-cols-2 lg:grid-cols-3">
          {moreReasons.map((r) => (
            <li key={r.id} className="border-t border-line-strong pt-4">
              <h3 className="type-title">{r.title}</h3>
              <p className="mt-3 text-fg-muted">{r.body}</p>
              <p className="mt-2 font-semibold">{r.outcome}</p>
            </li>
          ))}
        </ul>
      </Section>

      {/* What every engagement includes */}
      <Section surface="dark" id="includes" labelledBy="includes-title">
        <SectionHeader id="includes-title" title={p.includes.title} lead={p.includes.lead} size="md" />
        <div className="mt-10 border-y border-line-strong">
          <table className="w-full border-collapse text-start">
            <caption className="sr-only">{p.includes.caption}</caption>
            <tbody>
              {inclusions.map((row) => (
                <tr key={row.label} className="border-t border-line first:border-t-0">
                  <th scope="row" className="w-[34%] py-4 pe-5 align-top text-start font-semibold sm:w-[28%]">
                    {row.label}
                  </th>
                  <td className="py-4 align-top text-fg-muted">{row.detail}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </Section>

      {/* Commitments */}
      <Section surface="light" labelledBy="commit-title">
        <div className="grid gap-12 lg:grid-cols-[0.9fr_1.1fr] lg:items-start">
          <SectionHeader id="commit-title" title={p.commitments.title} lead={p.commitments.lead} size="md" />
          <ul className="border-t border-line-strong">
            {commitments.map((item) => (
              <li key={item} className="border-b border-line py-4 text-[1.125rem] font-medium">
                {item}
              </li>
            ))}
          </ul>
        </div>
      </Section>

      <ClosingCta title={p.closing.title} body={p.closing.body} secondary={{ label: ui.common.howWeWork, href: "/how-we-work" }} locale={locale} />

      <JsonLd data={crumbsJsonLd(locale, crumbs)} />
    </>
  );
}
