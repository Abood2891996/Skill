import Link from "next/link";
import { ArrowRight, BookOpenCheck, Globe, GraduationCap, HeartPulse, MessagesSquare, TrendingUp } from "lucide-react";
import { JobBoard, type JobSummary } from "@/components/careers/JobBoard";
import { ClosingCta } from "@/components/sections/ClosingCta";
import { PageHero } from "@/components/sections/PageHero";
import { ButtonLink } from "@/components/ui/ButtonLink";
import { FaqList } from "@/components/ui/FaqList";
import { JsonLd } from "@/components/ui/JsonLd";
import { Section, SectionHeader } from "@/components/ui/Section";
import { lhref, type Locale } from "@/content/i18n";
import { getContent } from "@/content/localized";
import { ui } from "@/content/ui";
import { formatPosted, getCounterpart, getOpenJobs } from "@/lib/careers/jobs";
import { breadcrumbJsonLd, faqJsonLd } from "@/lib/seo/structured-data";

export const CAREERS_META = {
  en: {
    title: "Careers — Jobs at JoDesx",
    description:
      "Careers at JoDesx: supervised, well-documented operations work for international businesses, in Arabic and English, remotely or at our offices in Jordan.",
  },
  ar: {
    title: "الوظائف في JoDesx",
    description:
      "الوظائف في JoDesx: عمل تشغيلي موثّق وتحت الإشراف لشركات دولية، بالعربية والإنجليزية، عن بُعد أو من مكاتبنا في الأردن.",
  },
};

const ICONS = {
  training: GraduationCap,
  clarity: BookOpenCheck,
  feedback: MessagesSquare,
  global: Globe,
  wellbeing: HeartPulse,
  growth: TrendingUp,
} as const;

const VALUES_AR: Record<string, string> = {
  "AI Data Operations": "عمليات بيانات الذكاء الاصطناعي",
  "Customer Support": "دعم العملاء",
  "Call Center": "مركز الاتصال",
  Sales: "المبيعات",
  "Content Moderation": "الإشراف على المحتوى",
  "Back-Office Operations": "العمليات المكتبية",
  "Operations & Quality": "العمليات والجودة",
  Company: "الشركة",
  "Full-time": "دوام كامل",
  "Part-time": "دوام جزئي",
  Contract: "عقد مستقل",
  Remote: "عن بُعد",
  "On-site": "في موقع العمل",
  Hybrid: "نظام مختلط",
};

function formatPostedAr(date: string): string {
  return new Date(`${date}T00:00:00Z`).toLocaleDateString("ar", { day: "numeric", month: "long", year: "numeric", timeZone: "UTC", numberingSystem: "latn" });
}

const T = {
  en: {
    openNow: (n: number) => (n === 0 ? "No roles open right now" : `${n} ${n === 1 ? "role" : "roles"} open now`),
    openApp: "Send an open application",
    seeRoles: "See open roles",
    whyWork: "Why work with us",
    lifeTitle: "Work that's structured to help you succeed",
    lifeLead: "Good operational work isn't about working harder. It's about knowing exactly what's expected — and having the support to deliver it.",
    rolesTitle: "Open roles",
    rolesLead: "Choose a role to see the full description and apply.",
    noRole: "Don\u2019t see the right role?",
    lookTitle: "What we look for",
    lookLead: "Skills can be taught. These qualities are what make people excellent at operational work.",
    hiringTitle: "How hiring works",
    hiringLead: "Clear steps, no mystery. You'll always know where your application stands.",
    step: (n: number) => `Step ${n}`,
    faqTitle: "Questions candidates ask",
    closingTitle: "Ready to do work you can be proud of?",
    closingBody: "Pick a role that fits you — or tell us about yourself in an open application.",
  },
  ar: {
    openNow: (n: number) => (n === 0 ? "لا توجد وظائف متاحة حاليًا" : n === 1 ? "وظيفة متاحة واحدة الآن" : n === 2 ? "وظيفتان متاحتان الآن" : `${n} وظائف متاحة الآن`),
    openApp: "أرسل طلبًا عامًا",
    seeRoles: "الوظائف المتاحة",
    whyWork: "لماذا تعمل معنا",
    lifeTitle: "عمل منظّم ليساعدك على النجاح",
    lifeLead: "العمل التشغيلي الجيد لا يعني أن تعمل بجهد أكبر، بل أن تعرف بالضبط ما هو متوقع منك، وأن تجد الدعم لتحقيقه.",
    rolesTitle: "الوظائف المتاحة",
    rolesLead: "اختر وظيفة لترى وصفها الكامل وتتقدم إليها.",
    noRole: "لم تجد الوظيفة المناسبة؟",
    lookTitle: "ما الذي نبحث عنه",
    lookLead: "المهارات يمكن تعلّمها. أما هذه الصفات فهي ما يجعل الأشخاص متميزين في العمل التشغيلي.",
    hiringTitle: "كيف يتم التوظيف",
    hiringLead: "خطوات واضحة بلا غموض، فتعرف دائمًا أين وصل طلبك.",
    step: (n: number) => `الخطوة ${n}`,
    faqTitle: "أسئلة يطرحها المتقدمون",
    closingTitle: "مستعد لعمل تفخر به؟",
    closingBody: "اختر وظيفة تناسبك، أو عرّفنا بنفسك من خلال طلب عام.",
  },
};

