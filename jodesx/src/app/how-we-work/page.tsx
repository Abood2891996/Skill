import { createMetadata } from "@/lib/seo/metadata";
import { HOW_META, HowView } from "@/views/HowView";

export const metadata = createMetadata({ ...HOW_META.en, path: "/how-we-work" });

export default function HowWeWorkPage() {
  return <HowView locale="en" />;
}
