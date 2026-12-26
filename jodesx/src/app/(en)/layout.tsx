import { rootMetadata, rootViewport, SiteShell } from "@/components/layout/SiteShell";
import { plexArabicLazy } from "@/lib/fonts-arabic";
import "@/styles/globals.css";

export const metadata = rootMetadata("en");
export const viewport = rootViewport;

export default function RootLayout({ children }: { children: React.ReactNode }) {
  // The Arabic face is loaded only where Arabic text appears (the worked examples).
  return (
    <SiteShell locale="en" fontClass={plexArabicLazy.variable}>
      {children}
    </SiteShell>
  );
}
