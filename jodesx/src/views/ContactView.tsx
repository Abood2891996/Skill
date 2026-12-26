import { Suspense } from "react";
import { ContactForm } from "@/components/forms/ContactForm";
import { Breadcrumbs } from "@/components/ui/Breadcrumbs";
import { JsonLd } from "@/components/ui/JsonLd";
import { LocaleLink } from "@/components/ui/LocaleLink";
import { getContent } from "@/content/bundle";
import { site } from "@/content/site";
import { fmt, getUi, type Locale } from "@/i18n";
import { crumbsJsonLd } from "./shared";

export function ContactView({ locale }: { locale: Locale }) {
  const c = getContent(locale);
  const ui = getUi(locale);
  const p = c.copy.contactPage;
  const crumbs = [
    { name: ui.common.home, path: "/" },
    { name: p.crumb, path: "/contact" },
  ];

  return (
    <>
      <div className="surface-dark relative overflow-hidden pt-[calc(var(--header-h)+3.5rem)] pb-14">
        <div aria-hidden="true" className="hero-grid pointer-events-none absolute inset-0" />
        <div className="container-site relative">
          <Breadcrumbs items={crumbs} label={ui.common.breadcrumb} />
          <h1 className="type-display-xl mt-10 max-w-4xl">{p.title}</h1>
          <p className="type-lead mt-6 max-w-2xl">{p.lead}</p>
        </div>
      </div>

      <section className="surface-light section-pad !pt-14 sm:!pt-20" aria-label={p.formAria}>
        <div className="container-site grid gap-14 lg:grid-cols-[1fr_1.5fr] lg:gap-20">
          <aside className="order-2 lg:order-1">
            <div className="lg:sticky lg:top-28">
              <h2 className="type-title">{p.nextTitle}</h2>
              <ol className="mt-6 grid gap-0 border-s border-line-strong">
                {p.nextSteps.map((s, i) => (
                  <li key={s.title} className="relative pb-8 ps-7 last:pb-0">
                    <span aria-hidden="true" className="absolute -start-[5px] top-1.5 size-[9px] bg-navy-900" />
                    <h3 className="font-semibold">
                      <span className="sr-only">{fmt(ui.common.stepPrefix, { n: i + 1 })}</span>
                      {s.title}
                    </h3>
                    <p className="mt-1 text-fg-muted">{s.body}</p>
                  </li>
                ))}
              </ol>

              <div className="mt-12 grid gap-4 border-t border-line pt-8 text-fg-muted">
                <p>
                  <span className="font-semibold text-fg">{p.noObligation[0]}</span> {p.noObligation[1]}
                </p>
                <p>
                  <span className="font-semibold text-fg">{p.private[0]}</span> {p.private[1]}{" "}
                  <LocaleLink href="/privacy" className="underline underline-offset-4">
                    {p.private[2]}
                  </LocaleLink>
                  {p.private[3]}
                </p>
                {site.contactEmail && (
                  <p>
                    {p.preferEmail[0]}{" "}
                    <a className="font-medium text-fg underline underline-offset-4" href={`mailto:${site.contactEmail}`}>
                      {site.contactEmail}
                    </a>
                    {p.preferEmail[1]}
                  </p>
                )}
              </div>
            </div>
          </aside>

          <div className="order-1 rounded-[var(--radius-xl)] border border-line bg-paper p-6 shadow-[0_30px_60px_-40px_rgb(11_18_32/0.35)] sm:p-10 lg:order-2">
            <Suspense fallback={<div className="min-h-[60rem]" aria-busy="true" />}>
              <ContactForm contactEmail={site.contactEmail} challenges={c.challenges} />
            </Suspense>
          </div>
        </div>
      </section>

      <JsonLd data={crumbsJsonLd(locale, crumbs)} />
    </>
  );
}
