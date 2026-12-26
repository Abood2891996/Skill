import { createMetadata } from "@/lib/seo/metadata";
import { ABOUT_META, AboutView } from "@/views/AboutView";

export const metadata = createMetadata({ ...ABOUT_META.ar, path: "/ar/about", locale: "ar" });

export default function Page() {
  return <AboutView locale="ar" />;
}
