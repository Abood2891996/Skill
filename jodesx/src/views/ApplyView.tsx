import { ApplicationForm } from "@/components/careers/ApplicationForm";
import { Breadcrumbs } from "@/components/ui/Breadcrumbs";
import { JsonLd } from "@/components/ui/JsonLd";
import { lhref, type Locale } from "@/content/i18n";
import { site } from "@/content/site";
import { ui } from "@/content/ui";
import { GENERAL_APPLICATION } from "@/lib/validation/application";
import { breadcrumbJsonLd } from "@/lib/seo/structured-data";

export const APPLY_META = {
  en: {
    title: "Open Application — Careers",
    description: "Don't see the right role at JoDesx? Send an open application and we'll consider you for future positions.",
  },
  ar: {
    title: "طلب توظيف عام — الوظائف",
    description: "لم تجد الوظيفة المناسبة في JoDesx؟ أرسل طلبًا عامًا وسننظر فيه للوظائف القادمة.",
  },
};

const T = {
  en: {
    crumb: "Open application",
    title: "Tell us who you are. We\u2019ll keep you in mind.",
    lead: "No matching role right now? Send an open application. When a role opens that fits your experience and languages, we\u2019ll be in touch.",
    formLabel: "Open application form",
    roleTitle: "Open application",
  },
  ar: {
    crumb: "طلب عام",
    title: "عرّفنا بنفسك، وسنتذكّرك.",
    lead: "لا توجد وظيفة مناسبة الآن؟ أرسل طلبًا عامًا، وعندما تُتاح وظيفة تناسب خبرتك ولغاتك سنتواصل معك.",
    formLabel: "نموذج الطلب العام",
    roleTitle: "طلب عام",
  },
};

export function ApplyView({ locale }: { locale: Locale }) {
  const t = ui(locale);
  const L = (p: string) => lhref(locale, p);
  const x = T[locale];
  const crumbs = [
    { name: t.home, path: L("/") },
    { name: t.nav.careers, path: L("/careers") },
    { name: x.crumb, path: L("/careers/apply") },
  ];
  return (
    <>
      <div className="surface-dark relative overflow-hidden pt-[calc(var(--header-h)+3.5rem)] pb-14">
        <div aria-hidden="true" className="hero-grid pointer-events-none absolute inset-0" />
        <div className="container-site relative">
          <Breadcrumbs items={crumbs} />
          <h1 className="type-display-xl mt-10 max-w-4xl">{x.title}</h1>
          <p className="type-lead mt-6 max-w-2xl">{x.lead}</p>
        </div>
      </div>
      <section className="surface-light section-pad !pt-14 sm:!pt-20" aria-label={x.formLabel}>
        <div className="container-site">
          <div className="mx-auto max-w-3xl rounded-[var(--radius-xl)] border border-line bg-paper p-6 shadow-[0_30px_60px_-40px_rgb(11_18_32/0.35)] sm:p-10">
            <ApplicationForm job={GENERAL_APPLICATION} roleTitle={x.roleTitle} contactEmail={site.contactEmail} locale={locale} />
          </div>
        </div>
      </section>
      <JsonLd data={breadcrumbJsonLd(crumbs)} />
    </>
  );
}
