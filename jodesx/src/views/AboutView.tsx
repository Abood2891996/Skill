import { ClosingCta } from "@/components/sections/ClosingCta";
import { PageHero } from "@/components/sections/PageHero";
import { LogoSymbol } from "@/components/brand/Logo";
import { JsonLd } from "@/components/ui/JsonLd";
import { Section, SectionHeader } from "@/components/ui/Section";
import { lhref, type Locale } from "@/content/i18n";
import { getContent } from "@/content/localized";
import { ui } from "@/content/ui";
import { breadcrumbJsonLd } from "@/lib/seo/structured-data";

export const ABOUT_META = {
  en: {
    title: "About JoDesx",
    description:
      "JoDesx is a Jordan-based operations company that designs, staffs and runs operational teams for businesses around the world, in Arabic and English.",
  },
  ar: {
    title: "عن JoDesx",
    description: "JoDesx شركة عمليات مقرها الأردن، تصمم فرقًا تشغيلية وتوفّرها وتديرها لشركات حول العالم، بالعربية والإنجليزية.",
  },
};

const T = {
  en: {
    philosophyTitle: "How we think about people and process",
    philosophyLead: "Four beliefs shape every engagement we take on.",
    markTitle: "The mark",
    markBody:
      "The JoDesx symbol joins a J and a D around a single square. The J is the connection to our clients; the D is the structure we build around their work; the square held inside is the operation itself — defined, contained and visible.",
    closingTitle: "Let's talk about your operation.",
    closingBody: "If the way we work sounds like what your business needs, the next step is a conversation.",
    bandCaption: "Standard working hours (09:00–18:00 local, winter time), shown in Jordan time",
    bands: ["Jordan, Saudi Arabia, Kuwait and Qatar (UTC+3)", "Central Europe (UTC+1)", "UAE (UTC+4)", "US Eastern (UTC−5)"],
  },
  ar: {
    philosophyTitle: "كيف ننظر إلى الأشخاص والإجراءات",
    philosophyLead: "أربع قناعات تحكم كل تعاقد نتولاه.",
    markTitle: "الشعار",
    markBody:
      "يجمع شعار JoDesx حرفَي J وD حول مربع واحد. يمثّل حرف J صلتنا بعملائنا، ويمثّل حرف D الهيكل الذي نبنيه حول عملهم، أما المربع في الداخل فهو العملية نفسها: محددة، ومحتواة، وظاهرة.",
    closingTitle: "لنتحدث عن عملياتك.",
    closingBody: "إذا كانت طريقة عملنا تناسب ما يحتاجه عملك، فالخطوة التالية محادثة.",
    bandCaption: "ساعات العمل المعتادة (من 09:00 إلى 18:00 بالتوقيت المحلي، في التوقيت الشتوي)، معروضة بتوقيت الأردن",
    bands: ["الأردن والسعودية والكويت وقطر (UTC+3)", "وسط أوروبا (UTC+1)", "الإمارات (UTC+4)", "شرق الولايات المتحدة (UTC−5)"],
  },
};

