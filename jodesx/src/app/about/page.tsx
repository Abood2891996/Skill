import { createMetadata } from "@/lib/seo/metadata";
import { ABOUT_META, AboutView } from "@/views/AboutView";

export const metadata = createMetadata({ ...ABOUT_META.en, path: "/about" });

export default function AboutPage() {
  return <AboutView locale="en" />;
}
