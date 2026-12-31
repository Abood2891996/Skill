import { absoluteUrl, site } from "@/content/site";
import type { Faq, Service } from "@/content/types";
import { localizePath, type Locale } from "@/i18n/config";

type JsonLd = Record<string, unknown>;

/** `description` is the site description in the page language. */
export function organizationJsonLd(description: string = site.description): JsonLd {
  return {
    "@context": "https://schema.org",
    "@type": "Organization",
    "@id": absoluteUrl("/#organization"),
    name: site.name,
    url: site.url,
    logo: absoluteUrl("/brand/jodesx-social-avatar.png"),
    description,
    address: { "@type": "PostalAddress", addressCountry: "JO" },
    areaServed: "Worldwide",
    knowsLanguage: ["ar", "en"],
    sameAs: Object.values(site.social),
    ...(site.contactEmail
      ? {
          email: site.contactEmail,
          contactPoint: {
            "@type": "ContactPoint",
            contactType: "sales",
            email: site.contactEmail,
            url: absoluteUrl("/contact"),
            availableLanguage: ["English", "Arabic"],
          },
        }
      : {}),
  };
}

export function websiteJsonLd(locale: Locale = "en"): JsonLd {
  return {
    "@context": "https://schema.org",
    "@type": "WebSite",
    "@id": absoluteUrl(locale === "en" ? "/#website" : `${localizePath(locale, "/")}#website`),
    name: site.name,
    url: locale === "en" ? site.url : absoluteUrl(localizePath(locale, "/")),
    publisher: { "@id": absoluteUrl("/#organization") },
    inLanguage: locale,
  };
}

export function serviceJsonLd(service: Service, locale: Locale = "en"): JsonLd {
  return {
    "@context": "https://schema.org",
    "@type": "Service",
    name: service.name,
    serviceType: service.name,
    description: service.meta.description,
    url: absoluteUrl(localizePath(locale, service.href)),
    ...(locale === "en" ? {} : { inLanguage: locale }),
    provider: { "@id": absoluteUrl("/#organization") },
    areaServed: "Worldwide",
  };
}

export function faqJsonLd(faqs: Faq[]): JsonLd {
  return {
    "@context": "https://schema.org",
    "@type": "FAQPage",
    mainEntity: faqs.map((f) => ({
      "@type": "Question",
      name: f.question,
      acceptedAnswer: { "@type": "Answer", text: f.answer },
    })),
  };
}

export function breadcrumbJsonLd(items: { name: string; path: string }[]): JsonLd {
  return {
    "@context": "https://schema.org",
    "@type": "BreadcrumbList",
    itemListElement: items.map((item, i) => ({
      "@type": "ListItem",
      position: i + 1,
      name: item.name,
      item: absoluteUrl(item.path),
    })),
  };
}
