import type { Metadata } from "next";
import { basePath, lhref, type Locale } from "@/content/i18n";
import { absoluteUrl, site } from "@/content/site";

interface PageMetadataInput {
  title: string;
  description: string;
  /** The page's path in its own language (e.g. /ar/about for the Arabic About page). */
  path: string;
  /** Use the bare title without the " | JoDesx" suffix (home page). */
  absoluteTitle?: boolean;
  /** True when the route has its own opengraph-image file. */
  ownImage?: boolean;
  /** Page language. Defaults to English. */
  locale?: Locale;
  /** Share image to use instead of the site-wide card (e.g. the English service card on an Arabic page). */
  image?: string;
  /** False when the page has no counterpart in the other language. */
  hasTranslation?: boolean;
}

/** Builds consistent per-page metadata: title, description, canonical, language alternates, Open Graph, Twitter. */
export function createMetadata({
  title,
  description,
  path,
  absoluteTitle = false,
  ownImage = false,
  locale = "en",
  image,
  hasTranslation = true,
}: PageMetadataInput): Metadata {
  const url = absoluteUrl(path);
  const fullTitle = absoluteTitle ? title : `${title} | ${site.name}`;
  const base = basePath(path);
  const images = ownImage ? undefined : [{ url: image ?? absoluteUrl("/opengraph-image"), width: 1200, height: 630, alt: site.name }];
  return {
    title: absoluteTitle ? { absolute: title } : title,
    description,
    alternates: {
      canonical: url,
      ...(hasTranslation
        ? { languages: { en: absoluteUrl(base), ar: absoluteUrl(lhref("ar", base)), "x-default": absoluteUrl(base) } }
        : {}),
    },
    openGraph: {
      type: "website",
      url,
      title: fullTitle,
      description,
      siteName: site.name,
      locale: locale === "ar" ? "ar_SA" : "en_US",
      ...(locale === "en" ? { alternateLocale: ["ar_SA"] } : { alternateLocale: ["en_US"] }),
      // Pages without their own opengraph-image route share the site-wide card.
      ...(images ? { images } : {}),
    },
    twitter: { card: "summary_large_image", title: fullTitle, description, ...(images ? { images: images.map((i) => i.url) } : {}) },
  };
}
