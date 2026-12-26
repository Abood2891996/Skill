import { createMetadata } from "@/lib/seo/metadata";
import { WHY_META, WhyView } from "@/views/WhyView";

export const metadata = createMetadata({ ...WHY_META.en, path: "/why-jodesx" });

export default function WhyPage() {
  return <WhyView locale="en" />;
}
