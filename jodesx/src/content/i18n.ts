/**
 * Site languages. English pages live at their usual paths; Arabic pages live
 * under /ar with the same structure (/services/sales → /ar/services/sales).
 */
export type Locale = "en" | "ar";

export const locales: Locale[] = ["en", "ar"];

/** Locale of a pathname. */
export function localeOf(pathname: string | null | undefined): Locale {
  return pathname === "/ar" || pathname?.startsWith("/ar/") ? "ar" : "en";
}

/** Internal link for a locale. Anchors, mailto and external links are left as they are. */
export function lhref(locale: Locale, path: string): string {
  if (locale === "en" || !path.startsWith("/") || path.startsWith("/ar/") || path === "/ar") return path;
  if (path === "/") return "/ar";
  if (path.startsWith("/?") || path.startsWith("/#")) return `/ar${path.slice(1)}`;
  return `/ar${path}`;
}

/** The English path behind any pathname (strips /ar). */
export function basePath(pathname: string): string {
  if (pathname === "/ar") return "/";
  return pathname.startsWith("/ar/") ? pathname.slice(3) : pathname;
}

/** The same page in the other language. */
export function switchHref(pathname: string): string {
  const base = basePath(pathname);
  return localeOf(pathname) === "ar" ? base : lhref("ar", base);
}

export const dirOf = (locale: Locale) => (locale === "ar" ? "rtl" : "ltr");
