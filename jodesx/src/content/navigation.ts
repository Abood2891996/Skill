import { lhref, type Locale } from "./i18n";
import { getServices } from "./localized";
import { ui } from "./ui";

export interface NavLink {
  label: string;
  href: string;
  description?: string;
}

/** Service links for a language (hrefs already carry the /ar prefix where needed). */
export function serviceNavFor(locale: Locale): NavLink[] {
  return getServices(locale).map((s) => ({ label: s.name, href: lhref(locale, s.href), description: s.summary }));
}

export function primaryNavFor(locale: Locale): NavLink[] {
  const t = ui(locale).nav;
  return [
    { label: t.why, href: lhref(locale, "/why-jodesx") },
    { label: t.how, href: lhref(locale, "/how-we-work") },
    { label: t.about, href: lhref(locale, "/about") },
    { label: t.careers, href: lhref(locale, "/careers") },
    { label: t.contact, href: lhref(locale, "/contact") },
  ];
}

export function footerNavFor(locale: Locale): { title: string; links: NavLink[] }[] {
  const t = ui(locale);
  return [
    {
      title: t.services,
      links: [{ label: t.allServices, href: lhref(locale, "/services") }, ...serviceNavFor(locale).map(({ label, href }) => ({ label, href }))],
    },
    {
      title: t.footer.company,
      links: [
        { label: t.nav.why, href: lhref(locale, "/why-jodesx") },
        { label: t.nav.how, href: lhref(locale, "/how-we-work") },
        { label: t.nav.aboutLong, href: lhref(locale, "/about") },
        { label: t.nav.careers, href: lhref(locale, "/careers") },
        { label: t.startInquiry, href: lhref(locale, "/contact") },
      ],
    },
    {
      title: t.footer.legal,
      links: [
        { label: t.nav.privacy, href: lhref(locale, "/privacy") },
        { label: t.nav.terms, href: lhref(locale, "/terms") },
      ],
    },
  ];
}

/* English defaults, kept for existing imports. */
export const serviceNav: NavLink[] = serviceNavFor("en");
export const primaryNav: NavLink[] = primaryNavFor("en");
export const footerNav = footerNavFor("en");
