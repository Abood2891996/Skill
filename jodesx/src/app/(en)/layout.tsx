import { rootMetadata, rootViewport, SiteShell } from "@/components/layout/SiteShell";
import "@/styles/globals.css";

export const metadata = rootMetadata("en");
export const viewport = rootViewport;

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return <SiteShell locale="en">{children}</SiteShell>;
}
