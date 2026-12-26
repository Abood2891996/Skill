import { ArrowRight, BookOpenCheck, Globe, GraduationCap, HeartPulse, MessagesSquare, TrendingUp } from "lucide-react";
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

const ICONS = {
  training: GraduationCap,
  clarity: BookOpenCheck,
  feedback: MessagesSquare,
  global: Globe,
  wellbeing: HeartPulse,
  growth: TrendingUp,
} as const;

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
          <div className="panel p-6 sm:p-7">
            <p className="flex items-center gap-2.5 text-sm text-fg-muted">
              <span aria-hidden="true" className="relative flex size-2.5">
                <span className="absolute inline-flex size-full animate-ping rounded-full bg-cyan-400 opacity-60 motion-reduce:hidden" />
                <span className="relative inline-flex size-2.5 rounded-full bg-cyan-400" />
              </span>
              {plural(locale, p.openCount, open.length)}
            </p>
            <ul className="mt-5 grid gap-2">
              {jobs.slice(0, 4).map((j) => (
                <li key={j.slug} lang={j.lang && j.lang !== locale ? j.lang : undefined}>
                  <LocaleLink
                    href={`/careers/${j.slug}`}
                    className="group flex items-center justify-between gap-4 rounded-[var(--radius-md)] border border-line px-4 py-3.5 transition-colors hover:border-line-strong hover:bg-slate-700/40"
                  >
                    <span>
                      <span className="block font-semibold">{j.title}</span>
                      <span className="block text-sm text-fg-subtle">
                        {j.type} · {j.workplace}
                      </span>
                    </span>
                    <ArrowRight
                      size={18}
                      className="flex-none text-fg-subtle transition-transform group-hover:translate-x-0.5 group-hover:text-cyan-300 rtl:-scale-x-100 rtl:group-hover:-translate-x-0.5"
                      aria-hidden="true"
                    />
                  </LocaleLink>
                </li>
              ))}
            </ul>
            <LocaleLink href="/careers/apply" className="link-signal mt-5 text-sm">
              {ui.common.sendOpenApplication}
            </LocaleLink>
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
        <ul className="mt-12 grid gap-px overflow-hidden rounded-[var(--radius-lg)] border border-line bg-line sm:grid-cols-2 lg:grid-cols-3">
          {c.reasonsToJoin.map((r) => {
            const Icon = ICONS[r.icon];
            return (
              <li key={r.title} className="bg-surface-raised p-7 sm:p-8">
                <span className="grid size-11 place-items-center rounded-[var(--radius-md)] bg-navy-900 text-cyan-400">
                  <Icon size={20} strokeWidth={1.75} aria-hidden="true" />
                </span>
                <h3 className="type-title mt-6">{r.title}</h3>
                <p className="mt-2.5 text-fg-muted">{r.body}</p>
              </li>
            );
          })}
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
          <ul className="grid gap-4 sm:grid-cols-2">
            {c.whatWeLookFor.map((q) => (
              <li key={q.title} className="rounded-[var(--radius-lg)] border border-line bg-slate-700/30 p-6">
                <h3 className="flex items-center gap-3 font-semibold">
                  <span aria-hidden="true" className="size-2.5 bg-violet-400" />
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
        <ol className="mt-12 grid gap-0 border-s border-line-strong md:grid-cols-3 md:gap-x-8 md:gap-y-10 md:border-s-0 lg:grid-cols-6">
          {c.hiringSteps.map((s, i) => (
            <li key={s.title} className="relative pb-8 ps-8 last:pb-0 md:border-t md:border-line-strong md:pb-0 md:ps-0 md:pt-6">
              <span aria-hidden="true" className="absolute -start-[5px] top-1.5 size-[9px] bg-navy-900 md:-top-[5px] md:start-0" />
              <p className="text-sm font-semibold text-violet-600">{fmt(p.process.step, { n: i + 1 })}</p>
              <h3 className="mt-1 font-semibold">{s.title}</h3>
              <p className="mt-1.5 text-sm leading-relaxed text-fg-muted">{s.body}</p>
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
