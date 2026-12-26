import { JobBoard, type JobSummary } from "@/components/careers/JobBoard";
import { ClosingCta } from "@/components/sections/ClosingCta";
import { PageHero } from "@/components/sections/PageHero";
import { ButtonLink } from "@/components/ui/ButtonLink";
import { FaqList } from "@/components/ui/FaqList";
import { JsonLd } from "@/components/ui/JsonLd";
import { LocaleLink } from "@/components/ui/LocaleLink";
import { Section, SectionHeader } from "@/components/ui/Section";
import { getContent } from "@/content/bundle";
import { fmt, getUi, plural, type Locale } from "@/i18n";
import { formatPosted, getCounterpart, getOpenJobs, type Job } from "@/lib/careers/jobs";
import { faqJsonLd } from "@/lib/seo/structured-data";
import { crumbsJsonLd } from "./shared";

/**
 * Open roles for this language: a posting is shown in the page language when a translation
 * exists; otherwise the original is shown and marked with its language.
 */
function jobsFor(locale: Locale): Job[] {
  return getOpenJobs().map((job) => {
    if (locale === "en") return job;
    const other = getCounterpart(job);
    return other?.lang === locale && other.status === "open" ? other : job;
  });
}

export function CareersView({ locale }: { locale: Locale }) {
  const c = getContent(locale);
  const ui = getUi(locale);
  const p = c.copy.careersPage;
  const value = (v: string) => ui.jobs.values[v] ?? v;
  const open = jobsFor(locale);
  const jobs: JobSummary[] = open.map((j) => ({
    slug: j.slug,
    title: j.title,
    team: value(j.team),
    type: value(j.type),
    workplace: value(j.workplace),
    location: j.location,
    summary: j.summary,
    postedLabel: formatPosted(j.posted, ui.jobs.dateLocale),
    ...(locale === "en" ? {} : { lang: j.lang ?? "en" }),
  }));
  const crumbs = [
    { name: ui.common.home, path: "/" },
    { name: c.copy.crumbs.careers, path: "/careers" },
  ];

  return (
    <>
      <PageHero
        crumbs={crumbs}
        crumbLabel={ui.common.breadcrumb}
        title={c.careersHero.title}
        lead={c.careersHero.lead}
        aside={
          <div>
            <p className="border-b border-line-strong pb-3 text-fg-muted">{plural(locale, p.openCount, open.length)}</p>
            <ul>
              {jobs.slice(0, 4).map((j) => (
                <li key={j.slug} lang={j.lang && j.lang !== locale ? j.lang : undefined} className="border-b border-line">
                  <LocaleLink href={`/careers/${j.slug}`} className="block py-4 underline-offset-4 hover:underline">
                    <span className="block font-semibold">{j.title}</span>
                    <span className="block text-sm text-fg-muted">
                      {j.type}
                      {locale === "ar" ? "، " : ", "}
                      {j.workplace}
                    </span>
                  </LocaleLink>
                </li>
              ))}
            </ul>
          </div>
        }
      >
        <ButtonLink href="#roles">{ui.common.seeOpenRoles}</ButtonLink>
        <ButtonLink href="#life" variant="secondary">
          {p.secondaryCta}
        </ButtonLink>
      </PageHero>

      <Section surface="light" id="life" labelledBy="life-title">
        <SectionHeader id="life-title" title={p.life.title} lead={p.life.lead} size="md" />
        <ul className="mt-12 grid gap-x-10 gap-y-9 sm:grid-cols-2 lg:grid-cols-3">
          {c.reasonsToJoin.map((r) => (
            <li key={r.title} className="border-t border-line-strong pt-4">
              <h3 className="type-title">{r.title}</h3>
              <p className="mt-2 text-fg-muted">{r.body}</p>
            </li>
          ))}
        </ul>
      </Section>

      <Section surface="paper" id="roles" labelledBy="roles-title">
        <div className="flex flex-wrap items-end justify-between gap-6">
          <SectionHeader id="roles-title" title={p.roles.title} lead={p.roles.lead} size="md" />
        </div>
        <div className="mt-10">
          <JobBoard jobs={jobs} />
        </div>
        {open.length > 0 && (
          <p className="mt-8 text-fg-muted">
            {p.noFit[0]}{" "}
            <LocaleLink href="/careers/apply" className="font-semibold text-fg underline underline-offset-4">
              {p.noFit[1]}
            </LocaleLink>
            {p.noFit[2]}
          </p>
        )}
      </Section>

      <Section surface="dark" labelledBy="look-title">
        <div className="grid gap-12 lg:grid-cols-[0.9fr_1.1fr] lg:items-center">
          <SectionHeader id="look-title" title={p.look.title} lead={p.look.lead} size="md" />
          <ul className="grid gap-x-10 gap-y-8 sm:grid-cols-2">
            {c.whatWeLookFor.map((q) => (
              <li key={q.title} className="border-t border-line-strong pt-4">
                <h3 className="font-semibold">
                  {q.title}
                </h3>
                <p className="mt-2 text-fg-muted">{q.body}</p>
              </li>
            ))}
          </ul>
        </div>
      </Section>

      <Section surface="light" labelledBy="process-title">
        <SectionHeader id="process-title" title={p.process.title} lead={p.process.lead} size="md" />
        <ol className="mt-12 grid gap-x-10 gap-y-9 sm:grid-cols-2 lg:grid-cols-3">
          {c.hiringSteps.map((s, i) => (
            <li key={s.title} className="border-t border-line-strong pt-4">
              <p className="text-sm text-fg-muted">{fmt(p.process.step, { n: i + 1 })}</p>
              <h3 className="mt-1 font-semibold">{s.title}</h3>
              <p className="mt-1.5 text-fg-muted">{s.body}</p>
            </li>
          ))}
        </ol>
      </Section>

      <Section surface="paper" labelledBy="careers-faq-title">
        <div className="grid gap-12 lg:grid-cols-[0.8fr_1.2fr]">
          <SectionHeader id="careers-faq-title" title={p.faq} size="md" />
          <FaqList faqs={c.careersFaqs} />
        </div>
      </Section>

      <ClosingCta
        title={p.closing.title}
        body={p.closing.body}
        primary={{ label: ui.common.seeOpenRoles, href: "/careers#roles" }}
        secondary={{ label: ui.common.sendOpenApplication, href: "/careers/apply" }}
        locale={locale}
      />

      <JsonLd data={[crumbsJsonLd(locale, crumbs), faqJsonLd(c.careersFaqs)]} />
    </>
  );
}
