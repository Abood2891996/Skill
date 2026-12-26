import { createMetadata } from "@/lib/seo/metadata";
import { APPLY_META, ApplyView } from "@/views/ApplyView";

export const metadata = createMetadata({ ...APPLY_META.en, path: "/careers/apply" });

export default function OpenApplicationPage() {
  return <ApplyView locale="en" />;
}
