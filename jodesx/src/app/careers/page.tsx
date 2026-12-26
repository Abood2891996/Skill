import { createMetadata } from "@/lib/seo/metadata";
import { CAREERS_META, CareersView } from "@/views/CareersView";

export const metadata = createMetadata({ ...CAREERS_META.en, path: "/careers" });

export default function CareersPage() {
  return <CareersView locale="en" />;
}
