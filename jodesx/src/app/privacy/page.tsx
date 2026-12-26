import { createMetadata } from "@/lib/seo/metadata";
import { PRIVACY_META, PrivacyView } from "@/views/PrivacyView";

export const metadata = createMetadata({ ...PRIVACY_META.en, path: "/privacy" });

export default function PrivacyPage() {
  return <PrivacyView locale="en" />;
}
