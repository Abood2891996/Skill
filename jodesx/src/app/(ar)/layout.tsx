import { rootMetadata, rootViewport, SiteShell } from "@/components/layout/SiteShell";
import { plexArabic } from "@/lib/fonts-arabic";
import "@/styles/globals.css";

export const metadata = rootMetadata("ar");
export const viewport = rootViewport;

/** Root layout of the Arabic site (/ar): <html lang="ar" dir="rtl"> with the Arabic typeface. */
export default function ArabicRootLayout({ children }: { children: React.ReactNode }) {
  return (
    <SiteShell locale="ar" fontClass={plexArabic.variable}>
      {children}
    </SiteShell>
  );
}
