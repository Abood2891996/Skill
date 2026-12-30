import { LogoSymbol } from "@/components/brand/Logo";
import { ClosingCta } from "@/components/sections/ClosingCta";
import { PageHero } from "@/components/sections/PageHero";
import { JsonLd } from "@/components/ui/JsonLd";
import { Section, SectionHeader } from "@/components/ui/Section";
import { getContent } from "@/content/bundle";
import { getUi, type Locale } from "@/i18n";
import { crumbsJsonLd } from "./shared";

export function AboutView({ locale }: { locale: Locale }) {
  const c = getContent(locale);
  const ui = getUi(locale);
  const { about } = c;
  const p = c.copy.aboutPage;
  const crumbs = [
    { name: ui.common.home, path: "/" },
    { name: c.copy.crumbs.about, path: "/about" },
  ];

  return (
    <>
      <PageHero crumbs={crumbs} crumbLabel={ui.common.breadcrumb} title={about.hero.title} lead={about.hero.lead} />

      <Section surface="light" labelledBy="why-exists-title">
        <div className="grid gap-12 lg:grid-cols-[0.8fr_1.2fr]">
          <SectionHeader id="why-exists-title" title={about.why.title} size="md" />
          <div className="grid max-w-[64ch] gap-6 text-[1.125rem] leading-relaxed text-fg-muted">
            {about.why.paragraphs.map((para) => (
              <p key={para.slice(0, 32)}>{para}</p>
            ))}
          </div>
        </div>
      </Section>

      <Section surface="paper" labelledBy="philosophy-title">
        <SectionHeader id="philosophy-title" title={p.philosophy.title} lead={p.philosophy.lead} size="md" />
        <ul className="mt-12 grid gap-px overflow-hidden rounded-[var(--radius-lg)] border border-line bg-line md:grid-cols-2">
          {about.philosophy.map((item) => (
            <li key={item.title} className="bg-surface-raised p-7 sm:p-9">
              <h3 className="type-title">{item.title}</h3>
              <p className="mt-3 text-fg-muted">{item.body}</p>
            </li>
          ))}
        </ul>
      </Section>

      <Section surface="dark" labelledBy="jordan-title">
        <div className="grid items-center gap-12 lg:grid-cols-[1.1fr_0.9fr]">
          <div>
            <SectionHeader id="jordan-title" title={about.jordan.title} size="md" />
            <div className="mt-6 grid max-w-[60ch] gap-5 text-fg-muted">
              {about.jordan.paragraphs.map((para) => (
                <p key={para.slice(0, 32)}>{para}</p>
              ))}
            </div>
          </div>
          <TimeZoneBand caption={p.zones.caption} labels={p.zones.rows} />
        </div>
      </Section>

      <Section surface="light" labelledBy="name-title">
        <div className="grid items-center gap-10 md:grid-cols-[auto_1fr]">
          <div className="surface-dark grid size-40 place-items-center rounded-[var(--radius-xl)]">
            <LogoSymbol size={88} />
          </div>
          <div className="max-w-2xl">
            <h2 id="name-title" className="type-display-md">
              {p.mark.title}
            </h2>
            <p className="mt-4 text-fg-muted">{p.mark.body}</p>
          </div>
        </div>
      </Section>

      <ClosingCta title={p.closing.title} body={p.closing.body} secondary={{ label: ui.common.howWeWork, href: "/how-we-work" }} locale={locale} />

      <JsonLd data={crumbsJsonLd(locale, crumbs)} />
    </>
  );
}

/**
 * Business-hours overlap, shown as bands against the Jordan working day (UTC+3).
 * The time axis always runs left to right (clock order), in both languages.
 */
function TimeZoneBand({ caption, labels }: { caption: string; labels: string[] }) {
  // Hours expressed in Jordan local time (UTC+3), standard working day 09:00–18:00.
  const rows = [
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
        {rows.map((r, i) => (
          <li key={labels[i]}>
            <p className="text-sm font-medium">{labels[i]}</p>
            <div className="relative mt-2 h-2 rounded-full bg-line" dir="ltr">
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
