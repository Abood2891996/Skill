import { Check } from "lucide-react";
import { ClosingCta } from "@/components/sections/ClosingCta";
import { PageHero } from "@/components/sections/PageHero";
import { ButtonLink } from "@/components/ui/ButtonLink";
import { JsonLd } from "@/components/ui/JsonLd";
import { Section, SectionHeader } from "@/components/ui/Section";
import { WhyVisual } from "@/components/why/WhyVisual";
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
      <PageHero crumbs={crumbs} crumbLabel={ui.common.breadcrumb} title={whyHero.title} lead={whyHero.lead} aside={<WhyVisual locale={locale} />}>
        <ButtonLink href="/contact">{p.primaryCta}</ButtonLink>
        <ButtonLink href="#includes" variant="secondary">
          {p.secondaryCta}
        </ButtonLink>
      </PageHero>

      {/* Core reasons */}
      <Section surface="light" labelledBy="core-title">
        <SectionHeader id="core-title" title={p.core.title} lead={p.core.lead} size="md" />
        <ol className="mt-12 grid gap-5 md:grid-cols-2">
          {coreReasons.map((r, i) => (
            <li key={r.id} className="reason-card group relative flex flex-col overflow-hidden rounded-[var(--radius-lg)] border border-line bg-paper p-7 sm:p-9">
              <span aria-hidden="true" className="reason-index">
                {String(i + 1).padStart(2, "0")}
              </span>
              <h3 className="type-display-md relative max-w-md pe-20 text-[1.75rem] sm:pe-24 sm:text-[2rem]">{r.title}</h3>
              <p className="relative mt-4 max-w-lg text-fg-muted">{r.body}</p>
              <p className="relative mt-auto flex items-center gap-3 pt-7 font-semibold text-fg">
                <span aria-hidden="true" className="size-2.5 flex-none bg-violet-600" />
                <span>
                  <span className="sr-only">{ui.common.whatThisMeans}</span>
                  {r.outcome}
                </span>
              </p>
            </li>
          ))}
        </ol>
      </Section>

      {/* More reasons */}
      <Section surface="paper" labelledBy="more-title">
        <SectionHeader id="more-title" title={p.more} size="md" />
        <ul className="mt-12 grid gap-px overflow-hidden rounded-[var(--radius-lg)] border border-line bg-line sm:grid-cols-2 lg:grid-cols-3">
          {moreReasons.map((r) => (
            <li key={r.id} className="flex flex-col bg-surface-raised p-7">
              <h3 className="type-title">{r.title}</h3>
              <p className="mt-3 text-fg-muted">{r.body}</p>
              <p className="mt-auto flex items-start gap-2.5 pt-6 text-sm font-semibold text-accent-text">
                <Check size={16} className="mt-0.5 flex-none" aria-hidden="true" />
                {r.outcome}
              </p>
            </li>
          ))}
        </ul>
      </Section>

      {/* What every engagement includes */}
      <Section surface="dark" id="includes" labelledBy="includes-title">
        <SectionHeader id="includes-title" title={p.includes.title} lead={p.includes.lead} size="md" />
        <div className="mt-12 overflow-hidden rounded-[var(--radius-lg)] border border-line">
          <table className="w-full border-collapse text-start">
            <caption className="sr-only">{p.includes.caption}</caption>
            <tbody>
              {inclusions.map((row) => (
                <tr key={row.label} className="border-t border-line first:border-t-0">
                  <th scope="row" className="w-[34%] p-5 align-top font-semibold sm:w-[28%]">
                    <span className="flex items-start gap-2.5">
                      <span aria-hidden="true" className="mt-2 size-2 flex-none bg-violet-400" />
                      {row.label}
                    </span>
                  </th>
                  <td className="p-5 align-top text-fg-muted">
                    <span className="flex gap-2.5">
                      <Check size={16} className="mt-1 flex-none text-cyan-400" aria-hidden="true" />
                      {row.detail}
                    </span>
                  </td>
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
          <ul className="grid gap-3 sm:grid-cols-2">
            {commitments.map((item) => (
              <li key={item} className="flex items-start gap-3 rounded-[var(--radius-md)] border border-line bg-paper p-5 font-medium">
                <span aria-hidden="true" className="grid size-6 flex-none place-items-center rounded-full bg-navy-900 text-cyan-400">
                  <Check size={14} strokeWidth={2.5} />
                </span>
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
