/**
 * Locales of the website. English lives at the root (/services), Arabic under /ar (/ar/services).
 * Content and UI strings for each locale live in src/content (English) and src/content/ar (Arabic).
 */
export const locales = ["en", "ar"] as const;
export type Locale = (typeof locales)[number];

export const localeInfo = {
  en: { htmlLang: "en", dir: "ltr", ogLocale: "en_US", name: "English" },
  ar: { htmlLang: "ar", dir: "rtl", ogLocale: "ar_AR", name: "العربية" },
} as const satisfies Record<Locale, { htmlLang: string; dir: "ltr" | "rtl"; ogLocale: string; name: string }>;

export const AR_PREFIX = "/ar";

/** Pages that exist only in English (job postings). The Arabic site links to them as they are. */
const englishOnly = (path: string) => /^\/careers\/(?!apply(?:$|[/?#]))[^/?#]+/.test(path);

/**
 * Prefixes an internal path for the given locale: "/services" → "/ar/services".
 * External links, mailto:, tel:, in-page anchors and English-only pages are returned unchanged.
 */
export function localizePath(locale: Locale, href: string): string {
  if (locale === "en" || !href.startsWith("/") || href.startsWith("//")) return href;
  if (href === AR_PREFIX || href.startsWith(`${AR_PREFIX}/`) || href.startsWith(`${AR_PREFIX}?`) || href.startsWith(`${AR_PREFIX}#`)) return href;
  if (englishOnly(href)) return href;
  if (href === "/") return AR_PREFIX;
  if (href.startsWith("/#") || href.startsWith("/?")) return `${AR_PREFIX}${href.slice(1)}`;
  return `${AR_PREFIX}${href}`;
}

/** Splits a pathname into its locale and the locale-free path: "/ar/about" → { locale: "ar", path: "/about" }. */
export function parsePath(pathname: string): { locale: Locale; path: string } {
  if (pathname === AR_PREFIX || pathname.startsWith(`${AR_PREFIX}/`)) {
    return { locale: "ar", path: pathname.slice(AR_PREFIX.length) || "/" };
  }
  return { locale: "en", path: pathname || "/" };
}

/**
 * The address of the current page in the other language. Job postings exist only in
 * English, so from a job page the Arabic switch leads to the Arabic careers page.
 */
export function counterpartPath(pathname: string, target: Locale): string {
  const { path } = parsePath(pathname);
  if (target === "ar" && englishOnly(path)) return `${AR_PREFIX}/careers`;
  return localizePath(target, path);
}

/** Simple placeholder formatting for UI strings: fmt("About {name}", { name: "Sales" }). */
export function fmt(template: string, values: Record<string, string | number>): string {
  return template.replace(/\{(\w+)\}/g, (m, key: string) => (key in values ? String(values[key]) : m));
}

/** Picks the plural form for a count using the locale's plural rules ("zero" is used for 0 when given). */
export function plural(locale: Locale, forms: Record<string, string>, n: number): string {
  const category = n === 0 && forms.zero ? "zero" : new Intl.PluralRules(locale).select(n);
  return (forms[category] ?? forms.other ?? "").replace("{n}", String(n));
}
