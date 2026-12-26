import type { Metadata, Viewport } from "next";
import localFont from "next/font/local";
import { IBM_Plex_Sans_Arabic } from "next/font/google";
import { LocaleShell } from "@/components/layout/LocaleShell";
import { SiteFooter } from "@/components/layout/SiteFooter";
import { SiteHeader } from "@/components/navigation/SiteHeader";
import { JsonLd } from "@/components/ui/JsonLd";
import { CommandMenu } from "@/components/ux/CommandMenu";
import { Spotlight } from "@/components/ux/Spotlight";
import { site } from "@/content/site";
import { organizationJsonLd, websiteJsonLd } from "@/lib/seo/structured-data";
import "@/styles/globals.css";

const instrument = localFont({
  src: "./fonts/InstrumentSans-Variable.woff2",
  variable: "--font-instrument",
  weight: "400 700",
  display: "swap",
  // Width axis (75–100) is used for condensed display type.
  declarations: [{ prop: "font-stretch", value: "75% 100%" }],
});

// Arabic typeface for /ar pages. Not preloaded, so English pages never download it.
const arabic = IBM_Plex_Sans_Arabic({
  subsets: ["arabic"],
  weight: ["400", "500", "600", "700"],
  variable: "--font-arabic",
  display: "swap",
  preload: false,
});

export const metadata: Metadata = {
  metadataBase: new URL(site.url),
  title: { default: `${site.name} — Business operations and outsourcing`, template: `%s | ${site.name}` },
  description: site.description,
  applicationName: site.name,
  openGraph: { siteName: site.name, type: "website", locale: "en_US" },
  twitter: { card: "summary_large_image" },
  robots: { index: true, follow: true },
  formatDetection: { telephone: false },
  // Google Search Console ownership verification for www.jodesx.com
  verification: { google: "rNkSC3I96srw3XN11LAOY19tTidDYGHB9UL7-5P4lBk" },
};

export const viewport: Viewport = {
  themeColor: "#0B1220",
  colorScheme: "dark light",
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en" className={`${instrument.variable} ${arabic.variable}`}>
      <body>
        <LocaleShell footers={{ en: <SiteFooter locale="en" />, ar: <SiteFooter locale="ar" /> }}>
          <SiteHeader />
          <main id="main" tabIndex={-1} className="outline-none">
            {children}
          </main>
          <CommandMenu />
          <Spotlight />
        </LocaleShell>
        <JsonLd data={[organizationJsonLd(), websiteJsonLd()]} />
      </body>
    </html>
  );
}
