import { ApplicationForm } from "@/components/careers/ApplicationForm";
import { Breadcrumbs } from "@/components/ui/Breadcrumbs";
import { JsonLd } from "@/components/ui/JsonLd";
import { getContent } from "@/content/bundle";
import { site } from "@/content/site";
import { getUi, type Locale } from "@/i18n";
import { GENERAL_APPLICATION } from "@/lib/validation/application";
import { crumbsJsonLd } from "./shared";

export function ApplyView({ locale }: { locale: Locale }) {
  const c = getContent(locale);
  const ui = getUi(locale);
  const p = c.copy.applyPage;
  const crumbs = [
    { name: ui.common.home, path: "/" },
    { name: c.copy.crumbs.careers, path: "/careers" },
    { name: p.crumb, path: "/careers/apply" },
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
        <div className="container-site">
          <div className="mx-auto max-w-3xl rounded-[var(--radius-xl)] border border-line bg-paper p-6 shadow-[0_30px_60px_-40px_rgb(11_18_32/0.35)] sm:p-10">
            <ApplicationForm job={GENERAL_APPLICATION} roleTitle={p.roleTitle} contactEmail={site.contactEmail} locale={locale} />
          </div>
        </div>
      </section>
      <JsonLd data={crumbsJsonLd(locale, crumbs)} />
    </>
  );
}
