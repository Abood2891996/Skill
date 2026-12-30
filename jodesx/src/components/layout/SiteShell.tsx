import type { Metadata, Viewport } from "next";
import type { ReactNode } from "react";
import { SiteFooter } from "@/components/layout/SiteFooter";
import { MobileCta } from "@/components/navigation/MobileCta";
import { SiteHeader } from "@/components/navigation/SiteHeader";
import { JsonLd } from "@/components/ui/JsonLd";
import { CommandMenu } from "@/components/ux/CommandMenu";
import { Spotlight } from "@/components/ux/Spotlight";
import { getContent } from "@/content/bundle";
import { site } from "@/content/site";
import { getUi, localeInfo, type Locale } from "@/i18n";
import { LocaleProvider } from "@/i18n/LocaleProvider";
import { instrument } from "@/lib/fonts";
import { organizationJsonLd, websiteJsonLd } from "@/lib/seo/structured-data";

/** Site-wide metadata for a language's root layout. */
export function rootMetadata(locale: Locale): Metadata {
  const { copy } = getContent(locale);
  return {
    metadataBase: new URL(site.url),
    title: { default: copy.meta.siteTitle, template: `%s | ${site.name}` },
    description: copy.meta.siteDescription,
    applicationName: site.name,
    openGraph: { siteName: site.name, type: "website", locale: localeInfo[locale].ogLocale },
    twitter: { card: "summary_large_image" },
    robots: { index: true, follow: true },
    formatDetection: { telephone: false },
    // Google Search Console ownership verification for www.jodesx.com
    verification: { google: "rNkSC3I96srw3XN11LAOY19tTidDYGHB9UL7-5P4lBk" },
  };
}

export const rootViewport: Viewport = {
  themeColor: "#0B1220",
  colorScheme: "dark light",
};

/**
 * The <html> document for one language: direction, fonts, header, footer and search.
 * Each language has its own root layout (app/(en) and app/(ar)) that renders this.
 */
export function SiteShell({ locale, fontClass = "", children }: { locale: Locale; fontClass?: string; children: ReactNode }) {
  const c = getContent(locale);
  const info = localeInfo[locale];
  const headerNav = {
    primary: c.nav.primary,
    services: c.services.map(({ slug, name, href, summary }) => ({ slug, name, href, summary })),
  };
  const commandData = {
    services: c.services.map(({ name, tagline, summary, href }) => ({ name, tagline, summary, href })),
    faqs: c.generalFaqs,
  };
  const fonts = `${instrument.variable} ${fontClass}`.trim();

  return (
    <html lang={info.htmlLang} dir={info.dir} className={fonts}>
      <body>
        <LocaleProvider locale={locale} ui={getUi(locale)}>
          <SiteHeader nav={headerNav} />
          <main id="main" tabIndex={-1} className="outline-none">
            {children}
          </main>
          <SiteFooter locale={locale} />
          <MobileCta />
          <CommandMenu data={commandData} />
          <Spotlight />
        </LocaleProvider>
        <JsonLd data={[organizationJsonLd(c.copy.meta.siteDescription), websiteJsonLd(locale)]} />
      </body>
    </html>
  );
}