export function CareersView({ locale }: { locale: Locale }) {
  const t = ui(locale);
  const L = (p: string) => lhref(locale, p);
  const x = T[locale];
  const v = (s: string) => (locale === "ar" ? (VALUES_AR[s] ?? s) : s);
  const { careersFaqs, careersHero, hiringSteps, reasonsToJoin, whatWeLookFor } = getContent(locale);
  const crumbs = [
    { name: t.home, path: L("/") },
    { name: t.nav.careers, path: L("/careers") },
  ];
  // Arabic visitors see a role's Arabic version where one exists.
  const open = getOpenJobs().map((j) => (locale === "ar" ? (getCounterpart(j)?.lang === "ar" ? getCounterpart(j)! : j) : j));
  const jobs: JobSummary[] = open.map((j) => ({
    slug: j.slug,
    title: j.title,
    team: v(j.team),
    type: v(j.type),
    workplace: v(j.workplace),
    location: j.location,
    summary: j.summary,
    postedLabel: locale === "ar" ? formatPostedAr(j.posted) : formatPosted(j.posted),
  }));

  return (
    <>
      <PageHero
        crumbs={crumbs}
        title={careersHero.title}
        lead={careersHero.lead}
        aside={
          <div className="panel p-6 sm:p-7">
            <p className="flex items-center gap-2.5 text-sm text-fg-muted">
              <span aria-hidden="true" className="relative flex size-2.5">
                <span className="absolute inline-flex size-full animate-ping rounded-full bg-cyan-400 opacity-60 motion-reduce:hidden" />
                <span className="relative inline-flex size-2.5 rounded-full bg-cyan-400" />
              </span>
              {x.openNow(open.length)}
            </p>
            <ul className="mt-5 grid gap-2">
              {open.slice(0, 4).map((j) => (
                <li key={j.slug}>
                  <Link href={`/careers/${j.slug}`} className="group flex items-center justify-between gap-4 rounded-[var(--radius-md)] border border-line px-4 py-3.5 transition-colors hover:border-line-strong hover:bg-slate-700/40">
                    <span>
                      <span className="block font-semibold">{j.title}</span>
                      <span className="block text-sm text-fg-subtle">
                        {v(j.type)} · {v(j.workplace)}
                      </span>
                    </span>
                    <ArrowRight size={18} className="flex-none text-fg-subtle transition-transform group-hover:translate-x-0.5 group-hover:text-cyan-300 rtl:rotate-180 rtl:group-hover:-translate-x-0.5" aria-hidden="true" />
                  </Link>
                </li>
              ))}
            </ul>
            <Link href={L("/careers/apply")} className="link-signal mt-5 text-sm">
              {x.openApp}
            </Link>
          </div>
        }
      >
        <ButtonLink href="#roles">{x.seeRoles}</ButtonLink>
        <ButtonLink href="#life" variant="secondary">
          {x.whyWork}
        </ButtonLink>
      </PageHero>

      <Section surface="light" id="life" labelledBy="life-title">
        <SectionHeader
          id="life-title"
          title={x.lifeTitle}
          lead={x.lifeLead}
          size="md"
        />
        <ul className="mt-12 grid gap-px overflow-hidden rounded-[var(--radius-lg)] border border-line bg-line sm:grid-cols-2 lg:grid-cols-3">
          {reasonsToJoin.map((r) => {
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
          <SectionHeader id="roles-title" title={x.rolesTitle} lead={x.rolesLead} size="md" />
        </div>
        <div className="mt-10">
          <JobBoard jobs={jobs} />
        </div>
        {open.length > 0 && (
        <p className="mt-8 text-fg-muted">
          {x.noRole}{" "}
          <Link href={L("/careers/apply")} className="font-semibold text-fg underline underline-offset-4">
            {x.openApp}
          </Link>
          .
        </p>
        )}
      </Section>

      <Section surface="dark" labelledBy="look-title">
        <div className="grid gap-12 lg:grid-cols-[0.9fr_1.1fr] lg:items-center">
          <SectionHeader
            id="look-title"
            title={x.lookTitle}
            lead={x.lookLead}
            size="md"
          />
          <ul className="grid gap-4 sm:grid-cols-2">
            {whatWeLookFor.map((q) => (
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
        <SectionHeader id="process-title" title={x.hiringTitle} lead={x.hiringLead} size="md" />
        <ol className="mt-12 grid gap-0 border-s border-line-strong md:grid-cols-3 md:gap-x-8 md:gap-y-10 md:border-s-0 lg:grid-cols-6">
          {hiringSteps.map((s, i) => (
            <li key={s.title} className="relative pb-8 ps-8 last:pb-0 md:border-t md:border-line-strong md:pb-0 md:ps-0 md:pt-6">
              <span aria-hidden="true" className="absolute -start-[5px] top-1.5 size-[9px] bg-navy-900 md:-top-[5px] md:start-0" />
              <p className="text-sm font-semibold text-violet-600">{x.step(i + 1)}</p>
              <h3 className="mt-1 font-semibold">{s.title}</h3>
              <p className="mt-1.5 text-sm leading-relaxed text-fg-muted">{s.body}</p>
            </li>
          ))}
        </ol>
      </Section>

      <Section surface="paper" labelledBy="careers-faq-title">
        <div className="grid gap-12 lg:grid-cols-[0.8fr_1.2fr]">
          <SectionHeader id="careers-faq-title" title={x.faqTitle} size="md" />
          <FaqList faqs={careersFaqs} />
        </div>
      </Section>

      <ClosingCta
        locale={locale}
        title={x.closingTitle}
        body={x.closingBody}
        primary={{ label: x.seeRoles, href: L("/careers#roles") }}
        secondary={{ label: x.openApp, href: L("/careers/apply") }}
      />

      <JsonLd data={[breadcrumbJsonLd(crumbs), faqJsonLd(careersFaqs)]} />
    </>
  );
}
