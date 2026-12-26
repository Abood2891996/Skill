import { findService, getContent } from "@/content/bundle";
import type { ServiceSlug } from "@/content/types";
import type { Locale } from "@/i18n/config";
import { createMetadata } from "@/lib/seo/metadata";

type PageKey = "home" | "services" | "why" | "how" | "about" | "careers" | "apply" | "contact" | "privacy" | "terms";

const PATHS: Record<PageKey, string> = {
  home: "/",
  services: "/services",
  why: "/why-jodesx",
  how: "/how-we-work",
  about: "/about",
  careers: "/careers",
  apply: "/careers/apply",
  contact: "/contact",
  privacy: "/privacy",
  terms: "/terms",
};

/** Metadata for a page in the given language, from copy.meta. */
export function pageMetadata(locale: Locale, key: PageKey) {
  const m = getContent(locale).copy.meta[key];
  return createMetadata({ title: m.title, description: m.description, path: PATHS[key], locale, absoluteTitle: key === "home" });
}

export function serviceMetadata(locale: Locale, slug: ServiceSlug) {
  const s = findService(getContent(locale), slug);
  return createMetadata({ title: s.meta.title, description: s.meta.description, path: s.href, locale, ownImage: locale === "en" });
}
