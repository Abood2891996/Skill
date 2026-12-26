import type { Metadata } from "next";
import { absoluteUrl, site } from "@/content/site";
import { localeInfo, localizePath, type Locale } from "@/i18n/config";

interface PageMetadataInput {
  title: string;
  description: string;
  /** Locale-free path, e.g. "/services". The Arabic URL is derived from it. */
  path: string;
  locale?: Locale;
  /** Use the bare title without the " | JoDesx" suffix (home page). */
  absoluteTitle?: boolean;
  /** True when the route has its own opengraph-image file. */
  ownImage?: boolean;
  /** False for pages that exist in one language only (no hreflang alternates). */
  bilingual?: boolean;
}

/** Social card for Arabic pages (rendered by scripts/build-og-ar.cjs; satori cannot shape Arabic). */
export const AR_OG_IMAGE = "/brand/jodesx-og-ar.png";

/** Builds consistent per-page metadata: title, description, canonical, hreflang, Open Graph, Twitter. */
export function createMetadata({
  title,
  description,
  path,
  locale = "en",
  absoluteTitle = false,
  ownImage = false,
  bilingual = true,
}: PageMetadataInput): Metadata {
  const url = absoluteUrl(localizePath(locale, path));
  const fullTitle = absoluteTitle ? title : `${title} | ${site.name}`;
  const image =
    locale === "ar"
      ? { url: absoluteUrl(AR_OG_IMAGE), width: 1200, height: 630, alt: site.name }
      : ownImage
        ? null
        : { url: absoluteUrl("/opengraph-image"), width: 1200, height: 630, alt: site.name };
  return {
    title: absoluteTitle ? { absolute: title } : title,
    description,
    alternates: {
      canonical: url,
      ...(bilingual
        ? {
            languages: {
              en: absoluteUrl(path),
              ar: absoluteUrl(localizePath("ar", path)),
              "x-default": absoluteUrl(path),
            },
          }
        : {}),
    },
    openGraph: {
      type: "website",
      url,
      title: fullTitle,
      description,
      siteName: site.name,
      locale: localeInfo[locale].ogLocale,
      ...(bilingual ? { alternateLocale: [localeInfo[locale === "en" ? "ar" : "en"].ogLocale] } : {}),
      // Pages without their own opengraph-image route share the site-wide card.
      ...(image ? { images: [image] } : {}),
    },
    twitter: { card: "summary_large_image", title: fullTitle, description, ...(image ? { images: [image.url] } : {}) },
  };
}