export function AboutView({ locale }: { locale: Locale }) {
  const t = ui(locale);
  const L = (p: string) => lhref(locale, p);
  const { about } = getContent(locale);
  const x = T[locale];
  const crumbs = [
    { name: t.home, path: L("/") },
    { name: t.nav.about, path: L("/about") },
  ];
  return (
    <>
      <PageHero crumbs={crumbs} title={about.hero.title} lead={about.hero.lead} />

      <Section surface="light" labelledBy="why-exists-title">
        <div className="grid gap-12 lg:grid-cols-[0.8fr_1.2fr]">
          <SectionHeader id="why-exists-title" title={about.why.title} size="md" />
          <div className="grid max-w-[64ch] gap-6 text-[1.125rem] leading-relaxed text-fg-muted">
            {about.why.paragraphs.map((p) => (
              <p key={p.slice(0, 32)}>{p}</p>
            ))}
          </div>
        </div>
      </Section>

      <Section surface="paper" labelledBy="philosophy-title">
        <SectionHeader id="philosophy-title" title={x.philosophyTitle} lead={x.philosophyLead} size="md" />
        <ul className="mt-12 grid gap-px overflow-hidden rounded-[var(--radius-lg)] border border-line bg-line md:grid-cols-2">
          {about.philosophy.map((p) => (
            <li key={p.title} className="bg-surface-raised p-7 sm:p-9">
              <h3 className="type-title">{p.title}</h3>
              <p className="mt-3 text-fg-muted">{p.body}</p>
            </li>
          ))}
        </ul>
      </Section>

      <Section surface="dark" labelledBy="jordan-title">
        <div className="grid items-center gap-12 lg:grid-cols-[1.1fr_0.9fr]">
          <div>
            <SectionHeader id="jordan-title" title={about.jordan.title} size="md" />
            <div className="mt-6 grid max-w-[60ch] gap-5 text-fg-muted">
              {about.jordan.paragraphs.map((p) => (
                <p key={p.slice(0, 32)}>{p}</p>
              ))}
            </div>
          </div>
          <TimeZoneBand caption={x.bandCaption} labels={x.bands} />
        </div>
      </Section>

      <Section surface="light" labelledBy="name-title">
        <div className="grid items-center gap-10 md:grid-cols-[auto_1fr]">
          <div className="surface-dark grid size-40 place-items-center rounded-[var(--radius-xl)]">
            <LogoSymbol size={88} />
          </div>
          <div className="max-w-2xl">
            <h2 id="name-title" className="type-display-md">
              {x.markTitle}
            </h2>
            <p className="mt-4 text-fg-muted">{x.markBody}</p>
          </div>
        </div>
      </Section>

      <ClosingCta
        locale={locale}
        title={x.closingTitle}
        body={x.closingBody}
        secondary={{ label: t.nav.how, href: L("/how-we-work") }}
      />

      <JsonLd data={breadcrumbJsonLd(crumbs)} />
    </>
  );
}

/** Business-hours overlap, shown as bands against the Jordan working day (UTC+3). Time runs left to right in both languages. */
function TimeZoneBand({ caption, labels }: { caption: string; labels: string[] }) {
  // Hours expressed in Jordan local time (UTC+3), standard working day 09:00–18:00.
  const spans = [
    { from: 9, to: 18, tone: "bg-cyan-400" },
    { from: 11, to: 20, tone: "bg-mist-300" },
    { from: 8, to: 17, tone: "bg-mist-300" },
    { from: 17, to: 26, tone: "bg-mist-300" },
  ];
  const start = 6;
  const span = 22; // 06:00 → 04:00 next day
  return (
    <figure className="panel p-6 sm:p-8">
      <figcaption className="text-sm text-fg-muted">{caption}</figcaption>
      <ul className="mt-6 grid gap-5">
        {spans.map((r, i) => (
          <li key={labels[i]}>
            <p className="text-sm font-medium">{labels[i]}</p>
            <div className="keep-ltr relative mt-2 h-2 rounded-full bg-line" dir="ltr">
              <span
                className={`absolute inset-y-0 rounded-full ${r.tone}`}
                style={{ left: `${((r.from - start) / span) * 100}%`, width: `${((r.to - r.from) / span) * 100}%` }}
              />
            </div>
          </li>
        ))}
      </ul>
      <div className="relative mt-3 h-4 text-xs text-fg-subtle" aria-hidden="true" dir="ltr">
        {[6, 12, 18, 24].map((h) => (
          <span key={h} className="absolute -translate-x-1/2 first:translate-x-0" style={{ left: `${((h - start) / span) * 100}%` }}>
            {String(h % 24).padStart(2, "0")}:00
          </span>
        ))}
      </div>
    </figure>
  );
}
